class AddEncodedAttrToNemoWords < ActiveRecord::Migration[7.1]
  def up
    # Add column if it doesn't exist (for fresh databases)
    unless column_exists?(:nemo_words, :encoded_attr)
      add_column :nemo_words, :encoded_attr, :string
    end

    # Backfill: set all encoded_attr to NULL (fresh start)
    execute "UPDATE nemo_words SET encoded_attr = NULL WHERE encoded_attr IS NULL OR encoded_attr = ''"

    # Drop the old unique index on (nemo_child_id, word)
    if index_exists?(:nemo_words, [:nemo_child_id, :word], name: 'index_nemo_words_on_nemo_child_id_and_word')
      remove_index :nemo_words, name: 'index_nemo_words_on_nemo_child_id_and_word'
    end

    # Create new unique index on (nemo_child_id, encoded_attr)
    # This will exclude NULLs naturally, allowing multiple records with NULL encoded_attr
    unless index_exists?(:nemo_words, [:nemo_child_id, :encoded_attr], name: 'index_nemo_words_on_nemo_child_id_and_encoded_attr')
      add_index :nemo_words, [:nemo_child_id, :encoded_attr], unique: true, name: 'index_nemo_words_on_nemo_child_id_and_encoded_attr'
    end
  end

  def down
    # Drop the new index
    if index_exists?(:nemo_words, [:nemo_child_id, :encoded_attr], name: 'index_nemo_words_on_nemo_child_id_and_encoded_attr')
      remove_index :nemo_words, name: 'index_nemo_words_on_nemo_child_id_and_encoded_attr'
    end

    # Restore the old unique index on (nemo_child_id, word)
    unless index_exists?(:nemo_words, [:nemo_child_id, :word], name: 'index_nemo_words_on_nemo_child_id_and_word')
      add_index :nemo_words, [:nemo_child_id, :word], unique: true, name: 'index_nemo_words_on_nemo_child_id_and_word'
    end

    # Remove the encoded_attr column
    if column_exists?(:nemo_words, :encoded_attr)
      remove_column :nemo_words, :encoded_attr, :string
    end
  end
end
