# Olist E-commerce Performance Dashboard

**Live dashboard:** https://public.tableau.com/app/profile/jeanna.hodge/viz/Olist_17976283230460/OlistE-commercePerformance

An end-to-end analysis of about 110K order items from the Olist Brazilian e-commerce marketplace. I used SQL to clean and join the raw tables, built an interactive Tableau dashboard, and turned the results into findings and recommendations.

**Tools:** SQL (SQLite via DB Browser for SQLite), Tableau Public

![Dashboard screenshot](https://github.com/.../Olist%20E-commerce%20Performance.png)

## Business questions

1. How has revenue grown over time, and which months stand out?
2. Which product categories drive the most revenue?
3. Which states generate the most and the least revenue?
4. How does delivery performance affect customer review scores?
5. How many customers come back for a second order?

## Data

- **Source:** [Olist Brazilian E-Commerce Public Dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) on Kaggle (9 CSV files, orders from 2016 to 2018).
- The raw files are not included in this repo because of their size. Download them from Kaggle to reproduce the work.
- Amounts are in Brazilian reais, as in the source data.

## Process

1. Imported all 9 CSV files into a SQLite database.
2. Joined 6 of them (orders, customers, order items, products, category translations, reviews) into one analysis-ready view called `order_facts`.
3. Cleaning decisions made in the SQL:
   - Kept only **delivered** orders that have a delivery date.
   - Translated Portuguese category names into English.
   - Averaged review scores per order, so orders with more than one review are not double counted.
   - Used `customer_unique_id` (not `customer_id`) to identify repeat customers, because Olist assigns a new `customer_id` to every order.
4. Exported the view (110,189 order-item rows) to CSV and built the dashboard in Tableau.
5. Created calculated fields in Tableau:
   - **Delay Days** = delivered date minus estimated delivery date
   - **Delay Bucket** = On time or early / 1-7 days late / 8+ days late
   - **Repeat Rate** = customers with more than one order divided by all customers

### Cleaning query

```sql
CREATE VIEW order_facts AS
SELECT
  o.order_id,
  c.customer_unique_id,
  c.customer_state,
  date(o.order_purchase_timestamp) AS purchase_date,
  date(o.order_delivered_customer_date) AS delivered_date,
  date(o.order_estimated_delivery_date) AS estimated_date,
  COALESCE(t.product_category_name_english,
           p.product_category_name) AS category,
  i.price,
  i.freight_value,
  r.review_score
FROM olist_orders_dataset o
JOIN olist_customers_dataset c
  ON o.customer_id = c.customer_id
JOIN olist_order_items_dataset i
  ON o.order_id = i.order_id
LEFT JOIN olist_products_dataset p
  ON i.product_id = p.product_id
LEFT JOIN product_category_name_translation t
  ON p.product_category_name = t.product_category_name
LEFT JOIN (
  SELECT order_id, AVG(review_score) AS review_score
  FROM olist_order_reviews_dataset
  GROUP BY order_id
) r ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL;
```

## Key findings

| Metric | Result |
|---|---|
| Total revenue (sum of item price) | 13,220,249 |
| Monthly revenue, Jan 2017 vs Jan 2018 | about 112K vs about 925K (more than 8x) |
| Revenue peak | Near 1M in November 2017 |
| Average review, on time or early | **4.21** |
| Average review, 1-7 days late | **2.68** |
| Average review, 8+ days late | **1.70** |
| Revenue from São Paulo (SP) | 5,066,563, about 38% of total |
| Lowest-revenue state | Roraima (RR), 7,057 |
| Top category | health_beauty, 1,233,132 |
| Second category | watches_gifts, 1,165,899 |
| Repeat customer rate | **3.00%** |

**1. Delivery speed is tied to customer satisfaction more strongly than anything else I measured.** Orders that arrive on time or early average 4.21 stars. Orders that are 1-7 days late drop to 2.68, and orders that are 8 or more days late fall to 1.70, a gap of about 2.5 stars.

**2. Revenue grew quickly, with a clear peak in late 2017.** Monthly revenue rose from about 112K in January 2017 to about 925K in January 2018. November 2017 is the highest point, which is consistent with Black Friday demand (I did not verify this against promotion data).

**3. Revenue is heavily concentrated in one state.** São Paulo alone generates about 38% of revenue, while northern states like Roraima contribute almost nothing.

**4. Category revenue is led by health_beauty and watches_gifts.** Together these two categories account for about 18% of total revenue, followed by bed_bath_table, sports_leisure, and computers_accessories.

**5. Almost no customers come back.** Only 3.00% of customers placed more than one order, so growth depends almost entirely on acquiring new customers.

## Recommendations

1. **Make delivery reliability the first priority.** Late deliveries are linked to the steepest drop in reviews. Set more realistic delivery estimates and notify customers proactively when an order will be late, especially orders likely to exceed 7 days.
2. **Build a retention program.** With a 3% repeat rate, even a small lift from post-purchase emails or loyalty offers could add meaningful revenue. Pilot it in the top categories first.
3. **Reduce dependence on São Paulo.** Investigate whether delivery delays are concentrated in specific states, and test targeted logistics or marketing investments outside the southeast.

## Limitations

- **Revenue** is the sum of item prices. It excludes freight, and the dataset has no cost data, so margins cannot be calculated.
- The delivery and review relationship is a **correlation**. Reviews are also affected by product quality and other factors I did not control for.
- Only **delivered** orders are included. The first and last months of the data are partial, so those points understate real activity.
- Review scores are averaged per order, and some orders have no review.

## Next steps

- Break down delivery delays by state to see where late orders cluster.
- Compare freight cost to item price by category.
- Run a cohort analysis to see whether repeat behavior differs by first-purchase category.

## Repo contents

| File | Description |
|---|---|
| `olist_cleaning.sql` | SQL used to build the `order_facts` view |
| `Olist.twbx` | Packaged Tableau workbook (includes the data) |
| `screenshots/` | Images of the dashboard |
| `README.md` | This file |

## Author

Jeanna Hodge | [LinkedIn](https://www.linkedin.com/in/jeannahodge) | JCHodge@proton.me
