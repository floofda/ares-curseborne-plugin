module AresMUSH
  module Scenes

    def self.custom_scene_data(char)
      sheet = char.sheet.template_config
      sheet[:id] = char.id
      sheet[:name] = char.name
      [:template, :health, :agg_wounds, :lethal_wounds, :bashing_wounds].each do |f|
        sheet[f] = char.sheet.public_send(f)
      end

      {
        is_st: Curseborne.is_st?(char),
        char: sheet,
        config: Global.read_config('curseborne', 'client'),
        settings: char.curseborne_settings
      }
    end

  end
end
