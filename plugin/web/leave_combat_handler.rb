module AresMUSH
  module Curseborne
    class LeaveCombatHandler
      def handle(request)
        scene = Scene[request.args['scene_id']]
        combat = Combat[request.args['combat_id']]
        enactor = request.enactor

        error = Website.check_login(request)
        return error if error

        return { error: t('webportal.not_found') } if !scene
        return { error: t('scenes.access_not_allowed') } if !Scenes.can_read_scene? enactor, scene
        return { error: t('scenes.scene_already_completed') } if scene.completed
        return { error: t('curseborne.combat_not_found') } if !combat

        Curseborne.remove_combatant combat, enactor
        Curseborne.system_emit t('curseborne.x_has_left_combat', name: enactor.name), nil, scene.room, :info
        return Curseborne.build_web_combat_data(combat)
      end
    end
  end
end
