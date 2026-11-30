-- Akimanizanye Kayondo Josiane | Student ID 29295 | Group B
-- Beverage Distribution Empty Bottle Collection and Reconciliation System

-- Redo log files belong to the container database and serve all its PDBs.
-- The archive log mode is set for the entire container database.
-- Changing the mode requires SYSDBA in the root while the database is mounted.

WHENEVER SQLERROR EXIT SQL.SQLCODE

ALTER SESSION SET CONTAINER = CDB$ROOT;

SELECT CAST(p.name AS VARCHAR2(30)) AS project_pdb,
       d.name AS database_name,
       d.log_mode,
       CAST(TO_CHAR(SYSTIMESTAMP, 'YYYY-MM-DD HH24:MI:SS TZH:TZM')
           AS VARCHAR2(26)) AS checked_at
FROM v$pdbs p
CROSS JOIN v$database d
WHERE p.name = 'B_29295_JOSIANE_BOTTLE_DB';

SELECT name, value
FROM v$parameter
WHERE name IN ('db_recovery_file_dest', 'db_recovery_file_dest_size',
               'log_archive_dest_1', 'log_archive_dest_state_1')
ORDER BY name;

-- Local Oracle installation only. Keep this section commented on a shared server.
-- If the mode is NOARCHIVELOG, confirm a valid archive destination and take
-- a backup before switching. Run the following commands as SYSDBA in local
-- SQL*Plus. The shutdown affects every PDB in this container database.
--
-- SHUTDOWN IMMEDIATE
-- STARTUP MOUNT
-- ALTER DATABASE ARCHIVELOG;
-- ALTER DATABASE OPEN;
-- SELECT name, log_mode FROM v$database;
--
-- Run this file again to capture the final mode with the project PDB name.
