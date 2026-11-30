-- Akimanizanye Kayondo Josiane | Student ID 29295 | Group B
-- Beverage Distribution Empty Bottle Collection and Reconciliation System

SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

CREATE PLUGGABLE DATABASE b_29295_josiane_bottle_db
    ADMIN USER josiane_admin IDENTIFIED BY "&pdb_admin_password"
    CREATE_FILE_DEST = 'C:\APP\KAYON\PRODUCT\21C\ORADATA\XE';

ALTER PLUGGABLE DATABASE b_29295_josiane_bottle_db OPEN;
ALTER PLUGGABLE DATABASE b_29295_josiane_bottle_db SAVE STATE;

SELECT name, open_mode
FROM v$pdbs
WHERE name = 'B_29295_JOSIANE_BOTTLE_DB';
