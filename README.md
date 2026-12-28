# convert-anything-md

Convert PDFs, Office files, OpenDocument files, CSV, HTML, EPUB, RTF, vCard,
images, and web pages to clean GitHub-Flavored Markdown. Chooses the best
extractor per format automatically, with graceful fallbacks. Runs offline, needs
no API keys, and ships as a single native binary.

**Version 2.0.0 is written in [Blood](https://anoma.ly/blood).** The whole
decision core — detection, routing, every built-in extractor, front-matter, and
output naming — is native Blood with no runtime dependencies. The Python
implementation under `src/` stays in the repository as the behavioral oracle
for parity checks.

## Why

Every document-to-markdown tool has different strengths. A native engine wins
on speed and zero setup; OCR is irreplaceable for scans; `anydoc` covers legacy
binary Office formats. This project routes each file to the best available
engine, and falls back automatically when a tool is missing or fails. One CLI,
one consistent output, every format.

## Install

Grab a prebuilt binary from the
[latest release](https://github.com/nosliwhtes/convert-anything-to-markdown/releases/latest):

```bash
# Linux x86-64
curl -LO https://github.com/nosliwhtes/convert-anything-to-markdown/releases/latest/download/cam-linux-x64
install -m 0755 cam-linux-x64 ~/.local/bin/convert-anything-md
ln -sf ~/.local/bin/convert-anything-md ~/.local/bin/cam
cam --version
```

macOS Apple Silicon (arm64):

```bash
curl -LO https://github.com/nosliwhtes/convert-anything-to-markdown/releases/latest/download/cam-macos-arm64
curl -LO https://github.com/nosliwhtes/convert-anything-to-markdown/releases/latest/download/SHA256SUMS
grep ' cam-macos-arm64$' SHA256SUMS | shasum -a 256 -c -
install -m 0755 cam-macos-arm64 ~/.local/bin/convert-anything-md
ln -sf ~/.local/bin/convert-anything-md ~/.local/bin/cam
cam --version
```

macOS Intel (x86_64):

```bash
curl -LO https://github.com/nosliwhtes/convert-anything-to-markdown/releases/latest/download/cam-macos-x64
curl -LO https://github.com/nosliwhtes/convert-anything-to-markdown/releases/latest/download/SHA256SUMS
grep ' cam-macos-x64$' SHA256SUMS | shasum -a 256 -c -
install -m 0755 cam-macos-x64 ~/.local/bin/convert-anything-md
ln -sf ~/.local/bin/convert-anything-md ~/.local/bin/cam
cam --version
```

If Gatekeeper blocks a downloaded binary, run `xattr -dr com.apple.quarantine
~/Downloads/cam-macos-arm64` (or the x64 file) before installing.

Build from source with the Blood toolchain (`blood new`/`blood build`):

```bash
cd blood/cam
blood check
blood test
blood build --release -o cam
install -m 0755 cam ~/.local/bin/convert-anything-md
ln -sf ~/.local/bin/convert-anything-md ~/.local/bin/cam
```

The toolchain also accepts `--target macos-arm64 | macos-x64 | linux-x64 |
linux-arm64 | windows-x64 | windows-arm64` when the matching linkers are
installed.

### Optional helpers, installed for you

The Blood core handles text, Markdown, CSV, HTML, vCard, RTF, EPUB, DOCX,
XLSX, PPTX, ODT/ODS/ODP and text-bearing PDFs with zero dependencies. These
optional tools widen coverage:

| Helper | Unlocks | Install |
|--------|---------|---------|
| `tesseract` | OCR for images and scanned PDFs | `cam deps --install` |
| `pdftoppm` (poppler) | rasterizes pages for scanned-PDF OCR | `cam deps --install` |
| `pandoc` | higher-fidelity RTF conversion | `cam deps --install` |
| `anydoc` | legacy `.doc`/`.xls`/`.ppt` and fast Office/PDF fallback | `cam deps --install` |

```bash
cam deps                # show what is installed and what is missing
cam deps --json         # machine-readable status
cam deps --install      # install missing helpers with your platform's package manager
```

`cam deps --install` uses apt, dnf, pacman, zypper, Homebrew, or npm (for
anydoc) automatically.

## Usage

```bash
# Single file — output to desktop (auto-detected per OS)
convert-anything-md report.pdf

# Multiple files + custom output dir
convert-anything-md -o ~/md *.pdf notes.docx

# Walk a directory recursively
convert-anything-md -r ~/Documents/inbox -o ~/md

# Force a specific engine
convert-anything-md --engine anydoc fast-preview.pdf

# List every extractor name the --engine flag accepts
convert-anything-md --list-engines

# Machine-readable output for scripts / agents
convert-anything-md --json file.pdf
```

## Supported formats

| Format | Extensions | Chain (first success wins) |
|--------|-----------|----------------------------|
| PDF (text) | `.pdf` | `pdf`, `anydoc`, `pdf_ocr` |
| PDF (scanned) | `.pdf` | `pdf_ocr`, `anydoc` |
| Word | `.docx`, `.doc`, `.docm` | `docx`, `anydoc` |
| PowerPoint | `.pptx`, `.ppt`, `.pps`, `.pot`, `.pptm`, `.ppsx`, `.ppsm` | `pptx`, `anydoc` |
| Excel | `.xlsx`, `.xls`, `.xlsm`, `.xlsb` | `xlsx`, `anydoc` |
| OpenDocument Text | `.odt` | `odf`, `anydoc` |
| OpenDocument Spreadsheet | `.ods` | `odf`, `anydoc` |
| OpenDocument Presentation | `.odp` | `odf`, `anydoc` |
| CSV / TSV | `.csv`, `.tsv` | `csv`, `anydoc` |
| HTML | `.html`, `.htm`, `.xhtml` | `html` |
| EPUB | `.epub` | `epub`, `anydoc` |
| RTF | `.rtf` | `rtf`, `pandoc`, `anydoc` |
| Markdown | `.md`, `.markdown`, `.mdown` | `markdown-passthrough` |
| Plain text | `.txt`, `.text`, `.log` | `plaintext` |
| Images | `.png`, `.jpg`, `.jpeg`, `.tif`, `.tiff`, `.bmp`, `.webp`, `.gif` | `tesseract` |
| vCard | `.vcf` | `vcf` |

The first engine in each chain is pure Blood; the rest are optional helpers
that activate when installed. PDFs with `/ToUnicode` fonts that the native
extractor cannot decode fall through to `anydoc`, then to OCR (`pdf_ocr`).

## How it works

1. **Detect** the file kind from extension, magic bytes, and OOXML container
   contents; PDFs are sampled to decide text vs. scanned
2. **Route** through that kind's ordered extractor chain, skipping unavailable
   engines and recording the full `fallback_chain`
3. **Extract** Markdown (tables GFM-aligned, headings, links, lists, code)
4. **Write** the file with optional YAML front-matter (source path, SHA-256,
   timestamp, engine, chain, pages, word count, duration, warnings)

Exit codes: `0` all succeeded, `1` mixed success/failure, `2` nothing
succeeded. Missing paths, unmatched globs, and directories without
`--recursive` are failed outcomes. Existing files get the `name (1).md` ladder
unless `--overwrite` is passed. `--dry-run` extracts but writes nothing.

## JSON envelope

```json
{
  "tool": "convert-anything-md",
  "version": "2.0.0",
  "output_dir": "/home/example/Desktop",
  "summary": { "total": 1, "succeeded": 1, "failed": 0 },
  "results": [
    {
      "source": "/home/example/report.docx",
      "kind": "docx",
      "ok": true,
      "output": "/home/example/Desktop/report.md",
      "engine": "docx",
      "pages": null,
      "word_count": 699,
      "duration_ms": 0,
      "warnings": [],
      "fallback_chain": ["docx"],
      "error": null
    }
  ]
}
```

## Agent skill

This project ships as an [agent skill](https://github.com/skills-sh) that
teaches any compatible agent (Claude Code, Codex, Cursor, OpenCode, Hermes,
etc.) to convert documents with the CLI. See `skills/SKILL.md`.

## Development

```bash
# Blood package (the v2 implementation)
cd blood/cam
blood check
blood test
blood build --release -o cam

# Python oracle (kept for parity checks and CI)
cd src
uv sync --locked --extra dev
uv run --no-sync ruff check .
uv run --no-sync pytest -ra -q
```

The Python tests use temporary files and mocks; they never download models or
call live providers.

## Contributing

Contributions are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md) for
guidelines on adding extractors, reporting bugs, and submitting pull requests.
New extractors belong in the Blood package (`blood/cam`) unless they are
Python-only oracles.

### Good first issues

New to the project? Check the
[good first issues](https://github.com/nosliwhtes/convert-anything-to-markdown/labels/good%20first%20issue)
label for small, well-scoped tasks.

## License

MIT. See [LICENSE](LICENSE).
