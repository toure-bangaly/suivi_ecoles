# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_19_121916) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "contacts", force: :cascade do |t|
    t.string "nom"
    t.string "prenom"
    t.string "tel"
    t.string "fonction"
    t.bigint "ecole_id", null: false
    t.bigint "membre_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["ecole_id"], name: "index_contacts_on_ecole_id"
    t.index ["membre_id"], name: "index_contacts_on_membre_id"
  end

  create_table "echanges", force: :cascade do |t|
    t.string "type_echan"
    t.text "note"
    t.string "nom_interlocuteur"
    t.string "resultat"
    t.datetime "date"
    t.string "prochaine_etape"
    t.bigint "ecole_id", null: false
    t.bigint "membre_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["ecole_id"], name: "index_echanges_on_ecole_id"
    t.index ["membre_id"], name: "index_echanges_on_membre_id"
  end

  create_table "ecoles", force: :cascade do |t|
    t.string "nom"
    t.string "ville"
    t.string "etape"
    t.text "motif_perte"
    t.bigint "membre_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.date "inscrite_le"
    t.string "statut"
    t.string "type_ecole"
    t.string "cycle"
    t.string "drena"
    t.integer "nombre_classes"
    t.integer "nombre_enseignants"
    t.index ["membre_id"], name: "index_ecoles_on_membre_id"
  end

  create_table "membres", force: :cascade do |t|
    t.string "nom"
    t.string "prenom"
    t.string "role"
    t.string "num"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "password_digest"
    t.index ["num"], name: "index_membres_on_num", unique: true
  end

  create_table "relances", force: :cascade do |t|
    t.date "date_prevue"
    t.string "raison"
    t.string "etat"
    t.date "date_faite"
    t.bigint "ecole_id", null: false
    t.bigint "membre_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["ecole_id"], name: "index_relances_on_ecole_id"
    t.index ["membre_id"], name: "index_relances_on_membre_id"
  end

  add_foreign_key "contacts", "ecoles"
  add_foreign_key "contacts", "membres"
  add_foreign_key "echanges", "ecoles"
  add_foreign_key "echanges", "membres"
  add_foreign_key "ecoles", "membres"
  add_foreign_key "relances", "ecoles"
  add_foreign_key "relances", "membres"
end
