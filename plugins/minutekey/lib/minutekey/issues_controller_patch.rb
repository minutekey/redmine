module Minutekey
  module IssuesControllerPatch
    private

    # Only users with the overwrite permission may resolve a conflict by
    # overwriting. Without it lock_version is kept, so the save re-raises the
    # conflict instead of clobbering the concurrent update.
    def update_issue_from_params
      if params[:conflict_resolution] == 'overwrite' &&
           !User.current.allowed_to?(:overwrite_conflicting_updates, @issue.project)
        params.delete(:conflict_resolution)
      end
      super
    end

    def save_issue_with_child_records
      saved = super
      unless saved
        Rails.logger.warn "Issue ##{@issue.id} save failed for user #{User.current.login}"
        Rails.logger.warn "  Errors: #{@issue.errors.full_messages.inspect}"
        Rails.logger.warn "  Changes: #{@issue.changes.inspect}"
        Rails.logger.warn "  Custom field values changed: #{@issue.custom_field_values_changed?}"
      end
      saved
    rescue ActiveRecord::StaleObjectError
      Rails.logger.warn "StaleObjectError updating issue ##{@issue.id} by user #{User.current.login} - issue was modified by another process"
      @issue.errors.add :base, l(:notice_locking_conflict)
      raise
    end
  end
end
