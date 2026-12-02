require 'rails_helper'

describe InvoicesController do
  describe 'POST mark_as_paid' do
    let!(:invoice) { create(:invoice) }

    it 'marks the invoice as paid and creates a credit mutation' do
      treasurer = create(:user, :treasurer)
      sign_in treasurer

      expect { post :mark_as_paid, params: { id: invoice.id } }.to change(CreditMutation, :count).by(1)
      mutation = CreditMutation.last
      expect(mutation.user).to eq invoice.user
      expect(mutation.amount).to eq invoice.amount
      expect(mutation.created_by).to eq treasurer

      expect(invoice.reload.status).to eq 'paid'
      expect(response).to redirect_to(invoices_path)
    end

    it 'does not change an invoice that is already paid' do
      invoice.update!(status: 'paid')
      sign_in create(:user, :treasurer)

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
