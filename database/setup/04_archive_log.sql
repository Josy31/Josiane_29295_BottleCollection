WHENEVER SQLERROR EXIT SQL.SQLCODE

ALTER SESSION SET CONTAINER = CDB$ROOT;

SELECT p.name AS project_pdb,
       d.name AS database_name,
       d.log_mode,
       TO_CHAR(SYSTIMESTAMP, 'YYYY-MM-DD HH24:MI:SS TZH:TZM') AS checked_at
FROM v$pdbs p
CROSS JOIN v$database d
WHERE p.name = 'B_29295_JOSIANE_BOTTLE_DB';

SELECT name, value
FROM v$parameter
WHERE name IN ('db_recovery_file_dest', 'db_recovery_file_dest_size',
               'log_archive_dest_1', 'log_archive_dest_state_1')
ORDER BY name;


