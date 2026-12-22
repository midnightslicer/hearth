require "minitest/autorun"
require "tmpdir"
require "fileutils"
require "open3"

# bin/suite against made-up apps and GitHub repos in a temporary folder.
# Run with: ruby test/suite_test.rb
class SuiteTest < Minitest::Test
  SCRIPT = File.expand_path("../bin/suite", __dir__)

  def setup
    @dir = Dir.mktmpdir
    @root = "#{@dir}/suite"
    @env = {
      "SUITE_ROOT" => @root, "TMPDIR" => @dir, "PATH" => "#{@dir}/path:#{ENV["PATH"]}",
      "GIT_CONFIG_GLOBAL" => "#{@dir}/gitconfig", "GIT_CONFIG_SYSTEM" => "/dev/null"
    }
    write "gitconfig", <<~TEXT
      [user]
        name = Test
        email = test@example.test
      [init]
        defaultBranch = master
      [url "file://#{@dir}/github/"]
        insteadOf = https://github.com/
    TEXT
    # Stand-ins, so nothing is installed: mise runs the command it's given.
    script "path/mise", 'shift 2; exec "$@"'
    script "path/bundle", 'echo "bundle $*"'
    release "me/hearth", "0.9.0", "0.10.0"
    release "me/hearth-auth", "0.3.2", "0.3.3"
    app "one"
    app "two"
  end

  def teardown = FileUtils.remove_entry(@dir)

  def test_status_changes_nothing
    write "suite/two/notes.txt", "mine"
    out = suite("status")
    assert_match(/^one +0\.9\.0 \(0\.10\.0 is out\) +0\.3\.2 \(0\.3\.3 is out\) +clean$/, out)
    assert_match(/^two .*1 uncommitted$/, out)
    assert_equal 1, commits("one")
  end

  def test_update_takes_the_newest_release_and_commits_only_the_pins
    out = suite("update")
    assert_match "✓ one: hearth_ui 0.9.0 → 0.10.0, hearth_auth 0.3.2 → 0.3.3 · 3 runs, 0 failures", out
    assert_match 'tag: "v0.10.0"', read("one/Gemfile")
    lock = read("one/Gemfile.lock")
    assert_match "revision: #{revision("me/hearth", "v0.10.0")}\n  tag: v0.10.0", lock
    assert_match "revision: #{revision("me/hearth-auth", "v0.3.3")}\n  tag: v0.3.3", lock
    assert_match "hearth_ui (0.10.0)", lock
    refute_match(/0\.9\.0|0\.3\.2/, lock)
    assert_equal "Gemfile\nGemfile.lock", git("suite/one", "show", "--name-only", "--format=")
    assert_equal "hearth_ui 0.10.0, hearth_auth 0.3.3", git("suite/one", "log", "-1", "--format=%s")
    assert_equal "1", git("suite/one", "rev-list", "--count", "origin/master"), "pushed without being asked"
    assert_match "✓ one: already on the newest", suite("update")
  end

  def test_update_one_gem_in_one_app
    suite("update", "hearth_auth", "two")
    assert_match 'hearth", tag: "v0.9.0"', read("two/Gemfile")
    assert_match 'hearth-auth", tag: "v0.3.3"', read("two/Gemfile")
    assert_equal 1, commits("one")
  end

  def test_failing_tests_put_the_app_back_and_the_others_carry_on
    script "suite/one/bin/rails", "echo boom; exit 1"
    commit "suite/one", "Break the tests"
    git "suite/one", "push", "-q", "origin", "master"
    out = suite("update", fails: true)
    assert_match "✗ one: tests failed, left as it was", out
    assert_match "✓ two:", out
    assert_empty git("suite/one", "status", "--porcelain")
    assert_match 'tag: "v0.9.0"', read("one/Gemfile")
    assert_match "boom", File.read("#{@dir}/hearth-suite-one.log")
  end

  def test_keep_leaves_a_failed_update_to_finish
    script "suite/one/bin/rails", "exit 1"
    commit "suite/one", "Break the tests"
    git "suite/one", "push", "-q", "origin", "master"
    out = suite("update", "one", "--keep", fails: true)
    assert_match "✗ one: tests failed, the update is there to finish", out
    assert_match 'tag: "v0.10.0"', read("one/Gemfile")
    assert_equal 2, commits("one")
  end

  def test_work_in_progress_is_left_alone
    write "suite/one/Gemfile", "#{read("one/Gemfile")}# mine\n"
    git "suite/two", "switch", "-q", "-c", "idea"
    out = suite("update", fails: true)
    assert_match "- one: skipped, has uncommitted work", out
    assert_match "- two: skipped, on branch idea", out
    assert_match "# mine", read("one/Gemfile")
  end

  def test_push
    suite("update", "one")
    out = suite("push")
    assert_match "✓ one: pushed 1 commit\n", out
    assert_match "✓ two: nothing to push", out
    assert_equal "2", git("suite/one", "rev-list", "--count", "origin/master")
  end

  def test_deploy_asks_loads_the_apps_settings_and_stops_at_a_failure
    assert_match "Nothing deployed", suite("deploy", input: "\n", fails: true)
    assert_match "deploying one to one.test", suite("deploy", "one", input: "y\n")
    write "suite/one/.env.kamal", "FAIL=1"
    out = suite("deploy", "--yes", fails: true)
    assert_match "✗ one: deploy failed", out
    assert_match "Not deployed: two", out
    refute_match "deploying two", out
  end

  def test_deploy_wants_everything_pushed
    suite("update", "one")
    assert_match "aren't pushed", suite("deploy", "one", "--yes", fails: true)
  end

  def test_a_name_it_does_not_know
    assert_match "Don't know three. Apps: one, two", suite("update", "three", fails: true)
  end

  private
    def suite(*args, input: "", fails: false)
      out, status = Open3.capture2e(@env, SCRIPT, *args, stdin_data: input)
      assert_equal !fails, status.success?, out
      out
    end

    def git(folder, *args)
      out, status = Open3.capture2e(@env, "git", "-C", "#{@dir}/#{folder}", *args)
      assert status.success?, out
      out.strip
    end

    def commits(app) = git("suite/#{app}", "rev-list", "--count", "HEAD").to_i
    def revision(repo, tag) = git("github/#{repo}.git", "rev-parse", "#{tag}^{commit}")
    def read(file) = File.read("#{@root}/#{file}")

    def write(file, text)
      FileUtils.mkdir_p File.dirname("#{@dir}/#{file}")
      File.write "#{@dir}/#{file}", text
    end

    def script(file, body)
      write file, "#!/bin/bash\n#{body}\n"
      File.chmod 0o755, "#{@dir}/#{file}"
    end

    def commit(folder, message)
      git folder, "add", "-A"
      git folder, "commit", "-q", "-m", message
    end

    def release(repo, *versions)
      FileUtils.mkdir_p "#{@dir}/github/#{repo}.git"
      git "github/#{repo}.git", "init", "-q"
      versions.each do |version|
        write "github/#{repo}.git/version", version
        commit "github/#{repo}.git", version
        git "github/#{repo}.git", "tag", "-a", "v#{version}", "-m", version
      end
    end

    def app(name)
      write "suite/#{name}/config/application.rb", ""
      write "suite/#{name}/.gitignore", ".env.kamal\n"
      write "suite/#{name}/.env.kamal", "DEPLOY_DOMAIN=#{name}.test\n"
      write "suite/#{name}/Gemfile", <<~RUBY
        gem "hearth_ui", github: "me/hearth", tag: "v0.9.0"
        gem "hearth_auth", github: "me/hearth-auth", tag: "v0.3.2"
      RUBY
      write "suite/#{name}/Gemfile.lock", [ %w[hearth-auth hearth_auth 0.3.2], %w[hearth hearth_ui 0.9.0] ].map { |repo, gem, version|
        "GIT\n  remote: https://github.com/me/#{repo}.git\n  revision: #{"a" * 40}\n  tag: v#{version}\n  specs:\n    #{gem} (#{version})\n"
      }.join("\n")
      script "suite/#{name}/bin/rails", 'echo "3 runs, 0 failures"'
      script "suite/#{name}/bin/kamal", "[ -z \"$FAIL\" ] && echo \"deploying #{name} to $DEPLOY_DOMAIN\""
      git "suite/#{name}", "init", "-q"
      commit "suite/#{name}", "Start"
      git @root.delete_prefix("#{@dir}/"), "clone", "-q", "--bare", name, "#{@dir}/github/me/#{name}.git"
      git "suite/#{name}", "remote", "add", "origin", "https://github.com/me/#{name}.git"
      git "suite/#{name}", "fetch", "-q"
    end
end
