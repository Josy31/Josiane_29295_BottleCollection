CREATE OR REPLACE FUNCTION fn_is_whole_quantity (
    p_quantity IN NUMBER,
    p_minimum  IN NUMBER
) RETURN NUMBER IS
    c_invalid_minimum CONSTANT PLS_INTEGER := -20101;
    e_invalid_minimum EXCEPTION;
BEGIN
    IF p_minimum IS NULL OR p_minimum < 0 OR p_minimum <> TRUNC(p_minimum) THEN
        RAISE e_invalid_minimum;
    END IF;

    IF p_quantity >= p_minimum AND p_quantity = TRUNC(p_quantity) THEN
        RETURN 1;
    END IF;

    RETURN 0;
EXCEPTION
    WHEN e_invalid_minimum THEN
        RAISE_APPLICATION_ERROR(c_invalid_minimum, 'Minimum must be a nonnegative whole number.');
END fn_is_whole_quantity;
/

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

CREATE OR REPLACE FUNCTION fn_retailer_balance (
    p_retailer_code    IN retailers.retailer_code%TYPE,
    p_bottle_type_code IN bottle_types.bottle_type_code%TYPE
) RETURN NUMBER IS
    c_unknown_balance_key CONSTANT PLS_INTEGER := -20103;
    v_balance_qty vw_retailer_bottle_balance.balance_qty%TYPE;
BEGIN
    SELECT NVL(b.balance_qty, 0)
    INTO v_balance_qty
    FROM retailers r
    CROSS JOIN bottle_types bt
    LEFT JOIN vw_retailer_bottle_balance b
        ON b.retailer_code = r.retailer_code
       AND b.bottle_type_code = bt.bottle_type_code
    WHERE r.retailer_code = p_retailer_code
      AND bt.bottle_type_code = p_bottle_type_code;

    RETURN v_balance_qty;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(
            c_unknown_balance_key,
            'Unknown retailer or bottle type. Check both codes.'
        );
END fn_retailer_balance;
/

CREATE OR REPLACE FUNCTION fn_warehouse_shortage (
    p_collection_id    IN collections.collection_id%TYPE,
    p_bottle_type_code IN bottle_types.bottle_type_code%TYPE
) RETURN NUMBER IS
    c_unknown_collection_line CONSTANT PLS_INTEGER := -20104;
    v_shortage NUMBER;
BEGIN
    SELECT CASE WHEN d.received_qty IS NOT NULL
                THEN GREATEST(d.collection_receipt_difference, 0)
           END
    INTO v_shortage
    FROM vw_collection_receipt_detail d
    WHERE d.collection_id = p_collection_id
      AND d.bottle_type_code = p_bottle_type_code;

    RETURN v_shortage;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(
            c_unknown_collection_line,
            'No collection line exists for that collection ID and bottle type.'
        );
END fn_warehouse_shortage;
/

SELECT object_name, status
FROM user_objects
WHERE object_type = 'FUNCTION'
  AND object_name IN (
      'FN_IS_WHOLE_QUANTITY', 'FN_BOTTLE_TYPE_NAME',
      'FN_RETAILER_BALANCE', 'FN_WAREHOUSE_SHORTAGE'
  )
ORDER BY object_name;

SELECT name, line, position, text
FROM user_errors
WHERE type = 'FUNCTION'
  AND name IN (
      'FN_IS_WHOLE_QUANTITY', 'FN_BOTTLE_TYPE_NAME',
      'FN_RETAILER_BALANCE', 'FN_WAREHOUSE_SHORTAGE'
  )
ORDER BY name, sequence;