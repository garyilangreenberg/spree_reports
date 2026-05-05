# frozen_string_literal: true

module Spree
  module ReportLineItems
    class AbandonedCart < Spree::ReportLineItem
      attribute :order_number, :string
      attribute :email,        :string
      attribute :state,        :string
      attribute :item_total,   :decimal
      attribute :item_count,   :integer
      attribute :last_active,  :string

      def order_number = record.number
      def email        = record.email.to_s
      def state        = record.state.to_s
      def item_total   = Spree::Money.new(record.item_total.to_f, currency: report.currency)
      def item_count   = record.line_items.sum(:quantity)
      def last_active  = record.updated_at.strftime('%Y-%m-%d %H:%M')
    end
  end
end
