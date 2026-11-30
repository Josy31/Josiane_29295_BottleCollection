# Phase II Data Dictionary

This dictionary documents the tables in the [Phase II ERD](erd.png). The [normalization notes](normalization.md) map source columns to the design. R3PACK supplies reference records. The application captures deliveries, empty-bottle collections, and warehouse receipts.

**Required** means a value is needed whenever the row exists. **Unique** refers to the value in that column by itself. For `PRODUCT_COMPONENT`, uniqueness applies to the two columns together. All imported reference fields below are planned as required because the source rows contain values for them.

## RETAILERS

One row identifies one retailer from the workbook.

| Column | Meaning | Key or reference | Required | Unique |
| --- | --- | --- | --- | --- |
| `retailer_code` | Retailer identifier from `Store.S` | PK | Yes | Yes |

## PACKAGING

One row describes one reusable packaging category from the workbook.

| Column | Meaning | Key or reference | Required | Unique |
| --- | --- | --- | --- | --- |
| `packaging_code` | Packaging category code from `Packaging.M` | PK | Yes | Yes |
| `scrap_rate` | Modelled fraction of packaging scrapped during washing | — | Yes | No |
| `pallet_weight_kg` | Weight of one pallet of reusable packaging, in kilograms | — | Yes | No |

## PRODUCT

One row describes one packaged product from the workbook.

| Column | Meaning | Key or reference | Required | Unique |
| --- | --- | --- | --- | --- |
| `product_code` | Product identifier from `Product.A` | PK | Yes | Yes |
| `packaging_code` | Product's main reusable packaging category | FK to `PACKAGING.packaging_code` | Yes | No |
| `item_volume_m3` | Volume of one packaged item, in cubic metres | — | Yes | No |
| `item_weight_kg` | Weight of one packaged item, in kilograms | — | Yes | No |
| `is_refrigerated` | True when the product requires refrigeration | — | Yes | No |
| `pallet_weight_kg` | Weight of one pallet of this packaged product, in kilograms | — | Yes | No |

## COMPONENT

One row identifies one component and its return-rate assumptions.

| Column | Meaning | Key or reference | Required | Unique |
| --- | --- | --- | --- | --- |
| `component_code` | Component code from `Component.M` | PK | Yes | Yes |
| `store_return_rate` | Modelled fraction returned at store collection points | — | Yes | No |
| `district_return_rate` | Modelled fraction returned at residential district collection points | — | Yes | No |

The modelled non-return rate is derived as `1 - store_return_rate - district_return_rate`.

## PRODUCT_COMPONENT

One row links one product to one component. The composite primary key is `(product_code, component_code)`.

| Column | Meaning | Key or reference | Required | Unique |
| --- | --- | --- | --- | --- |
| `product_code` | Product that uses the component | Part of PK. FK to `PRODUCT.product_code` | Yes | No |
| `component_code` | Component used for the product | Part of PK. FK to `COMPONENT.component_code` | Yes | No |
| `component_weight_kg_per_item` | Weight of this component used per packaged item, in kilograms | — | Yes | No |

## COLLECTIONS

One row identifies one collection recorded for a retailer.

| Column | Meaning | Key or reference | Required | Unique |
| --- | --- | --- | --- | --- |
| `collection_id` | Identifier of the collection record | PK | Yes | Yes |
| `retailer_code` | Retailer where the bottles were collected | FK to `RETAILERS.retailer_code` | Yes | No |
| `collected_at` | Date and time of collection at the retailer | — | Yes | No |

A retailer can have zero or many collections. Each collection belongs to one retailer.

## WAREHOUSE_RECEIPTS

One row identifies the warehouse receipt for a collection that arrives in one batch.

| Column | Meaning | Key or reference | Required | Unique |
| --- | --- | --- | --- | --- |
| `receipt_id` | Identifier of the warehouse receipt | PK | Yes | Yes |
| `collection_id` | Collection that the warehouse received | FK to `COLLECTIONS.collection_id` | Yes | Yes |
| `received_at` | Date and time the warehouse received the collection | — | Yes | No |

