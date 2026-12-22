require_relative "lib/hearth_ui/version"

Gem::Specification.new do |spec|
  spec.name        = "hearth_ui"
  spec.version     = HearthUi::VERSION
  spec.authors     = [ "Dylan Harris" ]
  spec.summary     = "The Hearth design system's stylesheet for Rails apps."
  spec.description = "A Rails engine that serves hearth.css, the tokens and class vocabulary the Hearth apps " \
                     "share, so a change to it reaches every app with a gem update."
  spec.homepage    = "https://github.com/midnightslicer/hearth"
  spec.license     = "MIT"
  spec.required_ruby_version = ">= 3.3"

  spec.metadata["source_code_uri"] = spec.homepage
  spec.metadata["changelog_uri"] = "#{spec.homepage}/blob/master/CHANGELOG.md"

  spec.files = Dir["{app,lib}/**/*", "LICENSE", "README.md", "CHANGELOG.md"]

  spec.add_dependency "railties", ">= 8.0"
end
