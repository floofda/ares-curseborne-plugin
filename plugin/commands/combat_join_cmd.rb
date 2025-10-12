module AresMUSH
  module Curseborne
    class CombatJoinCmd
      include CommandHandler

      def handle
        if !enactor.is_approved? && !Curseborne.is_st?(enactor)
          return Curseborne.system_emit t('curseborne.character_must_be_approved', name: enactor.name), client
        end

        combat = Combat.find(scene_id: enactor_room.scene.id).first if enactor_room.scene
        return Curseborne.system_emit(t('curseborne.no_combat_tracker_found_for_scene'), client) if !combat
        return Curseborne.system_emit(t('curseborne.already_in_combat'), client) if Curseborne.is_combatant? combat, enactor

        Curseborne.add_combatant combat, enactor
        Curseborne.system_emit t('curseborne.x_has_joined_combat', name: enactor_name), client, enactor_room, :info
      end
    end
  end
end
