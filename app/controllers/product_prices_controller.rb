class ProductPricesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_product_price, only: %i[assign_folder]
  before_action :set_price_list, only: %i[reorder]

  after_action :verify_authorized

  def assign_folder # rubocop:disable Metrics/MethodLength, Metrics/AbcSize
    authorize @product_price, :update?

    folder_id = params[:folder_id]
    position = params[:position]

    if folder_id.present?
      folder = ProductPriceFolder.find_by(id: folder_id)
      return render json: { errors: ['Folder not found'] }, status: :unprocessable_content unless folder
      unless folder.price_list_id == @product_price.price_list_id
        return render json: { errors: ['Folder does not belong to the same price list'] }, status: :unprocessable_content
      end
    end

    update_params = { product_price_folder_id: folder_id }
    update_params[:position] = position if position.present?

    if @product_price.update(update_params)
      render json: @product_price, include: product_price_includes
    else
      render json: { errors: @product_price.errors.full_messages }, status: :unprocessable_content
    end
  end

  def reorder # rubocop:disable Metrics/MethodLength, Metrics/AbcSize
    product_positions = params.require(:product_positions)

    ActiveRecord::Base.transaction do
      product_positions.each do |product_data|
        product_price = @price_list.product_prices.find(product_data[:id])
        authorize product_price, :update?

        if product_data[:folder_id].present? && !@price_list.product_price_folders.exists?(id: product_data[:folder_id])
          raise ActiveRecord::RecordInvalid.new(product_price),
                'Folder does not belong to this price list'
        end

        product_price.update!(
          position: product_data[:position],
          product_price_folder_id: product_data[:folder_id]
        )
      end
    end

    render json: { success: true }
  rescue ActiveRecord::RecordInvalid => e
    render json: { errors: [e.message] }, status: :unprocessable_content
  end

  private

  def set_product_price
    @product_price = ProductPrice.find(params.expect(:id))
  end

  def set_price_list
    @price_list = PriceList.find(params.expect(:price_list_id))
  end

  def product_price_includes
    { product: { only: %i[id name category color], methods: %i[requires_age] } }
  end
end
