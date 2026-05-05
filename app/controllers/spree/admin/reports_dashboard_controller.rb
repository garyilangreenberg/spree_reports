# frozen_string_literal: true

module Spree
  module Admin
    class ReportsDashboardController < Spree::Admin::BaseController
      def index
        @range_preset = (params[:preset].presence || 'last_30_days').to_s
        @date_from, @date_to = resolve_range(@range_preset, params[:from], params[:to])
        @currency = current_store.default_currency

        @sales_by_day  = aggregate_sales_by_day
        @top_products  = aggregate_top_products
        @top_customers = aggregate_top_customers

        @summary = {
          revenue: @sales_by_day.sum { |r| r['revenue'].to_f },
          orders:  @sales_by_day.sum { |r| r['order_count'].to_i },
          aov:     compute_aov(@sales_by_day)
        }

        respond_to do |format|
          format.html
          format.csv { send_data render_csv, filename: "dashboard-#{@date_from.to_date}-#{@date_to.to_date}.csv" }
        end
      end

      private

      def resolve_range(preset, from, to)
        tz = current_store.preferred_timezone.presence || 'UTC'
        now = Time.current.in_time_zone(tz)
        case preset
        when 'today'        then [now.beginning_of_day, now.end_of_day]
        when 'last_7_days'  then [(now - 6.days).beginning_of_day, now.end_of_day]
        when 'this_month'   then [now.beginning_of_month, now.end_of_day]
        when 'last_month'   then [(now - 1.month).beginning_of_month, (now - 1.month).end_of_month]
        when 'this_year'    then [now.beginning_of_year, now.end_of_day]
        when 'custom'       then [Time.zone.parse(from.to_s).beginning_of_day, Time.zone.parse(to.to_s).end_of_day]
        else                     [(now - 29.days).beginning_of_day, now.end_of_day] # last_30_days default
        end
      rescue ArgumentError, TypeError
        now = Time.current
        [(now - 29.days).beginning_of_day, now.end_of_day]
      end

      def base_orders_scope
        Spree::Order.complete.where(
          store_id: current_store.id,
          currency: @currency,
          completed_at: @date_from..@date_to
        )
      end

      def aggregate_sales_by_day
        ActiveRecord::Base.connection.select_all(
          base_orders_scope
            .group("DATE(completed_at)")
            .select("DATE(completed_at) AS day, COUNT(*) AS order_count, SUM(total) AS revenue")
            .order("day ASC")
            .to_sql
        ).to_a
      end

      def aggregate_top_products
        Spree::LineItem
          .joins(:order, variant: :product)
          .where(spree_orders: { store_id: current_store.id, state: 'complete', currency: @currency, completed_at: @date_from..@date_to })
          .group('spree_products.name')
          .select('spree_products.name AS product_name, SUM(spree_line_items.quantity) AS units_sold, SUM(spree_line_items.quantity * spree_line_items.price) AS revenue')
          .order('revenue DESC')
          .limit(10)
      end

      def aggregate_top_customers
        base_orders_scope
          .where.not(email: [nil, ''])
          .group(:email)
          .select('email, COUNT(*) AS order_count, SUM(total) AS revenue')
          .order('revenue DESC')
          .limit(10)
      end

      def compute_aov(rows)
        revenue = rows.sum { |r| r['revenue'].to_f }
        orders  = rows.sum { |r| r['order_count'].to_i }
        orders.positive? ? (revenue / orders).round(2) : 0.0
      end

      def render_csv
        require 'csv'
        CSV.generate do |csv|
          csv << ['Day', 'Orders', 'Revenue']
          @sales_by_day.each { |r| csv << [r['day'], r['order_count'], r['revenue']] }
        end
      end
    end
  end
end
