require 'rails_helper'

# These views are mounted as Vue templates in the browser, which would treat curly braces
# in names and titles as an expression. `v-pre` makes Vue show the text as it was entered.
describe 'text in views mounted by Vue' do
  let(:text) { '{{ 1 + 1 }}' }
  let(:current_user) { create(:user, :treasurer) }
  let(:user) { create(:user, name: "User #{text}", email: '{{1+1}}@example.com') }
  let(:mounted_element) { Nokogiri::HTML(rendered).at_css(selector) }
  let(:text_nodes) { mounted_element.xpath('.//text()[contains(., "{{")]') }
  let(:compiled_text_nodes) { text_nodes - mounted_element.xpath('.//*[@v-pre]//text()') }

  before do
    # These helpers come from the controller, which view specs don't have
    without_partial_double_verification do
      allow(view).to receive(:current_user).and_return(current_user)
      allow(view).to receive(:policy) { |record| Pundit.policy(current_user, record) }
    end
    allow(view).to receive(:javascript_include_tag).and_return('')
  end

  shared_examples 'a view that shows text literally' do |count|
    it { expect(text_nodes.size).to eq count }
    it { expect(compiled_text_nodes.map(&:text)).to be_empty }
  end

  describe 'users/show' do
    let(:selector) { '#user-container' }

    before do
      view.lookup_context.prefixes << 'users'
      create(:credit_mutation, user:, description: "Mutation #{text}")
      assign(:user, user)
      assign(:user_json, '{}')
      assign(:new_user, user)
      assign(:new_mutation, CreditMutation.new(user:))
      assign(:sofia_account, SofiaAccount.new)
      render template: 'users/show'
    end

    # Name, email, the message that there are no roles and the mutation
    it_behaves_like 'a view that shows text literally', 4
  end

  describe 'users/_mutation_modal' do
    let(:selector) { '#new_mutation_modal' }

    before do
      assign(:user, user)
      assign(:new_mutation, CreditMutation.new(user:))
      render partial: 'users/mutation_modal'
    end

    it_behaves_like 'a view that shows text literally', 1
  end

  describe 'payments/add' do
    let(:selector) { '#payment-add h1' }

    before do
      assign(:user, user)
      assign(:payment, Payment.new)
      render template: 'payments/add'
    end

    it { expect(mounted_element.key?('v-pre')).to be true }
    it { expect(mounted_element.text).to include(user.name) }
  end

  describe 'activities/show' do
    let(:selector) { '#activity' }
    let(:price_list) { create(:price_list, name: "List #{text}") }
    let(:activity) { create(:activity, title: "Activity #{text}", created_by: user, price_list:) }
    let(:product) { create(:product, name: "Product #{text}") }

    before do
      view.lookup_context.prefixes << 'activities'
      create(:product_price, product:, price_list:)
      create(:order_row, product:, order: create(:order, activity:, user:, created_by: user))
      create(:credit_mutation, activity:, user:)
      # Only locked now, because a locked activity does not accept orders
      activity.reload.locked_by = user
      assign(:activity, activity)
      assign(:price_list, price_list)
      assign(:bartenders, activity.bartenders)
      assign(:orders, activity.orders)
      assign(:credit_mutations, activity.credit_mutations)
      assign(:revenue_by_category, activity.revenue_by_category)
      assign(:count_per_product, activity.count_per_product)
      # The forms on this page take the id from the current url
      controller.request.path_parameters[:id] = activity.id
      render template: 'activities/show'
    end

    # Title, price list, creator, bartender, locked by, mutation user, order user, product and manually added user
    it_behaves_like 'a view that shows text literally', 9
  end

  describe 'activities/order_screen' do
    let(:selector) { '#order-screen' }
    let(:title_node) { mounted_element.at_xpath('.//text()[contains(., "Activity {{")]') }
    let(:price_list_node) { mounted_element.at_xpath('.//text()[contains(., "List {{")]') }

    before do
      view.lookup_context.prefixes << 'activities'
      allow(view).to receive(:sumup_callback_activity_url).and_return('/callback')
      assign(:activity, create(:activity, title: "Activity #{text}", price_list: create(:price_list, name: "List #{text}")))
      assign(:users_json, '[]')
      assign(:product_prices_json, '[]')
      assign(:activity_json, '{}')
      render template: 'activities/order_screen'
    end

    # The other curly braces on this page are meant for Vue
    it { expect(title_node.parent.key?('v-pre')).to be true }
    it { expect(price_list_node.parent.key?('v-pre')).to be true }
  end

  describe 'invoices/show' do
    before do
      assign(:invoice, create(:invoice))
      render template: 'invoices/show'
    end

    it 'does not use the id of the activity page, which is mounted by Vue' do
      expect(rendered).not_to include('id="activity"')
    end
  end
end
