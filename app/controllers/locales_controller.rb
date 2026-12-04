class LocalesController < ApplicationController
  # PATCH /locale?locale=en
  def update
    locale = available_locale(params[:locale])
    store_locale_cookie(locale) if locale

    redirect_back_or_to root_path, allow_other_host: false
  end

  private

  def store_locale_cookie(locale)
    cookies[LocaleSetting::LOCALE_COOKIE] = {
      value: locale.to_s,
      expires: LocaleSetting::LOCALE_COOKIE_DURATION.from_now,
      httponly: true,
      same_site: :lax,
      secure: Rails.env.production?
    }
  end
end
