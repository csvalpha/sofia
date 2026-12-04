require 'rails_helper'

describe 'partials/_locale_switcher' do
  it 'highlights the current locale and links to the other one' do
    I18n.with_locale(:en) { render partial: 'partials/locale_switcher' }

    expect(rendered).to include('<strong')
    expect(rendered).to include(locale_path(locale: :nl))
    expect(rendered).not_to include(locale_path(locale: :en))
  end
end
