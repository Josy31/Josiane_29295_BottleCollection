-- Akimanizanye Kayondo Josiane | Student ID 29295 | Group B
-- Beverage Distribution Empty Bottle Collection and Reconciliation System
-- Phase V: 05_pr_register_delivery.sql

CREATE OR REPLACE PROCEDURE pr_register_delivery (
    p_retailer_code    IN     retailers.retailer_code%TYPE,
    p_delivered_at     IN     deliveries.delivered_at%TYPE,
    p_bottle_type_code IN     bottle_types.bottle_type_code%TYPE,
    p_delivered_qty    IN     delivery_lines.delivered_qty%TYPE,
    p_delivery_id      IN OUT deliveries.delivery_id%TYPE
) IS
    v_delivery_id   deliveries.delivery_id%TYPE;
    v_retailer_code retailers.retailer_code%TYPE;
    v_delivered_at  deliveries.delivered_at%TYPE;
    v_saved_at      deliveries.delivered_at%TYPE;
    v_bottle_name   bottle_types.bottle_type_name%TYPE;
BEGIN
    SAVEPOINT register_delivery_work;

    IF p_delivered_at IS NULL OR fn_is_whole_quantity(p_delivered_qty, 1) = 0 THEN
        RAISE_APPLICATION_ERROR(-20110, 'Enter a delivery time and a positive whole bottle count.');
    END IF;
    v_delivered_at := p_delivered_at;
    v_bottle_name := fn_bottle_type_name(p_bottle_type_code);

    IF p_delivery_id IS NULL THEN
        SELECT retailer_code
        INTO v_retailer_code
        FROM retailers
        WHERE retailer_code = p_retailer_code;

        INSERT INTO deliveries (retailer_code, delivered_at)
        VALUES (v_retailer_code, v_delivered_at)
        RETURNING delivery_id INTO v_delivery_id;
    ELSE
        SELECT delivery_id, retailer_code, delivered_at
        INTO v_delivery_id, v_retailer_code, v_saved_at
        FROM deliveries
        WHERE delivery_id = p_delivery_id
        FOR UPDATE;

        IF p_retailer_code IS NULL OR p_retailer_code <> v_retailer_code
           OR v_delivered_at <> v_saved_at THEN
            RAISE_APPLICATION_ERROR(-20112, 'Retailer and time must match the existing delivery.');
        END IF;
    END IF;

    INSERT INTO delivery_lines (delivery_id, bottle_type_code, delivered_qty)
    VALUES (v_delivery_id, p_bottle_type_code, p_delivered_qty);

    p_delivery_id := v_delivery_id;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        ROLLBACK TO register_delivery_work;
        RAISE_APPLICATION_ERROR(-20111, 'The retailer or delivery ID was not found.');
    WHEN DUP_VAL_ON_INDEX THEN
        ROLLBACK TO register_delivery_work;
        RAISE_APPLICATION_ERROR(-20113, 'This delivery already has a line for ' || v_bottle_name || '.');
    WHEN OTHERS THEN
        ROLLBACK TO register_delivery_work;
        RAISE;
END pr_register_delivery;
/