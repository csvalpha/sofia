# rubocop:disable RSpec/AnyInstance
require 'rails_helper'

describe PaymentsController do
  describe 'GET callback' do
    let(:user) { create(:user) }
    let(:payment) do
      build(:payment)
    end

    describe 'handles paid payment' do
      let(:payment) { create(:payment, status: 'open', user:, amount: '22.00') }
      let(:request) { get :callback, params: { id: payment.id } }

      let(:mollie) { instance_double(Mollie::Payment) }

      before do
        allow_any_instance_of(Payment).to receive(:mollie_payment).and_return(mollie)
        allow(mollie).to receive_messages(status: :paid, paid?: true)

        request
        payment.reload
      end

      it { expect(payment.status).to eq 'paid' }
    end

    describe 'handles open payment' do
      let(:payment) { create(:payment, status: 'open', user:, amount: '22.00') }
      let(:request) { get :callback, params: { id: payment.id } }

      let(:mollie) { instance_double(Mollie::Payment) }

      before do
        allow_any_instance_of(Payment).to receive(:mollie_payment).and_return(mollie)
        allow(mollie).to receive_messages(status: :open, paid?: false)

        request
        payment.reload
      end

      it { expect(payment.status).to eq 'open' }
    end

    describe 'retries when the payment was changed concurrently' do
      let(:payment) { create(:payment, status: 'open', user:, amount: '22.00') }
      let(:mollie) { instance_double(Mollie::Payment) }
      let(:stale_error) { ActiveRecord::StaleObjectError.new(payment, 'update') }

      before do
        allow_any_instance_of(Payment).to receive(:mollie_payment).and_return(mollie)
        allow(mollie).to receive_messages(status: :open, paid?: false)
        calls = 0
        allow_any_instance_of(Payment).to receive(:update) do
          calls += 1
          raise stale_error if calls == 1

          true
        end
      end

      it 'reloads the payment and succeeds on the second try' do
        get :callback, params: { id: payment.id }

        expect(response).to have_http_status(:redirect)
        expect(flash[:error]).to be_present
      end
    end
  end
end
# rubocop:enable RSpec/AnyInstance
