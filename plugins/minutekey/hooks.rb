# Loaded once from init.rb rather than autoloaded from lib/: Redmine keeps every
# listener class it has seen, so a class redefined by a development code reload
# would render the partial twice
class MinutekeyHooks < Redmine::Hook::ViewListener
  # Error code cascades, tracking number links and status automation on the issue form
  render_on :view_issues_form_details_bottom, partial: 'minutekey/field_cascades'
end
