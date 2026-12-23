require 'rails_helper'

describe InvoicesController do
  describe 'POST send_invoice' do
    let(:invoice) { create(:invoice) }

    it 'sends the invoice mail and marks the invoice as sent' do
      sign_in create(:user, :treasurer)

      expect { post :send_invoice, params: { id: invoice.id } }.to change { ActionMailer::Base.deliveries.size }.by(1)
      expect(invoice.reload.status).to eq 'sent'
      expect(response).to redirect_to(invoice_path(invoice))
    end

    it 'redirects back to the invoice list when sent from there' do
      sign_in create(:user, :treasurer)
      request.env['HTTP_REFERER'] = invoices_url
      post :send_invoice, params: { id: invoice.id }

      expect(response).to redirect_to(invoices_url)
    end

    it 'does not send an invoice again once it is no longer pending' do
      invoice.update!(status: 'paid')
      sign_in create(:user, :treasurer)

      expect { post :send_invoice, params: { id: invoice.id } }.not_to(change { ActionMailer::Base.deliveries.size })
      expect(invoice.reload.status).to eq 'paid'
      expect(flash[:error]).to eq 'Factuur is al verstuurd'
    end

    it 'is forbidden for a normal user' do
      sign_in create(:user)
      post :send_invoice, params: { id: invoice.id }

      expect(response).to have_http_status(:forbidden)
    end
  end
end
