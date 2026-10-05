class Word < ApplicationRecord
    belongs_to :child
    validates :encoded_attr, uniqueness: { scope: :child_id, allow_nil: true }
end
