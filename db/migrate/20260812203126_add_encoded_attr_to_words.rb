class AddEncodedAttrToWords < ActiveRecord::Migration[7.1]
  def change
    add_column :words, :encoded_attr, :string, null: false, default: ''
    # Index is added in a later migration after cleanup of duplicates
  end
end
