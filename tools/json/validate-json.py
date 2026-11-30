#!/usr/bin/env python3
# Copyright 2026 GDK Software
# Licensed under the Apache License, Version 2.0; see the LICENSE file.
"""Validates JSON files against a JSON Schema (draft 2020-12).

Usage: python validate-json.py <schema> <file-or-folder>

A folder is searched for *.json files (recursively, sorted). Exit code 0 when every
file is valid, 1 on the first invalid file (the JSON path of the error is printed),
2 on a usage error or an unreadable schema.
"""

import base64
import binascii
import json
import sys
from pathlib import Path

from jsonschema import Draft202012Validator


def json_path(error):
    path = "$"
    for part in error.absolute_path:
        path += f"[{part}]" if isinstance(part, int) else f".{part}"
    return path


def reject_constant(name):
    # json.loads accepts NaN, Infinity and -Infinity; JSON does not
    raise ValueError(f"{name} is not a JSON number")


def reject_duplicate_keys(pairs):
    result = {}
    for key, value in pairs:
        if key in result:
            raise ValueError(f"duplicate key {key!r}")
        result[key] = value
    return result


def parse_strictly(data):
    return json.loads(data.decode("utf-8"), parse_constant=reject_constant, object_pairs_hook=reject_duplicate_keys)


def base64_errors(value, path):
    """The 2020-12 contentEncoding keyword is an annotation only, so base64 strings are checked here."""
    if isinstance(value, dict):
        for key, item in value.items():
            if key in ("base64", "data") and isinstance(item, str):
                try:
                    base64.b64decode(item, validate=True)
                except (binascii.Error, ValueError) as error:
                    yield f"{path}.{key}: not base64: {error}"
            else:
                yield from base64_errors(item, f"{path}.{key}")
    elif isinstance(value, list):
        for index, item in enumerate(value):
            yield from base64_errors(item, f"{path}[{index}]")


def collect_files(target):
    if target.is_dir():
        return sorted(target.rglob("*.json"))
    return [target]


def main(argv):
    if len(argv) != 3:
        print(__doc__, file=sys.stderr)
        return 2

    schema_path = Path(argv[1])
    target = Path(argv[2])
    if not schema_path.is_file():
        print(f"schema not found: {schema_path}", file=sys.stderr)
        return 2
    if not target.exists():
        print(f"not found: {target}", file=sys.stderr)
        return 2

    schema = json.loads(schema_path.read_text(encoding="utf-8"))
    Draft202012Validator.check_schema(schema)
    validator = Draft202012Validator(schema)

    files = collect_files(target)
    if not files:
        print(f"no JSON files in {target}", file=sys.stderr)
        return 2

    for file in files:
        # utf-8-sig would hide a BOM; the export must not write one
        data = file.read_bytes()
        if data.startswith(b"\xef\xbb\xbf"):
            print(f"INVALID {file}: starts with a byte order mark")
            return 1
        try:
            instance = parse_strictly(data)
        except ValueError as error:
            # UnicodeDecodeError and JSONDecodeError are ValueErrors
            print(f"INVALID {file}: {error}")
            return 1
        error = next(iter(sorted(validator.iter_errors(instance), key=lambda e: list(map(str, e.absolute_path)))), None)
        if error is not None:
            print(f"INVALID {file}: {json_path(error)}: {error.message}")
            return 1
        base64_error = next(base64_errors(instance, "$"), None)
        if base64_error is not None:
            print(f"INVALID {file}: {base64_error}")
            return 1
        print(f"valid   {file}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
