module AresMUSH
  module CoD
    class StatBuyCmd
      include CommandHandler

      attr_accessor :stat

      # person/type:stat
      def parse_args
        args = cmd.parse_args(/(?<arg1>[^\/]+)?/)
        self.stat = trim_arg(args.arg1)
      end

      def required_args
        [ self.stat ]
      end

      def handle
        # if self.stat != enactor_name && !Curseborne.is_st?(enactor)
        #   return Curseborne.system_emit t('curseborne.permission_denied'), client
        # end
        # stat = Character.named(self.stat)
        # return Curseborne.system_emit(t('curseborne.invalid_character', char: self.stat)) if !stat

      end
    end
  end
end
