# frozen_string_literal: true

module Spree
  module Reports
    # Carts that progressed past the cart step but never completed.
    # Useful for recovery campaigns.
    class AbandonedCart < Spree::Report
      ABANDON_AFTER_HOURS = 1

      def line_items_scope
        Spree::Order
          .where(store_id: store.id, currency: currency)
          .where.not(state: %w[complete canceled])
          .where(updated_at: date_from..date_to)
          .where('updated_at < ?', ABANDON_AFTER_HOURS.hours.ago)
          .where('item_total > 0')
          .order(updated_at: :desc)
          .limit(500)
      end
    end
  end
end
