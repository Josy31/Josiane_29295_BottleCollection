Phase II: Database Normalization

 UNF: Unnormalized Form

The example below combines three real products from the `Product` sheet with their linked components from `ProductPackaging`. The product code in column `A` connects the two sheets. This is a working representation for explaining normalization. The original workbook remains unchanged.

| Product code (`A`) | Product category (`MP`) | Components and source quantities (`M`, `Component weight (kg per item)`) | Excel source rows |
| --- | --- | --- | --- |
| `3248340054070` | `LIQUID PRODUCTS` | (`LIQUID PRODUCTS`, 0.033), (`MILK_COMPONENT`, 6.3) | `Product` 5; `ProductPackaging` 67, 83 |
| `3256225426775` | `LIQUID PRODUCTS` | (`JUICES_COMPONENT`, 1.09), (`LIQUID PRODUCTS`, 0.033) | `Product` 17; `ProductPackaging` 59, 69 |
| `3256550086286` | `LIQUID PRODUCTS` | (`JUICES_COMPONENT`, 0.075), (`LIQUID PRODUCTS`, 0.033) | `Product` 21; `ProductPackaging` 60, 70 |

Category labels are shown without trailing spaces for readability.

Repeating group: Each product row contains a list of component–quantity pairs. In 1NF, each pair will have its own row.

 1NF — First Normal Form

Split the list of components so that each row contains one product code,
one product category, one component code, and one quantity. The four
rows below show both component links for two of the products from the
UNF example.

| Product code (`A`) | Product category (`MP`) | Component code (`M`) | Quantity (`Component weight (kg per item)`) |
| --- | --- | --- | ---: |
| `3248340054070` | `LIQUID PRODUCTS` | `LIQUID PRODUCTS` | 0.033 |
| `3248340054070` | `LIQUID PRODUCTS` | `MILK_COMPONENT` | 6.3 |
| `3256225426775` | `LIQUID PRODUCTS` | `JUICES_COMPONENT` | 1.09 |
| `3256225426775` | `LIQUID PRODUCTS` | `LIQUID PRODUCTS` | 0.033 |

Repeating group removed: The component–quantity list was split into
individual rows, with one value per cell.

Composite key: (`A`, `M`). A product can have several components,
and a component can appear in several products. The two codes together
identify one product–component link.

2NF : Second Normal Form

In 1NF, the key was the combination of product code (`A`) and component
code (`M`). The product category (`MP`) depends only on the product code.
Move it into `PRODUCT`, where the product code is the entire key.

 PRODUCT

Primary key: `A`

| Product code (`A`) | Product category (`MP`) |
| --- | --- |
| `3248340054070` | `LIQUID PRODUCTS` |
| `3256225426775` | `LIQUID PRODUCTS` |

 PRODUCT_COMPONENT

Primary key:** (`A`, `M`)  
Foreign key:** `A` references `PRODUCT.A`.

| Product code (`A`) | Component code (`M`) | Quantity (`Component weight (kg per item)`) |
| --- | --- | ---: |
| `3248340054070` | `MILK_COMPONENT` | 6.3 |
| `3256225426775` | `JUICES_COMPONENT` | 1.09 |
| `3256225426775` | `LIQUID PRODUCTS` | 0.033 |

Partial dependency removed: `A` determines `MP`, so the product
category moves to `PRODUCT`. The quantity depends on the product and
component together, so it stays in `PRODUCT_COMPONENT`.

 3NF — Third Normal Form

The `Product` sheet gives each product a main packaging category (`MP`).
The `Packaging` sheet gives each category its scrap rate and pallet
capacity. If those values were copied into `PRODUCT`, the dependency
would be `A → MP → (ScrapRate, satMP)`.

Transitive dependency removed: Store the scrap rate and pallet weight (kg per pallet)
in `PACKAGING`, where they depend directly on the category code. In
`PRODUCT`, keep `MP` as a foreign key to that category. The source workbook
already keeps these details in separate sheets.

 PRODUCT

Primary key: `A`  
Foreign key: `MP` references `PACKAGING.M`.

| Product code (`A`) | Main packaging category (`MP`) |
| --- | --- |
| `3256225426775` | `LIQUID PRODUCTS` |

 PACKAGING

Primary key: `M`

| Category code (`M`) | Scrap rate (`ScrapRate`) | pallet weight (kg per pallet) (`satMP`) |
| --- | ---: | ---: |
| `LIQUID PRODUCTS` | 0.05 | 24.024 |

 PRODUCT_COMPONENT

