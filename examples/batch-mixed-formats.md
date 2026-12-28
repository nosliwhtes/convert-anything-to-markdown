# Convert a folder of mixed documents

Preview names before writing files. Quoting a glob leaves expansion to the
CLI, which records an unmatched pattern as a failed input.

```sh
cam --json --dry-run -r -o ./inbox/md -- ./inbox
cam --json -r -o ./inbox/md -- ./inbox
cam --json -o ./md -- 'reports/**/*.csv' ./notes.docx
```

A nested output directory is excluded on subsequent recursive runs.
Two source files named `budget.csv` and `budget.xlsx` get distinct outputs,
typically `budget.md` and `budget (1).md`.

With three readable native documents and an image, the default batch returns
1. The three successes have saved paths and the image has a null output.
Inspect the errors and warnings before retrying just the failed input.
See [OCR](scanned-ocr.md) for the opt-in image workflow.
