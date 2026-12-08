# Load the Redmine helper
require File.expand_path('../../../test/test_helper', __dir__)

# Meru's cookie name and URLs are built from the workspace
ENV['WORKSPACE'] ||= 'test'

# field_updater enqueues a delayed job on every new issue, which the inline adapter can't run
FieldUpdaterJob.queue_adapter = :test
