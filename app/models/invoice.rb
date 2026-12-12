class Invoice < ApplicationRecord
  has_secure_token

  enum :status, { pending: 0, sent: 1, paid: 3, booked: 4 }

  belongs_to :user
  belongs_to :activity
  has_many :rows, class_name: 'InvoiceRow', dependent: :destroy
  has_many :payments, dependent: :destroy
  accepts_nested_attributes_for :rows

  validates :token, uniqueness: true

  validate :activity_is_locked
  validates :booking_number, presence: { message: 'moet ingevuld zijn' }, on: :booking
  validate :settled_before_booking, on: :booking

  before_save :set_booked_status
  before_create :set_human_id

  def name
    name_override || user.name
  end

  def email
    email_override || user.email
  end

  def amount
    activity.revenue_by_user(user) + rows.sum(&:total)
  end

  def row_amount
    rows.sum(&:total)
  end

  # Paid, either still to be booked or already booked
  def settled?
    paid? || booked?
  end

  # Returns false when the invoice was already paid (also checked under a row lock to avoid double credit)
  def deletable?
    pending?
  end

  def mark_as_paid!(created_by)
    with_lock do
      next false if settled?

      CreditMutation.create!(user:, amount:, description: "Betaling factuur #{human_id}", created_by:)
      update!(status: 'paid')
    end
  end

  private

  def settled_before_booking
    errors.add(:base, 'Factuur is nog niet betaald') unless settled?
  end

  def set_booked_status
    self.status = 'booked' if booking_number.present? && paid?
  end

  def set_human_id
    year_prefix = Time.zone.now.year.to_s
    # Based on the highest existing number (not the count), so deleting an invoice never causes duplicate numbers
    last_human_id = Invoice.where('human_id LIKE ?', "#{year_prefix}%").maximum(:human_id)
    invoice_number = last_human_id.to_s.delete_prefix(year_prefix).to_i + 1

    self.human_id = "#{year_prefix}#{invoice_number.to_s.rjust(4, '0')}"
  end

  def activity_is_locked
    errors.add(:activity, 'should be locked') unless activity&.locked?
  end
end
