"""Builds the skeleton of the API reference in docs/api from the interface sections of the units.

Usage:
  python tools/apidoc/generate.py skeleton [--force]   writes docs/api/<Area>/<Unit>.md for every public unit
  python tools/apidoc/generate.py index                writes docs/api/README.md from the unit pages
  python tools/apidoc/generate.py check                lists the placeholders that are still open

A skeleton page holds every type and every visible member with its declaration and a link to the source line. The
descriptions are written by hand in place of the TODO markers; an existing page is never overwritten without --force.
The source comment above a declaration is copied into an HTML comment as a hint for the writer.
"""
import json
import os
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / 'src'
DOCS = ROOT / 'docs' / 'api'
PACKAGES = ROOT / 'packages'
TODO = 'TODO: describe.'

# The public API: whole folders, plus single units of other folders that the API exposes
PUBLIC_FOLDERS = ['Api', 'Extract', 'Viewer', 'Vcl', 'Vcl/Skia', 'Vcl/Design', 'FMX', 'FMX/Skia', 'FMX/Design']
PUBLIC_UNITS = [
    'Pdf4D.Common.Defines', 'Pdf4D.Common.Log', 'Pdf4D.Common.Quad', 'Pdf4D.Common.Matrix', 'Pdf4D.Model.Rectangle',
    'Pdf4D.Render.Bitmap', 'Pdf4D.Render.CancelToken', 'Pdf4D.Render.Device.Interfaces', 'Pdf4D.Render.Options',
    'Pdf4D.Render.PageTransform', 'Pdf4D.Render.Renderer.Interfaces', 'Pdf4D.Render.Renderer',
    'Pdf4D.Render.Native.Backend', 'Pdf4D.Render.Native.Limits', 'Pdf4D.Render.Skia.Backend',
]

TYPE_RE = re.compile(r'^(\s*)([A-Za-z_]\w*)(<[^=]*>)?\s*=\s*(.*)$')
MEMBER_RE = re.compile(r'^\s*(class\s+)?(function|procedure|constructor|destructor|property|operator)\s+(&?\w+)', re.I)
FIELD_RE = re.compile(r'^\s*(&?\w+(\s*,\s*&?\w+)*)\s*:\s*[^=]+;\s*(//.*)?$')
VISIBILITY_RE = re.compile(r'^\s*(strict\s+)?(private|protected|public|published)\s*$', re.I)


def is_test_unit(path):
    return path.name.endswith('.Tests.pas') or path.name.endswith('.Tests.Support.pas')


def all_units():
    return sorted(p for p in SRC.rglob('*.pas') if not is_test_unit(p))


def public_units():
    result = []
    for path in all_units():
        folder = path.parent.relative_to(SRC).as_posix()
        if folder in PUBLIC_FOLDERS or path.stem in PUBLIC_UNITS:
            result.append(path)
    return result


def package_map():
    owner = {}
    for dpk in PACKAGES.glob('*.dpk'):
        for match in re.finditer(r'^\s*([\w.]+)\s+in\s+\'', dpk.read_text(encoding='utf-8-sig'), re.M):
            owner[match.group(1)] = dpk.stem
    return owner


def strip_line_comment(line):
    depth = 0
    in_string = False
    for index, char in enumerate(line):
        if char == "'":
            in_string = not in_string
        elif not in_string and line.startswith('//', index):
            return line[:index]
    return line


def without_test_blocks(lines):
    """Blanks the lines of {$IFDEF PDF4D_TESTS} blocks (keeping an {$ELSE} branch), so that line numbers stay right."""
    result = []
    in_test_block = False
    for line in lines:
        directive = line.strip().upper()
        if directive.startswith('{$IFDEF PDF4D_TESTS}'):
            in_test_block = True
            result.append('')
        elif in_test_block and directive.startswith('{$ELSE}'):
            in_test_block = False
            result.append('')
        elif in_test_block and directive.startswith('{$ENDIF}'):
            in_test_block = False
            result.append('')
        else:
            result.append('' if in_test_block else line)
    return result


def interface_lines(path):
    lines = without_test_blocks(path.read_text(encoding='utf-8-sig').splitlines())
    start = next(i for i, l in enumerate(lines) if re.match(r'^\s*interface\s*$', l))
    end = next(i for i, l in enumerate(lines) if re.match(r'^\s*implementation\s*$', l))
    return lines, start, end


