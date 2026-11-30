import Vue from 'vue/dist/vue.esm';

import UserInput from './components/UserInput.vue';
import moment from 'moment';

let vueInstance = null;

document.addEventListener('turbo:before-cache', () => {
  if (vueInstance) {
    vueInstance.$destroy();
    vueInstance = null;
  }
});

document.addEventListener('turbo:load', () => {
  const element = document.getElementById('new_invoice_modal');
  if (element != null) {
    const activities = JSON.parse(element.dataset.activities);
    vueInstance = new Vue({
      el: element,
      components: {
        UserInput
      },
      data: {
        query: '',
        selectedSuggestion: {
          id: 0,
        },
        open: false,
        allSuggestions: activities
      },
      watch: {
        query: 'validateSelection',
        selectedSuggestion: 'validateSelection'
      },
      computed: {
        dropdownOpened() {
          return this.open === true;
        },
        suggestions() {
          return this.allSuggestions.filter(value => {
            return value.title.toLowerCase().indexOf(this.query.toLowerCase()) >= 0;
          });
        }
      },
      methods: {
        suggestionClicked: function (index) {
          this.selectedSuggestion = this.suggestions[index];
          this.query = this.selectedSuggestion.title;
          this.open = false;
        },

        openSuggestions: function () {
          this.open = true;
        },

        // Typed text only counts when it matches an activity picked from the suggestions
        validateSelection: function () {
          const input = this.$refs.activityInput;
          if (!input) return;

          const valid = this.query === '' || (this.selectedSuggestion.id && this.selectedSuggestion.title === this.query);
          input.setCustomValidity(valid ? '' : 'Selecteer een activiteit uit de lijst');
        },
        formatDate(time) {
          return moment(time).format('DD-MM-YY HH:mm');
        },
        addRow() {
          const invoiceRowContainer = document.getElementById('invoice_row');
          const lastRow = invoiceRowContainer.lastElementChild;
          const newRow = lastRow.cloneNode(true);

          invoiceRowContainer.appendChild(newRow);
          Array.from(newRow.children).forEach((fieldWrapper) => {
            let newIndex = -1;
            if (fieldWrapper.firstElementChild) {
              const nameAttr = fieldWrapper.firstElementChild.name;
              if (nameAttr) {
                if (newIndex === -1) {
                  const match = nameAttr.match(/invoice\[rows_attributes\]\[(\d+)\]/);
                  if (match && match[1]) {
                    newIndex = Number(match[1]) + 1;
                  }
                }
                if (newIndex !== -1) {
                  fieldWrapper.firstElementChild.name = nameAttr.replace(/\[\d+\]/g, '[' + newIndex + ']');
                  fieldWrapper.firstElementChild.value = '';
                }
              }
            }
          });
        }
      }
    });
  }
});