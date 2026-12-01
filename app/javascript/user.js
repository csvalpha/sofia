import { mountVue } from './helpers/mountVue';

import OrderHistory from './components/user/OrderHistory.vue';


document.addEventListener('turbo:load', () => {

  const element = document.getElementById('user-container');
  if (element !== null) {
    const user = JSON.parse(element.dataset.user);
    mountVue(element, {
      data: () => ({
        user,
      }),
      components: {
        OrderHistory
      }
    });
  }
});
