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

ActiveRecord::Schema[8.1].define(version: 2026_12_30_234505) do
  create_table "accounts", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "candidates", force: :cascade do |t|
    t.integer "job_id", null: false
    t.integer "round_id", null: false
    t.string "name", null: false
    t.string "email"
    t.string "phone"
    t.string "linkedin_url"
    t.string "portfolio_url"
    t.datetime "rejected_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["job_id"], name: "index_candidates_on_job_id"
    t.index ["round_id"], name: "index_candidates_on_round_id"
  end

  create_table "evaluations", force: :cascade do |t|
    t.integer "candidate_id", null: false
    t.integer "round_id", null: false
    t.integer "user_id", null: false
    t.integer "status"
    t.text "overall_note"
    t.datetime "submitted_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["candidate_id", "round_id", "user_id"], name: "index_evaluations_on_candidate_id_and_round_id_and_user_id", unique: true
    t.index ["round_id"], name: "index_evaluations_on_round_id"
    t.index ["user_id"], name: "index_evaluations_on_user_id"
  end

  create_table "invitations", force: :cascade do |t|
    t.integer "job_id", null: false
    t.integer "invited_by_id", null: false
    t.string "email_address", null: false
    t.string "role", null: false
    t.json "round_ids", default: [], null: false
    t.datetime "accepted_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["invited_by_id"], name: "index_invitations_on_invited_by_id"
    t.index ["job_id", "email_address"], name: "index_invitations_on_job_id_and_email_address", unique: true
  end

  create_table "job_members", force: :cascade do |t|
    t.integer "job_id", null: false
    t.integer "user_id", null: false
    t.string "role", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["job_id", "user_id"], name: "index_job_members_on_job_id_and_user_id", unique: true
    t.index ["user_id"], name: "index_job_members_on_user_id"
  end

  create_table "jobs", force: :cascade do |t|
    t.integer "account_id", null: false
    t.string "title", null: false
    t.text "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_jobs_on_account_id"
  end

  create_table "metrics", force: :cascade do |t|
    t.integer "job_id", null: false
    t.string "name", null: false
    t.integer "weight", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["job_id"], name: "index_metrics_on_job_id"
  end

  create_table "question_notes", force: :cascade do |t|
    t.integer "evaluation_id", null: false
    t.integer "question_id", null: false
    t.text "note"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["evaluation_id", "question_id"], name: "index_question_notes_on_evaluation_id_and_question_id", unique: true
    t.index ["question_id"], name: "index_question_notes_on_question_id"
  end

  create_table "questions", force: :cascade do |t|
    t.integer "metric_id", null: false
    t.text "text", null: false
    t.boolean "required", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["metric_id"], name: "index_questions_on_metric_id"
  end

  create_table "round_reviewers", force: :cascade do |t|
    t.integer "round_id", null: false
    t.integer "user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["round_id", "user_id"], name: "index_round_reviewers_on_round_id_and_user_id", unique: true
    t.index ["user_id"], name: "index_round_reviewers_on_user_id"
  end

  create_table "round_shares", force: :cascade do |t|
    t.integer "round_id", null: false
    t.integer "viewer_round_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["round_id", "viewer_round_id"], name: "index_round_shares_on_round_id_and_viewer_round_id", unique: true
    t.index ["viewer_round_id"], name: "index_round_shares_on_viewer_round_id"
  end

  create_table "rounds", force: :cascade do |t|
    t.integer "job_id", null: false
    t.string "name", null: false
    t.integer "position", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["job_id"], name: "index_rounds_on_job_id"
  end

  create_table "scores", force: :cascade do |t|
    t.integer "evaluation_id", null: false
    t.integer "metric_id", null: false
    t.integer "value"
    t.text "note"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["evaluation_id", "metric_id"], name: "index_scores_on_evaluation_id_and_metric_id", unique: true
    t.index ["metric_id"], name: "index_scores_on_metric_id"
    t.check_constraint "value BETWEEN 1 AND 5", name: "scores_value_range"
  end

  create_table "sessions", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "ip_address"
    t.string "user_agent"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.integer "account_id", null: false
    t.string "name", null: false
    t.string "email_address", null: false
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_users_on_account_id"
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "candidates", "jobs"
  add_foreign_key "candidates", "rounds"
  add_foreign_key "evaluations", "candidates"
  add_foreign_key "evaluations", "rounds"
  add_foreign_key "evaluations", "users"
  add_foreign_key "invitations", "jobs"
  add_foreign_key "invitations", "users", column: "invited_by_id"
  add_foreign_key "job_members", "jobs"
  add_foreign_key "job_members", "users"
  add_foreign_key "jobs", "accounts"
  add_foreign_key "metrics", "jobs"
  add_foreign_key "question_notes", "evaluations"
  add_foreign_key "question_notes", "questions"
  add_foreign_key "questions", "metrics"
  add_foreign_key "round_reviewers", "rounds"
  add_foreign_key "round_reviewers", "users"
  add_foreign_key "round_shares", "rounds"
  add_foreign_key "round_shares", "rounds", column: "viewer_round_id"
  add_foreign_key "rounds", "jobs"
  add_foreign_key "scores", "evaluations"
  add_foreign_key "scores", "metrics"
  add_foreign_key "sessions", "users"
  add_foreign_key "users", "accounts"
end
