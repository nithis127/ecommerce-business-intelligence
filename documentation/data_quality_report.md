# Data Quality Assessment Report

## 1. Customers Dataset

**File:** `olist_customers_dataset.csv`

**Original Dimensions:** 99,441 rows × 5 columns

**Cleaned Dimensions:** 99,441 rows × 5 columns

### Data Quality Findings

| Check | Result |
|---|---:|
| Missing values | 0 |
| Exact duplicate rows | 0 |
| Duplicate customer IDs | 0 |
| Unique customer IDs | 99,441 |
| Unique customer identities | 96,096 |
| Unique cities | 4,119 |
| Unique states | 27 |

### Cleaning Activities Completed
1. Preserved all customer records.
2. Retained repeated `customer_unique_id` values.
3. Converted `customer_zip_code_prefix` into a five-character string using zero-padding.
4. Preserved the original raw CSV file.

### Final Validation
- Original rows: 99,441
- Cleaned rows: 99,441
- Missing values: 0
- Duplicate customer IDs: 0
- Exact duplicate rows: 0
- ZIP code prefixes standardized to five characters.
- Rows deleted: 0

**Status:** Exploration and cleaning completed; validation successful.

---

## 2. Geolocation Dataset

**File:** `olist_geolocation_dataset.csv`

**Original dimensions:** 1,000,163 rows × 5 columns

**Cleaned dimensions:** 738,332 rows × 6 columns

### Data Quality Findings

| Check | Result |
|---|---:|
| Original missing values | 0 |
| Original exact duplicate rows | 261,831 |
| Duplicate rows after cleaning | 0 |
| Unique ZIP code prefixes | 19,015 |
| Unique city labels | 8,011 |
| Unique states | 27 |
| Coordinate anomalies after deduplication | 27 |

### Cleaning Operations
1. Converted ZIP code prefixes into five-character strings using zero-padding.
2. Removed 261,831 exact duplicate rows.
3. Added `coordinate_anomaly` to flag coordinates outside broad Brazil screening ranges.
4. Preserved all 27 flagged coordinate records.
5. Normalized city names using Unicode NFC.

### Final Validation
- No missing values.
- No exact duplicate rows.
- All ZIP code prefixes contain exactly five characters.
- All city names are NFC-normalized.
- Original raw CSV remains unchanged.

**Status:** Cleaning completed and validated.

---

## 3. Orders Dataset

**File:** `olist_orders_dataset.csv`

**Original dimensions:** 99,441 rows × 8 columns

**Cleaned dimensions:** 99,441 rows × 10 columns

### Data Quality Findings

| Check | Result |
|---|---:|
| Missing `order_approved_at` | 160 |
| Missing `order_delivered_carrier_date` | 1,783 |
| Missing `order_delivered_customer_date` | 2,965 |
| Exact duplicate rows | 0 |
| Duplicate `order_id` values | 0 |
| Delivered orders missing delivery timestamps | 8 |
| Canceled orders with delivery timestamps | 6 |

### Cleaning Operations
1. Converted all five timestamp columns to datetime.
2. Preserved existing missing timestamps.
3. Added `delivered_missing_timestamp` to flag 8 delivered orders missing customer delivery timestamps.
4. Added `canceled_with_delivery_timestamp` to flag 6 canceled orders with customer delivery timestamps.

### Final Validation
- No duplicate order IDs.
- No exact duplicate rows.
- Original row count preserved.
- Existing missing-value counts unchanged.
- Both data-quality flags validated.

**Status:** Cleaning completed and validated.

---

## 4. Order Items Dataset

**File:** `olist_order_items_dataset.csv`

**Original Dimensions:** 112,650 rows × 7 columns

**Cleaned Dimensions:** 112,650 rows × 10 columns

### Data Quality Findings

| Check | Result |
|---|---:|
| Missing values after cleaning | 0 |
| Exact duplicate rows | 0 |
| Duplicate `(order_id, order_item_id)` combinations | 0 |
| Unique orders | 98,666 |
| Unique products | 32,951 |
| Unique sellers | 3,095 |
| Zero product prices | 0 |
| Zero freight values | 383 |
| Negative prices | 0 |
| Negative freight values | 0 |
| Shipping deadline anomalies (>30 days) | 239 |
| Extreme shipping deadlines (>1,000 days) | 4 |

