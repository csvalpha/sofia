require 'rails_helper'

describe InvoicesController do
  describe 'DELETE destroy' do
    let!(:invoice) { create(:invoice) }

    it 'deletes a pending invoice' do
      sign_in create(:user, :treasurer)

      expect { delete :destroy, params: { id: invoice.id } }.to change(Invoice, :count).by(-1)
      expect(response).to redirect_to(invoices_path)
    end

    it 'does not delete a sent invoice' do
      invoice.update!(status: 'sent')
      sign_in create(:user, :treasurer)

      expect { delete :destroy, params: { id: invoice.id } }.not_to change(Invoice, :count)
      expect(response).to have_http_status(:forbidden)
    end

    it 'does not delete a paid invoice' do
      invoice.update!(status: 'paid')
      sign_in create(:user, :treasurer)

      expect { delete :destroy, params: { id: invoice.id } }.not_to change(Invoice, :count)
    end

    it 'does not delete an invoice with an iDEAL payment still in progress' do
      create(:payment, :invoice, invoice:, status: 'open')
      sign_in create(:user, :treasurer)

      expect { delete :destroy, params: { id: invoice.id } }.not_to change(Invoice, :count)
      expect(response).to have_http_status(:forbidden)
    end

    it 'is forbidden for a normal user' do
      sign_in create(:user)

      expect { delete :destroy, params: { id: invoice.id } }.not_to change(Invoice, :count)
    end
  end
end
