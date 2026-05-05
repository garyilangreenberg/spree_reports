# frozen_string_literal: true

module Spree
  module ReportLineItems
    class TopCustomer < Spree::ReportLineItem
      attribute :email,         :string
      attribute :order_count,   :integer
      attribute :revenue,       :decimal
      attribute :aov,           :decimal
      attribute :last_order_at, :string

      def email         = record['email'].to_s
      def order_count   = record['order_count'].to_i
      def revenue       = Spree::Money.new(record['revenue'].to_f, currency: report.currency)
      def aov           = Spree::Money.new(record['aov'].to_f,     currency: report.currency)
      def last_order_at = record['last_order_at']&.strftime('%Y-%m-%d %H:%M').to_s
    end
  end
end
