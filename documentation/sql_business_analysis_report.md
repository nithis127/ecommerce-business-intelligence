# Olist E-Commerce Business Intelligence
## SQL Business Analysis Report

### 1. Project Overview

This report presents SQL-based business analysis using the Olist Brazilian E-Commerce Public Dataset.

The objective is to analyze sales performance, customer behaviour, product performance, seller performance, payment methods, customer reviews, delivery efficiency, and freight costs.

**Database:** `ecommerce_bi`  
**Tools:** MySQL, Python, Pandas  
**Dataset:** Olist Brazilian E-Commerce Public Dataset

### 2. Overall Business KPIs

| KPI | Result |
|---|---:|
| Total orders in orders table | 99,441 |
| Orders with order items | 98,666 |
| Unique products sold | 32,951 |
| Active sellers | 3,095 |
| Product revenue | R$13,591,643.70 |
| Freight value | R$2,251,909.54 |
| Total sales value (product + freight) | R$15,843,553.24 |
| Average order value | R$160.58 |

**Insights**
- The dataset contains 99,441 orders, of which 98,666 have matching order-item records.
- Product revenue accounts for the majority of total sales value.
- Freight represents an additional cost component of customer purchases.

*Note: The reported AOV is calculated using product price plus freight, divided by orders with order items. It is not based on payment records.*

### 3. Monthly Sales Trends

**Key findings**
- November 2017 recorded the highest monthly sales at R$1,179,143.77.
- January 2018 generated R$1,107,301.89.
- March 2018 generated R$1,155,126.82.
- Sales volume increased substantially during 2017 and remained relatively high throughout 2018.

**Business insight**

The business experienced substantial growth in order volume during the observed period. November 2017 was the strongest month by sales value.

*Note: The first and last months contain partial-period observations.*

### 4. Order Status Analysis

| Order status | Orders | Percentage |
|---|---:|---:|
| Delivered | 96,478 | 97.02% |
| Shipped | 1,107 | 1.11% |
| Canceled | 625 | 0.63% |
| Unavailable | 609 | 0.61% |
| Invoiced | 314 | 0.32% |
| Processing | 301 | 0.30% |
| Created | 5 | 0.01% |
| Approved | 2 | 0.00% |

**Insights**
- Delivered orders account for approximately 97% of all orders.
- Canceled and unavailable orders together account for approximately 1.24%.
- The remaining statuses represent orders that had not reached the delivered state in the recorded data.

### 5. Customer Purchase Frequency

| Orders per customer | Customers |
|---:|---:|
| 1 | 93,099 |
| 2 | 2,745 |
| 3 | 203 |
| 4 | 30 |
| 5 | 8 |
| 6 | 6 |
| 7 | 3 |
| 9 | 1 |
| 17 | 1 |

**Insights**
- Total unique customers: 96,096.
- One-time customers: 93,099 (96.88%).
- Repeat customers: 2,997 (3.12%).
- Most customers placed only one order during the observation period.

**Business opportunity**

Customer retention and repeat purchase initiatives could help improve long-term customer value.

### 6. Product Category Performance

**Top categories by product revenue**

| Product category | Product revenue |
|---|---:|
| Health and beauty | R$1,258,681.34 |
| Watches and gifts | R$1,205,005.68 |
| Bed and bath table | R$1,036,988.68 |
| Sports and leisure | R$988,048.97 |
| Computers accessories | R$911,954.32 |

**Insights**
- Health and beauty generated the highest product revenue.
- Bed and bath table recorded the highest order count among the listed categories, with 9,417 orders.
- Watches and gifts ranked second in product revenue.

### 7. Seller Performance

**Top seller by product revenue**

- Seller location: Guariba, São Paulo.
- Orders: 1,132.
- Items sold: 1,156.
- Product revenue: R$229,472.63.
- Total sales including freight: R$249,640.70.

**Other observations**
- The top 10 sellers included eight sellers located in São Paulo state.
- A seller in Ibitinga recorded the highest order volume among the top 10, with 1,806 orders.
- Seller rankings vary depending on whether performance is measured by order count, item count, or revenue.

### 8. Payment Method Analysis

| Payment method | Payment records | Payment value |
|---|---:|---:|
| Credit card | 76,795 | R$12,542,084.19 |
| Boleto | 19,784 | R$2,869,361.27 |
| Voucher | 5,775 | R$379,436.87 |
| Debit card | 1,529 | R$217,989.79 |
| Not defined | 3 | R$0.00 |

**Insights**
- Credit cards account for approximately 73.92% of payment records.
- Boleto accounts for approximately 19.04%.
- Credit cards are the dominant payment method by transaction count and payment value.

*Note: The percentages are based on payment records, not distinct orders. Some orders have multiple payment records.*

### 9. Customer Review Analysis

| Review score | Review records |
|---:|---:|
| 1 | 11,424 |
| 2 | 3,151 |
| 3 | 8,179 |
| 4 | 19,142 |
| 5 | 57,328 |

**Key metrics**
- Total review records: 99,224.
- Average review score: 4.09 out of 5.
- Positive reviews (4–5): 77.07%.
- Negative reviews (1–2): 14.69%.
- Neutral reviews (3): 8.24%.

**Insights**
- Most recorded reviews are positive.
- Negative reviews still represent an opportunity to investigate customer dissatisfaction and service issues.

*Note: These percentages are calculated from review records, not from all customers.*

### 10. Delivery Performance

| Metric | Result |
|---|---:|
| Delivered orders analyzed | 96,470 |
| Average actual delivery time | 12.54 days |
| Minimum actual delivery time | 0.50 days |
| Maximum actual delivery time | 209.63 days |
| Average estimated delivery period | 23.72 days |

