# frozen_string_literal: true

SimpleCov.configure do
  skip '/spec/'
  skip '/lib/db_text_search/case_insensitive/abstract_adapter.rb'
  skip '/lib/db_text_search/full_text/abstract_adapter.rb'
  group 'Lib', 'lib/'
end
