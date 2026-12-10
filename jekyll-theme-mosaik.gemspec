# Lets a site load a local checkout of the theme as a gem theme, for builds
# without a network. Published sites use jekyll-remote-theme instead.
Gem::Specification.new do |spec|
  spec.name     = "jekyll-theme-mosaik"
  spec.version  = "0.1.0"
  spec.authors  = ["mosaikplayer"]
  spec.summary  = "A static, minimal Jekyll theme for the landing page of an app."
  spec.homepage = "https://github.com/mosaikplayer/jekyll-theme-mosaik"
  spec.license  = "MIT"

  spec.files = Dir["_layouts/**/*", "_includes/**/*", "assets/**/*", "LICENSE", "README.md"]

  spec.add_runtime_dependency "jekyll", ">= 3.10", "< 5"
end
