module AresMUSH
  module Curseborne
    class CronEventHandler
      def on_event(event)
        config = Global.read_config('curseborne', 'xp_cron')
        periodic_xp = Global.read_config('curseborne', 'periodic_xp')
        max_xp = Global.read_config('curseborne', 'max_xp')

        if Cron.is_cron_match? config, event.time
          Chargen.approved_chars.each do |char|
            next if max_xp && char.xp >= max_xp
            Curseborne.award_xp(Game.master.system_character, char.sheet, periodic_xp, 'Cron XP')
          end
        end
      end
    end
  end
end
