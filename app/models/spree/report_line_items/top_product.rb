# frozen_string_literal: true

module Spree
  module ReportLineItems
    class TopProduct < Spree::ReportLineItem
      attribute :product_name, :string
      attribute :units_sold,   :integer
      attribute :order_count,  :integer
      attribute :revenue,      :decimal

      def product_name = record['product_name'].to_s
      def units_sold   = record['units_sold'].to_i
      def order_count  = record['order_count'].to_i
      def revenue      = Spree::Money.new(record['revenue'].to_f, currency: report.currency)
    end
  end
end
