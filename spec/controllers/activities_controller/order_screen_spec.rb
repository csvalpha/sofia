require 'rails_helper'

describe ActivitiesController do
  describe 'GET order_screen' do
    let(:activity) { create(:activity) }
    let(:order) { create(:order, activity:) }
    let(:user) { create(:user, :main_bartender) }

    before { sign_in user }

    it 'renders the order screen without a sumup error' do
      get :order_screen, params: { id: activity.id }

      expect(response).to have_http_status(:ok)
      expect(assigns(:sumup_error_order)).to be false
    end

    it 'finds the order for a sumup error with an attempt number' do
      get :order_screen, params: { id: activity.id, sumup_error: "#{order.id}-2" }

      expect(assigns(:sumup_error_order)).to eq order
      expect(assigns(:sumup_tx_id)).to eq "#{order.id}-3"
    end

    it 'finds the order for a sumup error without an attempt number' do
      get :order_screen, params: { id: activity.id, sumup_error: order.id.to_s }

      expect(assigns(:sumup_error_order)).to eq order
      expect(assigns(:sumup_tx_id)).to eq "#{order.id}-1"
    end
  end
end
