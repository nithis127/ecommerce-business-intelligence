# Data Quality Assessment Report

## 1. Customers Dataset

**File:** `olist_customers_dataset.csv`

**Dimensions:** 99,441 rows × 5 columns

### Data Quality Findings

| Check | Result |
|---|---|
| Missing values | 0 |
| Exact duplicate rows | 0 |
| Duplicate customer IDs | 0 |
| Unique customer IDs | 99,441 |
| Unique customer identities | 96,096 |
| Unique cities | 4,119 |
| Unique states | 27 |

### Observations
- All columns contain complete data.
- `customer_unique_id` contains repeated values, which represent customers associated with multiple customer records.
- `customer_zip_code_prefix` is stored as an integer.

### Proposed Cleaning Decisions
1. Preserve all customer records.
2. Retain repeated `customer_unique_id` values.
3. Convert `customer_zip_code_prefix` into a five-character string using zero-padding.
4. Do not modify the original raw CSV file.

**Status:** Exploration completed; cleaning pending.

---

## 2. Geolocation Dataset

**File:** `olist_geolocation_dataset.csv`

**Dimensions:** 1,000,163 rows × 5 columns

### Data Quality Findings

| Check | Result |
|---|---:|
| Missing values | 0 |
| Exact duplicate rows | 261,831 |
| Unique ZIP code prefixes | 19,015 |
| Unique city labels | 8,011 |
| Unique states | 27 |
| Rows with coordinates outside broad Brazil screening ranges | 31 |

### Observations
- Multiple geographical records exist for the same ZIP code prefix.
- Multiple coordinates can exist within the same ZIP code prefix.
- City names have inconsistent accent representations, such as `niteroi` and `niterói`.
- Some latitude and longitude values fall outside the broad screening ranges used for Brazil.
- The coordinate screening ranges are preliminary checks, not definitive geographic validation.

### Proposed Cleaning Decisions
1. Investigate and remove exact duplicate rows in the processed dataset.
2. Preserve multiple coordinates per ZIP code prefix.
3. Standardize city-name Unicode representations in the processed dataset.
4. Investigate the 31 coordinate-anomaly records before deciding whether to exclude them.
5. Preserve the original raw CSV file.

**Status:** Exploration completed; cleaning pending.

---

## 3. Orders Dataset

**File:** `olist_orders_dataset.csv`

**Dimensions:** 99,441 rows × 8 columns

### Data Quality Findings

| Check | Result |
|---|---:|
| Missing `order_approved_at` | 160 |
| Missing `order_delivered_carrier_date` | 1,783 |
| Missing `order_delivered_customer_date` | 2,965 |
| Exact duplicate rows | 0 |
| Duplicate `order_id` values | 0 |
| Unique customer IDs | 99,441 |

### Observations
- All five date-related columns are currently stored as strings.
- The dataset contains eight order statuses.
- Eight orders marked as `delivered` have missing customer delivery timestamps.
- Six orders marked as `canceled` have customer delivery timestamps.
- Missing timestamps vary according to order status.

### Proposed Cleaning Decisions
1. Convert all order timestamp columns to datetime.
2. Preserve missing timestamps rather than filling them with artificial dates.
3. Investigate status and timestamp inconsistencies.
4. Preserve all orders because no duplicate order IDs were identified.
5. Preserve the original raw CSV file.

**Status:** Exploration completed; cleaning pending.
---

## 4. Order Items Dataset

**File:** `olist_order_items_dataset.csv`

**Dimensions:** 112,650 rows × 7 columns

### Data Quality Findings

| Check | Result |
|---|---:|
| Missing values | 0 |
| Exact duplicate rows | 0 |
| Duplicate `(order_id, order_item_id)` combinations | 0 |
| Unique orders | 98,666 |
| Unique products | 32,951 |
| Unique sellers | 3,095 |
| Zero product prices | 0 |
| Zero freight values | 383 |
| Negative prices | 0 |
| Negative freight values | 0 |

### Observations
- An order can contain multiple items. The maximum number of items in a single order is 21.
- `shipping_limit_date` is currently stored as a string.
- Four records across three orders have unusually distant shipping deadlines, approximately 1,052–1,056 days after purchase.
- Some records have zero freight charges.

### Proposed Cleaning Decisions
1. Convert `shipping_limit_date` to datetime.
2. Preserve multiple items belonging to the same order.
3. Investigate and flag the four unusual shipping deadline records.
4. Preserve zero freight values because they may represent free shipping.
5. Preserve all valid product prices and freight values.
6. Preserve the original raw CSV file.

**Status:** Exploration completed; cleaning pending.
---

## 5. Payments Dataset

**File:** `olist_order_payments_dataset.csv`

**Dimensions:** 103,886 rows × 5 columns

### Data Quality Findings

| Check | Result |
|---|---:|
| Missing values | 0 |
| Exact duplicate rows | 0 |
| Duplicate `(order_id, payment_sequential)` combinations | 0 |
| Unique orders | 99,440 |
| Orders with multiple payment records | 2,961 |
| Zero payment values | 9 |
| Negative payment values | 0 |
| Zero payment installments | 2 |
| Undefined payment types | 3 |

