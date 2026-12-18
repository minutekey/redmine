module Minutekey
  module IssuePatch
    def self.prepended(base)
      base.validate :validate_assignee_present_on_status_change
    end

    # A parent can be closed while it has open subtasks; only blocking issues prevent closing
    def closable?
      if blocked?
        @transition_warning = l(:notice_issue_not_closable_by_blocking_issue)
        return false
      end
      true
    end

    private

    def validate_assignee_present_on_status_change
      if status_id_changed? && !status.is_closed? && status_id != 1 && assigned_to_id.blank?
        errors.add(:assigned_to_id, :blank, message: "must be specified when changing status")
      end
    end
  end
end
