# frozen_string_literal: true

$LOAD_PATH.unshift File.expand_path('../lib', __dir__)
ENV['RAILS_ENV'] = ENV['RACK_ENV'] = 'test'

if ENV['COVERAGE']
  require 'simplecov'
  SimpleCov.command_name 'RSpec'
  SimpleCov.start
end

require 'db_text_search'
require 'fileutils'

FileUtils.mkpath 'log' unless File.directory? 'log'
ActiveRecord::Base.logger = Logger.new('log/test-queries.log')

ENV['DB'] ||= 'sqlite3'
case ENV['DB']
  when 'mysql2', 'postgresql'
    system({'DB' => ENV['DB']}, 'script/create-db-users') unless ENV['CI']
    config = {
        # Host 127.0.0.1 required for default postgres installation on Ubuntu.
        host:         '127.0.0.1',
        database:     'db_text_search_gem_test',
        encoding:     'utf8',
        min_messages: 'WARNING',
        adapter:      ENV['DB'],
        username:     ENV['DB_USERNAME'] || 'db_text_search',
        password:     ENV['DB_PASSWORD'] || 'db_text_search'
    }
    ActiveRecord::Tasks::DatabaseTasks.create(config)
    ActiveRecord::Base.establish_connection(config)
  when 'sqlite3'
    ActiveRecord::Base.establish_connection(adapter: 'sqlite3', database: ':memory:')
  else
    fail "Unknown DB adapter #{ENV['DB']}"
end

def force_index
  enable_force_index, disable_force_index = DbTextSearch.match_adapter(
      ActiveRecord::Base.lease_connection,
      postgres: -> { ['SET enable_seqscan=off', 'SET enable_seqscan=on'] },
      mysql:    -> { ['SET max_seeks_for_key=1', 'SET max_seeks_for_key=18446744073709551615'] },
      sqlite:   -> {}
  )
  # PG::Result needs clearing; the result type for other adapters varies by Rails version and may not respond to it.
  execute = ->(sql) { ActiveRecord::Base.lease_connection.execute(sql).then { |r| r.clear if r.respond_to?(:clear) } }
  begin
    execute.call(enable_force_index) if enable_force_index
    yield
  ensure
    execute.call(disable_force_index) if disable_force_index
  end
end

def explain_index_expr(index_name)
  DbTextSearch.match_adapter(
      ActiveRecord::Base.lease_connection,
      mysql:    -> { /\b(ref|index|range|fulltext)\b.*\b#{Regexp.escape index_name}\b/ },
      postgres: -> { /Index (?:Only )?Scan (?:using|on) #{Regexp.escape index_name}\b/ },
      sqlite:   -> { /USING (?:COVERING )?INDEX #{Regexp.escape index_name}\b/ }
  )
end

def psql_su_cmd
  system(%q(psql postgres -c '' 2>/dev/null)) ? 'psql' : 'sudo -u postgres psql -U postgres'
end

RSpec::Matchers.define :use_index do |index_name|
  match do |scope|
    @explain = scope.explain.inspect
    expect(@explain).to match(explain_index_expr(index_name))
  end

  failure_message do |scope|
    @explain ||= scope.explain.inspect
    "expected EXPLAIN result to include #{explain_index_expr(index_name).inspect}:\n#{@explain}"
  end
end
