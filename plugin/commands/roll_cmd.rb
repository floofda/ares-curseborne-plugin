module AresMUSH
  module Curseborne
    class RollCmd
      include CommandHandler

      attr_accessor :wp, :rote, :again, :char, :target, :char_roll_str, :target_roll_str

      def parse_args
        self.char = enactor_name

        allowed_switches = ['strict', '9', '8', 'rote', 'wp']
        matches = /(\/(?<switches>([\/\d\w]+)))?\s+(?<args>.+)*/.match(cmd.raw.strip)
        switches = (matches && matches[:switches]) ? matches[:switches].split('/') : []

        if !switches.empty?
          invalid = switches - allowed_switches
          if !invalid.empty?
            return Curseborne.system_emit t('curseborne.invalid_roll_switches', switches: invalid.join(', ')), client
          end
        end

        self.wp = switches.include? 'wp'
        self.rote = switches.include? 'rote'
        self.again = (['strict', '9', '8'] & switches).first || '10'

        set_values = lambda { |str, name|
          return if str.nil?
          c, roll_str = str.split('/')
          return [c.strip, roll_str.strip] if roll_str || name.nil?
          return [name.strip, c.strip]
        }

        return if !matches || !matches[:args]
        side_1, side_2 = matches[:args]&.split(/@|vs/)
        self.char, self.char_roll_str = set_values.call(side_1, self.char)
        self.target, self.target_roll_str = set_values.call(side_2, nil)
      end

      def required_args
        [ self.char, self.char_roll_str ]
      end

      def handle
        if self.char != enactor_name && !Curseborne.is_st?(enactor)
          return Curseborne.system_emit t('curseborne.permission_denied'), client
        end

        char = Character.named(self.char)
        return Curseborne.system_emit(t('curseborne.invalid_character', char: self.char), client) if !char

        if !char.is_approved?
          return Curseborne.system_emit t('curseborne.character_must_be_approved', name: char.name), client
        end

        if self.wp && (Curseborne.get_rating(char.sheet, 'curr_wp') < 1)
          return Curseborne.system_emit t('curseborne.insufficient_resource', type: 'Willpower'), client
        end

        res, error, dice = Curseborne.build_roll_emit({
          enactor: enactor,
          char: char,
          target: self.target,
          opposed: cmd.args.include?('vs'),
          modified: cmd.args.include?('@'),
          wp: self.wp,
          rote: self.rote,
          again: self.again,
          char_roll_str: self.char_roll_str,
          target_roll_str: self.target_roll_str
        })

        return Curseborne.system_emit(error, client) if error
        Curseborne.roll_notify(enactor_room.scene, char, dice) if enactor_room.scene
        Curseborne.emit_message(res, client, enactor_room, 'roll results')
      end
    end
  end
end
