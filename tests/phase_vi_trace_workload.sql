WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK
SET SERVEROUTPUT ON

DECLARE
    c_workload CONSTANT VARCHAR2(10) := 'DELIVERY';
    v_suffix VARCHAR2(16) := SUBSTR(RAWTOHEX(SYS_GUID()), 17);
    v_retailer retailers.retailer_code%TYPE := 'T5_' || v_suffix;
    v_bottle_a bottle_types.bottle_type_code%TYPE := 'T5_A_' || v_suffix;
    v_bottle_b bottle_types.bottle_type_code%TYPE := 'T5_B_' || v_suffix;
    v_delivery_id deliveries.delivery_id%TYPE;
    v_collection_id collections.collection_id%TYPE;
    v_receipt_id warehouse_receipts.receipt_id%TYPE;
    v_trace_enabled BOOLEAN := FALSE;
BEGIN
    SAVEPOINT phase_vi_trace_work;
    DBMS_OUTPUT.PUT_LINE('PDB ' || SYS_CONTEXT('USERENV', 'CON_NAME'));

    IF c_workload NOT IN ('DELIVERY', 'RECEIPT') THEN
        RAISE_APPLICATION_ERROR(-20330, 'Use DELIVERY or RECEIPT.');
    END IF;

    pkg_bottle_guard.pr_set_test_date(DATE '2026-12-06');

    INSERT INTO retailers (retailer_code) VALUES (v_retailer);

    INSERT INTO bottle_types (bottle_type_code, bottle_type_name)
    VALUES (v_bottle_a, 'Phase VI trace bottle A');

    IF c_workload = 'RECEIPT' THEN
        INSERT INTO bottle_types (bottle_type_code, bottle_type_name)
        VALUES (v_bottle_b, 'Phase VI trace bottle B');

        pkg_bottle_operations.pr_add_collection(
            v_retailer, TIMESTAMP '2026-12-06 09:00:00',
            v_bottle_a, 8, v_collection_id
        );
        pkg_bottle_operations.pr_add_collection(
            v_retailer, TIMESTAMP '2026-12-06 09:00:00',
            v_bottle_b, 5, v_collection_id
        );
    END IF;

    DBMS_SESSION.SESSION_TRACE_ENABLE(waits => TRUE, binds => FALSE);
    v_trace_enabled := TRUE;

    IF c_workload = 'DELIVERY' THEN
        pkg_bottle_operations.pr_add_delivery(
            v_retailer, TIMESTAMP '2026-12-06 08:00:00',
            v_bottle_a, 20, v_delivery_id
        );
    ELSE
        pkg_bottle_operations.pr_receive_collection(
            v_collection_id, TIMESTAMP '2026-12-06 10:00:00',
            SYS.ODCIVARCHAR2LIST(v_bottle_a, v_bottle_b),
            SYS.ODCINUMBERLIST(7, 5),
            SYS.ODCINUMBERLIST(1, 0),
            v_receipt_id
        );
    END IF;

    ROLLBACK TO phase_vi_trace_work;
    DBMS_SESSION.SESSION_TRACE_DISABLE;
    v_trace_enabled := FALSE;
    pkg_bottle_guard.pr_set_test_date(NULL);

    DBMS_OUTPUT.PUT_LINE(c_workload || ' traced. Simulated rows rolled back.');
EXCEPTION
    WHEN OTHERS THEN
        IF v_trace_enabled THEN
            DBMS_SESSION.SESSION_TRACE_DISABLE;
        END IF;
        ROLLBACK TO phase_vi_trace_work;
        pkg_bottle_guard.pr_set_test_date(NULL);
        RAISE;
END;
/

SELECT CAST(SYS_CONTEXT('USERENV', 'SID') AS VARCHAR2(10)) AS session_id,
       CAST(value AS VARCHAR2(150)) AS trace_file
FROM v$diag_info
WHERE name = 'Default Trace File';