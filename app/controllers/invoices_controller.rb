class InvoicesController < ApplicationController # rubocop:disable Metrics/ClassLength
  include ApplicationHelper

  before_action :authenticate_user!, except: %w[show pay]
  after_action :verify_authorized, except: %w[show pay]

  def index
    authorize Invoice

    @invoices = Invoice.includes(:user, :activity, :rows).order(created_at: :desc)
    @activities_json = Activity.all.to_json(only: %i[id title start_time])
    @invoice = Invoice.new
    @invoice.rows.build
  end

  def show
    @invoice = invoice
    token_based_access = !integer_id?(params[:id])

    # Authorize for authenticated access (integer ID), skip for token-based access
    authorize @invoice, :show? unless token_based_access

    # Hide navbar when generating PDF
    @show_navigationbar = params[:pdf].blank?
    @show_extras = params[:pdf].blank?

    respond_to do |format|
      format.html
      format.pdf { render_invoice_pdf }
    end
  end

  def create
    attributes = remove_empty(invoice_params.to_h)
    @invoice = Invoice.new(attributes)
    authorize @invoice

    if @invoice.save
      flash[:success] = 'Successfully created invoice'
    else
      flash[:error] = @invoice.errors.full_messages.join(', ')
    end

    redirect_to invoices_path
  end

  def pay # rubocop:disable Metrics/AbcSize, Metrics/MethodLength
    @invoice = invoice
    token_based_access = !integer_id?(params[:id])

    authorize @invoice, :pay? unless token_based_access

    # Locked so a treasurer cannot mark the invoice as paid or delete it while the checkout is being created
    payment = @invoice.with_lock do
      next if @invoice.settled?

      Payment.create_with_mollie("Betaling factuur #{@invoice.human_id}",
                                 invoice: @invoice, amount: @invoice.amount)
    end

    if payment.nil?
      redirect_to invoice_path params[:id]
      return
    end

    if payment.valid?
      checkout_url = payment.mollie_payment.checkout_url
      redirect_to URI.parse(checkout_url).to_s, allow_other_host: true
    else
      flash[:error] = payment.errors
      redirect_to invoice_path params[:id]
    end
  end

  def send_invoice
    @invoice = Invoice.find(params.expect(:id))
    authorize @invoice

    if @invoice.send_invoice!
      flash[:success] = "Factuur verzonden naar #{@invoice.user.name}"
    else
      flash[:error] = 'Factuur is al verstuurd'
    end
    redirect_back_or_to invoice_path(@invoice)
  end

  def mark_as_paid # rubocop:disable Metrics/AbcSize, Metrics/MethodLength
    @invoice = Invoice.find(params.expect(:id))
    authorize @invoice

    case @invoice.mark_as_paid!(current_user)
    when :paid
      flash[:success] = "Factuur #{@invoice.human_id} gemarkeerd als betaald"
    when :already_paid
      flash[:error] = 'Factuur is al betaald'
    when :payment_outstanding
      flash[:error] = 'Er loopt nog een iDEAL-betaling voor deze factuur, probeer het later opnieuw'
    end
    redirect_to invoice_path(@invoice)
  rescue ActiveRecord::RecordInvalid => e
    flash[:error] = e.record.errors.full_messages.join(', ')
    redirect_to invoice_path(@invoice)
  end

  def destroy
    @invoice = Invoice.find(params.expect(:id))

    # Lock before authorizing, so the invoice cannot be paid between the deletable? check and the delete
    @invoice.with_lock do
      authorize @invoice
      @invoice.destroy!
    end
    flash[:success] = "Factuur #{@invoice.human_id} verwijderd"
    redirect_to invoices_path
  end

  def book # rubocop:disable Metrics/AbcSize
    @invoice = Invoice.find(params.expect(:id))
    authorize @invoice

    @invoice.booking_number = params.expect(invoice: policy(@invoice).permitted_attributes_for_book)[:booking_number].to_s.strip
    if @invoice.save(context: :booking)
      flash[:success] = "Factuur #{@invoice.human_id} ingeboekt onder boeknummer #{@invoice.booking_number}"
    else
      flash[:error] = @invoice.errors.full_messages.join(', ')
    end
    redirect_to invoice_path(@invoice)
  end

  private

  def integer_id?(id)
    Integer(id)
    true
  rescue ArgumentError
    false
  end

  def invoice
    @invoice = Invoice.find(Integer(params.expect(:id)))
  rescue ArgumentError
    @invoice = Invoice.find_by!(token: params.expect(:id))
  end

  def invoice_params
    params.require(:invoice).permit(policy(Invoice.new).permitted_attributes)
  end

  # rubocop:disable-next Metrics/AbcSize, Metrics/MethodLength
  def render_invoice_pdf
    token_based_access = !integer_id?(params[:id])
    authorize @invoice, :download? unless token_based_access

    # Use token-based URL for unauthenticated Grover access
    url = invoice_url(@invoice.token, pdf: true, only_path: false)
    pdf = Grover.new(url).to_pdf
    send_data pdf, filename: "Factuur-#{@invoice.human_id}.pdf", type: 'application/pdf', disposition: 'attachment'
  rescue StandardError => e
    Rails.logger.error "Failed to generate PDF for invoice #{@invoice.id}: #{e.message}"
    if request.format.pdf?
      render plain: 'Er is een fout opgetreden bij het genereren van de PDF. Probeer het later opnieuw.', status: :internal_server_error
    else
      flash[:error] = 'Er is een fout opgetreden bij het genereren van de PDF. Probeer het later opnieuw.'
      redirect_to invoice_path(@invoice)
    end
  end
end
