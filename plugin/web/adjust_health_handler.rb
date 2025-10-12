module AresMUSH
  module Curseborne
    class AdjustHealthHandler
      def handle(request)
        scene = Scene[request.args['id']]
        target = Character.named(request.args['char']) || Npc.named(request.args['char'])
        enactor = request.enactor
        data = request.args
        amount = data['value'].to_i

        error = Website.check_login(request)
        return error if error

        return { c_error: t('webportal.not_found') } if !scene
        return { c_error: t('scenes.access_not_allowed') } if !Scenes.can_read_scene? enactor, scene
        return { c_error: t('scenes.scene_already_completed') } if scene.completed
        if !Curseborne.is_st?(enactor) && (Curseborne.is_npc?(target) && target.creator_id != enactor.id)
          return { c_error: t('curseborne.no_permission_to_change_x', name: target.name) }
        end

        data = request.args
        res, error = Curseborne.build_adjust_health_emit({
          enactor: enactor,
          char: target&.name || enactor.name,
          value: data['value'].to_i,
          type: ['agg', 'lethal', 'bashing'][[data['agg'], data['lethal'], data['bashing']].index(true) || 2]
        })

        return { c_error: error } if error
        Curseborne.emit_message res, nil, scene.room, true
        {}
      end
    end
  end
end
