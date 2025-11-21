class CreateFeeds < ActiveRecord::Migration[7.2]
  def change
    create_table :feeds do |t|
      t.string :name, null: false
      t.string :url, null: false
      t.text :description
      t.datetime :last_fetched_at

      t.timestamps
    end

    add_index :feeds, :url, unique: true
  end
end
