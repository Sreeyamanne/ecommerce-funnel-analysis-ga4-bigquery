# E-commerce Conversion Funnel Analysis (GA4 + BigQuery)

**Where do shoppers drop off before buying, and is it worse for certain devices or acquisition channels?**

I analysed 4.3 million events from an online store in BigQuery to measure the shopping funnel (view item, add to cart, begin checkout, purchase), compare it across devices and channels, and check how much the data itself can be trusted.

**Dashboard:** https://public.tableau.com/app/profile/sreeya.manne/viz/EcommerceFunnelAnalysis_17960394713920/Dashboard1

<img width="2940" height="1912" alt="image" src="https://github.com/user-attachments/assets/64c1220c-e332-4bab-ab39-521b5733dce5" />
<img width="2940" height="1912" alt="image" src="https://github.com/user-attachments/assets/1f78b3d6-bd9a-4811-8f6d-fbe5e27687e2" />

## Key findings

1. **4.3% of users who viewed an item went on to purchase** (strict funnel). With steps allowed in any order, the figure is 7.2%.
2. **The two biggest losses are early and late.** About 8 in 10 viewers never add to cart, and roughly 45% of users who reach checkout do not complete a purchase.
3. **Device and channel make little difference.** Overall conversion is 4.1% to 4.5% across desktop, mobile, tablet and the five main channels, so the leaks sit in the shopping experience itself, not in one group of visitors.
4. **Event tracking has gaps.** 42% of users who began checkout (4,058 of 9,715) have no `add_to_cart` event, so step-by-step numbers around checkout are understated in the strict funnel.
5. **A first version of the channel analysis was wrong.** 41,164 users (15%) have more than one `traffic_source.medium` value, which double-counted them and made paid search (cpc) look much worse (2.8%). Assigning one channel per user removed the gap (4.2%).

## Data

| | |
|---|---|
| Source | Google Merchandise Store GA4 sample dataset (BigQuery public data): `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*` |
| Size | 4,295,584 events, 270,154 users, 92 days |
| Period | 2020-11-01 to 2021-01-31 |
| Tools | BigQuery (SQL), Tableau Public |

The dataset is obfuscated, so some fields hold placeholder values (such as `<Other>` and `(data deleted)`) and the data is not fully consistent internally.

## Method

