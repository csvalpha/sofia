require 'rails_helper'

describe 'partials/_locale_switcher' do
  it 'offers English while the interface is Dutch' do
    render partial: 'partials/locale_switcher'

    expect(rendered).to include(locale_path(locale: :en))
    expect(rendered).not_to include(locale_path(locale: :nl))
  end

  it 'offers Dutch while the interface is English' do
    I18n.with_locale(:en) { render partial: 'partials/locale_switcher' }

    expect(rendered).to include(locale_path(locale: :nl))
    expect(rendered).not_to include(locale_path(locale: :en))
  end
end
