require 'redmine'

Redmine::Plugin.register :minutekey do
  name 'MinuteKey'
  author 'Hillman'
  description 'MinuteKey changes to Redmine: Meru sign-in, K2 auth source and issue rules'
  version '1.0.0'

  requires_redmine version_or_higher: '6.0.0'

  project_module :issue_tracking do
    permission :overwrite_conflicting_updates, {}, require: :member
  end
end

# init.rb runs on every code reload in development, so each patch is applied once
{
  ApplicationController => Minutekey::ApplicationControllerPatch,
  AccountController => Minutekey::AccountControllerPatch,
  IssuesController => Minutekey::IssuesControllerPatch,
  Issue => Minutekey::IssuePatch
}.each do |klass, patch|
  klass.prepend(patch) unless klass.ancestors.include?(patch)
end

# A development reload rebuilds Redmine's hook registry, so the listener is
# registered again from here on every reload
Minutekey::Hooks
