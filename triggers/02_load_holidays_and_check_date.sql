
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

MERGE INTO holidays h
USING (
    SELECT DATE '2026-12-25' AS holiday_date, 'Christmas Day' AS holiday_name FROM dual
    UNION ALL SELECT DATE '2026-12-26', 'Boxing Day' FROM dual
    UNION ALL SELECT DATE '2026-12-28', 'Boxing Day (observed)' FROM dual
    UNION ALL SELECT DATE '2027-01-01', 'New Year''s Day' FROM dual
    UNION ALL SELECT DATE '2027-01-02', 'Day after New Year''s Day' FROM dual
    UNION ALL SELECT DATE '2027-01-04', 'Day after New Year''s Day (observed)' FROM dual
) src
ON (h.holiday_date = src.holiday_date)
WHEN NOT MATCHED THEN
    INSERT (holiday_date, holiday_name)
    VALUES (src.holiday_date, src.holiday_name);

COMMIT;

CREATE OR REPLACE FUNCTION fn_policy_date
RETURN DATE IS
BEGIN
    RETURN TRUNC(CAST(SYSTIMESTAMP AT TIME ZONE 'Africa/Kigali' AS DATE));
END fn_policy_date;
/

CREATE OR REPLACE FUNCTION fn_write_block_reason (
    p_check_date IN DATE DEFAULT NULL
) RETURN VARCHAR2 IS
    v_day DATE;
    v_holiday_name holidays.holiday_name%TYPE;
BEGIN
    v_day := TRUNC(COALESCE(p_check_date, fn_policy_date()));

    SELECT holiday_name
    INTO v_holiday_name
    FROM holidays
    WHERE holiday_date = v_day;

    RETURN 'Public holiday: ' || v_holiday_name;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        IF v_day - TRUNC(v_day, 'IW') < 5 THEN
            RETURN 'Weekday restriction (Monday-Friday)';
        END IF;

        RETURN NULL;
END fn_write_block_reason;
/

SELECT CAST(SYS_CONTEXT('USERENV', 'CON_NAME') AS VARCHAR2(30)) AS pdb_name,
       TO_CHAR(fn_policy_date(), 'YYYY-MM-DD') AS kigali_date
FROM dual;

WITH calendar AS (
    SELECT TRUNC(fn_policy_date(), 'MM') AS month_start FROM dual
)
SELECT TO_CHAR(h.holiday_date, 'YYYY-MM-DD') AS upcoming_holiday, h.holiday_name
FROM holidays h
CROSS JOIN calendar c
WHERE h.holiday_date >= c.month_start + INTERVAL '1' MONTH
  AND h.holiday_date <  c.month_start + INTERVAL '2' MONTH
ORDER BY h.holiday_date;

WITH test_dates AS (
    SELECT DATE '2026-12-06' AS test_date FROM dual
    UNION ALL SELECT DATE '2026-12-07' FROM dual
    UNION ALL SELECT DATE '2027-01-02' FROM dual
)
SELECT TO_CHAR(test_date, 'YYYY-MM-DD') AS test_date,
       COALESCE(fn_write_block_reason(test_date), 'ALLOWED') AS decision
FROM test_dates
ORDER BY test_date;