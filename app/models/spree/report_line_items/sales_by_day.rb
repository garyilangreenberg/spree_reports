# frozen_string_literal: true

module Spree
  module ReportLineItems
    class SalesByDay < Spree::ReportLineItem
      attribute :day,            :string
      attribute :order_count,    :integer
      attribute :revenue,        :decimal
      attribute :item_total,     :decimal
      attribute :shipment_total, :decimal
      attribute :tax_total,      :decimal
      attribute :aov,            :decimal

      # Read SELECT aliases via record[] — `record.tax_total` would call
      # Spree::Order#tax_total (an instance method needing columns we didn't
      # SELECT) instead of our aggregated alias.
      def day            = record['day'].to_s
      def order_count    = record['order_count'].to_i
      def revenue        = format_money(record['revenue'])
      def item_total     = format_money(record['item_total'])
      def shipment_total = format_money(record['shipment_total'])
      def tax_total      = format_money(record['tax_total'])
      def aov            = format_money(record['aov'])

      private

      def format_money(value)
        Spree::Money.new(value.to_f, currency: report.currency)
      end
    end
  end
end
