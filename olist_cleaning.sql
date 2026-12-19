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