require_relative '../test_helper'

class Minutekey::AskAssistantLinkTest < Redmine::ControllerTest
  tests IssuesController

  def setup
    User.current = nil
    @request.session[:user_id] = 2
    @previous_env = ENV.to_h.slice('WORKSPACE', 'MERU_HOST')
    ENV['MERU_HOST'] = 'meru.example.test'
  end

  def teardown
    %w[WORKSPACE MERU_HOST].each { |name| ENV[name] = @previous_env[name] }
  end

  def test_issue_should_link_to_the_assistant_with_a_prompt_naming_the_ticket
    get :show, params: {id: 1}

    assert_response :success
    assistant = 'https://meru.example.test/#/assistant?prompt=Work%20ticket%201'
    # the action menu is drawn above and below the ticket
    assert_select 'div.contextual a.icon-ask-assistant[target=_blank]', 2 do |links|
      links.each { |link| assert_equal assistant, link['href'] }
    end
    assert_select 'div.contextual a.icon-ask-assistant', text: /Ask Tenzing/
  end

  def test_assistant_link_should_come_before_edit
    get :show, params: {id: 1}

    first_action = css_select('div.contextual').first.css('a').first
    assert_includes first_action['class'], 'icon-ask-assistant'
  end
end
