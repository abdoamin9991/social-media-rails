require_relative "lib/engine_chat/version"

Gem::Specification.new do |spec|
  spec.name        = "engine_chat"
  spec.version     = EngineChat::VERSION
  spec.authors     = [ "Abdo Amin" ]
  spec.email       = [ "abdo@example.com" ]
  spec.homepage    = "https://github.com/abdoamin/social-media"
  spec.summary     = "Chat engine for social media app."
  spec.description = "Handles conversations and messaging."

  spec.metadata["homepage_uri"] = spec.homepage

  spec.files = Dir.chdir(File.expand_path(__dir__)) do
    Dir["{app,config,db,lib}/**/*", "MIT-LICENSE", "Rakefile", "README.md"]
  end

  spec.add_dependency "rails", ">= 7.2.3"
end
