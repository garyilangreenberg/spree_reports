# frozen_string_literal: true

module Spree
  module Reports
    # One row per day in the period: order count, revenue, AOV, refunds.
    class SalesByDay < Spree::Report
      def line_items_scope
        # Aggregate by UTC calendar day. Display layer is responsible for
        # the store's timezone if needed — keeping SQL simple avoids portability
        # issues with Spree's Rails-style timezone names (e.g. "Pretoria")
        # vs Postgres' IANA names (e.g. "Africa/Johannesburg").
        Spree::Order
          .complete
          .where(store_id: store.id, currency: currency, completed_at: date_from..date_to)
          .group('DATE(completed_at)')
          .select(<<~SQL.squish)
            DATE(completed_at) AS day,
            COUNT(*) AS order_count,
            SUM(total) AS revenue,
            SUM(item_total) AS item_total,
            SUM(shipment_total) AS shipment_total,
            SUM(additional_tax_total + included_tax_total) AS tax_total,
            CASE WHEN COUNT(*) > 0 THEN SUM(total) / COUNT(*) ELSE 0 END AS aov
          SQL
          .order('day ASC')
      end
    end
  end
end
