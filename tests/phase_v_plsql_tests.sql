SET SERVEROUTPUT ON

DECLARE
    c_retailer CONSTANT retailers.retailer_code%TYPE := 'SIM_P5_TEST_29295';
    c_empty    CONSTANT retailers.retailer_code%TYPE := 'SIM_P5_EMPTY_29295';
    c_a        CONSTANT bottle_types.bottle_type_code%TYPE := 'SIM_P5_TEST_A';
    c_b        CONSTANT bottle_types.bottle_type_code%TYPE := 'SIM_P5_TEST_B';
    c_delivery_time CONSTANT TIMESTAMP := TIMESTAMP '2026-12-05 08:00:00';
    c_pickup_time   CONSTANT TIMESTAMP := TIMESTAMP '2026-12-05 09:00:00';
    c_receipt_time  CONSTANT TIMESTAMP := TIMESTAMP '2026-12-05 10:00:00';
    v_delivery_id deliveries.delivery_id%TYPE;
    v_collection_id collections.collection_id%TYPE;
    v_small_pickup_id collections.collection_id%TYPE;
    v_receipt_id warehouse_receipts.receipt_id%TYPE;
    v_rows pkg_bottle_operations.t_balance_rows;
    v_count NUMBER;
    v_headers_before NUMBER;
    v_lines_before NUMBER;
    v_headers_after NUMBER;
    v_lines_after NUMBER;
    v_result NUMBER;
    v_name VARCHAR2(100);

    PROCEDURE pr_check (
        p_test VARCHAR2, p_expected VARCHAR2, p_actual VARCHAR2
    ) IS
    BEGIN
        IF NVL(p_expected, '<NULL>') <> NVL(p_actual, '<NULL>') THEN
            RAISE_APPLICATION_ERROR(-20250, p_test || ' expected ' ||
                NVL(p_expected, '<NULL>') || ', got ' || NVL(p_actual, '<NULL>'));
        END IF;
        DBMS_OUTPUT.PUT_LINE('PASS ' || p_test || ' | expected ' ||
            NVL(p_expected, '<NULL>') || ' | actual ' || NVL(p_actual, '<NULL>'));
    END pr_check;
