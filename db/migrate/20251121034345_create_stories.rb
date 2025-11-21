class CreateStories < ActiveRecord::Migration[7.2]
  def change
    create_table :stories do |t|
      t.references :feed, null: false, foreign_key: true
      t.string :title, null: false
      t.string :url
      t.text :content
      t.datetime :published_at
      t.string :guid
      t.string :author

      t.timestamps
    end

    add_index :stories, [:feed_id, :guid], unique: true
    add_index :stories, :published_at
  end
end