### Observations
- An order can contain multiple items. The maximum number of items in a single order is 21.
- `shipping_limit_date` was originally stored as a string.
- 239 order-item records have shipping deadlines more than 30 days after purchase.
- Four records across three orders have extreme shipping deadlines exceeding 1,000 days (approximately 1,052–1,056 days).
- 383 records have zero freight charges.
- No invalid product prices or negative freight values were identified.

### Cleaning Activities Completed
1. Converted `shipping_limit_date` from string to datetime.
2. Preserved multiple items belonging to the same order.
3. Merged `order_purchase_timestamp` from the Orders dataset.
4. Created `shipping_limit_window_days` to calculate the elapsed time between purchase and shipping deadline.
5. Created `shipping_deadline_anomaly` to flag records with shipping windows exceeding 30 days.
6. Preserved all 239 flagged records and their original timestamps.
7. Preserved zero freight values because they may represent free shipping.
8. Preserved all valid product prices and freight values.
9. Preserved the original raw CSV file.

### Final Validation
- Original rows: 112,650
- Cleaned rows: 112,650
- Missing values: 0
- Exact duplicate rows: 0
- Duplicate order-item combinations: 0
- Invalid prices: 0
- Negative freight values: 0
- Zero freight values: 383
- Shipping deadline anomalies: 239
- Rows deleted: 0

**Status:** Exploration and cleaning completed; validation successful.

---

## 5. Payments Dataset

**File:** `olist_order_payments_dataset.csv`

**Original Dimensions:** 103,886 rows × 5 columns

**Cleaned Dimensions:** 103,886 rows × 8 columns

### Data Quality Findings

| Check | Result |
|---|---:|
| Missing values after cleaning | 0 |
| Exact duplicate rows | 0 |
| Duplicate `(order_id, payment_sequential)` combinations | 0 |
| Unique orders | 99,440 |
| Orders with multiple payment records | 2,961 |
| Zero payment values | 9 |
| Negative payment values | 0 |
| Zero installments | 2 |
| Negative installments | 0 |
| Undefined payment types | 3 |

### Payment Type Distribution

| Payment Type | Records | Percentage |
|---|---:|---:|
| Credit card | 76,795 | 73.92% |
| Boleto | 19,784 | 19.04% |
| Voucher | 5,775 | 5.56% |
| Debit card | 1,529 | 1.47% |
| Not defined | 3 | 0.003% |

### Observations
- Credit cards account for approximately 73.92% of payment records.
- 2,961 orders contain multiple payment records.
- Nine records have zero payment values: six voucher records and three `not_defined` records.
- Two credit card records have zero installments despite having positive payment values.
- No negative payment values or installments were identified.

### Cleaning Activities Completed
1. Preserved multiple payment records belonging to the same order.
2. Created `zero_payment_flag` to identify zero payment values.
3. Created `zero_installments_flag` to identify zero installments.
4. Created `undefined_payment_type_flag` to identify undefined payment types.
5. Preserved all unusual payment records without deleting or modifying their original values.
6. Created a separate `payment_summary` DataFrame by aggregating payment values and payment record counts at order level.

### Payment Summary

| Check | Result |
|---|---:|
| Summary dimensions | 99,440 rows × 3 columns |
| Unique orders | 99,440 |
| Missing values | 0 |
| Duplicate order IDs | 0 |
| Orders with multiple payment records | 2,961 |

**Summary columns:** `order_id`, `total_payment_value`, `payment_record_count`

### Final Validation
- Original rows: 103,886
- Cleaned rows: 103,886
- Missing values: 0
- Duplicate rows: 0
- Duplicate order-payment combinations: 0
- Rows deleted: 0

**Status:** Exploration and cleaning completed; validation successful.

---

## 6. Reviews Dataset

**File:** `olist_order_reviews_dataset.csv`

