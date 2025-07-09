class CreateClients < ActiveRecord::Migration[8.0]
  def change
    create_table :clients do |t|
      t.string :name, null: false
      t.string :email, null: false
      t.string :password_digest, null: false
      t.string :role, null: false, default: 'client' # allowed values will be client and admin


      t.timestamps
    end
    add_index :clients, :email, unique: true
  end
end
