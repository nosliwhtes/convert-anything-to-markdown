# Contributing to convert-anything-md

The shipped CLI lives in [blood/cam](blood/cam/README.md). Keep the native
path in Blood. The older implementation under `src/` is a behavioral reference
for comparison and rollback.

## Verify a change

Use a feature branch. Run the following commands from `blood/cam` with Blood
0.0.26 and Clang 16 or newer.

```sh
blood pkg fetch
blood --frozen check
blood --frozen lint
blood --frozen test --release --engine native
blood --frozen build --release -o cam
PATH='' ./cam --json --dry-run -- README.md
```

For parser or filesystem changes also run `blood test --engine native --guard`
and `blood test --engine native --asan`. Use synthetic fixtures and temporary
output directories. Compare the actual Markdown, warnings, exit codes and
filesystem effects. Explain intentional changes from the reference behavior.
Avoid live accounts, private documents and model downloads.

## Add a format

1. Add the file kind and its JSON name in `core.blood`. Register extensions
   and applicable signatures in `detect.blood`.
2. Write an extractor that consumes the supplied byte slice. Return
   `Attempt.Ok` with an `Extracted` result, `Attempt.Failed` for an unreadable
   document, or `Attempt.Unavailable` for an explicitly selected missing tool.
   Bound expanded content and preserve useful errors.
3. Register the engine in `chain_for`, `extractor_names` and `run_engine` in
   `engines.blood`. External programs must be marked in `is_helper` and may
   only run with explicit opt-in. Never execute commands embedded in input.
4. Add regression tests near the extractor, including malformed input,
   Unicode, a realistic fixture, and a CLI test with no helpers available.
   Update the format table and examples.
5. Commit `package.blood` and the generated `package.lock` together for new
   Blood dependencies. Keep the compiler and CI download pins in sync.

## Report bugs and propose changes

Include the CLI version, OS and architecture, a command, expected and actual
results, and a small reproducer. Remove personal paths and document contents
from JSON and logs. For a pull request, describe user-visible changes,
incompatibilities, test commands and any remaining limitations. The required
aggregate check is named `CI`.

Contributions are covered by the [MIT license](LICENSE).

## Python reference checks

Use a supported Python version from the CI matrix, for example
`UV_PYTHON=3.12`. The reference suite is separate from the native build.

The development dependency graph is recorded in `src/uv.lock`. From `src/`,
run `uv sync --locked --extra dev`, then `uv run --no-sync ruff check .`,
`uv run --no-sync pytest -ra -q`, and `uv run --no-sync python -m build --installer uv`.
CI uses these same commands. No static type checker is currently configured.
To refresh compatible releases, use `uv lock --upgrade` and commit the
lockfile together with any requirement changes.

The Pillow minimum is 12.3.0 to include the fixes documented in the
[upstream advisory](https://github.com/python-pillow/Pillow/security/advisories/GHSA-9hw9-ch79-4vh6);
that release retains Python 3.10 support. EbookLib 0.20 is the tested EPUB
baseline. CI uses current action majors on GitHub-hosted runners; consult the
[checkout](https://github.com/actions/checkout/releases),
[setup-python](https://github.com/actions/setup-python/releases), and
[setup-uv](https://github.com/astral-sh/setup-uv/releases) migration notes before
using older self-hosted runners.
