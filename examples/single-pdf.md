# Convert a text PDF

```sh
cam --json -o ./md -- ./quarterly-report.pdf
```

On success, look for `ok: true` and `engine: "pdf"` in the result. Use its
`output` path because a previous conversion can cause a numbered filename.
A report with only a few words can still be a text PDF.

Check the Markdown against the source, especially tables, reading order and
pages with scanned content. The native reader extracts text in stream order.
For an image-only PDF, see [OCR](scanned-ocr.md).
