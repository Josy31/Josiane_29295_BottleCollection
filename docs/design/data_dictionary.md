# Phase II Data Dictionary

This draft documents the seven tables in [the current ERD](erd.png). The [normalization notes](normalization.md) map the Excel columns to the design. The workbook supplies reference records. The application will capture collections and warehouse receipts.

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

A retailer can have zero or many collections. Each collection belongs to one retailer.

## WAREHOUSE_RECEIPTS

One row identifies the warehouse receipt for a collection that arrives in one batch.

| Column | Meaning | Key or reference | Required | Unique |
| --- | --- | --- | --- | --- |
| `receipt_id` | Identifier of the warehouse receipt | PK | Yes | Yes |
| `collection_id` | Collection that the warehouse received | FK to `COLLECTIONS.collection_id` | Yes | Yes |

Each receipt refers to exactly one collection. A collection can have zero receipts while it is in transit and one once the warehouse records it.

## Pending Design

Add bottle types and the detail rows that record quantities by type at collection and warehouse receipt. Update this dictionary and the ERD together when those tables are defined.