def collect_comment(lines, index):
    """The // lines directly above lines[index], without a blank line between."""
    found = []
    cursor = index - 1
    while cursor >= 0:
        stripped = lines[cursor].strip()
        if stripped.startswith('//'):
            found.insert(0, stripped[2:].strip())
        elif stripped.startswith('[') or stripped.startswith('{$'):
            pass
        else:
            break
        cursor -= 1
    return ' '.join(found)


def read_statement(lines, index):
    """The declaration starting at lines[index], up to the ; that closes it outside parentheses."""
    parts = []
    depth = 0
    cursor = index
    while cursor < len(lines):
        code = strip_line_comment(lines[cursor]).rstrip()
        parts.append(code.strip())
        depth += code.count('(') + code.count('[') - code.count(')') - code.count(']')
        if depth <= 0 and code.endswith(';'):
            break
        cursor += 1
    return ' '.join(p for p in parts if p), cursor


def type_kind(rest):
    text = rest.strip().lower()
    if re.match(r'^(packed\s+)?record\s+helper\b', text):
        return 'record helper'
    if re.match(r'^class\s+helper\b', text):
        return 'class helper'
    if re.match(r'^(packed\s+)?record\b', text):
        return 'record'
    if re.match(r'^class\s+of\b', text):
        return 'class reference'
    if re.match(r'^class\b', text):
        return 'exception' if re.match(r'^class\s*\(\s*e\w*', text) else 'class'
    if re.match(r'^(disp)?interface\b', text):
        return 'interface'
    if text.startswith('('):
        return 'enum'
    if text.startswith('reference to'):
        return 'reference'
    if text.startswith('set of'):
        return 'set'
    if text.startswith('array') or text.startswith('tarray'):
        return 'array'
    if text.startswith('procedure') or text.startswith('function'):
        return 'procedural'
    return 'alias'


def has_body(kind, rest):
    if kind not in ('record', 'class', 'interface', 'record helper', 'class helper', 'exception'):
        return False
    code = strip_line_comment(rest).strip()
    # class(EPdfException); or a forward declaration
    return not code.endswith(';')


def parse_body(lines, start, indent, kind):
    members = []
    visible = kind in ('record', 'interface', 'record helper')
    cursor = start + 1
    while cursor < len(lines):
        line = lines[cursor]
        code = strip_line_comment(line).rstrip()
        stripped = code.strip()
        line_indent = len(line) - len(line.lstrip())
        if re.match(r'^end\s*;', stripped, re.I) and line_indent <= indent:
            return members, cursor
        visibility = VISIBILITY_RE.match(stripped)
        if visibility:
            visible = visibility.group(2).lower() in ('public', 'published')
            cursor += 1
            continue
        if not stripped or stripped.startswith('[') or stripped.startswith('{') or stripped.startswith("['"):
            cursor += 1
            continue
        member = MEMBER_RE.match(code)
        if member:
            statement, last = read_statement(lines, cursor)
            if visible:
                kind_word = member.group(2).lower()
                is_class = bool(member.group(1))
                members.append({
                    'kind': 'property' if kind_word == 'property' else ('constructor' if kind_word == 'constructor' else
                            'destructor' if kind_word == 'destructor' else 'operator' if kind_word == 'operator' else 'method'),
                    'name': member.group(3).lstrip('&'),
                    'static': is_class,
                    'declaration': statement,
                    'line': cursor + 1,
                    'comment': collect_comment(lines, cursor),
                })
            cursor = last + 1
            continue
        if re.match(r'^(class\s+)?(var|const|type)\s*$', stripped, re.I):
            cursor += 1
            continue
        # A nested type: its own visibility sections must not change the visibility of the outer type
        nested = TYPE_RE.match(code)
        if nested and has_body(type_kind(nested.group(4)), nested.group(4)):
            _, last = parse_body(lines, cursor, len(nested.group(1)), type_kind(nested.group(4)))
            cursor = last + 1
            continue
        field = FIELD_RE.match(code)
        if field and visible and not stripped.lower().startswith(('case ', 'class var')):
            members.append({
                'kind': 'field',
                'name': field.group(1).replace(' ', ''),
                'static': False,
                'declaration': stripped,
                'line': cursor + 1,
                'comment': collect_comment(lines, cursor),
            })
        cursor += 1
    return members, cursor


