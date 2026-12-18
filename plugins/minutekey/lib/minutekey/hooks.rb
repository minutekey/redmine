module Minutekey
  class Hooks < Redmine::Hook::ViewListener
    # Error code cascades, tracking number links and status automation on the issue form
    render_on :view_issues_form_details_bottom, partial: 'minutekey/field_cascades'
  end
end
