
SET SERVEROUTPUT ON

DECLARE
    v_suffix VARCHAR2(16) := SUBSTR(RAWTOHEX(SYS_GUID()), 1, 16);
    v_retailer_code retailers.retailer_code%TYPE := 'T6_' || v_suffix;
    v_bottle_a bottle_types.bottle_type_code%TYPE := 'T6_A_' || v_suffix;
    v_bottle_b bottle_types.bottle_type_code%TYPE := 'T6_B_' || v_suffix;
    v_delivery_id deliveries.delivery_id%TYPE;
    v_collection_id collections.collection_id%TYPE;
    v_receipt_id warehouse_receipts.receipt_id%TYPE;
    v_start_id NUMBER;
    v_allowed NUMBER;
    v_denied NUMBER;
    v_compound NUMBER;
    v_remaining NUMBER;

    PROCEDURE pr_expect_denial(p_test IN VARCHAR2, p_code IN NUMBER, p_error IN VARCHAR2) IS
    BEGIN
        IF p_code <> -20310 THEN
            RAISE_APPLICATION_ERROR(-20320, p_test || ' expected ORA-20310. ' || p_error);
        END IF;
        DBMS_OUTPUT.PUT_LINE('PASS ' || p_test || ' | ' || p_error);
    END pr_expect_denial;
