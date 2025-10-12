module AresMUSH
  module Curseborne
    class ResourceCmd
      include CommandHandler

      attr_accessor :target, :amount, :msg

      def parse_args
        args = cmd.parse_args(/(?<arg1>[^\/]+)?\/?(?<arg2>[^\=]+)?\=?(?<arg3>.+)?/)
        if Curseborne.is_numeric? args.arg1
          self.target = enactor_name
          self.amount = integer_arg(args.arg1)
        else
          self.target = args.arg1
          self.amount = integer_arg(args.arg2)
        end
        self.msg = args.arg3
      end

      def handle
        if self.target != enactor_name && !Curseborne.is_st?(enactor)
          return Curseborne.system_emit t('curseborne.permission_denied'), client
        end

        amount = self.amount || 1
        target = Character.named(self.target || enactor_name)

        if (cmd.root == 'spend' || cmd.root == 'lose')
          amount = -amount
          action = cmd.root == 'spend' ? 'spent' : 'loses'
        else
          action = 'regains'
        end

        if !target
          return Curseborne.system_emit t('curseborne.invalid_character', char: self.target), client
        elsif !target.is_approved?
          return Curseborne.system_emit t('curseborne.character_must_be_approved', name: target.name), client
        end

        config = Curseborne.get_template_config(target.sheet.template)
        map = [
          { field: 'wp', switch: 'wp', name: 'Willpower' },
          { field: 'resource', switch: config['resource'], name: config['resource'] },
          { field: 'morality', switch: config['morality'], name: config['morality'] }
        ]

        type = map.select { |t| t[:switch]&.downcase&.start_with? (cmd.switch || 'x') }.first
        return Curseborne.system_emit(t('curseborne.invalid_switch', switch: cmd.switch), client) if !type

        stat = Curseborne.get_stat(target.sheet, type[:name])
        curr = Curseborne.get_rating(target.sheet, "curr_#{type[:field]}")

        if !(curr + amount).between?(0, stat[:value])
          return Curseborne.system_emit(t('curseborne.invalid_points'), client)
        end

        Curseborne.set_stat(target.sheet, 'field', "curr_#{type[:field]}", amount)

        msg = "#{enactor_name} #{action} #{amount.abs} #{type[:name]}#{target.name != enactor_name ? " for #{target.name}" : ''}."
        Curseborne.system_emit msg, client, enactor_room, :info
      end
    end
  end
end
