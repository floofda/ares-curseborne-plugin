module AresMUSH
  module Curseborne
    class StatCmd
      include CommandHandler

      attr_accessor :target, :stat, :value, :msg

      def parse_args
        args = cmd.parse_args(/(?<target>[^\/]+)\/(?<stat>[^\=]+)\=?(?<msg>.+)?/)
        self.target = trim_arg(args.target)
        split = trim_arg(args.stat).split(':')
        self.value = split.pop
        self.stat = split.join(':')
        self.value = 0 if cmd.switch == 'remove'
        self.msg = trim_arg(args.msg)
      end

      def required_args
        [ self.target, self.stat, self.value ]
      end

      def handle
        return Curseborne.system_emit(t('curseborne.permission_denied'), client) if !enactor.is_admin?
        return Curseborne.system_emit(t('curseborne.invalid_switch'), client) if !cmd.switch

        target = Character.named(self.target || enactor_name)
        if !target
          return Curseborne.system_emit t('curseborne.invalid_character', char: self.target), client
        elsif !target.is_approved?
          return Curseborne.system_emit t('curseborne.character_must_be_approved', name: target.name), client
        end

        name, spec = self.stat.split('.')
        type_name, name = name.split(':')

        if !name
          name = type_name
          type_name = nil
        end
        self.stat = "#{name}#{spec ? ".#{spec}" : ''}"

        category = Curseborne.get_stat_category(target.sheet, self.stat)
        return Curseborne.system_emit(t('curseborne.invalid_stat', stat: self.stat), client) if !category

        if category == 'Ability'
          type = Curseborne.get_ability_type(target.sheet.template, type_name)
          stat = Curseborne.get_stat(target.sheet, self.stat, category, type)
          stat = nil if stat && type && stat.type != type.dig('name')
          type = Curseborne.get_ability_type(target.sheet.template, stat.type) if stat
        else
          stat = Curseborne.get_stat(target.sheet, self.stat, category)
        end

        if stat
          mod_name = "#{Curseborne.get_field(stat, :name)}"
          if category == 'Merit' && !Curseborne.get_field(stat, :spec).nil?
            mod_name += ".#{Curseborne.get_field(stat, :spec)}"
          elsif category == 'Skill' && spec
            mod_name += ".#{Curseborne.get_skill_specialty(stat, spec) || spec}"
          elsif category == 'Ability' && type['spec_required'] && !Curseborne.get_field(stat, :spec).nil?
            mod_name += ".#{Curseborne.get_field(stat, :spec)}"
          end
        end

        if !stat
          stat = Curseborne.get_config_stat(target.sheet.template, name, type&.dig('name'))
          return Curseborne.system_emit(t('curseborne.x_not_on_sheet', stat: stat['name']), client) if stat && self.value == '0'
          stat.delete('has_spec') if type && !type['spec_required']
          mod_name = "#{stat['name']}#{stat['has_spec'] ? ".#{spec}" : ''}" if stat
        end

        return Curseborne.system_emit(t('curseborne.invalid_stat', stat: self.stat), client) if !stat
        if category == 'Ability'
          ability = Curseborne.abilities(target.sheet.template, type&.dig('config')).select { |a| a['name'] == name }.first
          category = "#{type&.dig('name') || ''}#{category}"

          if !spec && (type ? type['spec_required'] : Curseborne.get_field(ability, :has_spec))
            return Curseborne.system_emit t('curseborne.requires_more_info', field: Curseborne.get_field(ability, :name)), client
          end
        elsif !spec && Curseborne.get_field(stat, :has_spec)
          return Curseborne.system_emit t('curseborne.requires_more_info', field: Curseborne.get_field(stat, :name)), client
        end

        new_value = self.value.gsub(/^[+-]/, '')
        action = cmd.switch.to_sym
        actions = { set: 'set to', raise: 'raised by', lower: 'lowered by' }

        if [:raise, :lower].include?(action)
          if !Curseborne.is_numeric?(new_value)
            return Curseborne.system_emit t('curseborne.value_must_be_numeric', value: self.value), client
          end
          new_value = "#{:lower == action ? '-' : '+'}#{new_value}"
        end

        Curseborne.create_modification(enactor, target.sheet, "#{category}:#{mod_name}:#{new_value}", self.msg)
        Curseborne.run_modifications(target.sheet)
        Curseborne.build_derived_stats(target.sheet, true)

        msg = "#{mod_name} #{actions[action]} '#{new_value.gsub(/^[+-]/, '')}' on #{target.name}."
        Curseborne.system_emit msg, client, nil, :info
      end
    end
  end
end
