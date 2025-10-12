module AresMUSH
  module Curseborne
    class CurseborneUpdateSettingsHandler

      def handle(request)
        presets = Global.read_config('curseborne', 'char_settings').with_indifferent_access
        enactor = request.enactor

        error = Website.check_login(request)
        return error if error

        new_settings = request.args.map { |key, subset|
          [key, subset.map { |k, v|
            if Curseborne.is_numeric? v
              [k, v.to_i]
            elsif ['true', 'false'].include? v
              [k, Curseborne.to_b(v)]
            else
              [k, v]
            end
          }.to_h]
        }.to_h

        enactor.update(curseborne_settings: enactor.curseborne_settings.merge(new_settings))
        enactor.curseborne_settings
      end

    end
  end
end
