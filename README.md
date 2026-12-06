Beverage Distribution Empty Bottle Collection and Reconciliation System
Student Akimanizanye Kayondo Josiane · 
ID 29295 · 
Group B  
Course INSY 8311: Database Development with PL/SQL
Instructor Eric Maniraguha  
Academic year 2026–2027 
Domain: Logistics and Supply Chain

Downloads and project files
File	View on GitHub	File download
Full R3PACK dataset (13 Excel sheets)	View	Download XLSX
Business process diagram	View	Download PDF
Business process explanation	View	Download PDF
Database ERD image	View	Download PNG
Editable database ERD	View	Download Draw.io
Dataset card · Normalization · Data dictionary · Database setup scripts · Database setup screenshots
Download the current GitHub repository as a ZIP
Project overview
Beverage distributors need to know how many returnable bottles went to each retailer, how many the collector picked up, and how many the warehouse received. Manual records can miss pickups, duplicate transactions, or leave discrepancies unresolved. This Oracle Database 21c XE project keeps the delivery, pickup, and warehouse count linked so the distributor can check balances and investigate differences.
The project records bottle deliveries and retailer pickups, calculates outstanding balances, identifies warehouse shortages, protects transaction records with database constraints and PL/SQL, and provides reconciliation reports. Oracle APEX is the planned interface for authorized users.
Phase progress
Phase	Work completed or remaining	Files on GitHub
0 — Research and proposal	The project topic and proposed Oracle APEX interface were approved.	Dataset card
I — Business process modeling	Modeled collection, warehouse verification, discrepancy investigation, and balance updates.	Business process diagram · Process explanation
II — Data sourcing and normalization	Mapped the reference data and modeled the operational tables. Documented normalization through third normal form.	Workbook · Normalization
III — Database creation	Set up the project PDB, schema owner, and tablespaces. The setup scripts include archive logging and verification.	Database setup
IV — Tables, data loading, and validation	Created the 12-table schema, constraints, indexes, and three reporting views in Oracle. Loaded 320 reference rows. All five staging-to-final counts matched in Oracle.	Data dictionary · ERD · Editable ERD
V — PL/SQL development	Created three write procedures, four functions, one package with a bulk report, and four analytics queries. All 31 application checks passed in Oracle.	Scripts and test evidence are saved locally for upload.
VI — Advanced programming and auditing	Holiday calendar, date checks, audit package, six transaction triggers, and audit test scripts are saved locally. SQL Trace, TKPROF, access-control testing, and the Phase VI report are in progress.	Phase VI files are saved locally for upload.
VII — Documentation, innovation, and presentation	Oracle APEX interface, final documentation, and presentation are planned.	Deliverables will be added when ready.
Data source and cleaning
The real reference data comes from the R3PACK WP3 Dataset for Deliverable D3.4, published on Zenodo under CC BY 4.0. The original workbook contains 13 worksheets and 10,142 data rows. Five sheets supply the 320 reference rows used in Oracle. Delivery, collection, and warehouse-receipt transactions used in tests are simulated.
Workbook sheet	Oracle table	Rows loaded
`Store`	`RETAILERS`	148
`Packaging`	`PACKAGING`	9
`Component`	`COMPONENT`	19
`Product`	`PRODUCT`	48
`ProductPackaging`	`PRODUCT_COMPONENT`	96
Total		320
The import staged the fields as text, then trimmed 68 rows, converted 296 numeric values, and standardized 48 refrigeration flags to `Y` or `N`. The cleaning audit reported zero invalid rows and zero duplicates removed. Dataset card · Raw workbook
Business process and database design
The retailer hands empty bottles to the collector, who records a pickup by bottle type. The warehouse receives that collection as one batch. A unique foreign key allows one warehouse receipt per collection. The project records damage separately from the difference between the pickup and physical warehouse count.
Reference and master tables — `RETAILERS`, `PACKAGING`, `COMPONENT`, `PRODUCT`, `PRODUCT_COMPONENT`, and `BOTTLE_TYPES`.
Transaction tables — `DELIVERIES`, `DELIVERY_LINES`, `COLLECTIONS`, `COLLECTION_LINES`, `WAREHOUSE_RECEIPTS`, and `WAREHOUSE_RECEIPT_LINES`.
Phase VI tables — `HOLIDAYS` stores the calendar. `AUDIT_LOG` records the actor, actual timestamp, evaluated date, table, operation, and policy decision.
Reporting view	Result
`VW_COLLECTION_RECEIPT_DETAIL`	Pickup quantity, warehouse count, damaged quantity, and the difference by bottle type
`VW_RETAILER_BOTTLE_BALANCE`	Delivered bottles minus retailer pickups, grouped by retailer and bottle type
`VW_COLLECTIONS_PENDING_RECEIPT`	Collections awaiting a warehouse receipt, exposed through a read-only view
Interactive process diagram · Process diagram PDF · Data dictionary and delete rules · Physical ERD
![Physical entity-relationship diagram for the bottle collection database](docs/design/erd.png)
Oracle environment and run order
Setting	Value
Database engine	Oracle Database 21c Express Edition
Project PDB	`B_29295_JOSIANE_BOTTLE_DB`
Schema owner	`JOSIANE_ADMIN`
Tablespaces	`BOTTLE_DATA`, `BOTTLE_IDX`, `BOTTLE_TEMP`
Client	Oracle SQL Developer
The Phase III setup files are linked below. The other paths give the intended submission layout for scripts that are still in the local project folder.
Order	Folder	Run or review
1	`database/setup/`	`01_create_pdb.sql` through `05_verify.sql`. Use the administrative connection where the setup script requires it.
2	`database/ddl/`	`01_create_tables.sql`, `02_constraints.sql`, `03_indexes.sql`, and `04_views.sql`. Use the project owner in the project PDB.
3	`database/dml/`	`05_staging_load.sql`, import the five workbook sheets, then run `06_clean.sql` and `07_load_tables.sql`.
4	`database/tests/` and `queries/`	`08_constraint_tests.sql`, `09_cascade_tests.sql`, `10_validation.sql`, and `phase_iv_view_tests.sql`.
5	`plsql/`	Read `plsql/README.md`. Run the four functions (`01`–`04`), three procedures (`05`–`07`), and package specification and body (`08`–`09`). Run analytics (`10`–`13`) in `plsql/analytics/`.
6	`tests/`	Run `phase_v_analytics_demo.sql`, `phase_v_plsql_tests.sql`, and `phase_v_compile_check.sql`. Record the Phase V outcomes before enabling the Phase VI write rules.
7	`plsql/triggers/`	Run `01_create_holidays_and_audit_log.sql`, `02_load_holidays_and_check_date.sql`, `03_pkg_bottle_guard.sql`, and `04_protect_transactions.sql`.
8	`tests/` and `queries/`	Run `phase_vi_audit_tests.sql` and review the saved audit entries with `phase_vi_audit_queries.sql`.
Testing and evidence
Phase IV — The validation compared all five staging tables with the final tables. The index comparison showed a full scan with the delivery index excluded and an index range scan on `IX_BTL_DELIV_RETAILER_DATE` when available. The optimizer's estimated cost was 2 and 0, respectively.
Phase V: All 31 checks passed, covering valid and rejected inputs, bottle-count boundaries, duplicate receipt prevention, and batch fetching. A failed second receipt line raised `ORA-20133` and left both receipt-header and receipt-line counts at zero. The analytics demo verified latest pickups, changes in quantities, running balances, and shortage rankings. Simulated rows were rolled back.

