class AddBeneficiaryToTransactions < ActiveRecord::Migration[8.0]
  def change
    add_reference :transactions, :beneficiary, null: false, foreign_key: true
  end
end
