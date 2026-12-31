class CreateJobsAndFeedback < ActiveRecord::Migration[8.1]
  def change
    create_table :jobs do |t|
      t.references :account, null: false, foreign_key: true
      t.string :title, null: false
      t.text :description
      t.timestamps
    end

    create_table :job_members do |t|
      t.references :job, null: false, foreign_key: true, index: false
      t.references :user, null: false, foreign_key: true
      t.string :role, null: false
      t.timestamps
      t.index [ :job_id, :user_id ], unique: true
    end

    create_table :rounds do |t|
      t.references :job, null: false, foreign_key: true
      t.string :name, null: false
      t.integer :position, null: false
      t.timestamps
    end

    create_table :round_reviewers do |t|
      t.references :round, null: false, foreign_key: true, index: false
      t.references :user, null: false, foreign_key: true
      t.timestamps
      t.index [ :round_id, :user_id ], unique: true
    end

    create_table :round_shares do |t|
      t.references :round, null: false, foreign_key: true, index: false
      t.references :viewer_round, null: false, foreign_key: { to_table: :rounds }
      t.timestamps
      t.index [ :round_id, :viewer_round_id ], unique: true
    end

    create_table :metrics do |t|
      t.references :job, null: false, foreign_key: true
      t.string :name, null: false
      t.integer :weight, null: false
      t.timestamps
    end

    create_table :questions do |t|
      t.references :metric, null: false, foreign_key: true
      t.text :text, null: false
      t.boolean :required, null: false, default: false
      t.timestamps
    end

    create_table :candidates do |t|
      t.references :job, null: false, foreign_key: true
      t.references :round, null: false, foreign_key: true
      t.string :name, null: false
      t.string :email
      t.string :phone
      t.string :linkedin_url
      t.string :portfolio_url
      t.datetime :rejected_at
      t.timestamps
    end

    create_table :evaluations do |t|
      t.references :candidate, null: false, foreign_key: true, index: false
      t.references :round, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.integer :status
      t.text :overall_note
      t.datetime :submitted_at
      t.timestamps
      t.index [ :candidate_id, :round_id, :user_id ], unique: true
    end

    create_table :scores do |t|
      t.references :evaluation, null: false, foreign_key: true, index: false
      t.references :metric, null: false, foreign_key: true
      t.integer :value
      t.text :note
      t.timestamps
      t.index [ :evaluation_id, :metric_id ], unique: true
      t.check_constraint "value BETWEEN 1 AND 5", name: "scores_value_range"
    end

    create_table :question_notes do |t|
      t.references :evaluation, null: false, foreign_key: true, index: false
      t.references :question, null: false, foreign_key: true
      t.text :note
      t.timestamps
      t.index [ :evaluation_id, :question_id ], unique: true
    end

    create_table :invitations do |t|
      t.references :job, null: false, foreign_key: true, index: false
      t.references :invited_by, null: false, foreign_key: { to_table: :users }
      t.string :email_address, null: false
      t.string :role, null: false
      t.json :round_ids, null: false, default: []
      t.datetime :accepted_at
      t.timestamps
      t.index [ :job_id, :email_address ], unique: true
    end
  end
end
