class RemoveIndexWordsOnChildId < ActiveRecord::Migration[7.1]
  def change
     remove_index :words, name: "index_words_on_child_id"
     remove_index :nemo_words, name: "index_nemo_words_on_nemo_child_id"
  end
end
