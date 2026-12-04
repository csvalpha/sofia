require 'rails_helper'

describe LocalesController do
  describe 'PATCH update' do
    it 'stores a supported locale in a long-lived cookie and redirects back' do
      request.env['HTTP_REFERER'] = root_url
      patch :update, params: { locale: 'en' }

      expect(response).to redirect_to(root_url)
      expect(cookies[:locale]).to eq 'en'
    end

    it 'ignores unsupported locales' do
      patch :update, params: { locale: 'xx' }

      expect(cookies[:locale]).to be_nil
      expect(response).to redirect_to(root_path)
    end
  end
end
