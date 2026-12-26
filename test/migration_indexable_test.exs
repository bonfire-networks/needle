defmodule Needle.Migration.IndexableTest do
  @moduledoc """
  Indexes are built `CONCURRENTLY` by default, which can't run in a transaction. Ecto opens one for each migration, and another to hold its migration lock, which the build would wait for forever.
  """
  use ExUnit.Case, async: true
  @moduletag :backend

  defmodule IndexMigration do
    use Ecto.Migration
    use Needle.Migration.Indexable

    def change, do: create_index_for_pointer(:my_table, :subject_id)
  end

  test "a migration that uses it runs without a transaction and without the migration lock" do
    assert IndexMigration.__migration__()[:disable_ddl_transaction] == true
    assert IndexMigration.__migration__()[:disable_migration_lock] == true
  end
end
