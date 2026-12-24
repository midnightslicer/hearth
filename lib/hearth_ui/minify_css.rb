require "propshaft/compiler"
require "hearth_ui/css_minifier"

module HearthUi
  # A Propshaft compiler that minifies every stylesheet the app serves: its
  # own, hearth.css and any other gem's. The engine adds it in production.
  class MinifyCss < Propshaft::Compiler
    # Last in the list, so url()s have their digests by then.
    def self.register(assets)
      return if assets.compilers.any? { |_, compiler| compiler == self }
      assets.compilers += [ [ "text/css", self ] ]
      # Propshaft digests what a file says before compiling, plus this version.
      # Without a new one, a changed minifier would hide behind an old URL.
      assets.version = [ assets.version, "hearth-css-#{CssMinifier::VERSION}" ].compact.join("-")
    end

    def compile(asset, input)
      CssMinifier.minify(input)
    end
  end
end
