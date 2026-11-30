-- 1) Which traffic fields exist in the schema?
SELECT field_path, data_type
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.INFORMATION_SCHEMA.COLUMN_FIELD_PATHS`
WHERE table_name = 'events_20201101'
  AND (field_path LIKE 'traffic_source%' OR field_path LIKE 'session_traffic%');
-- Result: only traffic_source.medium, traffic_source.name, traffic_source.source

-- 2) Users per channel value (a user can be counted in more than one row)
SELECT traffic_source.medium AS channel,
       COUNT(DISTINCT user_pseudo_id) AS users
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
GROUP BY channel
ORDER BY users DESC;
-- Result: organic 112,358 | (none) 75,951 | referral 55,495 | <Other> 51,038 | (data deleted) 18,204 | cpc 15,528

-- 3) How many users have more than one channel value?
SELECT COUNT(*) AS users_with_multiple_channels
FROM (
  SELECT user_pseudo_id
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  WHERE _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
  GROUP BY user_pseudo_id
  HAVING COUNT(DISTINCT traffic_source.medium) > 1
);
-- Result: 41,164 users -> so channel in the funnel is taken from each user's first event
