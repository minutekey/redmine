module Minutekey
  # Sign-in happens in Meru: Redmine's login and logout hand over to it
  module AccountControllerPatch
    def login
      redirect_to MeruJwtAuth.meru_login_url(request.original_url)
    end

    def logout
      if User.current.anonymous?
        redirect_to MeruJwtAuth.meru_logout_url
      elsif request.post?
        logout_user
        redirect_to MeruJwtAuth.meru_logout_url
      end
      # display the logout form
    end
  end
end
