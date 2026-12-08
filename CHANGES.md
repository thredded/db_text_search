## Unreleased

## v2.0.0

* **Breaking** Requires Ruby 3.4+ and ActiveRecord 8.0+. Use v1.x for older versions of Ruby or Rails.
* We test on Rails 8.0, 8.1 and (informationally) Rails main, with Ruby 3.4 and 4.0.
* No longer uses the soft-deprecated `ActiveRecord::Base.connection`.
* CI moved from Travis to GitHub Actions; development dependencies (rubocop, database gems, rake, rspec,
  simplecov) updated to recent versions.

## v1.1.0

* Allow Ruby 4.0.x and add Rails 8.1 test coverage.
* Keep SQLite prefix searches fully compatibile with newer ActiveRecord by quoting the
  LIKE pattern as a SQL literal.
* This will be the last version that supports legacy rails / ruby versions

## v1.0.0

* We test on Rails 5.2, 6.0, 6.1, 7.0, so we're pretty sure these work.
* We test on Rails main, to find out about any impacts of new changes, this doesn't mean we know that 7.1 is supported yet.
* We no longer test on Rails < 5.2, so please use v0.3.2 or lower for guaranteed Rails 4.2 etc (however we haven't yet removed it from the gemspec, because it might still work)

## v0.3.2

* Allow Ruby 3.0

## v0.3.1

* Rails 6 support.
  [ff16189f](https://github.com/thredded/db_text_search/commit/ff16189fdc7b1bf7b66e4bedc27483aaf3e75414)

## v0.3.0

* **Feature** Case insensitive sorting via the new `CaseInsensitive#column_for_order(asc_or_desc)` method. Use it like `SomeModel.some_scope.order(CaseInsensitive.new(SomeModel, :some_field).column_for_order(:asc))`

## v0.2.2

* Raises a more helpful error if the column is not found when calling
  `DbTextSearch::CaseInsensitive`.

## v0.2.1

* Support for PostGIS adapters.
  [#2](https://github.com/thredded/db_text_search/issues/2)

## v0.2.0

* **Feature** Prefix matching via the new `CaseInsensitive#prefix` method.
* PostgreSQL CI index now uses the `text_pattern_ops` [opclass] by default (for prefix matching).
* Renamed `CaseInsensitiveEq` to `CaseInsensitive`, and `#find` to `#in`.
* Renamed `FullTextSearch` to `FullText`, and `#find` to `#search`.

[opclass]: http://www.postgresql.org/docs/9.5/static/indexes-opclass.html

## v0.1.2

Tightened the API. Improved documentation.

## v0.1.1

Initial release.
