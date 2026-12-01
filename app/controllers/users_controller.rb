class UsersController < ApplicationController # rubocop:disable Metrics/ClassLength
  before_action :authenticate_user!

  after_action :verify_authorized

  # Only show the first (truncated) import errors, the flash is stored in the session cookie which has a size limit
  MAX_IMPORT_ERRORS_SHOWN = 10
  MAX_IMPORT_ERROR_BYTES = 150

  def index # rubocop:disable Metrics/AbcSize, Metrics/MethodLength, Metrics/CyclomaticComplexity, Metrics/PerceivedComplexity
    authorize User

    @manual_users = User.manual.active.order(:name).select { |u| policy(u).show? }
    @amber_users = User.in_amber.active.order(:name).select { |u| policy(u).show? }
    @sofia_account_users = User.sofia_account.active.order(:name).select { |u| policy(u).show? }
    @not_activated_users = User.not_activated.order(:name).select { |u| policy(u).show? }
    @deactivated_users = User.deactivated.order(:name).select { |u| policy(u).show? }
    @users_credits = User.calculate_credits

    @manual_users_json = @manual_users.as_json(only: %w[id name])
                                      .each { |u| u['credit'] = @users_credits.fetch(u['id'], 0) }

    @sofia_account_users_json = @sofia_account_users.as_json(only: %w[id name])
                                                    .each { |u| u['credit'] = @users_credits.fetch(u['id'], 0) }

    @amber_users_json = @amber_users.as_json(only: %w[id name])
                                    .each { |u| u['credit'] = @users_credits.fetch(u['id'], 0) }

    @not_activated_users_json = @not_activated_users.as_json(only: %w[id name])
                                                    .each { |u| u['credit'] = @users_credits.fetch(u['id'], 0) }

    @deactivated_users_json = @deactivated_users.as_json(only: %w[id name])
                                                .each { |u| u['credit'] = @users_credits.fetch(u['id'], 0) }

    @new_user = User.new
  end

  def show # rubocop:disable Metrics/AbcSize, Metrics/MethodLength
    @user = User.includes(:credit_mutations, roles_users: :role).find(params.expect(:id))
    authorize @user

    @user_json = @user.to_json(only: %i[id name deactivated])
    @new_mutation = CreditMutation.new(user: @user)

    @sofia_account = SofiaAccount.find_by(user_id: @user.id)
    if @sofia_account
      qr_code = RQRCode::QRCode.new(@sofia_account.provisioning_uri(@sofia_account.username,
                                                                    issuer: "Streepsysteem #{Rails.application.config.x.site_association}"))
      @svg_qr_code = qr_code.as_svg(
        color: '000',
        shape_rendering: 'crispEdges',
        module_size: 10,
        standalone: true,
        use_path: true,
        viewbox: true,
        svg_attributes: {
          width: '100%',
          height: 'auto',
          class: 'qr-code'
        }
      )
    else
      @sofia_account = SofiaAccount.new
    end

    @new_user = @user
  end

  def json
    @user = User.find(params.expect(:id))
    authorize @user

    @user.current_activity = Activity.find(params.expect(:activity_id))

    render json: @user.as_json(methods: User.orderscreen_json_includes)
  end

  def create
    @user = User.new(user_params)
    authorize @user

    if @user.save
      flash[:success] = 'Successfully created user'
    else
      flash[:error] = @user.errors.full_messages.join(', ')
    end

    redirect_to users_path
  end

  def update
    @user = User.find(params.expect(:id))
    authorize @user

    if update_user
      flash[:success] = 'Gebruiker geupdate'
    else
      flash[:error] = "Gebruiker updaten mislukt; #{@user.errors.full_messages.join(', ')}"
    end

    redirect_to @user
  end

  def import
    authorize User

    if params[:file].blank?
      flash[:error] = 'Geen bestand geselecteerd'
    else
      import_users(params.expect(:file).read)
    end

    redirect_to users_path
  end

  def search
    authorize User

    @users = User.active.where('lower(name) LIKE ?', "%#{params[:query]&.downcase}%")

    render json: @users
  end

  def api_token
    return @token if @token

    options = { grant_type: 'client_credentials',
                client_id: Rails.application.config.x.amber_client_id,
                client_secret: Rails.application.config.x.amber_client_secret }
    token_response = RestClient.post "#{Rails.application.config.x.amber_api_url}/api/v1/oauth/token", options

    @token = JSON.parse(token_response)['access_token']
  end

  def activities # rubocop:disable Metrics/AbcSize
    user = User.find(params.require(:id))
    authorize user

    user_orders = policy_scope(Order).orders_for(user)
    activities = Activity.select(%i[id title start_time]).joins(:orders).merge(user_orders).distinct.order(start_time: :desc, id: :desc)
    activity_totals = user_orders.joins(:order_rows).group(:activity_id).sum('product_count * price_per_product')
    activities_hash = activities.map { |a| { id: a.id, title: a.title, start_time: a.start_time, order_total: activity_totals[a.id] } }

    render json: activities_hash
  end

  def update_with_sofia_account # rubocop:disable Metrics/AbcSize, Metrics/MethodLength
    @user = User.find(params.expect(:id))
    authorize @user

    @sofia_account = @user.sofia_account
    unless @sofia_account
      flash[:alert] = 'Nog geen Sofia-account geactiveerd.'
      redirect_back_or_to @user
      return
    end
    authorize @sofia_account

    if @user.update(params.require(:user).permit(policy(@user).permitted_attributes_for_update_with_sofia_account))
      flash[:success] = 'Gegevens gewijzigd'
    else
      flash[:error] = "Gegevens wijzigen mislukt; #{@user.errors.full_messages.join(', ')}"
    end

    redirect_to @user
  end

  private

  def import_users(content)
    importer = UserCsvImporter.new(content)
    if importer.import
      flash[:success] = "#{importer.users.size} gebruiker(s) geïmporteerd, er is een activatie-mail naar ze verstuurd"
    else
      flash[:error] = "Importeren mislukt, er is niemand geïmporteerd; #{import_errors_summary(importer.errors)}"
    end
  end

  def import_errors_summary(errors)
    shown = errors.first(MAX_IMPORT_ERRORS_SHOWN).map { |error| error.truncate_bytes(MAX_IMPORT_ERROR_BYTES) }
    hidden = errors.size - shown.size
    shown << "en nog #{hidden} andere fout(en)" if hidden.positive?
    shown.join('; ')
  end

  def update_user
    permitted_params = params.require(:user).permit(policy(@user).permitted_attributes_for_update)
    @user.update(permitted_params)
  end

  def find_or_create_user(user_json) # rubocop:disable Metrics/AbcSize, Metrics/MethodLength
    fields = user_json['attributes']
    u = User.find_or_initialize_by(uid: user_json['id'])
    u.name = User.full_name_from_attributes(fields['first_name'],
                                            fields['last_name_prefix'],
                                            fields['last_name'],
                                            fields['nickname'])
    u.provider = 'amber_oauth2'
    u.avatar_thumb_url = fields['avatar_thumb_url']
    u.email = fields['email']
    u.birthday = fields['birthday']
    u.save
  end

  def user_params
    params.require(:user).permit(policy(User.new).permitted_attributes)
  end
end
