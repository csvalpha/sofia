import { mountVue } from './helpers/mountVue';

document.addEventListener('turbo:load', () => {
  const element = document.getElementById('new_activity_modal');
  if (element) {
    const priceLists = JSON.parse(element.dataset.priceLists);

    mountVue(element, {
      data: () => ({
        query: '',
        selectedSuggestion: {
          id: 0,
        },
        open: false,
        allSuggestions: priceLists
      }),
      watch: {
        query: 'validateSelection',
        selectedSuggestion: 'validateSelection'
      },
      computed: {
        dropdownOpened () {
          return this.open === true;
        },
        suggestions () {
          return this.allSuggestions.filter(value => {
            return value.name.toLowerCase().indexOf(this.query.toLowerCase()) >= 0;
          });
        }
      },
      methods: {
        // When one of the suggestion is clicked
        suggestionClicked: function (index) {
          this.selectedSuggestion = this.suggestions[index];
          this.query = this.selectedSuggestion.name;
          this.open = false;
        },

        openSuggestions: function() {
          this.open = true;
        },

        // Typed text only counts when it matches a price list picked from the suggestions
        validateSelection: function() {
          const input = this.$refs.priceListInput;
          if (!input) return;

          const valid = this.query === '' || (this.selectedSuggestion.id && this.selectedSuggestion.name === this.query);
          input.setCustomValidity(valid ? '' : 'Selecteer een prijslijst uit de lijst');
        },
      }
    });
  }
});