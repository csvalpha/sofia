require 'rails_helper'

describe InvoicesController do
  describe 'PATCH book' do
    let!(:invoice) { create(:invoice, status: 'paid') }

    it 'stores the booking number and sets the status to booked' do
      sign_in create(:user, :treasurer)
      patch :book, params: { id: invoice.id, invoice: { booking_number: ' 2026-123 ' } }

      expect(invoice.reload).to have_attributes(booking_number: '2026-123', status: 'booked')
    end

    it 'does not book without a booking number' do
      sign_in create(:user, :treasurer)
      patch :book, params: { id: invoice.id, invoice: { booking_number: ' ' } }

      expect(invoice.reload.status).to eq 'paid'
    end

    it 'does not book an unpaid invoice' do
      unpaid = create(:invoice)
      sign_in create(:user, :treasurer)
      patch :book, params: { id: unpaid.id, invoice: { booking_number: '1' } }

      expect(unpaid.reload.status).to eq 'pending'
    end

    it 'is forbidden for a normal user' do
      sign_in create(:user)
      patch :book, params: { id: invoice.id, invoice: { booking_number: '1' } }

      expect(response).to have_http_status(:forbidden)
    end
  end
end
