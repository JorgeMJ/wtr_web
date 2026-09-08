class Word < ApplicationRecord
    belongs_to :child
    validates :word, uniqueness: {scope: :child_id}
    validates :encoded_attr, uniqueness: { scope: :child_id, allow_nil: true }
end