BEGIN
    SAVEPOINT phase_v_tests;
    DBMS_OUTPUT.PUT_LINE('PDB ' || SYS_CONTEXT('USERENV', 'CON_NAME'));

    INSERT INTO retailers (retailer_code) VALUES (c_retailer);
    INSERT INTO retailers (retailer_code) VALUES (c_empty);
    INSERT INTO bottle_types (bottle_type_code, bottle_type_name)
    VALUES (c_a, 'Simulated test bottle A');
    INSERT INTO bottle_types (bottle_type_code, bottle_type_name)
    VALUES (c_b, 'Simulated test bottle B');

    pr_check('Q01 valid whole count', 1, fn_is_whole_quantity(8, 1));
    pr_check('Q02 zero at receipt boundary', 1, fn_is_whole_quantity(0, 0));
    pr_check('Q03 fractional count', 0, fn_is_whole_quantity(1.5, 1));
    BEGIN
        v_result := fn_is_whole_quantity(8, -1);
        RAISE_APPLICATION_ERROR(-20251, 'Invalid minimum accepted.');
    EXCEPTION WHEN OTHERS THEN pr_check('Q04 invalid minimum', -20101, SQLCODE);
    END;

    pr_check('L01 known bottle type', 'Simulated test bottle A', fn_bottle_type_name(c_a));
    BEGIN
        v_name := fn_bottle_type_name(NULL);
        RAISE_APPLICATION_ERROR(-20251, 'Blank bottle code accepted.');
    EXCEPTION WHEN OTHERS THEN pr_check('L02 blank bottle code', -20102, SQLCODE);
    END;

    pkg_bottle_operations.pr_add_delivery(c_retailer, c_delivery_time, c_a, 50, v_delivery_id);
    SELECT delivered_qty INTO v_count
    FROM delivery_lines WHERE delivery_id = v_delivery_id AND bottle_type_code = c_a;
    pr_check('D01 delivery recorded', 50, v_count);

    pkg_bottle_operations.pr_add_delivery(c_retailer, c_delivery_time, c_b, 1, v_delivery_id);
    SELECT delivered_qty INTO v_count
    FROM delivery_lines WHERE delivery_id = v_delivery_id AND bottle_type_code = c_b;
    pr_check('D02 minimum quantity added to same delivery', 1, v_count);
    BEGIN
        pkg_bottle_operations.pr_add_delivery(c_retailer, c_delivery_time, c_b, 1, v_delivery_id);
        RAISE_APPLICATION_ERROR(-20251, 'Duplicate delivery line accepted.');
    EXCEPTION WHEN OTHERS THEN pr_check('D03 duplicate delivery line', -20113, SQLCODE);
    END;

    pkg_bottle_operations.pr_add_collection(c_retailer, c_pickup_time, c_a, 20, v_collection_id);
    pkg_bottle_operations.pr_add_collection(c_retailer, c_pickup_time, c_b, 2, v_collection_id);
    SELECT COUNT(*) INTO v_count FROM collection_lines WHERE collection_id = v_collection_id;
    pr_check('C01 number of lines on original pickup', 2, v_count);

    pkg_bottle_operations.pr_add_collection(c_retailer, c_pickup_time, c_a, 1, v_small_pickup_id);
    SELECT collected_qty INTO v_count
    FROM collection_lines WHERE collection_id = v_small_pickup_id AND bottle_type_code = c_a;
    pr_check('C02 minimum pickup quantity', 1, v_count);

    pr_check('S01 shortage while receipt pending', NULL, fn_warehouse_shortage(v_collection_id, c_a));

    SELECT COUNT(DISTINCT wr.receipt_id), COUNT(rl.receipt_id)
    INTO v_headers_before, v_lines_before
    FROM warehouse_receipts wr
    LEFT JOIN warehouse_receipt_lines rl ON rl.receipt_id = wr.receipt_id
    WHERE wr.collection_id = v_collection_id;

    BEGIN
        pkg_bottle_operations.pr_receive_collection(
            v_collection_id, c_receipt_time, SYS.ODCIVARCHAR2LIST(c_a, c_b),
            SYS.ODCINUMBERLIST(19, 0), SYS.ODCINUMBERLIST(1, 1), v_receipt_id
        );
        RAISE_APPLICATION_ERROR(-20251, 'Invalid second receipt line accepted.');
    EXCEPTION WHEN OTHERS THEN pr_check('R01 invalid second receipt line', -20133, SQLCODE);
    END;

    SELECT COUNT(DISTINCT wr.receipt_id), COUNT(rl.receipt_id)
    INTO v_headers_after, v_lines_after
    FROM warehouse_receipts wr
    LEFT JOIN warehouse_receipt_lines rl ON rl.receipt_id = wr.receipt_id
    WHERE wr.collection_id = v_collection_id;

    pr_check('R02 receipt headers before and after failure', v_headers_before, v_headers_after);
    pr_check('R03 receipt lines before and after failure', v_lines_before, v_lines_after);

    pkg_bottle_operations.pr_receive_collection(
        v_collection_id, c_receipt_time, SYS.ODCIVARCHAR2LIST(c_a, c_b),
        SYS.ODCINUMBERLIST(19, 0), SYS.ODCINUMBERLIST(1, 0), v_receipt_id
    );
    SELECT COUNT(*) INTO v_count FROM warehouse_receipt_lines WHERE receipt_id = v_receipt_id;
    pr_check('R04 two warehouse lines saved', 2, v_count);
    SELECT received_qty INTO v_count
    FROM warehouse_receipt_lines WHERE receipt_id = v_receipt_id AND bottle_type_code = c_b;
    pr_check('R05 zero count for missing bottle type', 0, v_count);

    BEGIN
        pkg_bottle_operations.pr_receive_collection(
            v_collection_id, c_receipt_time, SYS.ODCIVARCHAR2LIST(c_a, c_b),
            SYS.ODCINUMBERLIST(19, 0), SYS.ODCINUMBERLIST(1, 0), v_receipt_id
        );
        RAISE_APPLICATION_ERROR(-20251, 'Second receipt accepted.');
    EXCEPTION WHEN OTHERS THEN pr_check('R06 second receipt rejected', -20131, SQLCODE);
    END;

    BEGIN
        pkg_bottle_operations.pr_add_collection(c_retailer, c_pickup_time, c_a, 1, v_collection_id);
        RAISE_APPLICATION_ERROR(-20251, 'Pickup already received was changed.');
    EXCEPTION WHEN OTHERS THEN pr_check('C03 pickup closed after receipt', -20123, SQLCODE);
    END;

    pkg_bottle_operations.pr_receive_collection(
        v_small_pickup_id, c_receipt_time, SYS.ODCIVARCHAR2LIST(c_a),
        SYS.ODCINUMBERLIST(1), SYS.ODCINUMBERLIST(0), v_receipt_id
    );
    pr_check('S02 confirmed shortage', 1, fn_warehouse_shortage(v_collection_id, c_a));
    pr_check('S03 fully received pickup', 0, fn_warehouse_shortage(v_small_pickup_id, c_a));
    BEGIN
        v_result := fn_warehouse_shortage(v_small_pickup_id, c_b);
        RAISE_APPLICATION_ERROR(-20251, 'Wrong pickup bottle type accepted.');
    EXCEPTION WHEN OTHERS THEN pr_check('S04 bottle type absent from pickup', -20104, SQLCODE);
    END;

    pr_check('B01 signed balance A', 29, pkg_bottle_operations.fn_get_retailer_balance(c_retailer, c_a));
    pr_check('B02 signed balance B', -1, fn_retailer_balance(c_retailer, c_b));
    pr_check('B03 known retailer without transactions', 0, fn_retailer_balance(c_empty, c_a));
    BEGIN
        v_result := pkg_bottle_operations.fn_get_retailer_balance('MISSING_P5_RETAILER', c_a);
        RAISE_APPLICATION_ERROR(-20251, 'Unknown retailer accepted.');
    EXCEPTION WHEN OTHERS THEN pr_check('B04 unknown retailer balance', -20103, SQLCODE);
    END;

    pkg_bottle_operations.pr_get_retailer_balances(c_retailer, v_rows, 1);
    pr_check('P01 bulk result with batch size one', 2, v_rows.COUNT);
    pr_check('P02 first bulk balance', 29, v_rows(1).balance_qty);
    pr_check('P03 second bulk balance', -1, v_rows(2).balance_qty);
    pkg_bottle_operations.pr_get_retailer_balances(c_empty, v_rows);
    pr_check('P04 known retailer with empty bulk report', 0, v_rows.COUNT);
    BEGIN
        pkg_bottle_operations.pr_get_retailer_balances(c_retailer, v_rows, 0);
        RAISE_APPLICATION_ERROR(-20251, 'Invalid batch size accepted.');
    EXCEPTION WHEN OTHERS THEN pr_check('P05 invalid batch size', -20140, SQLCODE);
    END;

    ROLLBACK TO phase_v_tests;
    DBMS_OUTPUT.PUT_LINE('All Phase V checks passed. Simulated rows rolled back.');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO phase_v_tests;
        RAISE;
END;
/