Phase VI: The rule evaluates dates in Kigali time and blocks writes on weekdays and registered public holidays. A compound trigger counts the rows affected by each warehouse-receipt-line statement. The audit logger commits its entries independently so denied attempts remain visible after rollback. The audit test screenshot is saved locally for submission.
The local evidence includes `screenshots/phase_iv_final_validation.png`, `screenshots/phase_v_analytics_results.png`, `screenshots/phase_v_compilation.png`, `tests/phase_v_test_results.md`, and `screenshots/phase_vi_audit_tests.png`. The Phase VI TKPROF comparison, final security evidence, and report will be added when ready.
Files still to add to GitHub

Phase IV: Table, constraint, index, view, and data-loading scripts in `database/ddl/` and `database/dml/`. Add the validation scripts under `database/tests/`.

Phase V: The design answers in `plsql/README.md`, the scripts under `plsql/`, and the test scripts, results, and screenshots.

Phase VI: Holiday and guard scripts under `plsql/triggers/`, audit queries under `queries/`, testing evidence under `screenshots/`, TKPROF outputs under `trace/`, and `docs/phase6_report.pdf`.

Phase VII: The APEX deliverables, final documentation, and presentation.

Planned Oracle APEX interface

The planned interface will let authorized staff record deliveries, pickups, and warehouse receipts, and review outstanding bottle balances and reconciliation reports. Future improvements include barcode scanning, shortage notifications, mobile collection recording, and inventory integration.
