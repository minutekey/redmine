require_relative '../test_helper'

class Minutekey::MeruApiTokenTest < Redmine::ApiTest::Base
  def setup
    super
    User.current = nil
    @previous_workspace = ENV['WORKSPACE']
    ENV['WORKSPACE'] = 'test'
    @meru_key = OpenSSL::PKey::EC.generate('secp521r1')
    Minutekey::MeruJwtAuth.stubs(:public_key).returns(@meru_key)
  end

  def teardown
    ENV['WORKSPACE'] = @previous_workspace
    User.current = nil
    super
  end

  def test_meru_token_in_bearer_header_should_identify_user
    get '/users/current.json', headers: bearer(meru_token('user' => 'jsmith'))

    assert_response :ok
    assert_equal 'jsmith', response.parsed_body['user']['login']
  end

  def test_meru_token_should_not_start_a_session
    get '/users/current.json', headers: bearer(meru_token('user' => 'jsmith'))

    assert_nil session[:user_id]
  end

  def test_meru_token_should_act_with_the_users_own_permissions
    # jsmith is not an administrator, and only administrators may list users
    get '/users.json', headers: bearer(meru_token('user' => 'jsmith'))
    assert_response :forbidden

    get '/users.json', headers: bearer(meru_token('user' => 'admin'))
    assert_response :ok
  end

  def test_expired_meru_token_should_be_denied
    get '/users/current.json', headers: bearer(meru_token('user' => 'jsmith', 'exp' => 1.hour.ago.to_i))

    assert_response :unauthorized
  end

  def test_meru_token_signed_with_another_key_should_be_denied
    foreign = JWT.encode(claims('user' => 'jsmith'), OpenSSL::PKey::EC.generate('secp521r1'), 'ES512')

    get '/users/current.json', headers: bearer(foreign)

    assert_response :unauthorized
  end

  def test_meru_token_without_full_access_should_be_denied
    get '/users/current.json', headers: bearer(meru_token('user' => 'jsmith', 'vfy' => false))

    assert_response :unauthorized
  end

  def test_meru_token_for_locked_user_should_be_denied
    User.find_by_login('jsmith').lock!

    get '/users/current.json', headers: bearer(meru_token('user' => 'jsmith'))

    assert_response :unauthorized
  end

  # A page open in the user's browser sends Meru's cookie by itself, so the
  # cookie must not be enough to call the API
  def test_meru_token_in_cookie_should_not_authorize_api_calls
    get '/users/current.json', headers: {'Cookie' => "TEST_MERU_SESSION=#{meru_token('user' => 'jsmith')}"}

    assert_response :unauthorized
  end

  def test_meru_token_should_be_denied_when_rest_api_is_disabled
    with_settings rest_api_enabled: '0' do
      get '/users/current.json', headers: bearer(meru_token('user' => 'jsmith'))
    end

    assert_response :forbidden
  end

  def test_meru_token_should_not_switch_user
    get '/users/current.json',
        headers: bearer(meru_token('user' => 'admin')).merge('X-Redmine-Switch-User' => 'jsmith')

    assert_response :ok
    assert_equal 'admin', response.parsed_body['user']['login']
  end

  def test_bearer_that_is_not_a_meru_token_should_be_denied
    get '/users/current.json', headers: bearer('not-a-token')

    assert_response :unauthorized
  end

  def test_api_key_should_still_identify_user
    get '/users/current.json', headers: {'X-Redmine-API-Key' => User.find_by_login('jsmith').api_key}

    assert_response :ok
    assert_equal 'jsmith', response.parsed_body['user']['login']
  end

  private

  def bearer(token)
    {'Authorization' => "Bearer #{token}"}
  end

  def claims(overrides)
    {'vfy' => true, 'exp' => 1.hour.from_now.to_i}.merge(overrides)
  end

  def meru_token(overrides)
    JWT.encode(claims(overrides), @meru_key, 'ES512')
  end
end
