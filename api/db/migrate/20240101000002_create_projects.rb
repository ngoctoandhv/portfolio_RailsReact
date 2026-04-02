class CreateProjects < ActiveRecord::Migration[8.0]
  def change
    create_table :projects do |t|
      t.string :name, null: false
      t.text :description
      t.string :url
      t.string :tech_stack
      t.integer :position, default: 0
      t.boolean :is_featured, default: false
      t.string :slug

      t.timestamps
    end

    add_index :projects, :slug, unique: true
    add_index :projects, :position
    add_index :projects, :is_featured
  end
end
