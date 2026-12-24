require "minitest/autorun"
require "open3"
require "hearth_ui/css_minifier"

# Run with: ruby -Ilib test/css_minifier_test.rb
class CssMinifierTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)
  # Hearth's own, and those of the apps next to it, if they're there.
  STYLESHEETS = (Dir["#{ROOT}/app/assets/stylesheets/*.css"] + Dir["#{ROOT}/../*/app/assets/stylesheets/**/*.css"]).uniq { |file| File.realpath(file) }
  ESBUILD = Dir["#{ROOT}/../*/node_modules/.bin/esbuild"].first

  def test_comments_and_whitespace_go
    assert_minified ".a,.b{color:red;margin:0 auto}", <<~CSS
      /* What it's for; with { braces } and "quotes */
      .a,
      .b {
        color: red; /* why */
        margin : 0   auto;
      }
    CSS
    assert_minified "", " /* nothing */ \n"
    assert_minified ".a{}", ".a { }"
    assert_minified ".a{color:red}", ".a {; color: red;; }"
  end

  def test_whitespace_that_means_something_in_a_selector_stays
    assert_minified ".a .b{x:y}", ".a  .b { x: y }"
    assert_minified ".a :hover{x:y}", ".a :hover { x: y }"
    assert_minified ".a:hover{x:y}", ".a:hover { x: y }"
    assert_minified ".a *{x:y}", ".a * { x: y }"
    assert_minified ".a .b{x:y}", ".a/* */ .b { x: y }"
    assert_minified ".a/**/b{x:y}", ".a/* */b { x: y }"
    assert_minified ":not(.a) .b,.c [d] .e{x:y}", ":not( .a ) .b, .c [d] .e { x: y }"
    assert_minified ".a>.b+.c~.d{x:y}", ".a > .b + .c ~ .d { x: y }"
    assert_minified "a:nth-child(2n + 1){x:y}", "a:nth-child(2n + 1) { x: y }"
    assert_minified "main:has(~ .bar) p{x:y}", "main:has(~ .bar) p { x: y }"
    assert_minified "[a='b  > c' i]{x:y}", "[a='b  > c' i] { x: y }"
  end

  def test_values
    assert_minified ".a{width:calc(1px + 2 * (3px - 1em))}", ".a { width: calc( 1px + 2 * (3px - 1em) ); }"
    assert_minified ".a{margin:var(--a) var(--b,0px) -1px}", ".a { margin: var(--a) var(--b, 0px)  -1px }"
    assert_minified ".a{grid-area:1/2;color:red !important}", ".a { grid-area: 1/2; color: red !important; }"
    assert_minified ".a{transition:a 1s cubic-bezier(0,1,0,1),b 2s}", ".a { transition: a 1s cubic-bezier(0, 1, 0, 1),\n    b 2s; }"
    assert_minified ".a{margin:1px/**/2px}", ".a { margin: 1px/* */2px }"
  end

  def test_strings_urls_and_escapes_are_copied
    assert_minified %q(.a{content:"  /* ; } */  \"  "}), %q(.a { content: "  /* ; } */  \"  " ; })
    assert_minified ".a{content:'a,  b'}", ".a { content: 'a,  b'; }"
    assert_minified ".a{background:url(data:x;y,/*a*/{}) red}", ".a { background: url(data:x;y,/*a*/{})  red; }"
    assert_minified %q(.a{background:url("a, (b).svg")}), %q(.a { background: url( "a, (b).svg" ); })
    assert_minified ".a\\:b\\{c .d{x:y}", ".a\\:b\\{c .d { x: y }"
    assert_minified ".\\31 0{x:y}", ".\\31 0 { x: y }"
    assert_minified ".a{content:\"é — 日本\"}", ".a { content: \"é — 日本\"; }"
    assert_equal Encoding::UTF_8, HearthUi::CssMinifier.minify("é{}").encoding
  end

  def test_custom_properties_keep_what_is_inside
    assert_minified ":root{--a:1px 2px, 3px;--b:x}", ":root { --a:   1px  2px, 3px; --b: x; }"
    assert_minified ":root{--a:{b: c; d: e};--f:g}", ":root { --a: {b: c; d: e}; --f: g }"
    assert_minified ":root{--off: ;--on:initial}", ":root { --off: ; --on: initial; }"
    assert_minified ":root{--off: ;}.a{x:y}", ":root { --off: ; } .a { x: y }"
  end

  def test_at_rules_and_nesting
    assert_minified "@media (max-width:719px) and (hover:hover){.a{x:y}}", "@media (max-width: 719px) and (hover: hover) {\n  .a { x: y; }\n}"
    assert_minified "@container side (width < 26rem){.a{x:y}}", "@container side (width < 26rem) { .a { x: y } }"
    assert_minified "@supports not selector(a :hover){.a{x:y}}", "@supports not selector(a :hover) { .a { x: y } }"
    assert_minified "@keyframes a{from{x:y}50.5%{x:z}}@keyframes b{}", "@keyframes a { from { x: y; } 50.5% { x: z; } }\n@keyframes b { }"
    assert_minified '@charset "utf-8";@import url(a.css) screen,print;.a{x:y}', "@charset \"utf-8\";\n@import url(a.css) screen, print;\n.a { x: y }"
    assert_minified "@font-face{font-family:A;src:url(a.woff2) format('woff2')}", "@font-face { font-family: A; src: url(a.woff2) format('woff2'); }"
    assert_minified ".a{x:y;&:hover{x:z}& .b{x:w}>.c{x:v}color:red}", ".a { x: y; &:hover { x: z; } & .b { x: w } > .c { x: v } color: red; }"
  end

  def test_what_it_cannot_follow_comes_back_untouched
    [ ".a { x: y; /* open", ".a { content: \"open\n; }", ".a { x: y;", ".a { x: (y; }", ".a { x: y } }", ".a { x } ", "x: y;" ].each do |css|
      assert_equal css, HearthUi::CssMinifier.minify(css)
    end
  end

  def test_real_stylesheets_read_the_same_afterwards
    STYLESHEETS.each do |file|
      css = File.read(file)
      min = HearthUi::CssMinifier.minify(css)
      assert_operator min.bytesize, :<, css.bytesize * 0.9, file
      assert_equal min, HearthUi::CssMinifier.minify(min), "#{file}: twice isn't the same as once"
      assert_equal rules(css), rules(min), file
    end
  end

  # The same, as another CSS parser reads them.
  def test_real_stylesheets_read_the_same_to_esbuild
    skip "no esbuild in an app next to this repo" unless ESBUILD
    STYLESHEETS.each do |file|
      css = File.read(file)
      assert_equal esbuild(css), esbuild(HearthUi::CssMinifier.minify(css)), file
    end
  end

  private
    def assert_minified(expected, css)
      assert_equal expected, HearthUi::CssMinifier.minify(css)
      assert_equal expected, HearthUi::CssMinifier.minify(expected)
    end

    # Every selector, at-rule and declaration in order, read a simpler way than
    # the minifier's: enough for the stylesheets there are.
    def rules(css)
      css.gsub(%r{/\*.*?\*/}m, " ").scan(/(?:"[^"]*"|\([^()]*(?:\([^()]*(?:\([^()]*\)[^()]*)*\)[^()]*)*\)|[^{};"(])+|[{}]/).filter_map do |part|
        part = part.gsub(/\s+/, " ").gsub(/ ?([,>~]) ?/, '\1').gsub(/([(:]) /, '\1').gsub(" )", ")").gsub(/ ?\+ ?/, "+").strip
        part unless part.empty?
      end
    end

    def esbuild(css)
      out, status = Open3.capture2(ESBUILD, "--loader=css", "--minify", "--log-level=error", stdin_data: css)
      assert status.success?
      # It leaves the spaces in custom properties and var() as they were.
      out.gsub(/\s+/, " ").gsub(/(--[\w-]+:) /, '\1').gsub(", ", ",").gsub(/\( | \)/) { |match| match.strip }
    end
end
