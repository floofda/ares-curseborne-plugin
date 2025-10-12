module AresMUSH
  module Curseborne
    class CombatEndCmd
      include CommandHandler

      def handle
        if !enactor.is_approved? && !Curseborne.is_st?(enactor)
          return Curseborne.system_emit t('curseborne.character_must_be_approved', name: enactor.name), client
        end

        combat = Combat.find(scene_id: enactor_room.scene.id).first if enactor_room.scene
        return Curseborne.system_emit(t('curseborne.no_combat_tracker_found_for_scene'), client) if !combat

        Curseborne.combat_notify combat, :delete
        combat.delete
        Curseborne.system_emit t('curseborne.combat_tracker_ended'), client, enactor_room, :info
      end
    end
  end
end
