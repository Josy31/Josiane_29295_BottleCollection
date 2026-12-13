WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

BEGIN
    EXECUTE IMMEDIATE 'ALTER TABLE audit_log ADD (rows_affected NUMBER)';
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE <> -1430 THEN
            RAISE;
        END IF;
END;
/

CREATE OR REPLACE PACKAGE pkg_bottle_guard AUTHID DEFINER AS
    PROCEDURE pr_set_test_date(p_test_date IN DATE);

    FUNCTION fn_check_write(p_table IN VARCHAR2, p_operation IN VARCHAR2)
        RETURN NUMBER;

    PROCEDURE pr_check_write(p_table IN VARCHAR2, p_operation IN VARCHAR2);

    PROCEDURE pr_record_rows(p_audit_id IN NUMBER, p_rows IN NUMBER);
END pkg_bottle_guard;
/

CREATE OR REPLACE PACKAGE BODY pkg_bottle_guard AS
    g_test_date DATE;

    FUNCTION fn_log_attempt(
        p_table IN VARCHAR2, p_operation IN VARCHAR2, p_policy_date IN DATE,
        p_result IN VARCHAR2, p_reason IN VARCHAR2
    ) RETURN NUMBER IS
        PRAGMA AUTONOMOUS_TRANSACTION;
        v_audit_id audit_log.audit_id%TYPE;
    BEGIN
        INSERT INTO audit_log (
            username, policy_date, table_name, operation, result, decision_reason
        )
        VALUES (
            SYS_CONTEXT('USERENV', 'SESSION_USER'),
            p_policy_date, p_table, p_operation, p_result, p_reason
        )
        RETURNING audit_id INTO v_audit_id;

        COMMIT;
        RETURN v_audit_id;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END fn_log_attempt;

    PROCEDURE pr_set_test_date(p_test_date IN DATE) IS
    BEGIN
        IF SYS_CONTEXT('USERENV', 'SESSION_USER') <> 'JOSIANE_ADMIN' THEN
            RAISE_APPLICATION_ERROR(-20302, 'Only the project owner can set a test date.');
        END IF;

        g_test_date := TRUNC(p_test_date);
    END pr_set_test_date;

    FUNCTION fn_check_write(p_table IN VARCHAR2, p_operation IN VARCHAR2)
        RETURN NUMBER IS
        v_day DATE;
        v_block_reason VARCHAR2(200);
        v_audit_reason VARCHAR2(200);
        v_result audit_log.result%TYPE;
        v_audit_id audit_log.audit_id%TYPE;
    BEGIN
        v_day := COALESCE(g_test_date, fn_policy_date());
        v_block_reason := fn_write_block_reason(v_day);
        v_result := CASE WHEN v_block_reason IS NULL THEN 'ALLOWED' ELSE 'DENIED' END;
        v_audit_reason := COALESCE(v_block_reason, 'Weekend with no public holiday');

        IF g_test_date IS NOT NULL THEN
            v_audit_reason := '[TEST DATE] ' || v_audit_reason;
        END IF;

        v_audit_id := fn_log_attempt(p_table, p_operation, v_day, v_result, v_audit_reason);

        IF v_block_reason IS NOT NULL THEN
            RAISE_APPLICATION_ERROR(
                -20310, p_operation || ' on ' || p_table || ' denied. ' || v_block_reason
            );
        END IF;

        RETURN v_audit_id;
    END fn_check_write;

    PROCEDURE pr_check_write(p_table IN VARCHAR2, p_operation IN VARCHAR2) IS
        v_audit_id audit_log.audit_id%TYPE;
    BEGIN
        v_audit_id := fn_check_write(p_table, p_operation);
    END pr_check_write;

    PROCEDURE pr_record_rows(p_audit_id IN NUMBER, p_rows IN NUMBER) IS
        PRAGMA AUTONOMOUS_TRANSACTION;
    BEGIN
        UPDATE audit_log
        SET rows_affected = p_rows
        WHERE audit_id = p_audit_id
          AND table_name = 'WAREHOUSE_RECEIPT_LINES'
          AND result = 'ALLOWED';

        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END pr_record_rows;
END pkg_bottle_guard;
/

SELECT object_type, object_name, status
FROM user_objects
WHERE object_name = 'PKG_BOTTLE_GUARD'
ORDER BY object_type;