**Original Dimensions:** 99,224 rows × 7 columns

**Cleaned Dimensions:** 99,224 rows × 7 columns

### Data Quality Findings

| Check | Result |
|---|---:|
| Missing review titles | 87,656 |
| Missing review messages | 58,247 |
| Exact duplicate rows | 0 |
| Duplicate review ID occurrences | 814 |
| Unique review IDs | 98,410 |
| Unique orders | 98,673 |
| Orders with multiple reviews | 547 |
| Invalid review scores | 0 |
| Average review score | 4.0864 |

### Review Score Distribution

| Review Score | Records |
|---|---:|
| 1 | 11,424 |
| 2 | 3,151 |
| 3 | 8,179 |
| 4 | 19,142 |
| 5 | 57,328 |

Approximately 77.07% of reviews have a score of 4 or 5.

### Observations
- Many customers submitted ratings without writing review comments.
- The dataset contains 99,224 review records and 98,410 unique review IDs.
- 789 distinct review IDs appear more than once, accounting for 814 additional duplicate review ID occurrences.
- Repeated review IDs have matching feedback attributes, with no conflicting feedback groups identified.
- 547 orders have multiple review records.
- The average review score is approximately 4.09 out of 5.

### Cleaning Activities Completed
1. Converted `review_creation_date` to datetime.
2. Converted `review_answer_timestamp` to datetime.
3. Preserved missing review titles and messages.
4. Preserved repeated review IDs because their feedback attributes are identical across different orders.
5. Preserved multiple reviews associated with the same order.
6. Preserved all valid review scores.
7. Preserved the original raw CSV file.

### Final Validation
- Original rows: 99,224
- Cleaned rows: 99,224
- Exact duplicate rows: 0
- Invalid review scores: 0
- Rows deleted: 0

**Status:** Exploration and cleaning completed; validation successful.

---

## 7. Products Dataset

**File:** `olist_products_dataset.csv`

**Original Dimensions:** 32,951 rows × 9 columns

**Cleaned Dimensions:** 32,951 rows × 13 columns

### Data Quality Findings

| Check | Result |
|---|---:|
| Missing product categories | 610 |
| Missing product name lengths | 610 |
| Missing product description lengths | 610 |
| Missing product photo quantities | 610 |
| Missing physical measurements | 2 |
| Zero-weight records | 4 |
| Negative physical measurements | 0 |
| Duplicate product IDs | 0 |
| Exact duplicate rows | 0 |
| Missing English categories | 610 |

### Observations
- 610 products have missing category and descriptive attributes.
- Two products have missing physical measurements.
- One of these two products also has all four descriptive attributes missing.
- Four products have zero weight.
- Two original product categories do not have English translations.
- A total of 611 products have at least one missing value across the descriptive and physical attribute columns.
- No additional source information was available to recover their missing categories.

### Cleaning Activities Completed
1. Preserved missing product attributes without inventing values.
2. Preserved missing physical measurements.
3. Created `missing_product_attributes_flag`.
4. Created `missing_physical_measurements_flag`.
5. Created `zero_weight_flag`.
6. Preserved zero-weight records for further investigation.
7. Extended the category translation mapping with two standardized English labels:
   - `pc_gamer` → `pc_gamer`
   - `portateis_cozinha_e_preparadores_de_alimentos` → `small_kitchen_appliances_food_processors`
8. Merged English category translations into the Products dataset.
9. Preserved missing original and English category values as null.
10. Preserved the original raw CSV file.

### Final Validation
- Original rows: 32,951
- Cleaned rows: 32,951
- Duplicate product IDs: 0
- Exact duplicate rows: 0
- Rows deleted: 0

**Status:** Exploration and cleaning completed; validation successful.

---

## 8. Sellers Dataset

**File:** `olist_sellers_dataset.csv`

**Original Dimensions:** 3,095 rows × 4 columns

**Cleaned Dimensions:** 3,095 rows × 4 columns

### Data Quality Findings

