class Ecole < ApplicationRecord
  belongs_to :membre, optional: true
  has_many :contacts
  has_many :echanges
  has_many :relances
end
