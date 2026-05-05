# frozen_string_literal: true

require_relative 'lib/spree_reports/version'

Gem::Specification.new do |s|
  s.name        = 'spree_reports'
  s.version     = SpreeReports::VERSION
  s.summary     = 'Extra ecommerce reports + dashboard for Spree Commerce'
  s.description = 'Adds Sales by Day, Top Products, Top Customers, and ' \
                  'Abandoned Carts reports plus a chartkick-powered admin ' \
                  'dashboard with preset date filters and CSV export.'
  s.license     = 'BSD-3-Clause'

  s.author      = 'Uni-Tech Holdings'
  s.email       = 'dev@uth.co.za'
  s.homepage    = 'https://github.com/uth/spree_reports'

  s.required_ruby_version = '>= 3.2.0'

  s.files       = Dir['{app,config,db,lib}/**/*', 'LICENSE', 'README.md']
  s.require_paths = ['lib']

  s.add_dependency 'spree_core',  '>= 5.4.0', '< 6.0'
  s.add_dependency 'spree_admin', '>= 5.4.0', '< 6.0'
  s.add_dependency 'chartkick',   '>= 5.0'

  s.add_development_dependency 'rspec-rails'
end
