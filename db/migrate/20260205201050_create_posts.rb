class CreatePosts < ActiveRecord::Migration[8.1]
  def change
    create_table :posts do |t|
      t.string :title, null: false
      t.text :symptoms
      t.text :investigation
      t.text :root_cause
      t.text :solution
      t.integer :status, null: false, default: 0
      t.references :category, null: false, foreign_key: true

      t.timestamps
    end

    add_index :posts, :status
  end
end
