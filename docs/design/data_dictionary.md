# Phase IV Data Dictionary

Physical design draft for Oracle Database 21c XE. Use this draft to update the crow’s-foot diagram and prepare the DDL. Table and column names follow the Phase II design.

All operational quantities use whole bottle counts. The import converts the workbook’s refrigeration flags to `Y` and `N`. Reference codes are stored as text. The credit policy for damaged returns can be applied in reconciliation logic once confirmed.

## RETAILERS

`retailer_code` is the source’s natural key. The retailer row stores the source identifier once for all of its transactions.

| Column | Oracle data type | Null? | Constraint | Why / description |
| --- | --- | --- | --- | --- |
| `retailer_code` | `VARCHAR2(20 CHAR)` | No | PK | Retailer identifier from `Store.S`. Source store identifiers are five characters. Text preserves the code format and leaves room for future retailer codes. |

## PACKAGING

`packaging_code` is the natural category key. The scrap rate and pallet weight depend on that category and are stored here once.

| Column | Oracle data type | Null? | Constraint | Why / description |
| --- | --- | --- | --- | --- |
| `packaging_code` | `VARCHAR2(60 CHAR)` | No | PK | Packaging category code from `Packaging.M`. The longest trimmed source code is 42 characters. |
| `scrap_rate` | `NUMBER(6,5)` | No | CK `0 <= scrap_rate AND scrap_rate <= 1` | Modelled fraction of packaging scrapped during washing. A fraction represents a percentage consistently. |
| `pallet_weight_kg` | `NUMBER(20,15)` | No | CK `pallet_weight_kg > 0` | Weight of one pallet of reusable packaging, in kilograms. Allows five integer digits and preserves the source precision of up to 15 decimal places. |

## PRODUCT

`product_code` is the natural product identifier. Each product attribute describes that item. The reusable packaging parameters stay in `PACKAGING`.

| Column | Oracle data type | Null? | Constraint | Why / description |
| --- | --- | --- | --- | --- |
| `product_code` | `VARCHAR2(13 CHAR)` | No | PK, CK 13 digits | Product identifier from `Product.A`. Every source product code has 13 digits. Text can preserve leading zeroes. |
| `packaging_code` | `VARCHAR2(60 CHAR)` | No | FK to `PACKAGING.packaging_code` | Product's main reusable packaging category. Matches the parent code type and stores the category link. |
| `item_volume_m3` | `NUMBER(13,9)` | No | CK `item_volume_m3 > 0` | Volume of one packaged item, in cubic metres. Preserves the smallest decimal increments observed in the workbook. |
| `item_weight_kg` | `NUMBER(12,3)` | No | CK `item_weight_kg > 0` | Weight of one packaged item, in kilograms. Preserves up to three source decimal places. |
| `is_refrigerated` | `CHAR(1 CHAR)` | No | CK `is_refrigerated IN ('Y', 'N')` | True when the product requires refrigeration. Convert Excel TRUE to Y and FALSE to N for Oracle 21c. |
| `pallet_weight_kg` | `NUMBER(12,3)` | No | CK `pallet_weight_kg > 0` | Weight of one pallet of this packaged product, in kilograms. Stores packaged-product pallet weight with room for fractional kilograms. |

## COMPONENT

`component_code` is the natural component key. Both model rates depend on that identifier. The non-return rate is derived from the two recorded fractions.

| Column | Oracle data type | Null? | Constraint | Why / description |
| --- | --- | --- | --- | --- |
| `component_code` | `VARCHAR2(60 CHAR)` | No | PK | Component code from `Component.M`. The longest trimmed component code is 42 characters. |
| `store_return_rate` | `NUMBER(6,5)` | No | CK range 0 to 1. Shared CK on the sum | Modelled fraction returned at store collection points. Stores the fraction attributed to store returns. |
| `district_return_rate` | `NUMBER(6,5)` | No | CK range 0 to 1. Shared CK on the sum | Modelled fraction returned at residential district collection points. Stores the district fraction. The two rates together must be at most 1. |

## PRODUCT_COMPONENT

The pair `(product_code, component_code)` uniquely identifies the association. The component weight depends on both parts of that key.

| Column | Oracle data type | Null? | Constraint | Why / description |
| --- | --- | --- | --- | --- |
| `product_code` | `VARCHAR2(13 CHAR)` | No | Part of PK, FK to `PRODUCT.product_code` | Product that uses the component. Matches the product identifier. |
| `component_code` | `VARCHAR2(60 CHAR)` | No | Part of PK, FK to `COMPONENT.component_code` | Component used for the product. Matches the component identifier. |
| `component_weight_kg_per_item` | `NUMBER(12,3)` | No | CK `component_weight_kg_per_item > 0` | Weight of this component used per packaged item, in kilograms. Preserves the source’s three decimal places. This weight represents one product–component pair. |

## COLLECTIONS

