require_relative '../test_helper'

class Minutekey::IssuesControllerPatchTest < Redmine::ControllerTest
  tests IssuesController
  # A stale update raises inside the save transaction, as in Redmine's own conflict tests
  self.use_transactional_tests = false

  def setup
    User.current = nil
    @request.session[:user_id] = 2
  end

  def test_conflict_should_not_offer_overwrite_without_permission
    put_stale_update

    assert_response :success
    assert_select 'div.conflict'
    assert_select 'input[name=conflict_resolution][value=overwrite]', 0
    assert_select 'input[name=conflict_resolution][value=add_notes]'
    assert_select '#errorExplanation', text: /updated by another user/
  end

  def test_conflict_should_offer_overwrite_with_permission
    Role.find(1).add_permission!(:overwrite_conflicting_updates)
    put_stale_update

    assert_response :success
    assert_select 'input[name=conflict_resolution][value=overwrite]'
  end

  def test_overwrite_without_permission_should_not_update
    assert_no_difference 'Journal.count' do
      put_stale_update(conflict_resolution: 'overwrite')
    end

    assert_response :success
    assert_select 'div.conflict'
    assert_nil Issue.find(1).fixed_version_id
  end

  def test_overwrite_with_permission_should_update
    Role.find(1).add_permission!(:overwrite_conflicting_updates)

    assert_difference 'Journal.count' do
      put_stale_update(conflict_resolution: 'overwrite')
    end

    assert_response :found
    assert_equal 4, Issue.find(1).fixed_version_id
  end

  def test_edit_form_should_include_field_cascades
    get :edit, params: {id: 1}

    assert_response :success
    assert_includes response.body, 'var cascades'
  end

  private

  def put_stale_update(extra = {})
    put :update, params: {
      id: 1,
      issue: {fixed_version_id: 4, notes: 'stale update', lock_version: 2}
    }.merge(extra)
  end
end
