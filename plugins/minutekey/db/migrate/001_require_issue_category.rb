# Category is required on every issue. This sets Redmine's own rule for it,
# Administration > Workflow > Fields permissions: Category = Required, for every
# tracker, every role that follows workflows and every status. A tracker or role
# added later needs the rule set there by hand.
class RequireIssueCategory < ActiveRecord::Migration[7.2]
  FIELD = 'category_id'

  def up
    roles = Role.all.select(&:consider_workflow?)
    IssueStatus.find_each do |status|
      Tracker.find_each do |tracker|
        roles.each do |role|
          WorkflowPermission.find_or_create_by!(
            tracker_id: tracker.id, role_id: role.id, old_status_id: status.id, field_name: FIELD
          ) { |permission| permission.rule = 'required' }
        end
      end
    end
  end

  # The rules this migration added can't be told apart from ones set in
  # Administration > Workflow, before or since, so they are left in place
  def down
    raise ActiveRecord::IrreversibleMigration,
          'Remove the Category = Required rules in Administration > Workflow > Fields permissions'
  end
end
