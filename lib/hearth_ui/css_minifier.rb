require "strscan"

module HearthUi
  # Takes the comments and needless whitespace out of a stylesheet, and nothing
  # else: no value, selector, rule or order is changed, empty rules included.
  #
  #   HearthUi::CssMinifier.minify(".a {\n  color: red; /* why */\n}") # => ".a{color:red}"
  #
  # Strings, url() and escapes are copied as they are. A space stays wherever it
  # could mean something: between selectors, around + and - in calc(), before a
  # parenthesis, inside a custom property. CSS it can't follow (a comment or
  # string left open, brackets that don't match) comes back untouched.
  #
  # Change VERSION with anything that changes the output: it's part of every
  # digest, and a digested file is cached for a year.
  class CssMinifier
    VERSION = 1

    # CSS's own whitespace; Ruby's \s has \v too.
    SPACE = /[ \t\n\r\f]+/n
    COMMENT = %r{/\*.*?\*/}mn
    STRING = /"(?:[^"\\\n\r\f]|\\(?:\r\n|.))*"|'(?:[^'\\\n\r\f]|\\(?:\r\n|.))*'/mn
    URL = /url\([ \t\n\r\f]*(?!["' \t\n\r\f])(?:[^"'()\\ \t\n\r\f]|\\[^\n\r\f])*[ \t\n\r\f]*\)/in
    # The space after a hex escape is part of it: "\31 0" is "10".
    ESCAPE = /\\(?:\h{1,6}(?:\r\n|[ \t\n\r\f])?|[^\n\r\f])/n
    WORD = /(?:[\w-]|[^\x00-\x7f])+/n
    CLOSING = { "(" => ")", "[" => "]", "{" => "}" }.freeze

    class Unreadable < StandardError; end

    def self.minify(css) = new(css).minify

    def initialize(css)
      @css = css
    end

    def minify
      @tokens = tokenize(@css.b)
      @index = 0
      @out = "".b
      block(nested: false)
      @out.force_encoding(@css.encoding)
    rescue Unreadable
      @css
    end

    private
      # Strings of one character are punctuation. :space is any run of
      # whitespace and comments, and :gap a comment with no whitespace around it.
      def tokenize(css)
        scanner = StringScanner.new(css)
        tokens = []
        until scanner.eos?
          if scanner.match?(SPACE) || scanner.match?(%r{/\*}n)
            tokens << blank(scanner)
          elsif (text = scanner.scan(STRING) || scanner.scan(URL) || scanner.scan(ESCAPE) || scanner.scan(WORD))
            tokens << text
          else
            char = scanner.getch
            raise Unreadable if char.match?(/["'\\]/n)
            tokens << char
          end
        end
        tokens
      end

      def blank(scanner)
        spaced = false
        loop do
          if scanner.skip(SPACE)
            spaced = true
          elsif !scanner.skip(COMMENT)
            raise Unreadable if scanner.match?(%r{/\*}n)
            return spaced ? :space : :gap
          end
        end
      end

      # A stylesheet, or what's between a rule's braces: declarations, rules
      # and at-rules, in any mix.
      def block(nested:)
        ending = nil # the last statement's ";", held back: the one before "}" isn't needed
        loop do
          @index += 1 while blank?(@tokens[@index]) || @tokens[@index] == ";"
          token = @tokens[@index]
          if token.nil? || token == "}"
            raise Unreadable if token.nil? == nested
            @out << ending if ending && !nested
            return
          end
          @out << ending if ending
          ending = statement(nested)
        end
      end

      def statement(nested)
        tokens, ending = take
        if ending == "{"
          @out << prelude(tokens) << "{"
          @index += 1
          block(nested: true)
          @out << "}"
          @index += 1
          nil
        elsif tokens.first == "@"
          @out << squeeze(tokens, around: [ "," ])
          ";"
        else
          raise Unreadable unless nested
          declaration(tokens)
        end
      end

      # Everything up to the "{", ";" or "}" that ends a statement, leaving
      # @index on it. A custom property may hold braces of its own.
      def take
        start = @index
        custom = custom_property?(start)
        open = []
        while (token = @tokens[@index])
          break if open.empty? && (token == ";" || token == "}" || (token == "{" && !custom))
          if CLOSING.key?(token)
            open << CLOSING[token]
          elsif CLOSING.value?(token)
            raise Unreadable unless open.pop == token
          end
          @index += 1
        end
        raise Unreadable if open.any?
        [ trim(@tokens[start...@index]), token ]
      end

      def custom_property?(index)
        return false unless @tokens[index].is_a?(String) && @tokens[index].start_with?("--")
        index += 1
        index += 1 while blank?(@tokens[index])
        @tokens[index] == ":"
      end

      def declaration(tokens)
        colon = tokens.index(":") or raise Unreadable
        name, value = trim(tokens[0...colon]), trim(tokens[(colon + 1)..])
        if name.first.is_a?(String) && name.first.start_with?("--")
          # What's inside is only read where it's used, so it keeps its spaces.
          # An empty one stays "--a: ;": "--a:;" isn't valid everywhere.
          @out << join(name) << ":" << (value.empty? ? " ;" : join(value))
          ";" if value.any?
        else
          @out << join(name) << ":" << squeeze(value, around: [ "," ])
          ";"
        end
      end

      def prelude(tokens)
        return squeeze(tokens, around: [ "," ], combinators: true) unless tokens.first == "@"
        # (max-width: 719px). Not in @supports, which can hold a selector.
        after = tokens[1].to_s.match?(/\A(media|container)\z/in) ? [ ":" ] : []
        squeeze(tokens, around: [ "," ], after:)
      end

      # Leaves out the spaces next to the given characters, and just inside
      # parentheses.
      def squeeze(tokens, around:, after: [], combinators: false)
        depth = 0
        kept = tokens.each_with_index.reject do |token, index|
          depth += 1 if [ "(", "[" ].include?(token)
          depth -= 1 if [ ")", "]" ].include?(token)
          next unless token == :space
          before, following = tokens[index - 1], tokens[index + 1]
          around.include?(before) || around.include?(following) || after.include?(before) ||
            before == "(" || following == ")" ||
            (combinators && depth.zero? && (combinator?(before) || combinator?(following)))
        end
        join(kept.map(&:first))
      end

      def combinator?(token) = [ ">", "+", "~" ].include?(token)

      def join(tokens)
        tokens.map { |token| { space: " ", gap: "/**/" }.fetch(token, token) }.join
      end

      def trim(tokens)
        tokens = tokens.drop_while { |token| blank?(token) }
        tokens.pop while blank?(tokens.last)
        tokens
      end

      def blank?(token) = token.is_a?(Symbol)
  end
end
