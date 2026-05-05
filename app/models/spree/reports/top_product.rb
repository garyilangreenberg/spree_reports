# frozen_string_literal: true

module Spree
  module Reports
    # Top-selling products by revenue in the period.
    class TopProduct < Spree::Report
      LIMIT = 100

      def line_items_scope
        Spree::LineItem
          .joins(:order, variant: :product)
          .where(spree_orders: {
                   store_id: store.id,
                   state: 'complete',
                   currency: currency,
                   completed_at: date_from..date_to
                 })
          .group('spree_products.id', 'spree_products.name')
          .select(<<~SQL.squish)
            spree_products.id AS product_id,
            spree_products.name AS product_name,
            SUM(spree_line_items.quantity) AS units_sold,
            SUM(spree_line_items.quantity * spree_line_items.price) AS revenue,
            COUNT(DISTINCT spree_line_items.order_id) AS order_count
          SQL
          .order('revenue DESC')
          .limit(LIMIT)
      end
    end
  end
end
