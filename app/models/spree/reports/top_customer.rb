# frozen_string_literal: true

module Spree
  module Reports
    # Top customers by total spend in the period.
    class TopCustomer < Spree::Report
      LIMIT = 100

      def line_items_scope
        Spree::Order
          .complete
          .where(store_id: store.id, currency: currency, completed_at: date_from..date_to)
          .where.not(email: [nil, ''])
          .group(:email)
          .select(<<~SQL.squish)
            email,
            COUNT(*) AS order_count,
            SUM(total) AS revenue,
            CASE WHEN COUNT(*) > 0 THEN SUM(total) / COUNT(*) ELSE 0 END AS aov,
            MAX(completed_at) AS last_order_at
          SQL
          .order('revenue DESC')
          .limit(LIMIT)
      end
    end
  end
end
