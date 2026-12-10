# Licensed Bible Datasets (`assets/data/`)

Place your licensed English and Tamil Bible JSON files here:

- `assets/data/bible_en.json`
- `assets/data/bible_ta.json`

## Expected JSON Schema

Each file should be a JSON array of verse objects:

```json
[
  {
    "bookId": 1,
    "chapter": 1,
    "verse": 1,
    "text": "Verse text here..."
  }
]
```

- `bookId`: `1` (Genesis) through `66` (Revelation), matching `allBibleBooks`.
- `chapter`: `1`-based chapter number.
- `verse`: `1`-based verse number.
- `text`: Verse text in English (`bible_en.json`) or Tamil (`bible_ta.json`).

Until these files are added, `AssetBibleRepository` automatically falls back to clearly labelled demonstration placeholders.
