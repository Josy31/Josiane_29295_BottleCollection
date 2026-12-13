SET SERVEROUTPUT ON

DECLARE
    l_rows NUMBER;
    l_code VARCHAR2(30) := 'O''Brien test 29295';
BEGIN
    IF SYS_CONTEXT('USERENV', 'SESSION_USER') <> 'BOTTLE_REPORT_29295' THEN
        RAISE_APPLICATION_ERROR(-20002, 'Run this on Bottle Project-Reporter.');
    END IF;

    DBMS_OUTPUT.PUT_LINE('USER ' || SYS_CONTEXT('USERENV', 'SESSION_USER'));
    DBMS_OUTPUT.PUT_LINE('PDB  ' || SYS_CONTEXT('USERENV', 'CON_NAME'));

    SELECT COUNT(*) INTO l_rows
    FROM josiane_admin.vw_retailer_bottle_balance;
    DBMS_OUTPUT.PUT_LINE('PASS reporting view readable | rows=' || l_rows);

    SELECT COUNT(*) INTO l_rows
    FROM josiane_admin.vw_retailer_bottle_balance
    WHERE retailer_code = l_code;

    IF l_rows <> 0 THEN
        RAISE_APPLICATION_ERROR(-20003, 'Unexpected match for the test value.');
    END IF;
    DBMS_OUTPUT.PUT_LINE('PASS apostrophe treated as data | matches=0');

    BEGIN
        EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM josiane_admin.audit_log'
            INTO l_rows;
        RAISE_APPLICATION_ERROR(-20004, 'FAIL reporter can read audit log.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE NOT IN (-942, -1031) THEN
                RAISE;
            END IF;
            DBMS_OUTPUT.PUT_LINE('PASS audit log access denied | ' || SQLERRM);
    END;

    BEGIN
        EXECUTE IMMEDIATE
            'UPDATE josiane_admin.deliveries SET retailer_code = retailer_code WHERE 1 = 0';
        RAISE_APPLICATION_ERROR(-20005, 'FAIL reporter has delivery update access.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE NOT IN (-942, -1031) THEN
                RAISE;
            END IF;
            DBMS_OUTPUT.PUT_LINE('PASS delivery update denied | ' || SQLERRM);
    END;
END;
/