def parse_unit(path):
    lines, start, end = interface_lines(path)
    unit = {'name': path.stem, 'path': path.relative_to(ROOT).as_posix(), 'types': [], 'routines': [], 'constants': []}
    section = None
    cursor = start + 1
    while cursor < end:
        line = lines[cursor]
        stripped = strip_line_comment(line).strip()
        if re.match(r'^(type|const|resourcestring|var|uses)\b', stripped, re.I) and not TYPE_RE.match(stripped):
            section = stripped.split()[0].lower()
            if section == 'uses':
                _, cursor = read_statement(lines, cursor)
            cursor += 1
            continue
        if not stripped or stripped.startswith('{') or stripped.startswith('['):
            cursor += 1
            continue
        routine = MEMBER_RE.match(line)
        if routine and len(line) - len(line.lstrip()) == 0:
            statement, last = read_statement(lines, cursor)
            unit['routines'].append({'kind': 'routine', 'name': routine.group(3), 'declaration': statement,
                                     'line': cursor + 1, 'comment': collect_comment(lines, cursor)})
            cursor = last + 1
            continue
        if section in ('const', 'resourcestring'):
            match = re.match(r'^\s*(\w+)\s*(:\s*[^=]+)?=', line)
            if match:
                statement, last = read_statement(lines, cursor)
                unit['constants'].append({'kind': section, 'name': match.group(1), 'declaration': statement,
                                          'line': cursor + 1, 'comment': collect_comment(lines, cursor)})
                cursor = last + 1
                continue
        if section == 'type':
            match = TYPE_RE.match(line)
            if match:
                indent = len(match.group(1))
                rest = match.group(4)
                kind = type_kind(rest)
                code = strip_line_comment(rest).strip()
                is_forward = kind in ('class', 'interface') and re.match(r'^(class|interface)\s*;$', code, re.I)
                if is_forward:
                    cursor += 1
                    continue
                if has_body(kind, rest):
                    header = strip_line_comment(line).strip()
                    members, last = parse_body(lines, cursor, indent, kind)
                    unit['types'].append({'kind': kind, 'name': match.group(2) + (match.group(3) or ''), 'declaration': header,
                                          'line': cursor + 1, 'comment': collect_comment(lines, cursor), 'members': members})
                    cursor = last + 1
                    continue
                statement, last = read_statement(lines, cursor)
                unit['types'].append({'kind': kind, 'name': match.group(2) + (match.group(3) or ''), 'declaration': statement,
                                      'line': cursor + 1, 'comment': collect_comment(lines, cursor), 'members': []})
                cursor = last + 1
                continue
        cursor += 1
    return unit


def page_path(unit):
    folder = Path(unit['path']).parent.relative_to('src')
    return DOCS / folder / (unit['name'] + '.md')


def source_link(page, unit, line):
    relative = os.path.relpath(ROOT / unit['path'], page.parent).replace(os.sep, '/')
    return f'[{Path(unit["path"]).name}:{line}]({relative}#L{line})'


def hint(comment):
    return f'<!-- source: {comment.replace("--", "-")} -->\n' if comment else ''


def anchor(name):
    return re.sub(r'[^a-z0-9-]', '', name.lower().replace(' ', '-'))


MEMBER_GROUPS = [('field', 'Fields'), ('constructor', 'Constructors'), ('destructor', 'Destructors'),
                 ('method', 'Methods'), ('operator', 'Operators'), ('property', 'Properties')]


