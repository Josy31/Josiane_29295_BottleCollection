-- Akimanizanye Kayondo Josiane | Student ID 29295 | Group B
-- Beverage Distribution Empty Bottle Collection and Reconciliation System

WHENEVER SQLERROR EXIT SQL.SQLCODE

ALTER SESSION SET CONTAINER = CDB$ROOT;

SELECT CAST(p.name AS VARCHAR2(30)) AS pdb_name,
       p.open_mode,
       d.log_mode,
       CAST(TO_CHAR(SYSTIMESTAMP, 'YYYY-MM-DD HH24:MI:SS TZH:TZM')
           AS VARCHAR2(26)) AS checked_at
FROM v$pdbs p
CROSS JOIN v$database d
WHERE p.name = 'B_29295_JOSIANE_BOTTLE_DB';

ALTER SESSION SET CONTAINER = b_29295_josiane_bottle_db;

SELECT CAST(SYS_CONTEXT('USERENV', 'CON_NAME') AS VARCHAR2(30)) AS pdb_name,
       CAST(username AS VARCHAR2(16)) AS username,
       CAST(default_tablespace AS VARCHAR2(16)) AS default_ts,
       CAST(temporary_tablespace AS VARCHAR2(16)) AS temp_ts
FROM dba_users
WHERE username = 'JOSIANE_ADMIN';

WITH project_files AS (
    SELECT tablespace_name, bytes, autoextensible, increment_by, maxbytes
    FROM dba_data_files
    WHERE tablespace_name IN ('BOTTLE_DATA', 'BOTTLE_IDX')
    UNION ALL
    SELECT tablespace_name, bytes, autoextensible, increment_by, maxbytes
    FROM dba_temp_files
    WHERE tablespace_name = 'BOTTLE_TEMP'
)
SELECT CAST(SYS_CONTEXT('USERENV', 'CON_NAME') AS VARCHAR2(30)) AS pdb_name,
       CAST(f.tablespace_name AS VARCHAR2(12)) AS tablespace,
       ROUND(f.bytes / 1048576, 2) AS current_mb,
       f.autoextensible,
       ROUND(f.increment_by * t.block_size / 1048576, 2) AS next_mb,
       ROUND(f.maxbytes / 1048576, 2) AS max_mb
FROM project_files f
JOIN dba_tablespaces t ON t.tablespace_name = f.tablespace_name
ORDER BY f.tablespace_name;
