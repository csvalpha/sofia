require 'rails_helper'

# The modals opt in to client-side validation (app/javascript/forms/validation.js)
# with the `needs-validation` class. The browser checks the HTML5 attributes, so these
# specs verify the forms opt in and carry the right constraints.
describe 'modal form validation' do
  def form_in(html)
    Nokogiri::HTML(html).at_css('form.needs-validation')
  end

  shared_examples 'a client-side validated form' do
    it 'opts in to client-side validation' do
      expect(form_in(rendered)).to be_present
    end

    it 'disables native browser validation popups' do
      expect(form_in(rendered).key?('novalidate')).to be true
    end
  end

  describe 'activities/_modal' do
    before do
      assign(:activity, Activity.new)
      assign(:price_lists_json, '[]')
      render partial: 'activities/modal'
    end

    it_behaves_like 'a client-side validated form'

    it 'requires the title, times and price list' do
      form = form_in(rendered)
      %w[activity_title activity_start_time activity_end_time].each do |id|
        expect(form.at_css("##{id}")['required']).to be_present
      end
      expect(form.at_css('input[ref="priceListInput"]')['required']).to be_present
    end
  end

  describe 'activities/_edit_modal' do
    before do
      assign(:activity, create(:activity))
      render partial: 'activities/edit_modal'
    end

    it_behaves_like 'a client-side validated form'
  end

  describe 'credit_mutations/_modal' do
    before do
      assign(:new_mutation, CreditMutation.new)
      render partial: 'credit_mutations/modal'
    end

    it_behaves_like 'a client-side validated form'

    it 'requires a description and a valid amount' do
      form = form_in(rendered)
      expect(form.at_css('#credit_mutation_description')['required']).to be_present
      expect(form.at_css('#credit_mutation_amount')['required']).to be_present
      expect(form.at_css('#credit_mutation_amount')['max']).to eq '5000'
    end
  end

  describe 'invoices/_modal' do
    before do
      invoice = Invoice.new
      invoice.rows.build
      assign(:invoice, invoice)
      assign(:activities_json, '[]')
      render partial: 'invoices/modal'
    end

    it_behaves_like 'a client-side validated form'

    it 'requires an activity' do
      expect(form_in(rendered).at_css('input[ref="activityInput"]')['required']).to be_present
    end

    it 'keeps the extra invoice rows optional' do
      rows = form_in(rendered).css('input[name^="invoice[rows_attributes]"]')
      expect(rows).not_to be_empty
      expect(rows.pluck('required')).to all(be_nil)
    end
  end

  describe 'price_lists/_modal' do
    before do
      assign(:price_list, PriceList.new)
      render partial: 'price_lists/modal'
    end

    it_behaves_like 'a client-side validated form'

    it 'requires a name' do
      expect(form_in(rendered).at_css('#price_list_name')['required']).to be_present
    end
  end

  describe 'price_lists/_edit_modal' do
    before { render partial: 'price_lists/edit_modal' }

    it_behaves_like 'a client-side validated form'

    it 'has a placeholder for the error message' do
      expect(form_in(rendered).at_css('#edit-price-list-name + .invalid-feedback')).to be_present
    end
  end

  describe 'users/_modal' do
    before do
      assign(:new_user, User.new)
      render partial: 'users/modal'
    end

    it_behaves_like 'a client-side validated form'

    it 'requires a name and does not allow a birthday in the future' do
      form = form_in(rendered)
      expect(form.at_css('#user_name')['required']).to be_present
      expect(form.at_css('#user_birthday')['max']).to eq Time.zone.today.to_s
    end
  end

  describe 'users/_mutation_modal' do
    before do
      user = create(:user)
      assign(:user, user)
      assign(:new_mutation, CreditMutation.new(user:))
      render partial: 'users/mutation_modal'
    end

    it_behaves_like 'a client-side validated form'

    it 'requires a description and a valid amount' do
      form = form_in(rendered)
      expect(form.at_css('#credit_mutation_description')['required']).to be_present
      expect(form.at_css('#credit_mutation_amount')['required']).to be_present
      expect(form.at_css('#credit_mutation_amount')['max']).to eq '5000'
    end
  end

  describe 'users/_new_sofia_account_user_modal' do
    before do
      assign(:new_user, User.new)
      render partial: 'users/new_sofia_account_user_modal'
    end

    it_behaves_like 'a client-side validated form'

    it 'requires a name and an email address' do
      form = form_in(rendered)
      expect(form.at_css('#user_name')['required']).to be_present
      expect(form.at_css('#user_email')['required']).to be_present
      expect(form.at_css('#user_email')['type']).to eq 'email'
    end
  end
end
