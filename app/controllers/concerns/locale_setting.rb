# Picks the locale for each request from a long-lived cookie, so that the
# language can be chosen before logging in and survives logout.
module LocaleSetting
  extend ActiveSupport::Concern

  LOCALE_COOKIE = :locale
  LOCALE_COOKIE_DURATION = 1.year

  included do
    around_action :switch_locale
  end

  private

  def switch_locale(&)
    I18n.with_locale(requested_locale, &)
  end

  def requested_locale
    available_locale(cookies[LOCALE_COOKIE]) || I18n.default_locale
  end

  def available_locale(value)
    value = value.to_s
    value.to_sym if I18n.available_locales.map(&:to_s).include?(value)
  end
end
