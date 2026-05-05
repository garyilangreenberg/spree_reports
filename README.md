# Spree Reports

Adds four useful ecommerce reports plus a chartkick-powered dashboard to Spree admin.

## Reports

Each subclasses `Spree::Report` so you get the standard async generation, CSV attachment, email-on-complete, and admin UI for free.

| Report | What it shows | Export |
|---|---|---|
| Sales by Day | Revenue, order count, AOV per day in the period | CSV |
| Top Products | Best-selling products by revenue | CSV |
| Top Customers | Highest-value customers by spend | CSV |
| Abandoned Carts | Orders with items that never completed | CSV |

Generate from **Admin → Reports → New Report → \<type\>**.

## Dashboard

`/admin/reports_dashboard` — at-a-glance view with:

- Summary cards: revenue, order count, AOV
- Sales-over-time line chart (chartkick)
- Top 10 products table
- Top 10 customers table
- Date presets: today / 7d / 30d / this month / last month / this year / custom
- Export current view as CSV

## Install

```ruby
gem 'spree_reports', git: 'https://github.com/uth/spree_reports.git'
```

No migration — uses Spree's existing `spree_reports` table. Just bundle and restart.

## License

BSD-3-Clause.
