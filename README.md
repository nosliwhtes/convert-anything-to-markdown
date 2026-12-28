# convert-anything-md

Convert local documents to GitHub-Flavored Markdown. The default converter is
written in [Blood](https://github.com/anomalyco/blood) and runs offline in one
native executable. It reads files, writes Markdown, and reports what happened
for every input. It needs no Python environment, external converter or API key.

Download [v2.2.0](https://github.com/nosliwhtes/convert-anything-to-markdown/releases/tag/v2.2.0)
for Linux x64, macOS Apple Silicon or macOS Intel. Download `SHA256SUMS`
alongside the binary and verify it before installing. If you previously relied
on automatic external fallbacks, add `--allow-helpers` to your command.

```sh
# Change the filename for cam-macos-x64 or cam-linux-x64.
asset=cam-macos-arm64
grep "  $asset$" SHA256SUMS | shasum -a 256 -c - &&
  mkdir -p "$HOME/.local/bin" &&
  install -m 0755 "$asset" "$HOME/.local/bin/cam"
```

## Build and run

Install [Blood 0.0.26](https://github.com/anomalyco/blood/releases/tag/v0.0.26)
and Clang 16 or newer. The manifest pins the compiler and the lockfile pins
the five Blood libraries. The first fetch requires network access.

```sh
cd blood/cam
blood pkg fetch
blood --frozen check
blood --frozen lint
blood --frozen test --release --engine native
blood --frozen build --release -o cam
./cam --version
./cam --json -o ./output -- README.md
```

To install both CLI names under `~/.local/bin`, run
`sh blood/install.sh` from the repository root after building. This replaces
existing commands named `cam` and `convert-anything-md` in that directory.
You can also use the built executable directly.

## Convert files

```sh
cam report.pdf
cam --json -o ./converted -- report.docx "sales data.xlsx"
cam --recursive --dry-run --json -o ./inbox/md -- ./inbox
cam --no-frontmatter -o ./md -- 'reports/**/*.csv'
cam --list-engines
```

The default destination is the desktop. A path after `--` is always an
input, including a filename starting with a dash. Globs expand inside the
CLI when quoted. Recursive walks skip hidden entries, dependency directories,
directory symlinks, and an explicitly selected output directory nested in the
input. You can still name files in that output directory directly.

| Input | Native engine | What to expect |
|---|---|---|
| PDF | `pdf` | Text in content-stream order, including short pages, fixed-width ToUnicode maps and common simple fonts. No visual layout reconstruction. |
| Word DOCX, DOCM | `docx` | Headings, paragraphs, lists and tables. Nested tables flatten into cells. |
| PowerPoint PPTX, PPTM, PPSX, PPSM | `pptx` | Presentation order, slide text and speaker notes. |
| Excel XLSX, XLSM | `xlsx` | Sheets in workbook order, sparse cells, shared and inline strings, cached values. No formula execution or date-style rendering. |
| OpenDocument ODT, ODS, ODP | `odf` | Text, tables, repeated cells and presentation content. |
| CSV, TSV | `csv` | Quoted fields, ragged rows and escaped GFM tables. TSV uses tabs. |
| HTML, HTM, XHTML | `html` | Headings, lists, inline formatting, links, code, tables and entities. Supply a saved file. The CLI does not fetch URLs. |
| EPUB | `epub` | Local HTML chapters in reading order. Each referenced chapter is rendered once. |
| RTF | `rtf` | Text, paragraph breaks and Unicode escapes. Embedded objects are skipped. |
| VCF | `vcf` | Multiple contacts and structured fields. |
| MD, MARKDOWN, MDOWN | `markdown-passthrough` | Keeps Markdown syntax and normalizes line endings. |
| TXT, TEXT, LOG | `plaintext` | Filename heading and a code fence longer than any backtick run in the text. |

Text readers recognize UTF-8 and BOM-marked UTF-16/32. Windows-1252 fallback
produces a warning. Individual inputs are limited to 256 MiB. Archive, PDF
and table readers also bound expanded content. A failed conversion includes
an error instead of silently accepting a truncated document.

## Opt-in external tools

```sh
cam deps --json
cam --allow-helpers --json -o ./md -- scan.pdf older.doc
cam --engine tesseract -- scan.png
cam --engine pandoc -- letter.rtf
```

By default no conversion invokes an external program. `--engine NAME` tries
a compatible engine first and enables that particular helper if external.
`--allow-helpers` also enables the other installed fallbacks.

| External tool | Used for |
|---|---|
| Tesseract | Image OCR for PNG, JPEG, TIFF, BMP, WebP and GIF |
| Poppler's pdftoppm and Tesseract | Scanned PDF OCR through `pdf_ocr` |
| anydoc | Legacy DOC, XLS, XLSB, PPT, PPS and POT, plus Office, OpenDocument, PDF, CSV, EPUB and RTF fallbacks |
| pandoc | Alternative RTF conversion |

A PDF without extractable text tries OCR before anydoc when helpers are
enabled. Other PDF failures try anydoc before OCR. Some PDFs with mixed
scanned and text pages, custom encodings or form objects need a deliberately
selected helper. Image-only documents require OCR. Helpers read the source
path themselves and have their own runtime and privacy requirements.

`cam deps` lists installed executables and installation suggestions. The
separate `cam deps --install` command can change system packages using
Homebrew, Linux package managers or npm. Ordinary conversion never installs
anything.

## Outputs and automation

- Existing names get a numbered suffix such as `report (1).md`. New files
  are created exclusively. `--overwrite` atomically replaces the base output,
  refuses to overwrite input files, and keeps same-name batch results separate.
- `--dry-run` runs extraction and previews paths without creating the output
  directory or Markdown files. A preview cannot reserve names against other
  processes. Helpers can still run when explicitly enabled.
- YAML front matter records source path, SHA-256 fingerprint, time, engine,
  attempted engines, pages when known, word count, duration and warnings.
  Use `--no-frontmatter` to omit it, for example when sharing a file without
  its local path. The fingerprint is provenance metadata.
- `--json` writes one report to stdout. Input diagnostics go to stderr.
  Exit code **0** means all succeeded, **1** means a mixed batch, and **2**
  means no successes or invalid arguments. Failed conversions have
  `ok: false`, `output: null` and a readable `error`.

```json
{
  "tool": "convert-anything-md",
  "version": "2.2.0",
  "output_dir": "/tmp/md",
  "summary": { "total": 1, "succeeded": 1, "failed": 0 },
  "results": [{
    "source": "/tmp/tea.txt", "kind": "plaintext", "ok": true,
    "output": "/tmp/md/tea.md", "engine": "plaintext", "pages": null,
    "word_count": 2, "duration_ms": 0, "warnings": [],
    "fallback_chain": ["plaintext"], "error": null
  }]
}
```

## Development

See the [Blood implementation guide](blood/cam/README.md), the
[agent skill](skills/SKILL.md), [examples](examples), and
[contribution guide](CONTRIBUTING.md). The older Python package in `src/`
is retained as a behavioral reference and has separate CI checks.

[MIT license](LICENSE)
