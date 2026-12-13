module Minutekey
  # Signs users in from Meru's session cookie, accepts Meru's session token on
  # REST API calls and sends sign-in to Meru
  module ApplicationControllerPatch
    # Starts a session for the dev auto-login user or the Meru cookie's user,
    # then lets Redmine find the current user from that session as usual
    def find_current_user
      unless api_request?
        start_dev_auto_login_session
        try_meru_jwt_autologin if session[:user_id].nil?
      end
      meru_api_user || super
    end

    def require_login
      @meru_signin = true
      super
    ensure
      @meru_signin = false
    end

    # require_login redirects to signin_path; send that redirect to Meru instead
    def signin_path(*args)
      return super unless @meru_signin

      MeruJwtAuth.meru_login_url(args.first[:back_url])
    end

    private

    # The user whose Meru session token a REST API call carries as a bearer
    # header. Meru's cookie is not accepted here: a browser sends it by itself,
    # which would let any page the user has open call the API as them.
    def meru_api_user
      return unless Setting.rest_api_enabled? && accept_api_auth?

      token = request.authorization.to_s[/\ABearer (\S+)\z/i, 1]
      # Other bearer tokens (OAuth) are not JWTs and stay with Redmine
      return unless token&.count('.') == 2

      user = MeruJwtAuth.authenticate_token(token)
      user.remote_ip = request.remote_ip if user
      user
    end

    # Development only: sign in as DEV_AUTO_LOGIN
    def start_dev_auto_login_session
      return unless Rails.env.development? && ENV['DEV_AUTO_LOGIN'].present?

      dev_username = ENV['DEV_AUTO_LOGIN']
      user = User.active.find_by_login(dev_username)
      if user
        logger.info "[DEV] Auto-login as '#{dev_username}' via DEV_AUTO_LOGIN env var" if logger
        start_user_session(user) unless session[:user_id] == user.id
      else
        logger.warn "[DEV] DEV_AUTO_LOGIN user '#{dev_username}' not found or inactive" if logger
      end
    end

    def try_meru_jwt_autologin
      # Try to authenticate via Meru JWT cookie
      if jwt_user = MeruJwtAuth.authenticate_from_cookie(cookies)
        reset_session
        start_user_session(jwt_user)
        return jwt_user
      end
      nil
    rescue => e
      logger.error "Error during Meru JWT authentication: #{e.message}" if logger
      nil
    end
  end
end
