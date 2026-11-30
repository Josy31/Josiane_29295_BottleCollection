-- Akimanizanye Kayondo Josiane | Student ID 29295 | Group B
-- Beverage Distribution Empty Bottle Collection and Reconciliation System

WHENEVER SQLERROR EXIT SQL.SQLCODE

ALTER SESSION SET CONTAINER = b_29295_josiane_bottle_db;

SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name
FROM dual;

GRANT DBA TO josiane_admin CONTAINER = CURRENT;
