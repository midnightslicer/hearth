require "minitest/autorun"
require "tmpdir"
require "fileutils"
require "hearth_ui/reduced_motion"

# Run with: ruby -Ilib test/reduced_motion_test.rb
class ReducedMotionTest < Minitest::Test
  REDUCE = "@media (prefers-reduced-motion: reduce)"

  def test_hearth_itself_has_nothing_missing
    assert_empty HearthUi::ReducedMotion.new(stylesheets: [ HearthUi::ReducedMotion::STYLESHEET ]).problems
  end

  def test_keyframes_that_move_need_a_fade
    slide = "@keyframes slide { from { transform: translateX(9px); } }\n.a { animation: slide 1s; }"
    assert_match "@keyframes slide moves", problems(slide).first
    assert_empty problems("#{slide} #{REDUCE} { @keyframes slide { from { opacity: 0; } } }")
    assert_empty problems("#{slide} #{REDUCE} { @keyframes slide { } }")
    assert_empty problems("#{slide} #{REDUCE} { .a { animation: none; } }")
    assert_empty problems("@keyframes glow { from { opacity: 0; } }")
    refute_empty problems("#{REDUCE} { @keyframes slide { } } #{slide}"), "a later one of the same name wins"
  end

  def test_hover_and_press_must_be_undone_by_a_rule_that_wins
    hover = ".card:hover .icon-plus { transform: rotate(90deg); }"
    assert_match ".card:hover .icon-plus moves", problems(hover).first
    assert_empty problems("#{hover} #{REDUCE} { :is(.card, .row):hover .icon { transform: none; } .card { color: red; } }")
    refute_empty problems("#{hover} #{REDUCE} { .icon { transform: none; } }"), "too weak"
    refute_empty problems("#{REDUCE} { .card:hover .icon { transform: none; } } #{hover}"), "too early"
    refute_empty problems("#{hover} #{REDUCE} { .row:hover .icon { transform: none; } }"), "something else"
    refute_empty problems(".a:active { scale: 0.9; } #{REDUCE} { .a:active { transform: none; } }"), "another property"
    assert_empty problems(".a:hover { color: red; }")
  end

  def test_transitions_of_position_or_size
    ease = ".a { transition: color 1s, transform var(--medium) cubic-bezier(0, 1, 0, 1); }"
    assert_match "transitions transform", problems(ease).first
    assert_empty problems("#{ease} #{REDUCE} { .a { transition: color 1s; } }")
    assert_empty problems("#{ease} #{REDUCE} { .a:hover { transform: none; } }")
    assert_empty problems(".a { transition: opacity 1s, background 1s; }")
  end

  def test_opting_in_and_saying_why_not
    assert_empty problems("@media (prefers-reduced-motion: no-preference) { .a:hover { scale: 2; } }")
    assert_empty problems(".a { /* reduced-motion: ok. Too slow to see. */ transition: translate 90s; }")
  end

  def test_scripts_ask_first
    assert_match "app/javascript/a.js:2 moves things", problems("", js: "\nel.animate([])").first
    assert_empty problems("", js: 'if (matchMedia("(prefers-reduced-motion: reduce)").matches) return; el.animate([])')
  end

  private
    def problems(css, js: "")
      Dir.mktmpdir do |root|
        FileUtils.mkdir_p [ "#{root}/app/assets/stylesheets", "#{root}/app/javascript" ]
        File.write "#{root}/app/assets/stylesheets/application.css", css
        File.write "#{root}/app/javascript/a.js", js
        HearthUi::ReducedMotion.problems(root)
      end
    end
end
