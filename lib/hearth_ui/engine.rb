module HearthUi
  # Propshaft finds app/assets/stylesheets/hearth.css through the engine, so
  # an app needs only `stylesheet_link_tag "hearth"`, before its own CSS.
  #
  # In production all of the app's CSS is minified as assets:precompile runs.
  # `config.hearth_ui.minify_css = false` turns that off (or true, on).
  class Engine < ::Rails::Engine
    config.hearth_ui = ActiveSupport::OrderedOptions.new

    config.after_initialize do |app|
      minify = app.config.hearth_ui.minify_css
      minify = Rails.env.production? if minify.nil?
      if minify && defined?(::Propshaft) && app.config.respond_to?(:assets)
        require "hearth_ui/minify_css"
        MinifyCss.register(app.config.assets)
      end
    end
  end
end