| Check | Result |
|---|---:|
| Missing values | 0 |
| Duplicate seller IDs | 0 |
| Exact duplicate rows | 0 |
| Unique seller cities | 611 |
| Unique seller states | 23 |
| Invalid ZIP code lengths after cleaning | 0 |

### Observations
- 1,027 original ZIP code prefixes contained fewer than five digits.
- Seller city names included inconsistent Unicode representations.
- São Paulo has the highest number of sellers, with 1,849 records.

### Cleaning Activities Completed
1. Converted `seller_zip_code_prefix` from integer to string.
2. Standardized ZIP code prefixes to five characters using zero-padding.
3. Normalized `seller_city` using Unicode NFC normalization.
4. Preserved original city names and accents.
5. Preserved the original raw CSV file.

### Final Validation
- Original rows: 3,095
- Cleaned rows: 3,095
- Missing values: 0
- Duplicate seller IDs: 0
- Exact duplicate rows: 0
- Invalid ZIP code lengths: 0
- Rows deleted: 0

**Status:** Exploration and cleaning completed; validation successful.

---

## 9. Category Translation Dataset

**File:** `product_category_name_translation.csv`

**Original Dimensions:** 71 rows × 2 columns

**Cleaned Dimensions:** 73 rows × 2 columns

### Data Quality Findings

| Check | Result |
|---|---:|
| Missing values | 0 |
| Duplicate rows | 0 |
| Duplicate Portuguese categories | 0 |
| Duplicate English categories | 0 |
| Unique Portuguese categories | 73 |
| Unique English categories | 73 |
| Unmapped product categories | 0 |

### Observations
- The original dataset contained 71 category translations.
- Two product categories were missing English translations.
- All 73 Portuguese category names now have unique English mappings.

### Cleaning Activities Completed
1. Added the standardized English label for `pc_gamer` as `pc_gamer`.
2. Added the standardized English label for `portateis_cozinha_e_preparadores_de_alimentos` as `small_kitchen_appliances_food_processors`.
3. Validated Portuguese and English category uniqueness.
4. Confirmed that all non-null product categories in the cleaned products dataset have English mappings.
5. Preserved the original raw CSV file.

### Final Validation
- Original rows: 71
- Cleaned rows: 73
- Missing values: 0
- Duplicate rows: 0
- Duplicate Portuguese categories: 0
- Duplicate English categories: 0
- Unmapped product categories: 0
- Original rows deleted: 0

**Status:** Exploration and cleaning completed; validation successful.

---

## 10. Geolocation ZIP Lookup Dataset

**File:** `geolocation_zip_lookup.csv`

**Source Dataset:** `olist_geolocation_dataset.csv`

**Original Geolocation Dimensions:** 1,000,163 rows × 5 columns

**Cleaned Geolocation Dimensions:** 738,332 rows × 6 columns

**ZIP Lookup Dimensions:** 19,011 rows × 3 columns

### Purpose

The original geolocation dataset contains multiple coordinate records for the same ZIP code prefix. Directly joining it with customer or seller records could multiply rows and distort analytical results.

A separate ZIP-level lookup table was created to provide one representative coordinate pair per ZIP prefix.

### Data Preparation

1. Excluded 27 records flagged with `coordinate_anomaly = True` from the lookup calculation.
2. Preserved all records in the original cleaned geolocation dataset.
3. Grouped valid geolocation records by ZIP code prefix.
4. Calculated median latitude and longitude for each ZIP prefix.
5. Created a separate lookup table with one row per ZIP prefix.

### Final Validation

| Check | Result |
|---|---:|
| Valid source records used | 738,305 |
| Unique ZIP prefixes in lookup | 19,011 |
| Duplicate ZIP prefixes | 0 |
| Missing values | 0 |
| Customer records without matching coordinates | 279 |
| Seller records without matching coordinates | 7 |

### Observations

- Four ZIP prefixes had no remaining non-anomalous coordinate records and were therefore absent from the lookup.
- Some customer and seller ZIP prefixes could not be matched to the lookup.
- Missing coordinate matches were preserved rather than assigned invented coordinates.

**Status:** ZIP-level lookup created; validation successful.