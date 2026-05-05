# frozen_string_literal: true

module SpreeReports
  class Engine < Rails::Engine
    engine_name 'spree_reports'

    config.autoload_paths += %W[#{config.root}/lib]

    initializer 'spree_reports.add_routes', after: :add_routing_paths do |app|
      app.routes.append do
        get '/admin/reports_dashboard',
            to: 'spree/admin/reports_dashboard#index',
            as: :admin_reports_dashboard
      end
    end

    # Append our report classes to the Spree reports registry. Spree resets
    # this array inside its own after_initialize, so we must run AFTER it.
    # Class names are singular because Spree's ReportsController calls
    # `report_type.classify` on the URL param, which singularizes.
    config.after_initialize do
      Rails.application.config.spree.reports ||= []
      [
        Spree::Reports::SalesByDay,
        Spree::Reports::TopProduct,
        Spree::Reports::TopCustomer,
        Spree::Reports::AbandonedCart
      ].each do |klass|
        Rails.application.config.spree.reports << klass unless Rails.application.config.spree.reports.include?(klass)
      end
    end

    config.to_prepare do
      Dir.glob(SpreeReports::Engine.root.join('app/**/*_decorator*.rb')).each do |c|
        Rails.configuration.cache_classes ? require(c) : load(c)
      end
    end
  end
end
