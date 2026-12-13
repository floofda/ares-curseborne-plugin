module AresMUSH
  module Curseborne
    class CharCreatedEventHandler
      def on_event(event)
        char = Character[event.char_id]
        char.update(sheet: Sheet.create)
        char.sheet.update(template: 'Hungry', cg_sheet: { template: 'Hungry' }, character: char)
        groups = char.groups
        groups[:template] = 'Hungry'
        char.update(groups: groups)
        role = Role.find_one_by_name('hungry')
        char.roles.add role
      end
    end
  end
end
