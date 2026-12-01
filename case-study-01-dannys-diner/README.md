
# Danny's Diner – SQL Case Study

My solutions to **Case Study #1 – Danny's Diner** from the
[8 Week SQL Challenge](https://8weeksqlchallenge.com/case-study-1/) by
[Danny Ma](https://datawithdanny.com/).

> Source: [8weeksqlchallenge.com/case-study-1](https://8weeksqlchallenge.com/case-study-1/)
> Official solutions are part of the paid *Serious SQL* course — the queries
> below are my own work.

## Dataset

Three tables in the `dannys_diner` schema:

| Table     | Columns                                   |
|-----------|-------------------------------------------|
| `sales`   | `customer_id`, `order_date`, `product_id` |
| `menu`    | `product_id`, `product_name`, `price`     |
| `members` | `customer_id`, `join_date`                |

## Dialect

PostgreSQL 13 (same as the DB Fiddle provided in the challenge).

## Questions & approach

| # | Question | Key technique |
|---|----------|---------------|
| 1 | Total amount per customer | `JOIN` + `SUM` |
| 2 | Visit days per customer | `COUNT(DISTINCT order_date)` |
| 3 | First item per customer | `ROW_NUMBER()` + tie-breaker |
| 4 | Most purchased item overall | `GROUP BY` + `ORDER BY … DESC LIMIT 1` |
| 5 | Most popular item per customer | `ROW_NUMBER()` over aggregated counts |
| 6 | First item after joining | `ROW_NUMBER()` with `order_date ASC` |
| 7 | Last item before joining | `ROW_NUMBER()` with `order_date DESC` |
| 8 | Items & amount before joining | `JOIN` + `WHERE` + aggregates |
| 9 | Points (sushi 2x) | `SUM` + `CASE WHEN` |
| 10 | Points with first-week 2x rule | `CASE WHEN` + `INTERVAL` |

### Notes on interpretation

- **Data has day-level precision.** When a customer bought several items on
  the same day, "first" / "last" is ambiguous. I use `product_id` as a
  deterministic tie-breaker (`ROW_NUMBER() … ORDER BY date, product_id`).
  Switch to `RANK()` if you want to keep all tied rows.
- **Q6:** `>= join_date` — the join day itself counts as "after becoming
  a member".
- **Q7:** `< join_date` — strictly before joining.
- **Q10:** I use the *full* rule set — 2x on everything during the first
  week, and sushi keeps its 2x multiplier outside week 1 as well. The
  simplified variant (1x everywhere outside week 1) would yield lower
  totals; the difference is documented in the SQL comments.

## Files

- `dannys_diner.sql` – all 10 case study questions, commented.

## How to run

Load the sample data from the
[challenge page](https://8weeksqlchallenge.com/case-study-1/) (or the embedded
DB Fiddle), then run the queries in `dannys_diner.sql` against the
`dannys_diner` schema.

## License / attribution

Solutions are my own. The case study, dataset and problem statement belong to
Danny Ma / [Data With Danny](https://datawithdanny.com/) and are used here
under the challenge's encouragement to share solutions publicly.
