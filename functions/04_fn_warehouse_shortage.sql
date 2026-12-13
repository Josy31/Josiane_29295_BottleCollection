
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