import { mountVue } from './helpers/mountVue';

import ProductTotals from './components/activity/ProductTotals.vue';

document.addEventListener('turbo:load', () => {
  const element = document.getElementById('activity');
  if (element) {
    mountVue(element, {
      components: {
        ProductTotals
      }
    });
  }
});
