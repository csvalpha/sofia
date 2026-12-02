require 'rails_helper'

describe InvoicesController do
  describe 'POST mark_as_paid' do
    let(:invoice) { create(:invoice) }

    it 'marks the invoice as paid' do
      sign_in create(:user, :treasurer)
      post :mark_as_paid, params: { id: invoice.id }

      expect(invoice.reload.status).to eq 'paid'
      expect(response).to redirect_to(invoices_path)
    end

    it 'does not change an invoice that is already paid' do
      invoice.update!(status: 'paid')
      sign_in create(:user, :treasurer)
      post :mark_as_paid, params: { id: invoice.id }

      expect(flash[:error]).to eq 'Factuur is al betaald'
      expect(response).to redirect_to(invoices_path)
    end

    it 'is forbidden for a normal user' do
      sign_in create(:user)
      post :mark_as_paid, params: { id: invoice.id }

      expect(response).to have_http_status(:forbidden)
      expect(invoice.reload.status).to eq 'pending'
    end
  end
end