BEGIN
    SAVEPOINT phase_vi_audit_test;
    DBMS_OUTPUT.PUT_LINE('PDB ' || SYS_CONTEXT('USERENV', 'CON_NAME'));
    SELECT NVL(MAX(audit_id), 0) INTO v_start_id FROM audit_log;

    INSERT INTO retailers (retailer_code) VALUES (v_retailer_code);
    INSERT INTO bottle_types (bottle_type_code, bottle_type_name)
    VALUES (v_bottle_a, 'Phase VI simulated bottle A');
    INSERT INTO bottle_types (bottle_type_code, bottle_type_name)
    VALUES (v_bottle_b, 'Phase VI simulated bottle B');

    pkg_bottle_guard.pr_set_test_date(DATE '2026-12-06');

    INSERT INTO deliveries (retailer_code, delivered_at)
    VALUES (v_retailer_code, TIMESTAMP '2026-12-06 08:00:00')
    RETURNING delivery_id INTO v_delivery_id;
    DBMS_OUTPUT.PUT_LINE('PASS Sunday INSERT | delivery ID ' || v_delivery_id);

    INSERT INTO delivery_lines (delivery_id, bottle_type_code, delivered_qty)
    VALUES (v_delivery_id, v_bottle_a, 10);

    INSERT INTO collections (retailer_code, collected_at)
    VALUES (v_retailer_code, TIMESTAMP '2026-12-06 09:00:00')
    RETURNING collection_id INTO v_collection_id;

    INSERT INTO collection_lines (collection_id, bottle_type_code, collected_qty)
    SELECT v_collection_id, v_bottle_a, 2 FROM dual
    UNION ALL
    SELECT v_collection_id, v_bottle_b, 3 FROM dual;

    INSERT INTO warehouse_receipts (collection_id, received_at)
    VALUES (v_collection_id, TIMESTAMP '2026-12-06 10:00:00')
    RETURNING receipt_id INTO v_receipt_id;

    INSERT INTO warehouse_receipt_lines (receipt_id, bottle_type_code, received_qty)
    SELECT v_receipt_id, v_bottle_a, 2 FROM dual
    UNION ALL
    SELECT v_receipt_id, v_bottle_b, 3 FROM dual;

    pkg_bottle_guard.pr_set_test_date(DATE '2026-12-07');

    BEGIN
        INSERT INTO deliveries (retailer_code, delivered_at)
        VALUES (v_retailer_code, TIMESTAMP '2026-12-07 08:00:00');
        RAISE_APPLICATION_ERROR(-20321, 'Weekday INSERT was accepted.');
    EXCEPTION WHEN OTHERS THEN pr_expect_denial('weekday INSERT', SQLCODE, SQLERRM);
    END;

    BEGIN
        UPDATE deliveries
        SET delivered_at = TIMESTAMP '2026-12-06 08:30:00'
        WHERE delivery_id = v_delivery_id;
        RAISE_APPLICATION_ERROR(-20321, 'Weekday UPDATE was accepted.');
    EXCEPTION WHEN OTHERS THEN pr_expect_denial('weekday UPDATE', SQLCODE, SQLERRM);
    END;

    BEGIN
        DELETE FROM deliveries WHERE delivery_id = v_delivery_id;
        RAISE_APPLICATION_ERROR(-20321, 'Weekday DELETE was accepted.');
    EXCEPTION WHEN OTHERS THEN pr_expect_denial('weekday DELETE', SQLCODE, SQLERRM);
    END;

    pkg_bottle_guard.pr_set_test_date(DATE '2027-01-02');

    BEGIN
        INSERT INTO deliveries (retailer_code, delivered_at)
        VALUES (v_retailer_code, TIMESTAMP '2027-01-02 08:00:00');
        RAISE_APPLICATION_ERROR(-20321, 'Holiday INSERT was accepted.');
    EXCEPTION WHEN OTHERS THEN pr_expect_denial('Saturday holiday INSERT', SQLCODE, SQLERRM);
    END;

    BEGIN
        UPDATE warehouse_receipt_lines
        SET damaged_qty = 1
        WHERE receipt_id = v_receipt_id AND bottle_type_code = v_bottle_a;
        RAISE_APPLICATION_ERROR(-20321, 'Holiday receipt-line UPDATE was accepted.');
    EXCEPTION WHEN OTHERS THEN pr_expect_denial('compound trigger on holiday', SQLCODE, SQLERRM);
    END;

    ROLLBACK TO phase_vi_audit_test;
    pkg_bottle_guard.pr_set_test_date(NULL);

    SELECT COUNT(*) INTO v_remaining
    FROM deliveries
    WHERE delivery_id = v_delivery_id;

    SELECT COUNT(CASE WHEN result = 'ALLOWED' THEN 1 END),
           COUNT(CASE WHEN result = 'DENIED' THEN 1 END),
           COUNT(CASE WHEN table_name = 'WAREHOUSE_RECEIPT_LINES'
                       AND result = 'ALLOWED' AND rows_affected = 2 THEN 1 END)
    INTO v_allowed, v_denied, v_compound
    FROM audit_log
    WHERE audit_id > v_start_id
      AND username = SYS_CONTEXT('USERENV', 'SESSION_USER')
      AND decision_reason LIKE '[TEST DATE]%';

    IF v_remaining <> 0 OR v_allowed <> 6 OR v_denied <> 5 OR v_compound <> 1 THEN
        RAISE_APPLICATION_ERROR(-20322, 'Unexpected audit counts. Allowed=' || v_allowed ||
            ', denied=' || v_denied || ', compound=' || v_compound ||
            ', remaining test deliveries=' || v_remaining);
    END IF;

    DBMS_OUTPUT.PUT_LINE('PASS rollback | test deliveries remaining: ' || v_remaining);
    DBMS_OUTPUT.PUT_LINE('PASS audit | ALLOWED=' || v_allowed || ', DENIED=' || v_denied);
    DBMS_OUTPUT.PUT_LINE('PASS compound | one audit row recorded 2 affected rows');

    FOR a IN (
        SELECT username, attempted_at, policy_date, table_name,
               operation, result, rows_affected
        FROM audit_log
        WHERE audit_id > v_start_id
          AND username = SYS_CONTEXT('USERENV', 'SESSION_USER')
          AND decision_reason LIKE '[TEST DATE]%'
        ORDER BY audit_id
    ) LOOP
        DBMS_OUTPUT.PUT_LINE(
            a.username || ' | ' || TO_CHAR(a.attempted_at, 'YYYY-MM-DD HH24:MI:SS TZH:TZM') ||
            ' | rule date ' || TO_CHAR(a.policy_date, 'YYYY-MM-DD') ||
            ' | ' || a.table_name || ' | ' || a.operation || ' | ' || a.result ||
            CASE WHEN a.rows_affected IS NOT NULL THEN ' | rows=' || a.rows_affected END
        );
    END LOOP;
EXCEPTION
    WHEN OTHERS THEN
        pkg_bottle_guard.pr_set_test_date(NULL);
        ROLLBACK TO phase_vi_audit_test;
        RAISE;
END;
/
