class CreateBankAccounts < ActiveRecord::Migration[8.0]
  def change
    create_table :bank_accounts do |t|
      t.string :account_number
      t.string :account_type
      t.decimal :balance
      t.references :client, null: false, foreign_key: true

      t.timestamps
    end
  end
end
