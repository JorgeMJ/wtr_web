class NemoWord < ApplicationRecord
  belongs_to :nemo_child

  validates :encoded_attr, uniqueness: { scope: :nemo_child_id, allow_nil: true }
end
