# Phase V PL/SQL test results

Akimanizanye Kayondo Josiane | Student ID 29295 | Group B

Beverage Distribution Empty Bottle Collection and Reconciliation System

**Oracle PDB** `B_29295_JOSIANE_BOTTLE_DB`  
**Test script** `phase_v_plsql_tests.sql`  
**Result** 31 passed, 0 failed

| Test ID | Scenario | Expected | Actual | Result |
| --- | --- | --- | --- | --- |
| Q01 | Valid whole count | `1` | `1` | PASS |
| Q02 | Zero at receipt boundary | `1` | `1` | PASS |
| Q03 | Fractional count | `0` | `0` | PASS |
| Q04 | Invalid minimum | `-20101` | `-20101` | PASS |
| L01 | Known bottle type | `Simulated test bottle A` | `Simulated test bottle A` | PASS |
| L02 | Blank bottle code | `-20102` | `-20102` | PASS |
| D01 | Delivery recorded | `50` | `50` | PASS |
| D02 | Minimum quantity added to the same delivery | `1` | `1` | PASS |
| D03 | Duplicate delivery line | `-20113` | `-20113` | PASS |
| C01 | Number of lines on original pickup | `2` | `2` | PASS |
| C02 | Minimum pickup quantity | `1` | `1` | PASS |
| S01 | Shortage while receipt pending | `<NULL>` | `<NULL>` | PASS |
| R01 | Invalid second receipt line | `-20133` | `-20133` | PASS |
| R02 | Receipt headers before and after failure | `0` | `0` | PASS |
| R03 | Receipt lines before and after failure | `0` | `0` | PASS |
| R04 | Two warehouse lines saved | `2` | `2` | PASS |
| R05 | Zero count for missing bottle type | `0` | `0` | PASS |
| R06 | Second receipt rejected | `-20131` | `-20131` | PASS |
| C03 | Pickup closed after receipt | `-20123` | `-20123` | PASS |
| S02 | Confirmed shortage | `1` | `1` | PASS |
| S03 | Fully received pickup | `0` | `0` | PASS |
| S04 | Bottle type absent from pickup | `-20104` | `-20104` | PASS |
| B01 | Signed balance for bottle type A | `29` | `29` | PASS |
| B02 | Signed balance for bottle type B | `-1` | `-1` | PASS |
| B03 | Known retailer without transactions | `0` | `0` | PASS |
| B04 | Unknown retailer balance | `-20103` | `-20103` | PASS |
| P01 | Bulk result with batch size one | `2` | `2` | PASS |
| P02 | First bulk balance | `29` | `29` | PASS |
| P03 | Second bulk balance | `-1` | `-1` | PASS |
| P04 | Known retailer with empty bulk report | `0` | `0` | PASS |
| P05 | Invalid batch size | `-20140` | `-20140` | PASS |

## Transaction evidence

R01 submitted a two-line receipt. The first line had valid counts. The second reported one damaged bottle against a received count of zero, so the procedure raised `-20133`. In R02 and R03, the receipt-header and receipt-line counts both stayed at zero. R04 then saved a corrected receipt with two lines. The script ended by confirming that the simulated rows were rolled back.

## Analytics evidence

The separate analytics run confirmed that the latest pickup for both simulated retailers was at 11:00. The second pickup changed by −15 bottles for retailer A and −12 for retailer B. Their final running balances were 5 and 2, respectively. For confirmed warehouse shortages, retailer B ranked first with 4 missing bottles and retailer A ranked second with 1. SQL Developer confirmed the rollback of that run.

## Suggested evidence filenames

- `phase_v_plsql_tests.png` for the test results, including the PDB name and rollback checks.
- `phase_v_analytics_results.png` for the four analytics reports.
