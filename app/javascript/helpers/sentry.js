import * as Sentry from '@sentry/browser';

function metaContent(name) {
  return document.querySelector(`meta[name="${name}"]`)?.content || undefined;
}

function setSentryUser() {
  const id = metaContent('sentry-user-id');
  Sentry.setUser(id ? { id: Number(id) } : null);
}

export function setupSentry() {
  const dsn = metaContent('sentry-dsn');
  if (!dsn) return;

  Sentry.init({
    dsn,
    environment: metaContent('sentry-environment'),
    release: metaContent('sentry-release')
  });
  setSentryUser();

  // Turbo swaps the page without reloading this script, so keep the user in sync
  document.addEventListener('turbo:load', setSentryUser);

  // Page bundles such as order_screen.js report errors through the global
  window.Sentry = Sentry;
}
