class CreateBeneficiaries < ActiveRecord::Migration[8.0]
  def change
    create_table :beneficiaries do |t|
      t.references :client, null: false, foreign_key: true
      t.references :bank_account, null: false, foreign_key: true
      t.string :name
      t.string :account_number
      t.boolean :approved, default: false

      t.timestamps
    end
  end
end
