module HearthUi
  # Finds motion that ignores prefers-reduced-motion, for an app's tests:
  #
  #   require "hearth_ui/reduced_motion"
  #
  #   class ReducedMotionTest < ActiveSupport::TestCase
  #     test "everything that moves has a reduced-motion version" do
  #       assert_empty HearthUi::ReducedMotion.problems(Rails.root)
  #     end
  #   end
  #
  # It reads hearth.css and then the app's stylesheets, the order the layouts
  # load them in, and reports:
  #
  # - @keyframes that move something, with no fade (or empty) version of the
  #   same name in a later `@media (prefers-reduced-motion: reduce)` block
  # - :hover and :active rules that shift, grow or turn something, with no
  #   reduce rule putting it back
  # - transitions of position or size that no reduce rule turns off
  # - scripts that scroll smoothly or animate without asking matchMedia
  #
  # A rule inside `@media (prefers-reduced-motion: no-preference)` is fine as
  # it is. So is one with a comment inside it saying `reduced-motion: ok` and
  # why. It reads the text, not the page, so it's a safety net and no
  # replacement for turning the setting on and looking.
  class ReducedMotion
    STYLESHEET = File.expand_path("../../app/assets/stylesheets/hearth.css", __dir__)
    TRANSFORMS = %w[transform translate scale rotate].freeze
    MOVING = (TRANSFORMS + %w[top right bottom left inset width height margin offset all]).freeze
    STILL = /\A(none|0|0deg|1|auto|initial|unset)\z/
    OK = /reduced-motion: ok/
    SCRIPTED = /behavior:\s*["']smooth["']|\.animate\(|\.startViewTransition\(|\.style\.transition\s*=/

    Rule = Struct.new(:file, :line, :media, :selectors, :declarations, :body, :order) do
      def reduce? = media.match?(/prefers-reduced-motion:\s*reduce/)
      def opted_in? = media.match?(/prefers-reduced-motion:\s*no-preference/) || body.match?(OK)
      def [](property) = declarations[property]
    end
    Keyframes = Struct.new(:file, :line, :media, :name, :body, :order) do
      def reduce? = media.match?(/prefers-reduced-motion:\s*reduce/)
      def opted_in? = media.match?(/prefers-reduced-motion:\s*no-preference/) || body.match?(OK)
      def moves? = body.gsub(%r{/\*.*?\*/}m, "").match?(/(?<![\w-])(#{MOVING.join("|")})(-\w+)?\s*:/)
    end

    # What's wrong in the app at root, as "file:line what" strings.
    def self.problems(root)
      root = root.to_s
      new(stylesheets: [ STYLESHEET, *Dir["#{root}/app/assets/stylesheets/**/*.css"].sort ].uniq,
          scripts: Dir["#{root}/app/javascript/**/*.js"].sort, root: root).problems
    end

    def initialize(stylesheets:, scripts: [], root: nil)
      @root = root
      @rules, @keyframes = [], []
      stylesheets.each { |file| parse(File.read(file), file) }
      @reduce = @rules.select(&:reduce?)
      @scripts = scripts
    end

    def problems
      keyframe_problems + state_problems + transition_problems + script_problems
    end

    private
      def keyframe_problems
        @keyframes.group_by(&:name).filter_map do |name, all|
          last = all.reject(&:opted_in?).max_by(&:order)
          next if last.nil? || !last.moves?
          next if last_is_unused?(name)
          at last, "@keyframes #{name} moves; add a fade or an empty one to the reduced-motion block"
        end
      end

      # Every rule that plays it is opted in, or stopped by a reduce rule.
      def last_is_unused?(name)
        playing = @rules.reject { |rule| rule.reduce? || rule.opted_in? }.select { |rule| animation(rule)&.match?(/(?<![\w-])#{Regexp.escape(name)}(?![\w-])/) }
        playing.all? do |rule|
          rule.selectors.all? { |selector| covered?(selector, rule) { |r| animation(r) == "none" || r["display"] == "none" } }
        end
      end

      def animation(rule) = rule["animation"] || rule["animation-name"]

      def state_problems
        moving_rules { |rule| TRANSFORMS.select { |property| rule[property] && !rule[property].match?(STILL) } }.filter_map do |rule, properties|
          left = rule.selectors.select { |selector| selector.match?(/:(hover|active)(?![\w-])/) }.reject do |selector|
            properties.all? { |property| covered?(selector, rule) { |r| r[property]&.match?(STILL) } }
          end
          at rule, "#{left.join(", ")} moves; undo its #{properties.join(" and ")} in the reduced-motion block" if left.any?
        end
      end

      def transition_problems
        moving_rules { |rule| moving_transitions(rule) }.filter_map do |rule, properties|
          left = rule.selectors.reject do |selector|
            covered?(selector, rule) { |r| r["transition"] && moving_transitions(r).empty? || r["display"] == "none" } ||
              covered?(selector, rule, ignore_state: true) { |r| (properties - r.declarations.keys).empty? && properties.all? { |property| r[property].match?(STILL) } }
          end
          at rule, "#{left.join(", ")} transitions #{properties.join(" and ")}; turn that off in the reduced-motion block" if left.any?
        end
      end

      def script_problems
        @scripts.filter_map do |file|
          text = File.read(file)
          next if text.match?(/prefers-reduced-motion/) || !(match = text.match(SCRIPTED))
          "#{short(file)}:#{match.pre_match.count("\n") + 1} moves things (#{match[0]}); check matchMedia(\"(prefers-reduced-motion: reduce)\")"
        end
      end

      def moving_rules
        @rules.reject { |rule| rule.reduce? || rule.opted_in? }.map { |rule| [ rule, yield(rule) ] }.reject { |_, properties| properties.empty? }
      end

      def moving_transitions(rule)
        value = rule["transition-property"] || rule["transition"] or return []
        value.gsub(/\([^()]*(\([^()]*\)[^()]*)*\)/, "").split(",").map { |part| part.split.first.to_s }
             .select { |property| MOVING.any? { |moving| property == moving || property.start_with?("#{moving}-") } }
      end

      # Does a reduce rule the block accepts reach all of what selector does,
      # and win over it?
      def covered?(selector, rule, ignore_state: false)
        wanted = expand(selector)
        wanted.all? do |want|
          @reduce.any? do |candidate|
            yield(candidate) && candidate.selectors.flat_map { |s| expand(s) }.any? do |have|
              reaches?(ignore_state ? stateless(have) : have, want) &&
                (ignore_state || beats?(candidate, have, rule, want))
            end
          end
        end
      end

      def beats?(candidate, have, rule, want)
        ((specificity(have) <=> specificity(want)).nonzero? || (candidate.order <=> rule.order)) > 0
      end

      # have matches everything want does: its last compound asks for no more
      # than want's, and each one before it is found, in order, further up.
      def reaches?(have, want)
        have, want = compounds(have), compounds(want)
        return false unless within?(have.pop, want.pop)
        have.reverse_each do |compound|
          index = want.rindex { |other| within?(compound, other) } or return false
          want = want.first(index)
        end
        true
      end

      def within?(have, want)
        want += [ ".icon" ] if want.any? { |part| part.start_with?(".icon-") } # IconsHelper gives both
        (have - want - [ "*" ]).empty? && have.grep(/\A::/) == want.grep(/\A::/)
      end

      def compounds(selector)
        selector.gsub(/\s*[>+~]\s*(?![^(]*\))/, " ").split(/\s+(?![^(\[]*[)\]])/).map { |compound| simples(compound) }
      end

      def simples(compound)
        compound.scan(/::?[\w-]+(?:\((?:[^()]|\([^()]*\))*\))?|\[[^\]]*\]|[.#]?[\w-]+|\*/)
      end

      def stateless(selector) = selector.gsub(/:(hover|active)(?![\w-])/, "")

      # :is(a, b) c => [ "a c", "b c" ], innermost first.
      def expand(selector)
        match = selector.match(/:is\(((?:[^()]|\([^()]*\))*)\)/) or return [ selector ]
        split(match[1]).flat_map do |option|
          # A type can't follow a class in one compound; it still reads as one here.
          expand("#{match.pre_match}#{"\u200b" if option.match?(/\A[a-z]/i)}#{option}#{match.post_match}".delete("\u200b"))
        end
      end

      # Close enough to compare: ids, then classes, then elements.
      def specificity(selector)
        parts = compounds(selector.gsub(/:not\(([^()]*)\)/, '\1')).flatten
        [ parts.count { |part| part.start_with?("#") },
          parts.count { |part| part.match?(/\A(\.|\[|:(?!:))/) },
          parts.count { |part| part.match?(/\A(::|[a-z])/i) } ]
      end

      def split(list) = list.split(/,(?![^(]*\))/).map(&:strip)

      def parse(text, file)
        blank = ->(match) { match.gsub(/[^\n]/, " ") }
        code = text.gsub(%r{/\*.*?\*/}m, &blank).gsub(/"[^"\n]*"/) { |string| string.tr("{};", "   ") }
        walk(code, text, 0, code.length, "", file)
      end

      def walk(code, text, from, to, media, file)
        while (open = code.index("{", from)) && open < to
          semicolon = code.rindex(";", open)
          from = semicolon + 1 if semicolon && semicolon >= from
          prelude = code[from...open].strip.gsub(/\s+/, " ")
          line = code[0...from + code[from...open][/\A\s*/].length].count("\n") + 1
          close = closing(code, open)
          order = @rules.size + @keyframes.size
          if prelude.match?(/\A@(-\w+-)?keyframes/)
            @keyframes << Keyframes.new(file, line, media, prelude.split.last, text[open + 1...close], order)
          elsif prelude.match?(/\A@(media|supports|layer|container)/)
            walk(code, text, open + 1, close, "#{media} #{prelude}", file)
          elsif !prelude.start_with?("@")
            declarations = code[open + 1...close].split(";").filter_map { |pair| pair.split(":", 2).map(&:strip) if pair.include?(":") }.to_h
            @rules << Rule.new(file, line, media, split(prelude), declarations, text[open + 1...close], order)
          end
          from = close + 1
        end
      end

      def closing(code, open)
        depth = 0
        (open...code.length).each do |index|
          depth += 1 if code[index] == "{"
          depth -= 1 if code[index] == "}"
          return index if depth.zero?
        end
        code.length
      end

      def at(node, message) = "#{short(node.file)}:#{node.line} #{message}"
      def short(file) = file == STYLESHEET ? "hearth.css" : @root ? file.delete_prefix("#{@root}/") : File.basename(file)
  end
end
