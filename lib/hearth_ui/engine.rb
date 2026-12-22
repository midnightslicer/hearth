module HearthUi
  # Propshaft finds app/assets/stylesheets/hearth.css through the engine, so
  # an app needs only `stylesheet_link_tag "hearth"`, before its own CSS.
  class Engine < ::Rails::Engine
  end
end
