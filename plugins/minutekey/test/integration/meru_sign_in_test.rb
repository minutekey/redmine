require_relative '../test_helper'

class Minutekey::MeruSignInTest < Redmine::IntegrationTest
  def setup
    User.current = nil
    @meru_host = 'meru.example.com'
    # Meru's cookie name (TEST_MERU_SESSION) and URLs come from these
    @previous_env = ENV.to_h.slice('WORKSPACE', 'MERU_HOST')
    ENV['WORKSPACE'] = 'test'
    ENV['MERU_HOST'] = @meru_host
  end

  def teardown
    %w(WORKSPACE MERU_HOST).each { |name| ENV[name] = @previous_env[name] }
  end

  def test_login_page_should_redirect_to_meru
    get '/login'

    assert_redirected_to "https://#{@meru_host}/#/?redirectTo=#{CGI.escape('http://www.example.com/login')}"
  end

  def test_page_needing_login_should_redirect_to_meru_with_its_url
    get '/my/page'

    assert_redirected_to "https://#{@meru_host}/#/?redirectTo=#{CGI.escape('http://www.example.com/my/page')}"
  end

  def test_logout_should_redirect_to_meru_logout
    Minutekey::MeruJwtAuth.stubs(:authenticate_from_cookie).returns(User.find(2))
    get '/my/page'
    Minutekey::MeruJwtAuth.unstub(:authenticate_from_cookie)
    post '/logout'

    assert_redirected_to "https://#{@meru_host}/logout"
  end

  def test_valid_meru_cookie_should_sign_in
    jsmith = User.find(2)
    Minutekey::MeruJwtAuth.stubs(:authenticate_from_cookie).returns(jsmith)
    get '/my/page'

    assert_response :success
    assert_equal jsmith.id, session[:user_id]
  end

  def test_jwt_signed_with_meru_key_should_identify_user
    key = OpenSSL::PKey::EC.generate('secp521r1')
    Minutekey::MeruJwtAuth.stubs(:public_key).returns(key)
    token = JWT.encode({'user' => 'jsmith', 'vfy' => true, 'exp' => 1.hour.from_now.to_i}, key, 'ES512')

    assert_equal User.find(2), Minutekey::MeruJwtAuth.authenticate_from_cookie({'TEST_MERU_SESSION' => token})
  end

  def test_expired_or_foreign_jwt_should_not_identify_user
    key = OpenSSL::PKey::EC.generate('secp521r1')
    Minutekey::MeruJwtAuth.stubs(:public_key).returns(key)
    expired = JWT.encode({'user' => 'jsmith', 'vfy' => true, 'exp' => 1.hour.ago.to_i}, key, 'ES512')
    foreign = JWT.encode({'user' => 'jsmith', 'vfy' => true}, OpenSSL::PKey::EC.generate('secp521r1'), 'ES512')

    assert_nil Minutekey::MeruJwtAuth.authenticate_from_cookie({'TEST_MERU_SESSION' => expired})
    assert_nil Minutekey::MeruJwtAuth.authenticate_from_cookie({'TEST_MERU_SESSION' => foreign})
  end
end
