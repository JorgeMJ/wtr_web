class BackfillEncodedAttrAndAddIndex < ActiveRecord::Migration[7.1]
  def up
    # Add column if it doesn't exist (for fresh databases)
    unless column_exists?(:words, :encoded_attr)
      add_column :words, :encoded_attr, :string
    else
      # For existing databases, use raw SQL to alter constraints reliably
      # 1. Drop default
      execute "ALTER TABLE words ALTER COLUMN encoded_attr DROP DEFAULT"
      
      # 2. Allow NULL
      execute "ALTER TABLE words ALTER COLUMN encoded_attr DROP NOT NULL"
      
      # 3. Backfill: set empty strings to NULL
      execute "UPDATE words SET encoded_attr = NULL WHERE encoded_attr = '' OR encoded_attr IS NULL"
    end

    # Create unique index (will exclude NULLs naturally)
    unless index_exists?(:words, [:child_id, :encoded_attr], name: 'index_words_on_child_id_and_encoded_attr')
      add_index :words, [:child_id, :encoded_attr], unique: true, name: 'index_words_on_child_id_and_encoded_attr'
    end
  end

  def down
    if index_exists?(:words, [:child_id, :encoded_attr], name: 'index_words_on_child_id_and_encoded_attr')
      remove_index :words, name: 'index_words_on_child_id_and_encoded_attr'
    end

    # Restore to previous state (NOT NULL with default empty string)
    execute "ALTER TABLE words ALTER COLUMN encoded_attr SET DEFAULT ''"
    execute "ALTER TABLE words ALTER COLUMN encoded_attr SET NOT NULL"
  end
end
