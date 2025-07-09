class CreateTransactions < ActiveRecord::Migration[8.0]
  def change
    create_table :transactions do |t|
      t.references :sender_account, null: false, foreign_key: { to_table: :bank_accounts }
      t.references :beneficiary, null: false, foreign_key: { to_table: :bank_accounts }
      t.decimal :amount, precision: 15, scale: 2, null: false
      t.string :status, default: "pending" # pending, approved, rejected
      t.string :transaction_type # transfer, deposit, etc

      t.timestamps
    end
  end
end
