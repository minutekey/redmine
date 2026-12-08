require_relative '../test_helper'

class Minutekey::ConfigurationTest < ActiveSupport::TestCase
  def test_sudo_mode_should_be_off
    # Redmine's test helper turns it off for every test, so look past that
    Redmine::SudoMode.unstub(:enabled?)

    assert_not Redmine::SudoMode.enabled?
  end
end
