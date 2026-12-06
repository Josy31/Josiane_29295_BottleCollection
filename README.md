# Beverage Distribution Empty Bottle Collection and Reconciliation System

**Student** Akimanizanye Kayondo Josiane · **ID** 29295 · **Group** B  
**Course** INSY 8311 — Database Development with PL/SQL · **Instructor** Eric Maniraguha  
**Academic year** 2026–2027 · **Domain** Logistics and Supply Chain

## Downloads and project files

| File | View on GitHub | File download |
| --- | --- | --- |
| Full R3PACK dataset (13 Excel sheets) | [View](data/raw/D3.4_R3PACK_Dataset.xlsx) | [Download XLSX](https://raw.githubusercontent.com/Josy31/Josiane_29295_BottleCollection/main/data/raw/D3.4_R3PACK_Dataset.xlsx) |
| Business process diagram | [View](docs/business_process/business_process_diagram.pdf) | [Download PDF](https://raw.githubusercontent.com/Josy31/Josiane_29295_BottleCollection/main/docs/business_process/business_process_diagram.pdf) |
| Business process explanation | [View](docs/business_process/business_process_explanation.pdf) | [Download PDF](https://raw.githubusercontent.com/Josy31/Josiane_29295_BottleCollection/main/docs/business_process/business_process_explanation.pdf) |
| Database ERD image | [View](docs/design/erd.png) | [Download PNG](https://raw.githubusercontent.com/Josy31/Josiane_29295_BottleCollection/main/docs/design/erd.png) |
| Editable database ERD | [View](docs/design/erd.drawio) | [Download Draw.io](https://raw.githubusercontent.com/Josy31/Josiane_29295_BottleCollection/main/docs/design/erd.drawio) |

[Dataset card](data/dataset_card.md) · [Normalization](docs/design/normalization.md) · [Data dictionary](docs/design/data_dictionary.md) · [Database setup scripts](database/setup/) · [Database setup screenshots](database/screenshots/)

[Download the current GitHub repository as a ZIP](https://github.com/Josy31/Josiane_29295_BottleCollection/archive/refs/heads/main.zip)

## Project overview

Beverage distributors need to know how many returnable bottles went to each retailer, how many the collector picked up, and how many the warehouse received. Manual records can miss pickups, duplicate transactions, or leave discrepancies unresolved. This Oracle Database 21c XE project keeps the delivery, pickup, and warehouse count linked so the distributor can check balances and investigate differences.

The project records bottle deliveries and retailer pickups, calculates outstanding balances, identifies warehouse shortages, protects transaction records with database constraints and PL/SQL, and provides reconciliation reports. Oracle APEX is the planned interface for authorized users.

## Phase progress

| Phase | Work completed or remaining | Files on GitHub |
| --- | --- | --- |
| **0 — Research and proposal** | The project topic and proposed Oracle APEX interface were approved. | [Dataset card](data/dataset_card.md) |
| **I — Business process modeling** | Modeled collection, warehouse verification, discrepancy investigation, and balance updates. | [Business process diagram](docs/business_process/business_process_diagram.pdf) · [Process explanation](docs/business_process/business_process_explanation.pdf) |
| **II — Data sourcing and normalization** | Mapped the reference data and modeled the operational tables. Documented normalization through third normal form. | [Workbook](data/raw/D3.4_R3PACK_Dataset.xlsx) · [Normalization](docs/design/normalization.md) |
| **III — Database creation** | Set up the project PDB, schema owner, and tablespaces. The setup scripts include archive logging and verification. | [Database setup](database/setup/) |
| **IV — Tables, data loading, and validation** | Created the 12-table schema, constraints, indexes, and three reporting views in Oracle. Loaded 320 reference rows. All five staging-to-final counts matched in Oracle. | [Data dictionary](docs/design/data_dictionary.md) · [ERD](docs/design/erd.png) · [Editable ERD](docs/design/erd.drawio) |
| **V — PL/SQL development** | Created three write procedures, four functions, one package with a bulk report, and four analytics queries. All 31 application checks passed in Oracle. | Scripts and test evidence are saved locally for upload. |
| **VI — Advanced programming and auditing** | Holiday calendar, date checks, audit package, six transaction triggers, and audit test scripts are saved locally. SQL Trace, TKPROF, access-control testing, and the Phase VI report are in progress. | Phase VI files are saved locally for upload. |
| **VII — Documentation, innovation, and presentation** | Oracle APEX interface, final documentation, and presentation are planned. | Deliverables will be added when ready. |

## Data source and cleaning

The real reference data comes from the **R3PACK WP3 Dataset for Deliverable D3.4**, published on [Zenodo](https://zenodo.org/records/21391977) under **CC BY 4.0**. The original workbook contains 13 worksheets and 10,142 data rows. Five sheets supply the 320 reference rows used in Oracle. Delivery, collection, and warehouse-receipt transactions used in tests are simulated.

| Workbook sheet | Oracle table | Rows loaded |
| --- | --- | ---: |
| `Store` | `RETAILERS` | 148 |
| `Packaging` | `PACKAGING` | 9 |
| `Component` | `COMPONENT` | 19 |
| `Product` | `PRODUCT` | 48 |
| `ProductPackaging` | `PRODUCT_COMPONENT` | 96 |
| **Total** | | **320** |

The import staged the fields as text, then trimmed 68 rows, converted 296 numeric values, and standardized 48 refrigeration flags to `Y` or `N`. The cleaning audit reported zero invalid rows and zero duplicates removed. [Dataset card](data/dataset_card.md) · [Raw workbook](data/raw/D3.4_R3PACK_Dataset.xlsx)

## Business process and database design

The retailer hands empty bottles to the collector, who records a pickup by bottle type. The warehouse receives that collection as one batch. A unique foreign key allows one warehouse receipt per collection. The project records damage separately from the difference between the pickup and physical warehouse count.

- **Reference and master tables** — `RETAILERS`, `PACKAGING`, `COMPONENT`, `PRODUCT`, `PRODUCT_COMPONENT`, and `BOTTLE_TYPES`.
- **Transaction tables** — `DELIVERIES`, `DELIVERY_LINES`, `COLLECTIONS`, `COLLECTION_LINES`, `WAREHOUSE_RECEIPTS`, and `WAREHOUSE_RECEIPT_LINES`.
- **Phase VI tables** — `HOLIDAYS` stores the calendar. `AUDIT_LOG` records the actor, actual timestamp, evaluated date, table, operation, and policy decision.

| Reporting view | Result |
| --- | --- |
| `VW_COLLECTION_RECEIPT_DETAIL` | Pickup quantity, warehouse count, damaged quantity, and the difference by bottle type |
| `VW_RETAILER_BOTTLE_BALANCE` | Delivered bottles minus retailer pickups, grouped by retailer and bottle type |
| `VW_COLLECTIONS_PENDING_RECEIPT` | Collections awaiting a warehouse receipt, exposed through a read-only view |

[Interactive process diagram](https://viewer.diagrams.net/?tags=%7B%7D&lightbox=1&highlight=0000ff&edit=_blank&layers=1&nav=1&title=Empty_Bottle_Collection.drawio&dark=auto#R%3Cmxfile%3E%3Cdiagram%20name%3D%22Page-1%22%20id%3D%22IyPJwPXVOLAfxLtGGg_C%22%3E7V1Zd9o4G%2F41nDNzQY8XbMJlWNL0a9pQSNrp1RxhC9DEWK4tAvTXj2RLeMWAkQlhvt7UFrIsv5ued5HS0HuL9UcfePMv2IZOQ1PsdUPvNzRNVXSN%2FsdaNlFLu9WKGmY%2BsnmnuGGMfkPxJG9dIhsGqY4EY4cgL91oYdeFFkm1Ad%2FHq3S3KXbSb%2FXADOYaxhZw8q0%2FkE3mUeuN1o7b7yGazcWbVbMT%2FbIAojP%2FkmAObLxKNOmDht7zMSbR1WLdgw4jnqBL9Nzdjl%2B3E%2FOhSw55wB4NPr8O%2Bs%2F3wV%2Ffhtq3vjWZDpsFo%2FCmgGwEDYIVWjjApXdda44c%2BwFs8JL1DgiwXsRd14cBZd9QDKVmmr4AJhQKbaWP%2BYSzWmMNc%2Byj39glwOE94oYxewUfLZrYK3CWfGKDhUc2tKmLCaGT1ZQedhwqBQi7vC%2F0CVwnvouT5iPEC0h89uw8yT29w5m1inmtai3eyAfS%2Ba2QaH4LuKTNtmPHzKAXnB%2FFvIHf742n2%2FW6P%2FwM75zf7vJj8L%2BmqkcDQzsnojG3yrga4KVvwZI33ORYzd415rfYJ3M8wy5wBnFr18dL14Y2Z1Tc5wFjj%2FPpH0jIhvMXLAlmDCULh%2F9qwylYOuQBTKDTpcydhSNSzmGf9oj0seuwX4fAtpE7C1%2BlKa2tBFDxmUFSRjklJyrFzPehAwh6TZOXs1n5oCimsZu34Wi3vg82iQ4eRi4JEi8bsoZ40I6RFh5VySjtcf3pRTSDWMq2X3eC4Jl1C55g0PuRPPrd%2FuYvPlB485P9%2BsEQt31h3aK7Db87VGJbUiRWNQxTssSqimGkRbBt7BbB3ONGO%2F20pmTMZUQa%2FlTGYkqQZV2tXZbfxIpu5TEhgj9TElgsj2ewvpp5hOhKXzUF4OSAEEwEU5Q830slJsPPkGJpHgAHzVx6bdEBISVfl8ENRLHjLf9hgWw7YjfDQXwqjAtc6ejgRrdh9GkLcufQR%2BQJrgV2Op1TCWPy9fFgQFRmYZp0UWyZGXuwx%2BDEJkF0wdNpAOvR9tpXLk17W21Prz7avuXnDOquG2%2Bq7jd1c1w33htWOZRx7VMwxymcLOSHdiTfCv3TnGuZ%2B8Tx83Aw%2Bv5p%2FDg62CLudRG1TtpD1CS4hJ3O7PFp5MyWf%2Fd%2Bz3986zY%2F3z00xcDHS7swWwlpL3yDcDrfs7QXf1jnTMJdStaD%2BRSTPyYuo9RqjggceyBk4soHXpqQvPOQYgk6cQZKiiMnn9xXGBA0A4SFTWwUWD70gGsxiiwDRmCGoOJgigJcOySWBZFHoivs29RvUCiEGTEMU0WbzIJwi5HWpXbaATZatelW5XDLwbrVuVLdEqDo%2FCtJ8XSMw12AUlG4Khfg52AszwcQUfxzo%2F5Cdun1r4pvorm7UH%2BdoB%2BuEdm%2Bkl4n3kjv4heym90xrmKtOmYFjkNasgNarUz4vpUKZ%2B3r3mnLDcAWC%2FQRMYxSjbgqAyYphkFFShX6%2FLYhjFJTUwUpzvFisgz2o8RgDjz4yQ2QDXcBxH4KElLeY%2BeV2bK7SjhPVQuAnpoGejdpRTM7dQE9tXLI4E1iP3VkLdrHpy1K3Jrj8YPekp1YM7Jm3SxPrGX7q8qeTFzWETn6AePmqLyJUvw9W4JEmCWXN9k7DTMbnJCXgCn1DS7F8731PB%2B%2FwnB19f3Ivw2SDi51axuaCRZsfHcSeOEgkQVcis50yXuW6fOaaVOYybjd1Ofztiszh46OvAAWLCz0Grr2mLDYgt6dIscRxiogPn6B%2FC7PmkrkbOXJmanXUJWs5ta2tOi1xxC0q40htI9YSuTVY2REQ4CSWuG9dgLEq8MkfgH%2BC21JQz6P6nAUB4wsIwgC5hCEJXQOXjWX3tntYEeGHSwk9KHR2RNzDz9uR4P7x%2BfxgDb3Hgajz5UIV5iC0Ntp0umqBFoVpo0EdDvexomo2r6MW%2Bvd4ey8jSv%2BsJOqfKQZvQwibHXKgWx593pK0IQIHCxTNZvIHu1HtrYQuYHHio01xYYOZZMPWeskrEJl8HDCuEE2FArJMowZX1nLsEQtcadOU%2FZ27creulZlN2Ur%2B2mcbF2WRo24p6Ws6ITmeBnARjK%2FGCmaDRaUFezq1xK4BBEEufvVkwk7MtqVKfA2siWL8njSqV27zGvVrpvL0i7zsrSrhxdsKjvVa4Wo8IcJhinyF6GGpdL926R%2BNhByHo2rz0GvXeGuYE9FsdP6VvpWOBsOS6onyAq59L7zY2GC33TYViwbvdLLGQm7RU0TP9tCCZ%2Fqd6Bq782tqSldbl5Ucq1ypcB%2FXv87F6X%2FqnaiAdixA%2Bl9WwB5Vf5au3O5Vf5Cx6qALYkp8m9JlyTyV6g42kgkiRaAWAxkhUlzCThqm8dIAiklDaQyWU3zpi4gVTmHXmBIy%2FDG1dlR6SHA0xKA1TWpDrflDlFuMeYUVh8vPTuqV56I%2Fd4T4ADXgnWkZMsVq76UbPUwzfvJyGYiylLyOmWg5VLEW1QXiGgWoxwlvIhzNbKV%2BLLjXBmZ1rI1JjICXYX0PVSoT8yv9R4fHga9J6lbezJ5NSkraiGqqRwLFAH0vRuV3%2F%2BKWnaKxYVEAo%2FlWpH9PhqbgigfpfenaM24JcmS63l90NPqoKqZ7f11JaIOhfx5stZiyb%2BjADFnZwQJQA5kNnwaWvItNLFOO4qmwHxnNhnepClf3zE09Ruma00Bqhdmmg5dhs%2BkRNaOpHqNifRyHVLLypJP26ZeOfFwsBJdQeCx9MSFC1EinTOk%2BvkiV5t7kBR61M1WSivfKoNQqmZVbKjE2OOtGxZ8WRb0IhFMWs2qu3QOcBkzm3S2cFC6mgmtv5S1ipGV581YzIQVxkZ5s20dS8SMfLFKuIZtYWG0mDHP3ory6yIVlx71POudLjY6y7eSh24sOBP7nnxA4QVd4FKKQlezVIHEWXRGSrFeIS0PNU0nRllGg6fbTw8DmUGWjJhuTz2UD4ELVukyWtZvVopsypCu5zBc0MQJp7HMRm5m0rs8rwkx09JcWzisVfngPsG6vUd5XWttnP5mufpSOl%2BKzo1YFRzbAZjb5AfXHrWCQCRwI1VzceMM0ZxtRZxYmmtDVuI8s0thB69BzMImvuvIenHxygmNQL5EUWbCbw8%2FWrUVAQttrcCPS8n47Y8TZ%2FOnpRvAT1s3aj81W2Dbq1s3xKabS6lNkHmYZ%2Bne9Os%2F1icvAbvLQc7B79HIvv%2BF0T%2Fu5usQP3rw%2B9cvh%2F0tAhIGsJLkLFqGUkau72I3awV50xERthTXC%2FQkUXibmK%2F5a8n%2BvkOXTbvJ33ZLezhwyktxeYdscW7gAbdwpMmW800r%2Bhg2Hgn9W065brRUit8cZqibNvBf%2FmhQuxz%2Ba2i98AP8P5rNGWxGXaJnwl9ox2n4788%2FS6c5xcxN4W08phG%2B1PJhWKvDBgtAeN4CYGAKrhqJUxaE55IaJuHQhEQor1r%2BP93FXo3wpSOqigi%2BcspTbBVQkxFCWxSQaD%2F39ujGCyR%2F0UwunSUch4YveOYlaiHx58ANYWs4%2FVIGFFH60j875z7tk5sdUrZLnPY27d%2FRcNI%2Bhz3%2BgqZrH4wUxjX0D%2B1sPrFCVp7exn8UKEpbxH9aSR%2F8Cw%3D%3D%3C%2Fdiagram%3E%3C%2Fmxfile%3E#%7B%22pageId%22%3A%22IyPJwPXVOLAfxLtGGg_C%22%7D) · [Process diagram PDF](docs/business_process/business_process_diagram.pdf) · [Data dictionary and delete rules](docs/design/data_dictionary.md) · [Physical ERD](docs/design/erd.png)

![Physical entity-relationship diagram for the bottle collection database](docs/design/erd.png)

## Oracle environment and run order

| Setting | Value |
| --- | --- |
| Database engine | Oracle Database 21c Express Edition |
| Project PDB | `B_29295_JOSIANE_BOTTLE_DB` |
| Schema owner | `JOSIANE_ADMIN` |
| Tablespaces | `BOTTLE_DATA`, `BOTTLE_IDX`, `BOTTLE_TEMP` |
| Client | Oracle SQL Developer |

The Phase III setup files are linked below. The other paths give the intended submission layout for scripts that are still in the local project folder.

| Order | Folder | Run or review |
| --- | --- | --- |
| 1 | [`database/setup/`](database/setup/) | `01_create_pdb.sql` through `05_verify.sql`. Use the administrative connection where the setup script requires it. |
| 2 | `database/ddl/` | `01_create_tables.sql`, `02_constraints.sql`, `03_indexes.sql`, and `04_views.sql`. Use the project owner in the project PDB. |
| 3 | `database/dml/` | `05_staging_load.sql`, import the five workbook sheets, then run `06_clean.sql` and `07_load_tables.sql`. |
| 4 | `database/tests/` and `queries/` | `08_constraint_tests.sql`, `09_cascade_tests.sql`, `10_validation.sql`, and `phase_iv_view_tests.sql`. |
| 5 | `plsql/` | Read `plsql/README.md`. Run the four functions (`01`–`04`), three procedures (`05`–`07`), and package specification and body (`08`–`09`). Run analytics (`10`–`13`) in `plsql/analytics/`. |
| 6 | `tests/` | Run `phase_v_analytics_demo.sql`, `phase_v_plsql_tests.sql`, and `phase_v_compile_check.sql`. Record the Phase V outcomes before enabling the Phase VI write rules. |
| 7 | `plsql/triggers/` | Run `01_create_holidays_and_audit_log.sql`, `02_load_holidays_and_check_date.sql`, `03_pkg_bottle_guard.sql`, and `04_protect_transactions.sql`. |
| 8 | `tests/` and `queries/` | Run `phase_vi_audit_tests.sql` and review the saved audit entries with `phase_vi_audit_queries.sql`. |

## Testing and evidence

- **Phase IV** — The validation compared all five staging tables with the final tables. The index comparison showed a full scan with the delivery index excluded and an index range scan on `IX_BTL_DELIV_RETAILER_DATE` when available. The optimizer's estimated cost was 2 and 0, respectively.
- **Phase V** — All 31 checks passed, covering valid and rejected inputs, bottle-count boundaries, duplicate receipt prevention, and batch fetching. A failed second receipt line raised `ORA-20133` and left both receipt-header and receipt-line counts at zero. The analytics demo verified latest pickups, changes in quantities, running balances, and shortage rankings. Simulated rows were rolled back.
- **Phase VI** — The rule evaluates dates in Kigali time and blocks writes on weekdays and registered public holidays. A compound trigger counts the rows affected by each warehouse-receipt-line statement. The audit logger commits its entries independently so denied attempts remain visible after rollback. The audit test screenshot is saved locally for submission.

The local evidence includes `screenshots/phase_iv_final_validation.png`, `screenshots/phase_v_analytics_results.png`, `screenshots/phase_v_compilation.png`, `tests/phase_v_test_results.md`, and `screenshots/phase_vi_audit_tests.png`. The Phase VI TKPROF comparison, final security evidence, and report will be added when ready.

## Files still to add to GitHub

- **Phase IV** — Table, constraint, index, view, and data-loading scripts in `database/ddl/` and `database/dml/`. Add the validation scripts under `database/tests/`.
- **Phase V** — The design answers in `plsql/README.md`, the scripts under `plsql/`, and the test scripts, results, and screenshots.
- **Phase VI** — Holiday and guard scripts under `plsql/triggers/`, audit queries under `queries/`, testing evidence under `screenshots/`, TKPROF outputs under `trace/`, and `docs/phase6_report.pdf`.
- **Phase VII** — The APEX deliverables, final documentation, and presentation.

## Planned Oracle APEX interface

The planned interface will let authorized staff record deliveries, pickups, and warehouse receipts, and review outstanding bottle balances and reconciliation reports. Future improvements include barcode scanning, shortage notifications, mobile collection recording, and inventory integration.
