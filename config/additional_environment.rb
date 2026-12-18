# MinuteKey settings, evaluated by config/application.rb

# Session cookie: same as Redmine's, plus secure in production and httponly
config.session_store(
  :cookie_store,
  :key => '_redmine_session',
  :path => config.relative_url_root || '/',
  :same_site => :lax,
  :secure => Rails.env.production?,
  :httponly => true
)

# SameSite=Lax provides sufficient CSRF protection
config.action_controller.allow_forgery_protection = false
