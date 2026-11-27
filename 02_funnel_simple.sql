-- Simple funnel: distinct users who did each step, in any order
with event_count as (select count(DISTINCT IF(event_name = 'view_item', user_pseudo_id , NULL)) AS viewed, 
       count(DISTINCT IF(event_name = 'add_to_cart', user_pseudo_id, NULL)) AS carted,
       count(DISTINCT IF(event_name = 'begin_checkout', user_pseudo_id, NULL)) AS checkout,
       count(DISTINCT IF(event_name = 'purchase', user_pseudo_id, NULL)) AS purchased
       from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*` 
       WHERE _TABLE_SUFFIX BETWEEN '20201101' AND '20210131' )
select viewed, carted, checkout, purchased, round(100.0*carted/viewed ,2) as view_to_cart_pct, round(100.0*checkout/carted, 2) as cart_to_checkout_pct, round(100.0*purchased/checkout, 2) as checkout_to_purchase_pct, round(100.0*purchased/viewed, 2) as overall_pct from event_count;
