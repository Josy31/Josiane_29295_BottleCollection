-- Akimanizanye Kayondo Josiane | Student ID 29295 | Group B
-- Beverage Distribution Empty Bottle Collection and Reconciliation System
-- Phase V: 02_fn_bottle_type_name.sql

CREATE OR REPLACE FUNCTION fn_bottle_type_name (
    p_bottle_type_code IN bottle_types.bottle_type_code%TYPE
) RETURN VARCHAR2 IS
    c_unknown_bottle_type CONSTANT PLS_INTEGER := -20102;
    v_bottle_type_name bottle_types.bottle_type_name%TYPE;
BEGIN
    SELECT bt.bottle_type_name
    INTO v_bottle_type_name
    FROM bottle_types bt
    WHERE bt.bottle_type_code = p_bottle_type_code;

    RETURN v_bottle_type_name;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(
            c_unknown_bottle_type,
            'Unknown bottle type code: ' || NVL(SUBSTR(p_bottle_type_code, 1, 30), '(blank)')
        );
END fn_bottle_type_name;
/