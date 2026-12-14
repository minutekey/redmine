# Open the Meru Assistant on this ticket: first in the ticket's action menu, with the
# message box already holding a prompt that names the ticket. Nothing is sent until the
# user presses Enter there.
Deface::Override.new virtual_path: 'issues/_action_menu',
                     name: 'minutekey_ask_assistant',
                     insert_top: 'div.contextual',
                     text: <<~ERB
                       <%= link_to sprite_icon('message', l(:button_ask_assistant)),
                                   Minutekey::MeruJwtAuth.meru_assistant_url(l(:text_assistant_work_ticket, id: @issue.id)),
                                   class: 'icon icon-ask-assistant', target: '_blank', rel: 'noopener' %>
                     ERB
