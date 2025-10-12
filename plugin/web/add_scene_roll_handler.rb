module AresMUSH
  module Curseborne
    class AddSceneRollHandler
      def handle(request)
        scene = Scene[request.args['id']]
        char = Character.named(request.args['char']) || Npc.named(request.args['char'])
        enactor = request.enactor
        data = request.args

        error = Website.check_login(request)
        return error if error

        return { c_error: t('webportal.not_found') } if !scene
        return { c_error: t('scenes.access_not_allowed') } if !Scenes.can_read_scene? enactor, scene
        return { c_error: t('scenes.scene_already_completed') } if scene.completed
        if !Curseborne.is_st?(enactor) && (Curseborne.is_npc?(char) && char.creator_id != enactor.id)
          return { c_error: t('curseborne.no_permission_to_change_x', name: char.name) }
        end

        return Curseborne.system_emit(t('curseborne.invalid_character', char: data['char']), nil, scene.room) if !char

        if !char.is_approved?
          return Curseborne.system_emit t('curseborne.character_must_be_approved', name: char.name), nil, scene.room
        end

        if Curseborne.to_b(data['wp']) && (Curseborne.get_rating(char.sheet, 'curr_wp') < 1)
          return Curseborne.system_emit t('curseborne.insufficient_resource', type: 'Willpower'), nil, scene.room
        end

        res, error, dice = Curseborne.build_roll_emit({
          enactor: enactor,
          char: char,
          target: data['target'].blank? ? nil : data['target'],
          opposed: Curseborne.to_b(data['opposed']),
          modified: Curseborne.to_b(data['modified']),
          wp: Curseborne.to_b(data['wp']),
          rote: Curseborne.to_b(data['rote']),
          again: data['again'].to_i,
          char_roll_str: data['char_roll_str'],
          target_roll_str: data['target_roll_str']
        })

        return { c_error: error } if error
        Curseborne.roll_notify scene, char, dice
        Curseborne.emit_message res, nil, scene.room, true
        dice
      end
    end
  end
end
