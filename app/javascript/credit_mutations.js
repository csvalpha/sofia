import { mountVue } from './helpers/mountVue';

import UserInput from './components/UserInput.vue';

document.addEventListener('turbo:load', () => {

  const element = document.getElementById('new_mutation_modal');
  if (element != null) {
    mountVue(element, {
      components: {
        UserInput
      }
    });
  }
});