# Offer "Overwrite" on an edit conflict only to users with the overwrite permission.
# Deface's closing_selector doesn't apply to surround, so the option's label and the
# line break after it are wrapped separately; the break goes first, while it still
# directly follows the label.
overwrite_option = "label:has(erb[loud]:contains(\"'conflict_resolution', 'overwrite'\"))"
only_with_permission = <<~ERB.chomp
  <% if User.current.allowed_to?(:overwrite_conflicting_updates, @issue.project) %><%= render_original %><% end %>
ERB

Deface::Override.new virtual_path: 'issues/_conflict',
                     name: 'minutekey_overwrite_break_needs_permission',
                     surround: "#{overwrite_option} + br",
                     text: only_with_permission,
                     sequence: {before: 'minutekey_overwrite_needs_permission'}

Deface::Override.new virtual_path: 'issues/_conflict',
                     name: 'minutekey_overwrite_needs_permission',
                     surround: overwrite_option,
                     text: only_with_permission
