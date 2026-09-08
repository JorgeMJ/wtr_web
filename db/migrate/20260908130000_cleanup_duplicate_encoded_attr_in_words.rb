class CleanupDuplicateEncodedAttrInWords < ActiveRecord::Migration[7.1]
  def up
    # Step 1: Ensure column allows NULL (drop NOT NULL constraint if present)
    begin
      execute "ALTER TABLE words ALTER COLUMN encoded_attr DROP NOT NULL"
    rescue => e
      Rails.logger.warn "Could not drop NOT NULL constraint: #{e.message}"
    end

    # Step 2: Convert all empty strings to NULL
    execute "UPDATE words SET encoded_attr = NULL WHERE encoded_attr = '' OR encoded_attr IS NULL"

    # Step 3: Delete duplicate (child_id, NULL) pairs
    # Keep only one record per child_id where encoded_attr is NULL
    # Use window function to identify duplicates and delete all but the first (min id)
    execute <<~SQL
      DELETE FROM words
      WHERE id IN (
        SELECT id FROM (
          SELECT id,
                 ROW_NUMBER() OVER (PARTITION BY child_id ORDER BY id) as rn
          FROM words 
          WHERE encoded_attr IS NULL
        ) duplicates
        WHERE rn > 1
      )
    SQL

    # Step 4: Create unique index (will now succeed because duplicates are gone and NULLs are excluded)
    unless index_exists?(:words, [:child_id, :encoded_attr], name: 'index_words_on_child_id_and_encoded_attr')
      add_index :words, [:child_id, :encoded_attr], unique: true, name: 'index_words_on_child_id_and_encoded_attr'
    end
  end

  def down
    # Remove the index
    if index_exists?(:words, [:child_id, :encoded_attr], name: 'index_words_on_child_id_and_encoded_attr')
      remove_index :words, name: 'index_words_on_child_id_and_encoded_attr'
    end
  end
end
