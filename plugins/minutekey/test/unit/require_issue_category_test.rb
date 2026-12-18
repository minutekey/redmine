require_relative '../test_helper'
require_relative '../../db/migrate/001_require_issue_category'

class Minutekey::RequireIssueCategoryTest < ActiveSupport::TestCase
  def setup
    User.current = nil
    WorkflowPermission.where(field_name: 'category_id').delete_all
  end

  def test_up_should_require_category_for_every_tracker_role_and_status
    migrate(:up)

    roles = Role.all.select(&:consider_workflow?)
    expected = IssueStatus.count * Tracker.count * roles.size
    assert_equal expected, WorkflowPermission.where(field_name: 'category_id', rule: 'required').count
  end

  def test_up_should_make_category_required_on_issues
    migrate(:up)
    issue = Issue.find(1)

    assert issue.required_attribute?('category_id', User.find(2))
    assert issue.required_attribute?('category_id', User.find(1)), 'admins follow the rule too'

    issue.init_journal(User.find(2))
    issue.category_id = nil
    User.current = User.find(2)
    assert_not issue.save
    assert issue.errors[:category_id].any?
  end

  def test_up_should_keep_existing_rules
    WorkflowPermission.create!(tracker_id: 1, role_id: 1, old_status_id: 1, field_name: 'category_id', rule: 'readonly')
    migrate(:up)

    assert_equal 'readonly',
                 WorkflowPermission.find_by(tracker_id: 1, role_id: 1, old_status_id: 1, field_name: 'category_id').rule
  end

  def test_down_should_not_delete_rules
    migrate(:up)

    assert_raises(ActiveRecord::IrreversibleMigration) { migrate(:down) }
    assert WorkflowPermission.where(field_name: 'category_id', rule: 'required').exists?
  end

  private

  def migrate(direction)
    ActiveRecord::Migration.suppress_messages { RequireIssueCategory.new.migrate(direction) }
  end
end
