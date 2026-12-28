# Native converter

The executable entry point is `cam.main`. Build from this directory using
the pinned Blood toolchain and Clang.

```sh
blood pkg fetch
blood --frozen check
blood --frozen lint
blood --frozen test --release --engine native
blood --frozen build --release -o cam
./cam --help
```

## Conversion flow

1. `main.blood` parses flags, validates the engine and emits a typed JSON
   report or human-readable diagnostics. `inputs.blood` resolves paths and
   matches Unicode globs. Recursive discovery filters by supported extension.
2. `engines.blood` reads a bounded snapshot of each regular file.
   `detect.blood` uses extensions first, then signatures, ZIP entries and
   text checks. A short text layer is sufficient to convert a PDF.
3. The router filters external engines out of the chain by default. Every
   native extractor reads the supplied bytes. A failed attempt records its
   warning before the router tries another enabled engine.
4. `core.blood` builds optional YAML metadata. `output.blood` allocates names
   for the whole batch, including dry runs. It checks source identities before
   replacement. Exclusive creates retry only on actual collisions. Use a
   trusted output directory whose parent directories stay in place.
5. The CLI accounts for each result and each input error in its exit status.

| File | What it handles |
|---|---|
| `pdfx.blood`, `cmap.blood` | Blood PDF package, supplemental font decoding, separate opt-in OCR path |
| `office.blood` | ZIP archives, validated XML parts, Office relationships and bounded tables |
| `html.blood`, `epub.blood` | HTML rendering, entity decoding and EPUB spine resolution |
| `table.blood` | CSV dialect detection, row parsing and GFM table output |
| `textx.blood`, `vcf.blood` | Text decoding, Markdown, RTF and vCard |
| `deps.blood` | Executable lookup and explicit helper installation |

See [supported formats and limitations](../../README.md#convert-files).
The tests construct synthetic archives and PDFs, use isolated directories and
exercise the CLI through captured stdin, stdout and stderr. No model or
network access is required after fetching the locked Blood packages.