def render_unit(unit, package):
    page = page_path(unit)
    out = [f'# {unit["name"]}', '']
    relative = os.path.relpath(ROOT / unit['path'], page.parent).replace(os.sep, '/')
    out.append(f'Source: [{unit["path"]}]({relative}) · Package: `{package}`')
    out.append('')
    out.append(TODO)
    out.append('')
    if unit['types']:
        out += ['## Types', '', '| Type | Kind |', '|---|---|']
        for item in unit['types']:
            out.append(f'| [{item["name"]}](#{anchor(item["name"])}) | {item["kind"]} |')
        out.append('')
    for item in unit['types']:
        out += [f'## {item["name"]}', '', f'`{item["kind"]}` · {source_link(page, unit, item["line"])}', '',
                '```delphi', item['declaration'], '```', '', hint(item['comment']) + TODO, '']
        republished = [m for m in item['members'] if is_republished(m)]
        for kind, title in MEMBER_GROUPS:
            group = [m for m in item['members'] if m['kind'] == kind and not is_republished(m)]
            if not group:
                continue
            out += [f'### {title}', '']
            seen = []
            for member in group:
                if member['name'] in seen:
                    continue
                seen.append(member['name'])
                overloads = [m for m in group if m['name'] == member['name']]
                out += [f'#### {item["name"]}.{member["name"]}', '', '```delphi']
                out += [m['declaration'] for m in overloads]
                out += ['```', '']
                links = ', '.join(source_link(page, unit, m['line']) for m in overloads)
                comments = ' '.join(m['comment'] for m in overloads if m['comment'])
                out += [links, '', hint(comments) + TODO, '']
        if republished:
            names = ', '.join(f'`{m["name"]}`' for m in republished)
            out += ['### Inherited members made visible', '', f'{names}.', '']
    if unit['routines']:
        out += ['## Routines', '']
        for member in unit['routines']:
            out += [f'### {member["name"]}', '', '```delphi', member['declaration'], '```', '',
                    source_link(page, unit, member['line']), '', hint(member['comment']) + TODO, '']
    constants = [c for c in unit['constants'] if c['kind'] == 'const']
    if constants:
        out += ['## Constants', '']
        for member in constants:
            out += [f'### {member["name"]}', '', '```delphi', member['declaration'], '```', '',
                    source_link(page, unit, member['line']), '', hint(member['comment']) + TODO, '']
    strings = [c for c in unit['constants'] if c['kind'] == 'resourcestring']
    if strings:
        out += ['## Resource strings', '', '| Name | Text | Source |', '|---|---|---|']
        for member in strings:
            text = member['declaration'].split('=', 1)[1].strip().rstrip(';').replace('|', '\\|')
            out.append(f'| `{member["name"]}` | {text} | {source_link(page, unit, member["line"])} |')
        out.append('')
    return page, '\n'.join(out).rstrip() + '\n'


def is_republished(member):
    """A published property of the ancestor that is only made visible again: property Align;"""
    return member['kind'] == 'property' and ':' not in member['declaration']


def skeleton(force):
    owner = package_map()
    written = 0
    for path in public_units():
        unit = parse_unit(path)
        page, text = render_unit(unit, owner.get(unit['name'], '(none)'))
        if page.exists() and not force:
            continue
        page.parent.mkdir(parents=True, exist_ok=True)
        page.write_text(text, encoding='utf-8', newline='\n')
        written += 1
    print(f'{written} pages written to {DOCS.relative_to(ROOT)}')


def first_paragraph(page):
    lines = page.read_text(encoding='utf-8').splitlines()
    for line in lines[3:]:
        if line.strip() and not line.startswith(('#', '<!--', '|')):
            return line.strip()
    return ''


def index():
    owner = package_map()
    by_package = {}
    for path in public_units():
        page = page_path({'name': path.stem, 'path': path.relative_to(ROOT).as_posix()})
        by_package.setdefault(owner.get(path.stem, '(none)'), []).append((path.stem, page))
    out = ['# Pdf4D API reference', '',
           'The reference for the public API of Pdf4D: one page per unit, with every type and every public member, '
           'a short description and a link to the declaration in the source. The internal units are listed in '
           '[internals.md](internals.md).', '',
           'The pages were generated by `tools/apidoc/generate.py skeleton` and the descriptions were written by hand. '
           'Run `python tools/apidoc/generate.py check` to list descriptions that are still open.', '']
    for package in sorted(by_package):
        out += [f'## {package}', '', '| Unit | Description |', '|---|---|']
        for name, page in sorted(by_package[package]):
            relative = page.relative_to(DOCS).as_posix()
            out.append(f'| [{name}]({relative}) | {first_paragraph(page) if page.exists() else ""} |')
        out.append('')
    (DOCS / 'README.md').write_text('\n'.join(out).rstrip() + '\n', encoding='utf-8', newline='\n')
    print('README.md written')


def check():
    open_count = 0
    for page in sorted(DOCS.rglob('*.md')):
        text = page.read_text(encoding='utf-8')
        count = text.count(TODO) + text.count('<!-- source:')
        if count:
            print(f'{page.relative_to(ROOT)}: {count}')
            open_count += count
    print(f'{open_count} open')
    return 1 if open_count else 0


