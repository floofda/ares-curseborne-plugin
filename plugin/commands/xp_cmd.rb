module AresMUSH
  module Curseborne
    class XpCmd
      include CommandHandler

      attr_accessor :target, :amount, :msg

      def parse_args
        args = cmd.parse_args(/(?<arg1>[^\/]+)?\/?(?<arg2>[^\=]+)?\=?(?<arg3>.+)?/)
        if Curseborne.is_numeric? args.arg1
          self.target = enactor_name
          self.amount = args.arg1 ? trim_arg(args.arg1).to_f : nil
        else
          self.target = args.arg1
          self.amount = args.arg1 ? trim_arg(args.arg2).to_f : nil
        end
        self.target = enactor_name if !args.arg1
        self.msg = args.arg3
      end

      def handle
        if cmd.switch && !Curseborne.is_st?(enactor)
          return Curseborne.system_emit t('curseborne.permission_denied'), client
        end

        amount = self.amount || 1
        target = Character.named(self.target || enactor_name)
        if !target
          return Curseborne.system_emit t('curseborne.invalid_character', char: self.target), client
        elsif !target.is_approved?
          return Curseborne.system_emit t('curseborne.character_must_be_approved', name: target.name), client
        end

        curr_xp = Curseborne.get_rating(target.sheet, 'curr_xp').ceil(1)
        if !cmd.switch
          xp = Curseborne.get_rating(target.sheet, 'xp').ceil(1)
          return Curseborne.system_emit t('curseborne.current_xp', curr: curr_xp, total: xp), client, nil, :info
        elsif !['spend', 'award', 'beats'].include? cmd.switch
          return Curseborne.system_emit t('curseborne.invalid_switch', switch: cmd.switch), client
        end

        return Curseborne.sytem_emit t('curseborne.amount_cant_be_negative') if amount < 0
        action = nil
        case cmd.switch
        when 'spend'
          return Curseborne.system_emit t('curseborne.insufficient_xp'), client if amount > curr_xp
          Curseborne.spend_xp(enactor, target.sheet, amount, self.msg)
          action = 'spends'
        when 'award'
          Curseborne.award_xp(enactor, target.sheet, amount.round(1), self.msg)
          action = 'awards'
        when 'beats'
          amount = amount * 0.2
          Curseborne.award_xp(enactor, target.sheet, amount.round(1), self.msg)
          action = 'awards'
        end

        msg = "#{enactor_name} #{action} #{amount.abs.round(1)} " +
          "XP#{target.name != enactor_name ? " #{action == 'awards' ? 'to' : 'for'} " +
          "#{target.name}" : ''}#{self.msg ? ": #{self.msg}" : '.'}"
        Curseborne.system_emit msg, client, nil, :info
        if enactor.id != target.id
          t_client = Global.client_monitor.find_client(target)
          Curseborne.system_emit(msg, t_client, nil, :info) if t_client
        end
      end
    end
  end
end
