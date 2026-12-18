require_relative '../test_helper'

class Minutekey::IssuePatchTest < ActiveSupport::TestCase
  def setup
    User.current = nil
  end

  def test_parent_with_open_subtask_should_be_closable
    parent = Issue.generate!
    Issue.generate!(parent_issue_id: parent.id)

    assert parent.reload.closable?
    assert parent.new_statuses_allowed_to(User.find(1)).any?(&:is_closed?)
  end

  def test_blocked_issue_should_not_be_closable
    blocked = Issue.generate!
    IssueRelation.create!(issue_from: Issue.generate!, issue_to: blocked, relation_type: IssueRelation::TYPE_BLOCKS)

    assert_not blocked.reload.closable?
  end

  def test_changing_to_open_status_other_than_new_should_require_assignee
    issue = Issue.generate!(status_id: 1, assigned_to_id: nil)
    issue.status_id = 2

    assert_not issue.save
    assert_includes issue.errors[:assigned_to_id], 'must be specified when changing status'
  end

  def test_changing_status_with_assignee_should_save
    issue = Issue.generate!(status_id: 1, assigned_to_id: nil)
    issue.status_id = 2
    issue.assigned_to_id = 2

    assert issue.save
  end

  def test_closing_without_assignee_should_save
    issue = Issue.generate!(status_id: 1, assigned_to_id: nil)
    issue.status_id = 5

    assert issue.save
  end

  def test_editing_without_status_change_should_not_require_assignee
    issue = Issue.generate!(status_id: 2, assigned_to_id: 2)
    issue.update_column(:assigned_to_id, nil)
    issue.reload.subject = 'Changed'

    assert issue.save
  end
end
