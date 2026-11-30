Phase II: Database Normalization

 UNF: Unnormalized Form

The example below combines three real products from the `Product` sheet with their linked components from `ProductPackaging`. The product code in column `A` connects the two sheets. This is a working representation for explaining normalization. The original workbook remains unchanged.

| Product code (`A`) | Product category (`MP`) | Components and source quantities (`M`, `qm_b`) | Excel source rows |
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

| Product code (`A`) | Product category (`MP`) | Component code (`M`) | Quantity (`qm_b`) |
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

| Product code (`A`) | Component code (`M`) | Quantity (`qm_b`) |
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

Transitive dependency removed: Store the scrap rate and pallet capacity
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

| Category code (`M`) | Scrap rate (`ScrapRate`) | Pallet capacity (`satMP`) |
| --- | ---: | ---: |
| `LIQUID PRODUCTS` | 0.05 | 24.024 |

 PRODUCT_COMPONENT

Primary key: (`A`, `M`)  
Foreign keys: `A` references `PRODUCT.A` and `M` references `COMPONENT.M`.

| Product code (`A`) | Component code (`M`) | Quantity (`qm_b`) |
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
