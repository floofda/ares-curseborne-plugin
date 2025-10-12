module AresMUSH
  module Curseborne
    class CombatCursorCmd
      include CommandHandler

      def handle
        combat = Combat.find(scene_id: enactor_room.scene.id).first if enactor_room.scene
        return Curseborne.system_emit(t('curseborne.no_combat_tracker_found_for_scene'), client) if !combat

        if !enactor.is_approved? && !Curseborne.is_st?(enactor)
          return Curseborne.system_emit t('curseborne.character_must_be_approved', name: enactor.name), client
        end

        msg = cmd.switch == 'next' ?
          t('curseborne.combat_next_char', name: Curseborne.next_combatant(combat)) :
          t('curseborne.combat_prev_char', name: Curseborne.prev_combatant(combat))

        Curseborne.system_emit msg, client, enactor_room, :info
      end
    end
  end
end
