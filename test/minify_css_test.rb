require "minitest/autorun"
require "tmpdir"
require "fileutils"
require "open3"
require "json"

# The minifier in a small Rails app with Propshaft, which has to be installed.
# Run with: ruby -Ilib test/minify_css_test.rb
class MinifyCssTest < Minitest::Test
  LIB = File.expand_path("../lib", __dir__)

  def setup
    skip "propshaft isn't installed" unless Gem::Specification.any? { |spec| spec.name == "propshaft" }
    @dir = File.realpath(Dir.mktmpdir)
    write "app/assets/stylesheets/application.css", ".a {\n  background: url(\"dot.svg\"); /* why */\n}\n"
    write "app/assets/stylesheets/dot.svg", "<svg/>"
    write "app/assets/javascripts/a.js", "let a = 1 // left alone\n"
  end

  def teardown = @dir && FileUtils.remove_entry(@dir)

  def test_production_minifies_the_apps_css_and_hearths
    built = precompile
    assert_match(/\A\.a\{background:url\("\/assets\/dot-\h{8}\.svg"\)\}\z/, built["application.css"])
    refute_includes built["hearth.css"], "/*"
    assert_includes built["a.js"], "// left alone"
  end

  def test_development_and_switched_off_serve_it_as_written
    assert_includes precompile(env: "development")["application.css"], "/* why */"
    assert_includes precompile(config: "config.hearth_ui.minify_css = false")["application.css"], "/* why */"
    refute_includes precompile(env: "development", config: "config.hearth_ui.minify_css = true")["application.css"], "/* why */"
  end

  def test_minified_css_has_its_own_digest_and_the_apps_version_still_counts
    on, off = [ "", "config.hearth_ui.minify_css = false" ].map { |config| precompile(config:); names["application.css"] }
    refute_equal on, off
    precompile
    assert_equal on, names["application.css"], "the same CSS keeps its URL"
    precompile(config: "config.assets.version = '2'")
    refute_equal on, names["application.css"]
  end

  private
    def precompile(env: "production", config: "")
      FileUtils.rm_rf "#{@dir}/public"
      write "app.rb", <<~RUBY
        require "action_controller/railtie"
        require "propshaft"
        require "hearth_ui"
        class App < Rails::Application
          config.root = #{@dir.inspect}
          config.eager_load = false
          config.secret_key_base = "x" * 32
          config.logger = Logger.new(nil)
          #{config}
        end
        App.initialize!
        App.assets.processor.process
      RUBY
      out, status = Open3.capture2e({ "RAILS_ENV" => env }, RbConfig.ruby, "-I#{LIB}", "#{@dir}/app.rb")
      assert status.success?, out
      names.transform_values { |name| File.read("#{@dir}/public/assets/#{name}") }
    end

    def names
      JSON.parse(File.read("#{@dir}/public/assets/.manifest.json")).transform_values { |entry| entry.is_a?(Hash) ? entry["digested_path"] : entry }
    end

    def write(file, text)
      FileUtils.mkdir_p File.dirname("#{@dir}/#{file}")
      File.write "#{@dir}/#{file}", text
    end
end
