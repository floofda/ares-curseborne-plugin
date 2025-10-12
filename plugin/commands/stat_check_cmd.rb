module AresMUSH
  module Curseborne
    class StatCheckCmd
      include CommandHandler

      attr_accessor :target, :stat

      def parse_args
        args = cmd.parse_args(/(?<arg1>[^\/]+)?\/?(?<arg2>[^\=]+)?/)
        self.target = trim_arg(args.arg1)
        self.stat = trim_arg(args.arg2)
      end

      def required_args
        [ self.target ]
      end

      def handle
        if self.target != enactor_name && !Curseborne.is_st?(enactor)
          return Curseborne.system_emit t('curseborne.permission_denied'), client
        end
        target = Character.named(self.target)
        return Curseborne.system_emit(t('curseborne.invalid_character', char: self.target)) if !target

        if !self.stat
          target.sheet.merits.each { |m|
            stat = Curseborne.get_stat_from_config Curseborne.merits(target.sheet.template), m.name

            next Curseborne.system_emit(t('curseborne.invalid_stat', stat: self.stat), client) if !stat
            next Curseborne.system_emit(t('curseborne.no_reqs_found_stat', stat: stat['name']), client, nil, :info) if !stat['reqs']

            met = Curseborne.parse_expression(stat['reqs'], target.sheet)
            if !met
              Curseborne.system_emit t('curseborne.reqs_not_met_for_stat', stat: stat['name'], reqs: stat['reqs']), client
            else
              Curseborne.system_emit t('curseborne.reqs_met_for_stat', stat: stat['name']), client, nil, :info
            end
          }
          return
        end

        stat = Curseborne.get_stat_from_config Curseborne.merits(target.sheet.template), self.stat
        return Curseborne.system_emit(t('curseborne.invalid_stat', stat: self.stat), client) if !stat
        return Curseborne.system_emit(t('curseborne.no_reqs_found_stat', stat: stat['name']), client, nil, :info) if !stat['reqs']

        met = Curseborne.parse_expression(stat['reqs'], target.sheet)

        if !met
          Curseborne.system_emit t('curseborne.reqs_not_met_for_stat', stat: stat['name'], reqs: stat['reqs']), client
        else
          Curseborne.system_emit t('curseborne.reqs_met_for_stat', stat: stat['name']), client, nil, :info
        end
      end
    end
  end
end
