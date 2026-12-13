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