| # | Step | Why |
|---|---|---|
| 1 | **Sanity check** the dataset (events, users, days) | Confirm the data loaded correctly |
| 2 | **Simple funnel:** distinct users who did each step, in any order | See the overall shape of the funnel |
| 3 | **Strict funnel:** a user counts at a step only if every earlier step happened first (using each user's first event time per step) | Remove users with missing or out-of-order events |
| 4 | **Diagnostic** of why the two funnels differ | Explain the gap instead of picking one number |
| 5 | **Funnel by device** (`device.category`) | Test whether one device converts worse |
| 6 | **Funnel by channel** (`traffic_source.medium`), one channel per user | Test whether some sources bring better buyers |
| 7 | **Validate the channel field** (schema check, users with several values) | Catch the double-counting described above |

**Funnel steps:** `view_item` > `add_to_cart` > `begin_checkout` > `purchase`

**Design choices**
- A user is counted once per step (`COUNT(DISTINCT user_pseudo_id)`).
- In the strict funnel, events at the same timestamp count as in order (`>=`). Using `>` instead dropped about 1,400 users who were not out of sequence, and gave 3.85% overall.
- A user's channel is the `traffic_source.medium` on their first event in the data window.

## Results

### Overall funnel

| Step | Simple (any order) | Strict (in order) |
|---|---|---|
| Viewed item | 61,252 | 61,252 |
| Added to cart | 12,545 | 12,536 |
| Began checkout | 9,715 | 4,729 |
| Purchased | 4,419 | 2,637 |
| **Overall conversion** | **7.21%** | **4.31%** |

Step conversion, simple funnel: view to cart 20.48%, cart to checkout 77.44%, checkout to purchase 45.49%.
Step conversion, strict funnel: view to cart 20.47%, cart to checkout 37.72%, checkout to purchase 55.76%.

### Why the two funnels differ

Among the 9,715 users who began checkout:

| Pattern | Users |
|---|---|
| Checkout with no `add_to_cart` event at all | 4,058 |
| First `add_to_cart` came after the first checkout | 927 |
| Checkout with no `view_item` event | 78 |

So most of the gap at checkout comes from missing cart events. The simple funnel's 77% cart-to-checkout rate is probably closer to real behaviour, and the strict funnel is a conservative lower bound.

### By device (strict funnel)

| Device | Viewed | Carted | Checkout | Purchased | Overall |
|---|---|---|---|---|---|
| desktop | 36,323 | 7,375 | 2,758 | 1,512 | 4.16% |
| mobile | 24,810 | 5,142 | 1,948 | 1,111 | 4.48% |
| tablet | 1,443 | 276 | 103 | 59 | 4.09% |

A user who uses two devices appears in both rows, so these viewer counts add up to 62,576, which is more than the 61,252 unique viewers.

### By channel (strict funnel, one channel per user)

| Channel | Viewed | Carted | Checkout | Purchased | Overall |
|---|---|---|---|---|---|
| organic | 22,689 | 4,488 | 1,677 | 936 | 4.13% |
| (none) | 14,491 | 3,092 | 1,149 | 628 | 4.33% |
| `<Other>` | 10,262 | 2,120 | 811 | 438 | 4.27% |
| referral | 9,443 | 1,931 | 739 | 421 | 4.46% |
| cpc | 3,118 | 597 | 225 | 130 | 4.17% |
| (data deleted) | 1,249 | 308 | 128 | 84 | 6.73% |

`(none)` is direct traffic (no medium). `<Other>` and `(data deleted)` look like placeholders, so I draw no conclusion from them, and `(data deleted)` also rests on a small sample. The five named channels differ by less than 0.4 percentage points, which is too small to call a real difference with 130 to 936 purchasers per channel.

## Recommendations (hypotheses to test, not conclusions)

1. **Product page to cart:** review price and shipping clarity, product options and images, then A/B test the changes.
2. **Checkout completion:** look at payment options, the point where shipping cost appears, and forced account creation.
3. **Tracking:** audit why many checkouts have no `add_to_cart` event, before relying on step-level numbers.
4. **Do not prioritise a device-specific or channel-specific fix**, because the data shows no meaningful gap.

## Limitations

- Three months of one store's sample data, which may not generalise.
- The dataset is obfuscated and not fully consistent internally.
- Analysis is at **user** level over the whole period, not session level.
- Channel is the medium on a user's first event inside the window, which is not necessarily their true first-ever acquisition channel.
- No significance tests were run, so small differences between groups should not be read as real.
- The data shows where users leave, not why. Revenue and order value are not analysed.

## Repository structure

```
sql/    numbered queries, run in order
data/   exported result tables (CSV)
images/ dashboard screenshots
```

| File | Purpose |
|---|---|
| `sql/01_sanity_check.sql` | Dataset size check |
| `sql/02_funnel_simple.sql` | Simple funnel |
| `sql/03_funnel_strict.sql` | Strict funnel |
| `sql/04_diagnostic.sql` | Why the funnels differ |
| `sql/05_funnel_by_device.sql` | Funnel by device |
| `sql/06_funnel_by_channel.sql` | Funnel by channel |
| `sql/07_traffic_source_checks.sql` | Channel field validation |

## How to reproduce

1. Open [BigQuery](https://console.cloud.google.com/bigquery) in your own Google Cloud project (the free sandbox is enough for this public dataset).
2. Run the files in `sql/` in order. Each query reads under about 210 MB because it selects only the needed columns and limits the date range with `_TABLE_SUFFIX`.
3. Export the results as CSV if you want to rebuild the dashboard.

## SQL skills used

`COUNT(DISTINCT IF(...))`, conditional aggregation, CTEs, `MIN(IF(...))` per user, `GROUP BY` at user and segment level, `ARRAY_AGG ... ORDER BY ... LIMIT 1`, `COUNTIF`, `INFORMATION_SCHEMA`, wildcard tables with `_TABLE_SUFFIX`.

## Next steps

- A/B test design for the product-page and checkout changes (hypothesis, sample size, significance).
- Weekly conversion trend across the holiday period.

## Author

Sreeya, working towards a product/data analyst role. https://www.linkedin.com/in/sreeya-manne-599a6a238/ | https://github.com/Sreeyamanne