Primary key: (`A`, `M`)  
Foreign keys: `A` references `PRODUCT.A` and `M` references `COMPONENT.M`.

| Product code (`A`) | Component code (`M`) | Quantity (`Component weight (kg per item)`) |
| --- | --- | ---: |
| `3256225426775` | `JUICES_COMPONENT` | 1.09 |
| `3256225426775` | `LIQUID PRODUCTS` | 0.033 |

 COMPONENT

Primary key: `M`

| Component code (`M`) | Assumed store return rate (`percs_m`) | Assumed district return rate (`percdd_m`) |
| --- | ---: | ---: |
| `JUICES_COMPONENT` | 0.60 | 0.08 |

The non-return rate can be calculated as `1 - percs_m - percdd_m`.
For this sample component, the result is `0.32`, which matches `percnot_m`
in the raw workbook. The raw workbook retains all three values.

 Raw-to-Table Field Mapping

Apply these conversions during Phase IV data loading.

| Workbook field | Target column or decision | Conversion or reason |
| --- | --- | --- |
| `Store.S` | `RETAILERS.retailer_code` | Keep as text. |
| `Store.fco_s`, `Store.sc_s` | Exclude | Store model parameters outside the collection and reconciliation scope. |
| `Product.A` | `PRODUCT.product_code` | Keep as text, even though it contains only digits. |
| `Product.vol_a` | `PRODUCT.item_volume_m3` | Keep the decimal value in cubic metres. |
| `Product.wkg_a` | `PRODUCT.item_weight_kg` | Keep the decimal value in kilograms. |
| `Product.ref_a` | `PRODUCT.is_refrigerated` | Preserve the true or false value. |
| `Product.satA` | `PRODUCT.pallet_weight_kg` | Keep the numeric value in kg per pallet. |
| `Product.MP` | `PRODUCT.packaging_code` | Trim outer spaces. Match to `PACKAGING.packaging_code`. |
| `ProductPackaging.A` | `PRODUCT_COMPONENT.product_code` | Keep as text. Match to `PRODUCT.product_code`. |
| `ProductPackaging.M` | `PRODUCT_COMPONENT.component_code` | Trim outer spaces. Match to `COMPONENT.component_code`. |
| `ProductPackaging.qm_b` | `PRODUCT_COMPONENT.component_weight_kg_per_item` | Preserve decimal precision. |
| `Packaging.M` | `PACKAGING.packaging_code` | Trim outer spaces. |
| `Packaging.ScrapRate` | `PACKAGING.scrap_rate` | Keep as a fraction. For example, `0.05` means 5%. |
| `Packaging.satMP` | `PACKAGING.pallet_weight_kg` | Preserve the decimal value in kg per pallet. |
| `Component.M` | `COMPONENT.component_code` | Trim outer spaces. |
| `Component.percs_m` | `COMPONENT.store_return_rate` | Keep as a fraction. This is a model assumption. |
| `Component.percdd_m` | `COMPONENT.district_return_rate` | Keep as a fraction. This is a model assumption. |
| `Component.percnot_m` | Derive when needed | Calculate `1 - store_return_rate - district_return_rate`. |

 Fields Excluded from the Logical Design

| Worksheet | Fields excluded | Reason |
| --- | --- | --- |
| `DwellerDistrict` | `DD` | Residential districts are outside the retailer collection workflow. |
| `DistributionCenter` | `D`, `fc_d`, `isref_d`, `osref_d`, `isnonref_d`, `osnonref_d` | Facility codes, costs, and capacities do not provide warehouse receipt transactions. |
| `FoodPackager` | `F`, `fc_f`, `is_f`, `osref_f`, `osnonref_f` | Food-packaging facility planning is outside the project scope. |
| `PackagingProducer` | `P`, `fc_p` | Producer setup is outside the project scope. |
| `RVM` | `RVM`, `fco_rvm`, `c_rvm`, `COMPATIBILITA` | The modeled collection process uses a collector at the retailer. |
| `Transport` | `T`, `dc_t`, `eCO2eqFix_t`, `eCO2eqVar_t`, `cap_t` | Vehicle costs, emissions, and capacities are outside the reconciliation scope. |
| `WasherPackaging` | `W`, `fc_w`, `is_w`, `os_w` | The process ends at warehouse reconciliation, before washing. |
| `Distances` | `NodeFrom`, `NodeTo`, `Distances` | Route distances are used for network planning. Reconciliation compares bottle counts. |
