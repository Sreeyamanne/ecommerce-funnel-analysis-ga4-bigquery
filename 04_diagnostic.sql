-- Diagnostic: why the simple and strict funnels differ (missing or out-of-order events)
WITH per_user AS (
  SELECT user_pseudo_id,
         MIN(IF(event_name = 'view_item', event_timestamp, NULL)) AS t_view,
         MIN(IF(event_name = 'add_to_cart', event_timestamp, NULL)) AS t_cart,
         MIN(IF(event_name = 'begin_checkout', event_timestamp, NULL)) AS t_checkout
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  WHERE _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
  GROUP BY user_pseudo_id
)
SELECT COUNTIF(t_checkout IS NOT NULL AND t_cart IS NULL) AS checkout_without_cart,
       COUNTIF(t_checkout IS NOT NULL AND t_cart > t_checkout) AS cart_after_checkout,
       COUNTIF(t_checkout IS NOT NULL AND t_view IS NULL) AS checkout_without_view,
       COUNTIF(t_cart IS NOT NULL AND t_view IS NULL) AS cart_without_view,
       COUNTIF(t_cart IS NOT NULL AND t_view IS NOT NULL AND t_cart < t_view) AS cart_before_view
FROM per_user;
