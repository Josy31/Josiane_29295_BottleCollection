
WHENEVER SQLERROR EXIT SQL.SQLCODE

BEGIN
    IF SYS_CONTEXT('USERENV', 'CON_NAME') <> 'B_29295_JOSIANE_BOTTLE_DB'
       OR SYS_CONTEXT('USERENV', 'SESSION_USER') <> 'JOSIANE_ADMIN'
       OR SYS_CONTEXT('USERENV', 'CURRENT_SCHEMA') <> 'JOSIANE_ADMIN' THEN
        RAISE_APPLICATION_ERROR(-20301, 'Use Bottle Project-Admin as JOSIANE_ADMIN.');
    END IF;
END;
/

CREATE TABLE holidays (
    holiday_date DATE CONSTRAINT nn_holidays_date NOT NULL,
    holiday_name VARCHAR2(120 CHAR) CONSTRAINT nn_holidays_name NOT NULL,
    CONSTRAINT pk_holidays PRIMARY KEY (holiday_date)
        USING INDEX TABLESPACE bottle_idx,
    CONSTRAINT ck_holidays_midnight CHECK (holiday_date = TRUNC(holiday_date))
) TABLESPACE bottle_data;

CREATE TABLE audit_log (
    audit_id NUMBER GENERATED ALWAYS AS IDENTITY,
    username VARCHAR2(128 CHAR) CONSTRAINT nn_audit_log_username NOT NULL,
    attempted_at TIMESTAMP(6) WITH TIME ZONE DEFAULT SYSTIMESTAMP
        CONSTRAINT nn_audit_log_attempted_at NOT NULL,
    policy_date DATE CONSTRAINT nn_audit_log_policy_date NOT NULL,
    table_name VARCHAR2(128 CHAR) CONSTRAINT nn_audit_log_table_name NOT NULL,
    operation VARCHAR2(6 CHAR) CONSTRAINT nn_audit_log_operation NOT NULL,
    result VARCHAR2(7 CHAR) CONSTRAINT nn_audit_log_result NOT NULL,
    decision_reason VARCHAR2(200 CHAR),
    CONSTRAINT pk_audit_log PRIMARY KEY (audit_id)
        USING INDEX TABLESPACE bottle_idx,
    CONSTRAINT ck_audit_log_operation CHECK (operation IN ('INSERT', 'UPDATE', 'DELETE')),
    CONSTRAINT ck_audit_log_result CHECK (result IN ('ALLOWED', 'DENIED'))
) TABLESPACE bottle_data;

SELECT CAST(SYS_CONTEXT('USERENV', 'CON_NAME') AS VARCHAR2(30)) AS pdb_name,
       table_name, tablespace_name
FROM user_tables
WHERE table_name IN ('AUDIT_LOG', 'HOLIDAYS')
ORDER BY table_name;