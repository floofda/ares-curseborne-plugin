module AresMUSH
  module Curseborne
    class CombatCmd
      include CommandHandler

      attr_accessor :target

      def parse_args
        self.target = !cmd.args ? enactor_name : titlecase_arg(cmd.args)
      end

      def handle
        if self.target != enactor_name && !Curseborne.can_view_sheets?(enactor) && !Curseborne.is_st?(enactor)
          return Curseborne.system_emit t('curseborne.permission_denied'), client
        end

        combat = Combat.find(scene_id: enactor_room.scene.id).first if enactor_room.scene

        ClassTargetFinder.with_a_character(self.target, client, enactor) do |model|
          if !model.is_approved? && !Curseborne.is_st?(enactor)
            return Curseborne.system_emit t('curseborne.character_must_be_approved', name: model.name), client
          end
          template = CombatTemplate.new(combat, model, client, cmd.switch)
          client.emit template.render
        end
      end
    end
  end
end
