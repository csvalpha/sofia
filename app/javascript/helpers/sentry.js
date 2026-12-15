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
    release: metaContent('sentry-release'),
    // Turbo aborts a page fetch when a link is clicked again before the page has loaded. Browsers
    // report that as a rejected fetch that Turbo does not catch (Safari: "Load failed", Chrome:
    // "Failed to fetch" or AbortError, Firefox: "NetworkError ..."). The second click loads the
    // page normally, so these are noise. Our own fetch calls handle their errors (SOFIA-HY, SOFIA-N1).
    ignoreErrors: [
      'AbortError',
      'Load failed',
      'Failed to fetch',
      'NetworkError when attempting to fetch resource'
    ]
  });
  setSentryUser();

  // Turbo swaps the page without reloading this script, so keep the user in sync
  document.addEventListener('turbo:load', setSentryUser);

  // Page bundles such as order_screen.js report errors through the global
  window.Sentry = Sentry;
}
