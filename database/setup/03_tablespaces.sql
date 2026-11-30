-- Akimanizanye Kayondo Josiane | Student ID 29295 | Group B
-- Beverage Distribution Empty Bottle Collection and Reconciliation System

WHENEVER SQLERROR EXIT SQL.SQLCODE

BEGIN
    IF SYS_CONTEXT('USERENV', 'CON_NAME') <> 'B_29295_JOSIANE_BOTTLE_DB' THEN
        RAISE_APPLICATION_ERROR(-20001, 'Use the Bottle Project - Admin connection.');
    END IF;
END;
/

CREATE TABLESPACE bottle_data
    DATAFILE SIZE 100M AUTOEXTEND ON NEXT 10M MAXSIZE 1G;

CREATE TABLESPACE bottle_idx
    DATAFILE SIZE 50M AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

CREATE TEMPORARY TABLESPACE bottle_temp
    TEMPFILE SIZE 50M AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

ALTER USER josiane_admin
    DEFAULT TABLESPACE bottle_data
    TEMPORARY TABLESPACE bottle_temp
    QUOTA UNLIMITED ON bottle_data
    QUOTA UNLIMITED ON bottle_idx;

SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name,
       tablespace_name,
       bytes / 1048576 AS size_mb,
       autoextensible,
       maxbytes / 1048576 AS max_mb
FROM (
    SELECT tablespace_name, bytes, autoextensible, maxbytes
    FROM dba_data_files
    WHERE tablespace_name IN ('BOTTLE_DATA', 'BOTTLE_IDX')
    UNION ALL
    SELECT tablespace_name, bytes, autoextensible, maxbytes
    FROM dba_temp_files
    WHERE tablespace_name = 'BOTTLE_TEMP'
)
ORDER BY tablespace_name;

SELECT username, default_tablespace, temporary_tablespace
FROM dba_users
WHERE username = 'JOSIANE_ADMIN';