A generated `collection_id` distinguishes collection events. The retailer and timestamp describe the event. Bottle-type counts live in `COLLECTION_LINES`.

| Column | Oracle data type | Null? | Constraint | Why / description |
| --- | --- | --- | --- | --- |
| `collection_id` | `NUMBER(12,0)` | No | PK, generated identity | Identifier of the collection record. Gives each recorded collection a stable identifier. |
| `retailer_code` | `VARCHAR2(20 CHAR)` | No | FK to `RETAILERS.retailer_code` | Retailer where the bottles were collected. Links each collection to its retailer. |
| `collected_at` | `TIMESTAMP(0)` | No | — | Date and time of collection at the retailer. Records the collection date and time to the second. |

## WAREHOUSE_RECEIPTS

A generated `receipt_id` identifies the warehouse record. A unique `collection_id` enforces the confirmed single-batch rule. Each receipt’s quantities are recorded in its detail table.

| Column | Oracle data type | Null? | Constraint | Why / description |
| --- | --- | --- | --- | --- |
| `receipt_id` | `NUMBER(12,0)` | No | PK, generated identity | Identifier of the warehouse receipt. Gives each receipt a stable identifier. |
| `collection_id` | `NUMBER(12,0)` | No | UQ, FK to `COLLECTIONS.collection_id` | Collection that the warehouse received. The unique key permits at most one warehouse receipt per collection. |
| `received_at` | `TIMESTAMP(0)` | No | — | Date and time the warehouse received the collection. Records the warehouse arrival date and time to the second. |

## DELIVERIES

A generated `delivery_id` distinguishes deliveries, including multiple deliveries on the same day. Each delivery's bottle-type counts depend on its detail key.

| Column | Oracle data type | Null? | Constraint | Why / description |
| --- | --- | --- | --- | --- |
| `delivery_id` | `NUMBER(12,0)` | No | PK, generated identity | Identifier of the delivery. Gives each delivery a stable identifier. |
| `retailer_code` | `VARCHAR2(20 CHAR)` | No | FK to `RETAILERS.retailer_code` | Retailer receiving the delivery. Identifies the destination retailer. |
| `delivered_at` | `TIMESTAMP(0)` | No | — | Date and time of delivery. Records the delivery date and time to the second. |

## BOTTLE_TYPES

The operational `bottle_type_code` is a natural key. Names and optional reference classifications describe that type.

| Column | Oracle data type | Null? | Constraint | Why / description |
| --- | --- | --- | --- | --- |
| `bottle_type_code` | `VARCHAR2(30 CHAR)` | No | PK | Identifier of the bottle type. Supports operational bottle codes up to 30 characters. |
| `bottle_type_name` | `VARCHAR2(100 CHAR)` | No | — | Name used to identify the type on collection and delivery forms. Provides a readable label for forms and reports. |
| `packaging_code` | `VARCHAR2(60 CHAR)` | Yes | FK to `PACKAGING.packaging_code` | Related reference category, when a match is available. An optional connection to a source category when a match is known. |

## DELIVERY_LINES

The pair `(delivery_id, bottle_type_code)` permits one line for each type in a delivery. Its count depends on the complete pair.

| Column | Oracle data type | Null? | Constraint | Why / description |
| --- | --- | --- | --- | --- |
| `delivery_id` | `NUMBER(12,0)` | No | Part of PK, FK to `DELIVERIES.delivery_id` | Delivery containing these bottles. Identifies the delivery header. |
| `bottle_type_code` | `VARCHAR2(30 CHAR)` | No | Part of PK, FK to `BOTTLE_TYPES.bottle_type_code` | Type of bottle delivered. Identifies the bottle type on the line. |
| `delivered_qty` | `NUMBER` | No | CK `delivered_qty > 0 AND delivered_qty = TRUNC(delivered_qty)` | Number of bottles of this type delivered. Requires a positive whole count before applying any rounding. |

## COLLECTION_LINES

The pair `(collection_id, bottle_type_code)` permits one line for each type in a collection. Its count depends on the complete pair.

| Column | Oracle data type | Null? | Constraint | Why / description |
| --- | --- | --- | --- | --- |
| `collection_id` | `NUMBER(12,0)` | No | Part of PK, FK to `COLLECTIONS.collection_id` | Collection containing these bottles. Identifies the collection header. |
| `bottle_type_code` | `VARCHAR2(30 CHAR)` | No | Part of PK, FK to `BOTTLE_TYPES.bottle_type_code` | Type of empty bottle collected. Identifies the type counted at the retailer. |
| `collected_qty` | `NUMBER` | No | CK `collected_qty > 0 AND collected_qty = TRUNC(collected_qty)` | Number of empty bottles of this type accepted at the retailer. Requires a positive whole count. |

## WAREHOUSE_RECEIPT_LINES

The pair `(receipt_id, bottle_type_code)` permits one line for each type in the receipt. Both counts describe this pair. Good-condition quantity is calculated from the two counts.

