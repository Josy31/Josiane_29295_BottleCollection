WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

DECLARE
    v_valid_objects PLS_INTEGER;
BEGIN
    SELECT COUNT(*) INTO v_valid_objects
    FROM user_objects
    WHERE object_name = 'PKG_BOTTLE_GUARD'
      AND object_type IN ('PACKAGE', 'PACKAGE BODY')
      AND status = 'VALID';

    IF v_valid_objects <> 2 THEN
        RAISE_APPLICATION_ERROR(-20303, 'Compile PKG_BOTTLE_GUARD before creating triggers.');
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_deliveries_guard
BEFORE INSERT OR UPDATE OR DELETE ON deliveries
DISABLE
BEGIN
    pkg_bottle_guard.pr_check_write(
        'DELIVERIES',
        CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END
    );
END;
/

CREATE OR REPLACE TRIGGER trg_delivery_lines_guard
BEFORE INSERT OR UPDATE OR DELETE ON delivery_lines
DISABLE
BEGIN
    pkg_bottle_guard.pr_check_write(
        'DELIVERY_LINES',
        CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END
    );
END;
/

CREATE OR REPLACE TRIGGER trg_collections_guard
BEFORE INSERT OR UPDATE OR DELETE ON collections
DISABLE
BEGIN
    pkg_bottle_guard.pr_check_write(
        'COLLECTIONS',
        CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END
    );
END;
/

CREATE OR REPLACE TRIGGER trg_collection_lines_guard
BEFORE INSERT OR UPDATE OR DELETE ON collection_lines
DISABLE
BEGIN
    pkg_bottle_guard.pr_check_write(
        'COLLECTION_LINES',
        CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END
    );
END;
/

CREATE OR REPLACE TRIGGER trg_warehouse_receipts_guard
BEFORE INSERT OR UPDATE OR DELETE ON warehouse_receipts
DISABLE
BEGIN
    pkg_bottle_guard.pr_check_write(
        'WAREHOUSE_RECEIPTS',
        CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END
    );
END;
/

CREATE OR REPLACE TRIGGER trg_warehouse_lines_guard
FOR INSERT OR UPDATE OR DELETE ON warehouse_receipt_lines
DISABLE
COMPOUND TRIGGER
    v_audit_id audit_log.audit_id%TYPE;
    v_rows NUMBER := 0;

    BEFORE STATEMENT IS
    BEGIN
        v_audit_id := pkg_bottle_guard.fn_check_write(
            'WAREHOUSE_RECEIPT_LINES',
            CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END
        );
    END BEFORE STATEMENT;

    AFTER EACH ROW IS
    BEGIN
        v_rows := v_rows + 1;
    END AFTER EACH ROW;

    AFTER STATEMENT IS
    BEGIN
        pkg_bottle_guard.pr_record_rows(v_audit_id, v_rows);
    END AFTER STATEMENT;
END trg_warehouse_lines_guard;
/

DECLARE
    v_valid_triggers PLS_INTEGER;
BEGIN
    SELECT COUNT(*) INTO v_valid_triggers
    FROM user_objects
    WHERE object_type = 'TRIGGER'
      AND status = 'VALID'
      AND object_name IN (
          'TRG_DELIVERIES_GUARD', 'TRG_DELIVERY_LINES_GUARD',
          'TRG_COLLECTIONS_GUARD', 'TRG_COLLECTION_LINES_GUARD',
          'TRG_WAREHOUSE_RECEIPTS_GUARD', 'TRG_WAREHOUSE_LINES_GUARD'
      );

    IF v_valid_triggers <> 6 THEN
        RAISE_APPLICATION_ERROR(-20304, 'Review USER_ERRORS before enabling the triggers.');
    END IF;
END;
/

ALTER TRIGGER trg_deliveries_guard ENABLE;
ALTER TRIGGER trg_delivery_lines_guard ENABLE;
ALTER TRIGGER trg_collections_guard ENABLE;
ALTER TRIGGER trg_collection_lines_guard ENABLE;
ALTER TRIGGER trg_warehouse_receipts_guard ENABLE;
ALTER TRIGGER trg_warehouse_lines_guard ENABLE;

SELECT CAST(SYS_CONTEXT('USERENV', 'CON_NAME') AS VARCHAR2(30)) AS pdb_name,
       trigger_name, table_name, status
FROM user_triggers
WHERE trigger_name IN (
    'TRG_DELIVERIES_GUARD', 'TRG_DELIVERY_LINES_GUARD',
    'TRG_COLLECTIONS_GUARD', 'TRG_COLLECTION_LINES_GUARD',
    'TRG_WAREHOUSE_RECEIPTS_GUARD', 'TRG_WAREHOUSE_LINES_GUARD'
)
ORDER BY table_name;