Each receipt refers to exactly one collection. A collection can have zero receipts while it is in transit and one once the warehouse records it.

## DELIVERIES

One row identifies one beverage bottle delivery to a retailer.

| Column | Meaning | Key or reference | Required | Unique |
| --- | --- | --- | --- | --- |
| `delivery_id` | Identifier of the delivery | PK | Yes | Yes |
| `retailer_code` | Retailer receiving the delivery | FK to `RETAILERS.retailer_code` | Yes | No |
| `delivered_at` | Date and time of delivery | — | Yes | No |

## BOTTLE_TYPES

One row identifies a bottle type used by the distributor. Bottle types use operational codes. A category from the R3PACK workbook can be linked when an appropriate match is known.

| Column | Meaning | Key or reference | Required | Unique |
| --- | --- | --- | --- | --- |
| `bottle_type_code` | Identifier of the bottle type | PK | Yes | Yes |
| `bottle_type_name` | Name used to identify the type on collection and delivery forms | — | Yes | No |
| `packaging_code` | Related reference category, when a match is available | FK to `PACKAGING.packaging_code` | No | No |

## DELIVERY_LINES

One row gives the number of bottles of one type in one delivery. The composite primary key is `(delivery_id, bottle_type_code)`.

| Column | Meaning | Key or reference | Required | Unique |
| --- | --- | --- | --- | --- |
| `delivery_id` | Delivery containing these bottles | Part of PK. FK to `DELIVERIES.delivery_id` | Yes | No |
| `bottle_type_code` | Type of bottle delivered | Part of PK. FK to `BOTTLE_TYPES.bottle_type_code` | Yes | No |
| `delivered_qty` | Number of bottles of this type delivered | — | Yes | No |

## COLLECTION_LINES

One row gives the number of empty bottles of one type accepted at the retailer during one collection. The composite primary key is `(collection_id, bottle_type_code)`.

| Column | Meaning | Key or reference | Required | Unique |
| --- | --- | --- | --- | --- |
| `collection_id` | Collection containing these bottles | Part of PK. FK to `COLLECTIONS.collection_id` | Yes | No |
| `bottle_type_code` | Type of empty bottle collected | Part of PK. FK to `BOTTLE_TYPES.bottle_type_code` | Yes | No |
| `collected_qty` | Number of empty bottles of this type accepted at the retailer | — | Yes | No |

## WAREHOUSE_RECEIPT_LINES

One row records what the warehouse counted for one bottle type in one receipt. The composite primary key is `(receipt_id, bottle_type_code)`.

| Column | Meaning | Key or reference | Required | Unique |
| --- | --- | --- | --- | --- |
| `receipt_id` | Receipt for the collection that reached the warehouse | Part of PK. FK to `WAREHOUSE_RECEIPTS.receipt_id` | Yes | No |
| `bottle_type_code` | Type of bottle counted or expected | Part of PK. FK to `BOTTLE_TYPES.bottle_type_code` | Yes | No |
| `received_qty` | Total bottles physically counted, including damaged bottles | — | Yes | No |
| `damaged_qty` | Bottles in the received count found damaged | — | Yes | No |

## Quantity and Reconciliation Rules

- Record bottle quantities as whole counts. Each delivery or collection line records a positive count. A warehouse line may record zero when an expected type is missing.
- For each warehouse line, `0 ≤ damaged_qty ≤ received_qty`. The count received in good condition is `received_qty - damaged_qty`.
- A collection can have zero or one warehouse receipt. Its receipt can have multiple lines, with a maximum of one line per bottle type.
- Compare collection and receipt quantities for the same collection and bottle type. The difference `collected_qty - received_qty` shows physical shortages or overages. Report damaged bottles alongside the difference.
- For retailer bottle balances, deliveries and returns can be grouped by retailer and bottle type. Confirm whether damaged bottles count as credited returns before defining the final credit rule.
- Transaction records entered for testing must be labeled as simulated in the test data. The R3PACK reference workbook supplies store, product, packaging, and component data.
