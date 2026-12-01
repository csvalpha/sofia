require 'rails_helper'

describe UsersController do
  describe 'GET json' do
    let(:eve) { create(:user, :manual) }
    let(:activity) { create(:activity) }

    it 'renders the user as json for a main-bartender' do
      sign_in create(:user, :main_bartender)
      get :json, params: { id: eve.id, activity_id: activity.id }

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body['id']).to eq eve.id
    end
  end
end
