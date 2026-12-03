import { createApp } from 'vue';

// Vue apps mounted from this bundle, unmounted before Turbo caches the page.
const mountedApps = [];

document.addEventListener('turbo:before-cache', () => {
  mountedApps.splice(0).forEach(({ app, element, template }) => {
    app.unmount();
    // Put the original in-DOM template back so a cached page can be mounted again
    element.innerHTML = template;
  });
});

// Mounts a Vue app on an element whose template is the HTML rendered by the
// Rails view. Returns the root component instance, or null when the element is
// missing or already mounted.
export function mountVue(element, options = {}) {
  if (!element || element.__vue_app__) {
    return null;
  }

  const template = element.innerHTML;
  const app = createApp({ template, ...options });
  const vm = app.mount(element);
  mountedApps.push({ app, element, template });
  return vm;
}
