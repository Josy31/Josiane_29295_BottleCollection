Dataset Card

Source and File Details

- Dataset: R3PACK WP3 Dataset for Deliverable D3.4
- Source: https://zenodo.org/records/21391977
- License: Creative Commons Attribution 4.0 International (CC BY 4.0)
- Raw file: [D3.4_R3PACK_Dataset.xlsx](raw/D3.4_R3PACK_Dataset.xlsx)
- Format: Excel workbook (.xlsx)
- File size: 252,761 bytes
- Downloaded: 30 November 2026
- Size: 13 worksheets and 10,142 data rows, excluding headers

What One Record Represents

Each worksheet has a different record type. The main sheets for understanding the dataset are:

| Worksheet | Data rows | What one row represents |
| --- | ---: | --- |
| `Store` | 148 | One retail store identified by a store code |
| `Product` | 48 | One packaged product |
| `ProductPackaging` | 96 | One link between a product and a packaging component |
| `Component` | 19 | One packaging component and its assumed return rates |
| `Packaging` | 9 | One reusable packaging category and its technical parameters |
| `Distances` | 9,525 | The distance from one network location to another |

The workbook provides reference data for reusable-packaging logistics. It does not contain individual bottle delivery, collection, or warehouse receipt transactions.

Data Quality Checks

| Check | Result |
| --- | --- |
| Blank cells within the data tables | 0 |
| Exact duplicate rows within the same worksheet | 0 |
| Extra spaces in packaging or component codes | 68 values: 29 in `ProductPackaging.M`, 29 in `Product.MP`, 5 in `Packaging.M`, and 5 in `Component.M` |
| Product codes in `ProductPackaging` with no match in `Product` | 0 |
| Component codes in `ProductPackaging` with no match in `Component` | 0 |