| Column | Oracle data type | Null? | Constraint | Why / description |
| --- | --- | --- | --- | --- |
| `receipt_id` | `NUMBER(12,0)` | No | Part of PK, FK to `WAREHOUSE_RECEIPTS.receipt_id` | Receipt for the collection that reached the warehouse. Identifies the warehouse receipt header. |
| `bottle_type_code` | `VARCHAR2(30 CHAR)` | No | Part of PK, FK to `BOTTLE_TYPES.bottle_type_code` | Type of bottle counted or expected. Identifies the bottle type counted or expected. |
| `received_qty` | `NUMBER` | No | CK `received_qty >= 0 AND received_qty = TRUNC(received_qty)` | Total bottles physically counted, including damaged bottles. A zero count records that the expected type was missing. |
| `damaged_qty` | `NUMBER` | No | DEFAULT `0`. CK whole number from 0 through `received_qty` | Bottles in the received count found damaged. Records damage within the physical receipt count so damaged bottles can be reported separately. |

## Referential actions

| Rule | Oracle support | Effect on child rows | When to use it |
| --- | --- | --- | --- |
| ON DELETE CASCADE | Supported | Deleting the parent deletes all matching child rows. | For dependent reference associations with no independent meaning. |
| ON DELETE SET NULL | Supported with nullable foreign keys | Deleting the parent clears matching foreign key values. | For optional links where the child record is still meaningful. |
| NO ACTION / RESTRICT | Oracle applies NO ACTION by default | Oracle rejects a parent delete when child rows still reference it. | To preserve operational history or a required reference. |
| ON UPDATE CASCADE | Unsupported in Oracle | Oracle does not propagate parent key changes to child rows. | Keep keys stable and apply reviewed data corrections in a transaction. |

### Project decisions

| Foreign key | Child table and column | Parent table | Delete rule | Why |
| --- | --- | --- | --- | --- |
| `fk_product_packaging` | `PRODUCT.packaging_code` | `PACKAGING` | NO ACTION | The category is required for each product. |
| `fk_product_component_product` | `PRODUCT_COMPONENT.product_code` | `PRODUCT` | ON DELETE CASCADE | The association has no business meaning if its reference product is deleted. |
| `fk_product_component_component` | `PRODUCT_COMPONENT.component_code` | `COMPONENT` | NO ACTION | Keep components referenced by product definitions. |
| `fk_bottle_types_packaging` | `BOTTLE_TYPES.packaging_code` | `PACKAGING` | ON DELETE SET NULL | Bottle types and their history remain usable when an optional classification is removed. |
| `fk_deliveries_retailers` | `DELIVERIES.retailer_code` | `RETAILERS` | NO ACTION | Preserve delivery history for the retailer. |
| `fk_collections_retailers` | `COLLECTIONS.retailer_code` | `RETAILERS` | NO ACTION | Preserve collection history for the retailer. |
| `fk_warehouse_receipts_collections` | `WAREHOUSE_RECEIPTS.collection_id` | `COLLECTIONS` | NO ACTION | Keep the collection that supports the recorded receipt. |
| `fk_delivery_lines_deliveries` | `DELIVERY_LINES.delivery_id` | `DELIVERIES` | NO ACTION | A recorded delivery with detail requires an explicit correction workflow. |
| `fk_delivery_lines_bottle_types` | `DELIVERY_LINES.bottle_type_code` | `BOTTLE_TYPES` | NO ACTION | Preserve the bottle type on delivery records. |
| `fk_collection_lines_collections` | `COLLECTION_LINES.collection_id` | `COLLECTIONS` | NO ACTION | Protect the retailer’s recorded bottle counts. |
| `fk_collection_lines_bottle_types` | `COLLECTION_LINES.bottle_type_code` | `BOTTLE_TYPES` | NO ACTION | Preserve the bottle type on collection records. |
| `fk_receipt_lines_receipts` | `WAREHOUSE_RECEIPT_LINES.receipt_id` | `WAREHOUSE_RECEIPTS` | NO ACTION | Protect the warehouse counts used in reconciliation. |
| `fk_receipt_lines_bottle_types` | `WAREHOUSE_RECEIPT_LINES.bottle_type_code` | `BOTTLE_TYPES` | NO ACTION | Preserve the bottle type on warehouse receipts. |

Keep identity keys and operational codes stable after creation. Changing a display name does not require changing its key.
For a confirmed code correction, first create the correct parent, move the affected references in a single transaction, and check the resulting counts and constraints.
Remove a superseded parent only after verifying that the intended rows have been migrated.

## References

- [Oracle Database 21c SQL data types](https://docs.oracle.com/en/database/oracle/oracle-database/21/sqlrf/Data-Types.html)
- [Oracle Database 21c referential integrity](https://docs.oracle.com/en/database/oracle/oracle-database/21/cncpt/data-integrity.html)
- [R3PACK D3.4 source workbook](https://zenodo.org/records/21391977)
