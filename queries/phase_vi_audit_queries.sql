SELECT CAST(SYS_CONTEXT('USERENV', 'CON_NAME') AS VARCHAR2(30)) AS pdb_name
FROM dual;

SELECT audit_id, username, attempted_at, policy_date,
       table_name, operation, result, rows_affected, decision_reason
FROM audit_log
ORDER BY audit_id DESC
FETCH FIRST 30 ROWS ONLY;

SELECT username, table_name, operation, result, COUNT(*) AS attempts
FROM audit_log
GROUP BY username, table_name, operation, result
ORDER BY username, table_name, operation, result;
