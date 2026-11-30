-- Strict funnel by device category (a user can appear under more than one device)
with event_min as (select user_pseudo_id, device.category as device_category, MIN(IF(event_name = 'view_item', event_timestamp, NULL))as t_view,
MIN(IF(event_name = 'add_to_cart', event_timestamp, NULL))as t_cart,
MIN(IF(event_name ='begin_checkout', event_timestamp, NULL)) as t_checkout,
MIN(IF(event_name = 'purchase', event_timestamp, NULL))as t_buy 
from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'                                
  GROUP BY user_pseudo_id, device_category ),
counts as(
  select device_category, count(t_view)as viewed,
  count(IF(t_cart >= t_view, 1, NULL)) AS carted,
  count(IF(t_cart >= t_view AND t_checkout >= t_cart, 1, NULL)) AS checkout,
  count(IF(t_cart >= t_view AND t_checkout >= t_cart AND t_buy >= t_checkout, 1, NULL)) as purchased
  from event_min
  GROUP BY device_category 
)
select device_category, viewed, carted, checkout, purchased, round(100.0*carted/viewed ,2) as view_to_cart_pct, round(100.0*checkout/carted, 2) as cart_to_checkout_pct, round(100.0*purchased/checkout, 2) as checkout_to_purchase_pct, round(100.0*purchased/viewed, 2) as overall_pct from counts
order by device_category;
