# Late Deliveries: How do they affect Olist customers?

## The business problem
Customer reviews are sliding, and leadership suspects late deliveries.
This project measures the impact and finds where to act first.

## Key findings
- **Reviews:** 53.8% of late orders got one star, vs. 6.6% of on-time orders (about 8 times as often). Late orders were under 7% of reviewed orders but about 37% of one-star orders.
- **Revenue:** late orders made up 7.5% of delivered item revenue (about R$986,000).
- **States:** Alagoas (AL) had the highest late rate (21.4%). São Paulo (SP) had the most late orders (1,820). Rio de Janeiro (RJ) was high on both (12.1%, 1,495 late orders).
- **Repeat purchases:** 2.5% of customers with a late first order ordered again, vs. 3.0% with an on-time one.

## My recommendation
![Late orders got one star about 8 times as often as on-time orders](one_star_chart.png)
1. **Start with Rio de Janeiro.** Its late rate is well above the 6.8% overall rate, and it has 23% of all late orders.
2. **Review delivery estimates and shipping in the highest-rate states,** starting with AL and Maranhão (MA, 17.4%).
3. **Test early delay notices** to customers, and measure whether one-star reviews fall.


## SQL files
| File | What it answers |
|---|---|
| late_vs_ontime_one_star_rate.sql | Are late orders more likely to get one star? |
| Revenue_by_Delivery_Status.sql | How much revenue is on late orders? |
| Repeat_Purchase_by_First_Order_Exp.sql | Do customers return after a late first order? |
| late_rate_by_state.sql | Which states have the highest late rates? |

## How I did it
- Tools: Microsoft SQL Server (T-SQL)
- Data: Brazilian E-Commerce Public Dataset by Olist, from Kaggle: https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce
- Loaded the CSV files into a database named olist, then joined orders to reviews, items and customers.
- "Late" means delivered after the estimated delivery date.

## Limits
- The data is historical.
- The review comparison leaves out orders without reviews.
- States with fewer than 100 delivered orders are left out of the state ranking.
- The results show a link, not proof that lateness caused the difference.
- A repeat order may have been placed before the first one arrived.
- Revenue on late orders is not necessarily lost revenue.

## What I'd do next
Check whether delays start with the seller's handoff or during shipping, and compare late rates by product category.
