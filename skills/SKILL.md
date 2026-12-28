---
name: convert-to-markdown
description: Convert local documents, spreadsheets, presentations, saved HTML, EPUB, vCards, PDF and text files to Markdown using the native Blood cam CLI. Use for OCR requests when the user allows external helpers.
---

# Convert local files to Markdown

Use `cam` or `convert-anything-md`. Check `cam --version` and `cam --help`
first. These instructions describe the Blood build with `--allow-helpers`.
If needed, follow the [source build instructions](../README.md#build-and-run).
The Python package under `src/` serves as a reference for maintainers.

1. Resolve the requested local files and destination. Prefer an explicit
   output directory for batches. Use `--recursive` only for requested walks.
2. Run `cam --json -o OUTPUT -- INPUT...`. Use `--dry-run` for extraction and
   preview only. Omit `-o OUTPUT` to use the desktop. Pass `--no-frontmatter`
   to omit source path and metadata.
3. Check the exit status and each element of `results`. Exit 0 indicates full
   success, 1 mixed results, and 2 no successes or a CLI error. Read stderr if
   there is no JSON. Verify written files exist and inspect the Markdown before
   reporting success. Distinguish previews from saved files.
4. Report paths, warnings, unsupported inputs and actionable errors. Never
   overwrite a source. Use `--overwrite` only when requested.

Conversion runs in Blood by default. Use saved HTML for web content.
Scanned PDFs and images require external OCR. Legacy Office binaries need
anydoc. For an authorized helper workflow, check `cam deps --json`, then
choose `--engine pdf_ocr`, `--engine tesseract` or `--engine anydoc` as
appropriate. `--allow-helpers` enables all installed fallback engines.
Do not install system packages as part of routine conversion.

For a complete list see [formats and limitations](../README.md#convert-files).
