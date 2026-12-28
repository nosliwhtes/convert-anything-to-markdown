# cam 2.0 — Blood package

`blood/cam` is the native Blood implementation of `convert-anything-md`
(CLI names: `convert-anything-md`, `cam`). One binary converts PDFs, Office
documents, OpenDocument files, CSV/TSV, HTML, EPUB, RTF, vCard, Markdown,
plain text and images to GitHub-Flavored Markdown.

Everything that decides behavior lives in Blood:

| File | Responsibility |
|------|----------------|
| `main.blood` | CLI parsing, input resolution (globs, recursive walks), human and JSON output, exit codes, `deps` command |
| `core.blood` | Types (`FileKind`, `Outcome`, `Extracted`, `Attempt`), text/path helpers, SHA-256 hex, timestamps, YAML front-matter |
| `detect.blood` | Extension table, magic-byte sniffing, OOXML classification, scanned-PDF heuristic |
| `table.blood` | Markdown table rendering, CSV/TSV parsing and delimiter guessing |
| `office.blood` | DOCX, PPTX, XLSX and OpenDocument (ODT/ODS/ODP) engines over `zip` + `xml` |
| `html.blood` | HTML to Markdown walker (headings, links, lists, quotes, code, tables) |
| `epub.blood` | EPUB container, OPF metadata, spine-ordered chapters |
| `vcf.blood` | vCard parser and renderer |
| `textx.blood` | Plain text, Markdown passthrough, RTF stripper |
| `pdfx.blood` | PDF text extraction (`pdf` package) and the `pdftoppm` + `tesseract` OCR fallback |
| `engines.blood` | Chains, engine dispatch, optional `anydoc`/`pandoc` engines, router and output writing |
| `deps.blood` | Optional dependency detection and per-platform install commands |
| `tests.blood` | Unit tests (27) covering the decision core and generated OOXML/ODF/EPUB archives |

Pure-Blood engines need no external libraries. Optional helpers widen
coverage and never gate the core:

- `tesseract` — OCR for images and scanned PDFs
- `pdftoppm` (poppler) — rasterizes PDF pages for the OCR path
- `pandoc` — higher-fidelity RTF conversion
- `anydoc` — legacy binary Office (`.doc`, `.xls`, `.ppt`) and a fast fallback

`cam deps --install` installs the missing helpers with the platform's package
manager (apt, dnf, pacman, zypper, Homebrew, or npm for anydoc).

## Build and test

```sh
cd blood/cam
blood check
blood test
blood build --release -o cam
./cam --version
```

Install the binary as both names:

```sh
install -m 0755 cam ~/.local/bin/convert-anything-md
ln -sf ~/.local/bin/convert-anything-md ~/.local/bin/cam
```

## Engine chains

| Kind | Order |
|------|-------|
| `pdf_text` | `pdf`, `anydoc`, `pdf_ocr` |
| `pdf_scanned` | `pdf_ocr`, `anydoc` |
| `docx` / `pptx` / `xlsx` | native engine (`docx`/`pptx`/`xlsx`), `anydoc` |
| `odt` / `ods` / `odp` | `odf`, `anydoc` |
| `csv` | `csv`, `anydoc` |
| `html` | `html` |
| `epub` | `epub`, `anydoc` |
| `rtf` | `rtf`, `pandoc`, `anydoc` |
| `markdown` / `plaintext` | passthrough engines |
| `image` | `tesseract` |
| `vcf` | `vcf` |

`--engine NAME` moves a compatible engine to the front of that kind's chain;
an incompatible override logs a warning and keeps the default order.

## Contract

The CLI keeps the Python oracle's contract: exit code `0` when every input
succeeded, `1` on mixed results, `2` when nothing succeeded; missing paths,
unmatched globs and directories without `--recursive` count as failed
outcomes; existing outputs use the `name (1).md` ladder unless `--overwrite`
is passed; `--json` prints the `tool`/`version`/`output_dir`/`summary`/
`results[]` envelope with `source`, `kind`, `ok`, `output`, `engine`, `pages`,
`word_count`, `duration_ms`, `warnings`, `fallback_chain`, `error`.

The Python implementation under `src/` remains the behavioral oracle and its
test suite keeps running in CI; this package is the shipped v2.0 product.
