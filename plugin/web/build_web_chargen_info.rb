module AresMUSH
  module Curseborne
    class BuildWebChargenInfo

      def build(char)
        template = char.sheet.template

        build = {
          attributes: Curseborne.attributes,
          skills: Curseborne.skills,
          merits: Curseborne.merits(template),
          template_info: Curseborne.get_template_config(template)
        }
        if build[:template_info]['abilities']
          build[:template_info]['abilities'].each { |a| build[a['key']] = Curseborne.abilities(template, a['config']) }
        end
        build
      end

    end
  end
end