### Observations
- Five payment types are present: credit card, boleto, voucher, debit card, and not defined.
- Some orders have multiple payment records.
- Three `not_defined` records have zero payment values.
- Six zero-value payment records use vouchers.
- Two credit-card records have zero installments.
- Payment values are recorded in Brazilian Real (BRL).

### Proposed Cleaning Decisions
1. Preserve multiple payment records belonging to the same order.
2. Preserve zero payment values and investigate their context.
3. Flag the two records with zero installments.
4. Flag the three undefined payment types.
5. Aggregate `payment_value` by `order_id` when calculating order-level payment totals.
6. Preserve the original raw CSV file.

**Status:** Exploration completed; cleaning pending.
---

## 6. Reviews Dataset

**File:** `olist_order_reviews_dataset.csv`

**Dimensions:** 99,224 rows × 7 columns

### Data Quality Findings

| Check | Result |
|---|---:|
| Missing review titles | 87,656 |
| Missing review messages | 58,247 |
| Missing values in other columns | 0 |
| Exact duplicate rows | 0 |
| Duplicate review IDs (additional occurrences) | 814 |
| Unique review IDs | 98,410 |
| Unique orders | 98,673 |
| Orders with multiple reviews | 547 |

### Observations
- Review scores range from 1 to 5.
- Average review score is approximately 4.09.
- Approximately 77.07% of reviews have scores of 4 or 5.
- Review titles and messages contain many missing values.
- Some review IDs are associated with multiple orders, with matching feedback attributes.
- Some orders have multiple review records.

### Proposed Cleaning Decisions
1. Preserve missing review titles and messages; do not replace them with artificial text.
2. Convert review creation and answer timestamps to datetime.
3. Preserve repeated review IDs because the repeated records have matching feedback attributes.
4. Preserve multiple reviews associated with an order until an aggregation rule is defined.
5. Define an appropriate review aggregation method before calculating order-level satisfaction metrics.
6. Preserve the original raw CSV file.

**Status:** Exploration completed; cleaning pending.
---

## 7. Products Dataset

**File:** `olist_products_dataset.csv`

**Dimensions:** 32,951 rows × 9 columns

### Data Quality Findings

| Check | Result |
|---|---:|
| Missing product categories | 610 |
| Missing product name lengths | 610 |
| Missing product description lengths | 610 |
| Missing product photo quantities | 610 |
| Missing physical measurements | 2 per measurement column |
| Rows with at least one missing value | 611 |
| Exact duplicate rows | 0 |
| Duplicate product IDs | 0 |
| Zero product weights | 4 |
| Negative physical measurements | 0 |

### Observations
- Product categories are originally stored in Portuguese.
- The category translation dataset contains 71 Portuguese-to-English mappings.
- Two product categories are not available in the translation mapping: `pc_gamer` and `portateis_cozinha_e_preparadores_de_alimentos`.
- Four products have zero weight.
- Two products have missing physical measurements.
- One product has missing category and descriptive attributes as well as physical measurements.

### Proposed Cleaning Decisions
1. Preserve all product records.
2. Merge English category translations using `product_category_name`.
3. Provide appropriate English labels for the two unmapped categories.
4. Handle missing product categories using an `Unknown` reporting category where appropriate.
5. Preserve missing descriptive attributes.
6. Investigate zero weights and missing physical measurements before deciding how to handle them.
7. Preserve the original raw CSV file.

**Status:** Exploration completed; cleaning pending.
---

## 8. Sellers Dataset

**File:** `olist_sellers_dataset.csv`

**Dimensions:** 3,095 rows × 4 columns

### Data Quality Findings

| Check | Result |
|---|---:|
| Missing values | 0 |
| Exact duplicate rows | 0 |
| Duplicate seller IDs | 0 |
| Unique seller IDs | 3,095 |
| Unique seller cities | 611 |
| Unique seller states | 23 |
| Unique ZIP code prefixes | 2,246 |
| ZIP prefixes with fewer than five digits | 1,027 |

### Observations
- All columns contain complete data.
- Seller ZIP code prefixes are stored as integers.
- Some ZIP code prefixes contain fewer than five digits.
- City names may contain inconsistent Unicode representations.

### Proposed Cleaning Decisions
1. Preserve all seller records.
2. Convert `seller_zip_code_prefix` into a five-character string using zero-padding.
3. Normalize city-name Unicode representations in the processed dataset.
4. Preserve the original raw CSV file.

**Status:** Exploration completed; cleaning pending.
---

## 9. Category Translation Dataset

**File:** `product_category_name_translation.csv`

**Dimensions:** 71 rows × 2 columns

### Data Quality Findings

| Check | Result |
|---|---:|
| Missing values | 0 |
| Exact duplicate rows | 0 |
| Unique Portuguese categories | 71 |
| Unique English categories | 71 |
| Data types | Both columns are strings |

### Observations
- Each Portuguese category has a corresponding English category in the translation table.
- Two categories present in the Products dataset are not included in this mapping:
  - `pc_gamer`
  - `portateis_cozinha_e_preparadores_de_alimentos`

### Proposed Cleaning Decisions
1. Preserve all 71 translation records.
2. Use this dataset to translate product categories into English.
3. Add appropriate English labels for the two unmapped categories.
4. Validate the category mapping after merging it with the Products dataset.
5. Preserve the original raw CSV file.

**Status:** Exploration completed; cleaning pending.