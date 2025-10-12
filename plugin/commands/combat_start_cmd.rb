module AresMUSH
  module Curseborne
    class CombatStartCmd
      include CommandHandler

      def handle
        if !enactor.is_approved? && !Curseborne.is_st?(enactor)
          return Curseborne.system_emit t('curseborne.character_must_be_approved', name: enactor.name), client
        end

        combat = Combat.find(scene_id: enactor_room.scene.id).first if enactor_room.scene
        return Curseborne.system_emit(t('curseborne.combat_tracker_already_exists_for_scene'), client) if combat

        scene = enactor_room.scene
        return Curseborne.system_emit(t('curseborne.combat_tracker_requires_an_active_scene'), client) if !scene

        combat = Combat.create(scene_id: scene.id, owner_id: enactor.id)
        Curseborne.combat_notify combat
        Curseborne.system_emit t('curseborne.combat_tracker_started'), client, enactor_room, :info
      end
    end
  end
end
