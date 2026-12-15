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

  # An iDEAL checkout that has not completed yet; PaymentPollJob eventually moves it to a final status
  def outstanding_payment?
    payments.not_completed.exists?
  end

  def deletable?
    pending? && !outstanding_payment?
  end

  # Sends the invoice mail once. Returns false when the invoice is no longer pending.
  def send_invoice!
    with_lock do
      next false unless pending?

      InvoiceMailer.invoice_mail(self).deliver_now
      update!(status: 'sent')
    end
  end

  # Returns :already_paid or :payment_outstanding when the invoice cannot be marked as paid,
  # otherwise credits the user and returns :paid. Checked under a row lock to avoid double credit.
  def mark_as_paid!(created_by)
    with_lock do
      next :already_paid if settled?
      next :payment_outstanding if outstanding_payment?

      credit!(amount, created_by)
      update!(status: 'paid')
      :paid
    end
  end

  # Called when an iDEAL payment for this invoice completes. The user always gets the money they paid,
  # but a settled (or booked) invoice keeps its status.
  def process_payment!(payment_amount)
    with_lock do
      credit!(payment_amount, user)
      update!(status: 'paid') unless settled?
    end
  end

  # Splits the credit into mutations of at most CreditMutation::MAX_AMOUNT each
  def credit!(total, created_by)
    remaining = total
    while remaining.positive?
      part = [remaining, CreditMutation::MAX_AMOUNT].min
      CreditMutation.create!(user:, amount: part, description: "Betaling factuur #{human_id}", created_by:)
      remaining -= part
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
    # Based on the highest existing number (not the count, and compared as numbers rather than strings, so
    # 10000 comes after 9999), including deleted invoices, so a number is never handed out twice
    last_number = Invoice.with_deleted.where('human_id LIKE ?', "#{year_prefix}%").pluck(:human_id)
                         .map { |human_id| human_id.delete_prefix(year_prefix).to_i }.max || 0
    invoice_number = last_number + 1

    self.human_id = "#{year_prefix}#{invoice_number.to_s.rjust(4, '0')}"
  end

  def activity_is_locked
    errors.add(:activity, 'should be locked') unless activity&.locked?
  end
end
