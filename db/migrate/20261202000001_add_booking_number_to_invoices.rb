class AddBookingNumberToInvoices < ActiveRecord::Migration[7.2]
  def change
    add_column :invoices, :booking_number, :string
  end
end
