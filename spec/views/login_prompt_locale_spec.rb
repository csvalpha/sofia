require 'rails_helper'

describe 'partials/_login_prompt' do
  it 'renders in English' do
    I18n.with_locale(:en) { render partial: 'partials/login_prompt' }

    expect(rendered).to include('Log in to continue')
  end

  it 'renders in Dutch by default' do
    render partial: 'partials/login_prompt'

    expect(rendered).to include('Log in om door te gaan')
  end
end