**Insights**
- The average recorded delivery duration was 12.54 days.
- The maximum delivery duration of 209.63 days indicates an extreme observation that deserves further investigation.
- Delivery duration varies considerably across orders.

### 11. On-Time vs Delayed Delivery

| Delivery performance | Orders | Percentage |
|---|---:|---:|
| On time or early | 88,644 | 91.89% |
| Delayed | 7,826 | 8.11% |

**Insights**
- Approximately 91.89% of eligible delivered orders arrived on or before their estimated delivery date.
- Approximately 8.11% were delivered late.
- Delayed deliveries represent an opportunity to improve logistics and customer satisfaction.

*Note: The denominator includes delivered orders with both actual and estimated delivery timestamps.*

### 12. State-Wise Sales Analysis

**Top states by total sales value**

| State | Total sales value |
|---|---:|
| São Paulo (SP) | R$5,921,678.12 |
| Rio de Janeiro (RJ) | R$2,129,681.98 |
| Minas Gerais (MG) | R$1,856,161.49 |
| Rio Grande do Sul (RS) | R$885,826.76 |
| Paraná (PR) | R$800,935.44 |

**Insights**
- São Paulo generated the highest sales value.
- São Paulo, Rio de Janeiro, and Minas Gerais together generated approximately 62.5% of total sales value.
- The Southeast region is a major contributor to the observed sales.

### 13. Top-Selling Products

**Top product by quantity**
- Product ID: `aca2eb7d00ea1a7b8ebd4e68314663af`
- Category: Furniture decor.
- Items sold: 527.
- Orders: 431.
- Product revenue: R$37,608.90.

**Top product by revenue among the top 10 by quantity**
- Product ID: `d1c427060a0f73f6b889a5c7c61f2ac4`
- Category: Computers accessories.
- Items sold: 343.
- Orders: 323.
- Product revenue: R$47,214.51.

**Insights**
- The product with the highest sales volume is not necessarily the product with the highest revenue.
- Garden tools products appeared multiple times among the top five by quantity.
- Product performance should be evaluated using both sales volume and revenue.

*Note: The revenue leader above is the highest-revenue product within the top 10 products ranked by quantity, not necessarily the highest-revenue product across the entire catalog.*

### 14. Freight Cost Analysis

**Highest freight-to-product-revenue ratios**

| Product category | Freight percentage |
|---|---:|
| Home comfort 2 | 53.97% |
| Flowers | 44.04% |
| Furniture mattress and upholstery | 37.33% |
| Christmas supplies | 36.69% |
| Diapers and hygiene | 36.60% |

**Additional findings**
- Office furniture recorded the highest total freight value: R$68,571.95.
- Computers recorded the lowest freight-to-product-revenue ratio: 4.41%.
- Categories with low item counts can show unusually high freight percentages.

**Insights**
- Freight burden varies considerably across product categories.
- High-volume categories should be prioritized when investigating shipping cost optimization.
- High freight percentages in low-volume categories should be interpreted cautiously.

### 15. Repeat vs One-Time Customer Revenue

| Metric | One-time customers | Repeat customers |
|---|---:|---:|
| Customers | 92,431 | 2,989 |
| Revenue | R$14,921,510.75 | R$922,042.49 |
| Average revenue per customer | R$161.43 | R$308.48 |
| Revenue contribution | 94.18% | 5.82% |

**Insights**
- Repeat customers generated approximately 1.91 times the average revenue per customer compared with one-time customers.
- Repeat customers contributed 5.82% of the analyzed revenue.
- The small repeat-customer segment suggests a potential opportunity to improve customer retention and repeat purchasing.

*Note: This analysis includes only customers with revenue from order items. It therefore has a different customer denominator from the purchase-frequency analysis.*

### 16. Overall Business Recommendations

Based on the SQL analysis, the following opportunities were identified:

1. **Customer retention:** Develop strategies to encourage one-time customers to make repeat purchases.
2. **Product strategy:** Monitor both sales quantity and revenue to identify high-performing products.
3. **Category strategy:** Prioritize categories generating substantial revenue and order volume.
4. **Seller performance:** Monitor seller-level sales, order volumes, and fulfillment performance.
5. **Delivery optimization:** Investigate the 8.11% delayed-delivery segment and extreme delivery-duration observations.
6. **Freight optimization:** Review categories with high freight-to-product-revenue ratios, considering their sales volume.
7. **Customer experience:** Investigate negative reviews to identify recurring service and delivery issues.
8. **Geographic strategy:** Focus on major sales-contributing states while evaluating opportunities in lower-volume markets.

### 17. Analytical Limitations

- The dataset represents historical Brazilian e-commerce transactions, primarily from 2016–2018.
- It should not be treated as a representation of current market conditions.
- Some orders have no matching order-item records.
- Some records contain missing delivery timestamps.
- Customer purchase frequency reflects only the observed dataset period.
- Freight-to-product-revenue ratio is not a profit margin.
- Payment records and order counts are different measures.
- Results depend on the selected joins, filters, and aggregation levels.

### 18. Conclusion

The SQL analysis provides an overview of Olist's historical e-commerce performance across sales, customers, products, sellers, payments, reviews, logistics, and geographic markets.

The findings highlight strong sales contribution from São Paulo, a high proportion of one-time customers, substantial credit-card usage, generally positive customer reviews, and opportunities to improve repeat purchasing and delivery performance.

These findings will form the analytical foundation for the next phase: developing an interactive Power BI dashboard.

---

**Project:** Olist E-Commerce Business Intelligence  
**Analysis phase:** SQL Business Analysis  
**Status:** 15 queries completed