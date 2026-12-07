# Pdf4D

## Running the tests

After a change, run `.\build.ps1 -Platform Win64 -Quick`: the categories `Core` and `Extended`, plus the `Corpus` fixtures that the changes touch. Run the whole suite (without `-Quick`) only before a pull request to `main` or a release. A new fixture needs a `[Category('...')]` on the line after `[TestFixture]`, and a new `Corpus` fixture an entry in `tests/corpus-fixtures.json`; see "Test categories" in `docs/building.md`.

## Finding code: start in docs/api

Before you search `src/` for a type, member or unit, look it up in the API reference in `docs/api`:

- `docs/api/README.md` lists every public unit with a one-line description of what it holds and when you need it. Start there to find the right unit.
- `docs/api/<Area>/<Unit>.md` describes every type and every public member of one unit, and links each one to its declaration in `src/` (`[Unit.pas:123](...#L123)`). Follow that link to read the code instead of grepping for the declaration.
- `docs/api/internals.md` lists the internal units by layer, from the bytes of a file up to rendering, with what each one does. Use it for code that is not part of the public API.

Search `src/` directly only when the reference does not cover what you need, such as the body of a method or code across many units.

## Keeping docs/api in step

The pages are built by `tools/apidoc/generate.py`; the descriptions are written by hand. After you change the interface section of a public unit (add, remove, rename or move a type or member), run from the repo root:

```
python tools/apidoc/generate.py skeleton   # adds pages for new public units; never overwrites an existing page
python tools/apidoc/generate.py prune      # removes sections of types and members that no longer exist
python tools/apidoc/generate.py relink     # points the source links at the current line numbers
python tools/apidoc/generate.py index      # rebuilds docs/api/README.md
python tools/apidoc/generate.py check      # lists descriptions that are still open
```

Add the sections for new types and members to the existing page by hand, replace every `TODO: describe.` with a description, and run `check` until it reports nothing open. A new or removed internal unit gets its row in `docs/api/internals.md` (`python tools/apidoc/generate.py internals` lists them).
