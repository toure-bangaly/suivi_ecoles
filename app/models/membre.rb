class Membre < ApplicationRecord
    has_many :contacts
    has_many :echanges
    has_many :relances
end
