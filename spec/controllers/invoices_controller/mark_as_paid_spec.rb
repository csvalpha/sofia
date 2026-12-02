require 'rails_helper'

describe InvoicesController do
  describe 'POST mark_as_paid' do
    let!(:invoice) { create(:invoice) }

    let(:treasurer) { create(:user, :treasurer) }

    before { sign_in treasurer }

    it 'marks the invoice as paid' do
      post :mark_as_paid, params: { id: invoice.id }

      expect(invoice.reload.status).to eq 'paid'
      expect(response).to redirect_to(invoices_path)
    end

    it 'creates a credit mutation for the invoice user' do
      expect { post :mark_as_paid, params: { id: invoice.id } }.to change(CreditMutation, :count).by(1)
      expect(CreditMutation.last).to have_attributes(user: invoice.user, amount: invoice.amount, created_by: treasurer)
    end

    it 'does not change an invoice that is already paid' do
      invoice.update!(status: 'paid')

      expect { post :mark_as_paid, params: { id: invoice.id } }.not_to change(CreditMutation, :count)

      expect(flash[:error]).to eq 'Factuur is al betaald'
      expect(response).to redirect_to(invoices_path)
    end

    it 'is forbidden for a normal user' do
      sign_in create(:user)

      expect { post :mark_as_paid, params: { id: invoice.id } }.not_to change(CreditMutation, :count)

      expect(response).to have_http_status(:forbidden)
      expect(invoice.reload.status).to eq 'pending'
    end
  end
end
