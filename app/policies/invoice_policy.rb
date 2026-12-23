class InvoicePolicy < ApplicationPolicy
  def index?
    user&.treasurer? || user&.renting_manager?
  end

  def send_invoice?
    user&.treasurer?
  end

  def mark_as_paid?
    user&.treasurer?
  end

  def book?
    user&.treasurer?
  end

  def destroy?
    user&.treasurer? && record.deletable?
  end

  def download?
    user&.treasurer?
  end

  def pay?
    show?
  end

  def permitted_attributes
    [
      :user_id, :activity_id, :name_override, :email_override,
      { rows_attributes: %i[name amount price] }
    ]
  end

  def permitted_attributes_for_book
    %i[booking_number]
  end
end
