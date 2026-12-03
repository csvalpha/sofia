import { mountVue } from './helpers/mountVue';
import UsersTable from './components/user/UsersTable.vue';

document.addEventListener('turbo:load', () => {
  const element = document.getElementById('users-index');
  if (element !== null) {
    try {
      const manual_users = JSON.parse(element.dataset.manualUsers || '[]');
      const sofia_account_users = JSON.parse(element.dataset.sofiaAccountUsers || '[]');
      const amber_users = JSON.parse(element.dataset.amberUsers || '[]');
      const not_activated_users = JSON.parse(element.dataset.notActivatedUsers || '[]');
      const deactivated_users = JSON.parse(element.dataset.deactivatedUsers || '[]');
      mountVue(element, {
        data: () => ({
          manual_users,
          sofia_account_users,
          amber_users,
          not_activated_users,
          deactivated_users
        }),
        components: {
          UsersTable
        },
      });
    } catch (error) {
      console.error('Failed to initialize users table:', error);
    }
  }
});