STRUCTURAL_HEADINGS = {'Types', 'Routines', 'Constants', 'Resource strings'}


def expected_headings(unit):
    types = {t['name'] for t in unit['types']}
    members = {f"{t['name']}.{m['name']}" for t in unit['types'] for m in t['members'] if not is_republished(m)}
    return types, members


def prune():
    """Removes from the existing pages the types and members that the source no longer declares as public."""
    removed_total = 0
    for path in public_units():
        unit = parse_unit(path)
        page = page_path(unit)
        if not page.exists():
            continue
        types, members = expected_headings(unit)
        lines = page.read_text(encoding='utf-8').splitlines()
        kept = []
        skip_level = 0
        removed = []
        for line in lines:
            level = len(line) - len(line.lstrip('#')) if line.startswith('#') else 0
            if skip_level and level and level <= skip_level:
                skip_level = 0
            if skip_level:
                continue
            title = line[level:].strip() if level else ''
            stale_type = level == 2 and title not in STRUCTURAL_HEADINGS and title not in types
            stale_member = level == 4 and title not in members
            if stale_type or stale_member:
                skip_level = level
                removed.append(title)
                continue
            kept.append(line)
        # The rows of the type table that point at a removed type
        stale_rows = {f'| [{name}](#{anchor(name)}) |' for name in removed}
        kept = [l for l in kept if not any(l.startswith(row) for row in stale_rows)]
        # A member group heading (### Fields) left without members
        cleaned = []
        for index, line in enumerate(kept):
            if line.startswith('### ') and line != '### Inherited members made visible':
                following = next((l for l in kept[index + 1:] if l.startswith('#')), '')
                if not following.startswith('#### '):
                    continue
            cleaned.append(line)
        if removed:
            text = re.sub(r'\n{3,}', '\n\n', '\n'.join(cleaned)).rstrip() + '\n'
            page.write_text(text, encoding='utf-8', newline='\n')
            print(f'{page.relative_to(ROOT)}: removed {", ".join(removed)}')
            removed_total += len(removed)
    print(f'{removed_total} sections removed')


def relink():
    """Points the source links of the existing pages at the current line of each declaration."""
    changed_total = 0
    for path in public_units():
        unit = parse_unit(path)
        page = page_path(unit)
        if not page.exists():
            continue
        lines_of = {}
        for item in unit['types']:
            lines_of[item['name']] = [item['line']]
            for member in item['members']:
                lines_of.setdefault(f"{item['name']}.{member['name']}", []).append(member['line'])
        for member in unit['routines'] + unit['constants']:
            lines_of[member['name']] = [member['line']]
        file_name = re.escape(Path(unit['path']).name)
        link = re.compile(rf'\[{file_name}:\d+\]\(([^)#]+)#L\d+\)')
        current = None
        output = []
        changed = 0
        for line in page.read_text(encoding='utf-8').splitlines():
            if re.match(r'^#{2,4} ', line):
                current = line.lstrip('#').strip()
            targets = lines_of.get(current, [])
            found = list(link.finditer(line))
            if found and len(found) == len(targets):
                new_line = line
                for match, target in zip(reversed(found), reversed(targets)):
                    replacement = f'[{Path(unit["path"]).name}:{target}]({match.group(1)}#L{target})'
                    new_line = new_line[:match.start()] + replacement + new_line[match.end():]
                changed += new_line != line
                line = new_line
            output.append(line)
        if changed:
            page.write_text('\n'.join(output).rstrip() + '\n', encoding='utf-8', newline='\n')
            print(f'{page.relative_to(ROOT)}: {changed} links moved')
            changed_total += changed
    print(f'{changed_total} links moved')


def internal_units():
    public = {p.stem for p in public_units()}
    return [p for p in all_units() if p.stem not in public]


if __name__ == '__main__':
    command = sys.argv[1] if len(sys.argv) > 1 else 'skeleton'
    if command == 'skeleton':
        skeleton('--force' in sys.argv)
    elif command == 'index':
        index()
    elif command == 'check':
        sys.exit(check())
    elif command == 'prune':
        prune()
    elif command == 'relink':
        relink()
    elif command == 'dump':
        print(json.dumps(parse_unit(SRC / sys.argv[2]), indent=2))
    elif command == 'internals':
        for path in internal_units():
            print(path.relative_to(ROOT).as_posix())
    else:
        print(__doc__)
        sys.exit(2)
