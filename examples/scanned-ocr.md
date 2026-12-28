# Convert a scan with external OCR

The native PDF engine cannot recognize characters in pixels. The optional
`pdf_ocr` engine needs Poppler's `pdftoppm` and Tesseract with English data.

```sh
cam deps --json
cam --engine pdf_ocr --json -o ./md -- ./scan.pdf
cam --engine tesseract --json -o ./md -- ./receipt.png
```

These commands explicitly enable the named helpers. For PDF scans the CLI
renders pages at 200 dpi in a temporary directory. Check the reported page
count, warnings and headings for unreadable pages. Verify amounts, dates
and identifiers against the original before using them.
