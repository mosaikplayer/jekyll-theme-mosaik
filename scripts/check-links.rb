# Part of check.sh: ruby scripts/check-links.rb <built site> [baseurl]
# Reads the languages from the menu that the theme writes, so it needs no
# configuration. Prints one line per problem and fails if there is one.
require 'cgi'
require 'set'

site, base = ARGV[0].chomp('/'), ARGV[1].to_s
pages = Dir[File.join(site, '**', '*.html')].to_h do |file|
  [file.delete_prefix(site).delete_suffix('index.html'), File.read(file, encoding: 'UTF-8')]
end
problems = []

MENU = /<details\b[^>]*\sdata-language-menu>.*?<\/details>/m
menu = ->(html) { html[MENU].to_s }
# The addresses of all links; those with the site's own host without it.
links = lambda do |html|
  origin = html[%r{<link rel="canonical" href="(https?://[^/"]+)/}, 1]
  html.scan(/<a\b[^>]*?\shref="([^"]*)"/).map do |(href)|
    href = CGI.unescapeHTML(href)
    origin && href.start_with?("#{origin}/") ? href.delete_prefix(origin) : href
  end
end
anchors = pages.transform_values { |html| html.scan(/\sid="([^"]+)"/).flatten.to_set }

# Folder of each language, from the menu of the home page.
folders = menu.call(pages.fetch('/', '')).scan(/href="([^"]*)" lang="([^"]+)"/)
              .to_h { |href, lang| [lang, href.delete_prefix(base).chomp('/')] }
folder_of = lambda do |path|
  folders.values.reject(&:empty?).find { |folder| path.start_with?("#{folder}/") } || ''
end
plain = ->(path) { path.delete_prefix(folder_of.call(path)) }

pages.each do |path, html|
  lang = html[/<html lang="([^"]+)"/, 1]
  if folders.any? && folders.key(folder_of.call(path)) != lang
    problems << "#{path}: language #{lang} in the folder of #{folders.key(folder_of.call(path))}"
  end
  (links.call(html)).each do |href|
    if href.empty?
      problems << "#{path}: link without an address"
      next
    end
    next if href == '#' || href.match?(/\A(?:[a-z]+:|\/\/)/i)

    target, anchor = href.split('#', 2)
    target = target.empty? ? path : target.sub(/\?.*/, '').delete_prefix(base)
    if !pages.key?(target) && !File.file?(File.join(site, target))
      problems << "#{path}: no page #{href}"
    elsif anchor && !anchor.empty? && !anchors.fetch(target, Set.new).include?(anchor)
      problems << "#{path}: no anchor #{href}"
    end
  end
  next if folders.empty?

  links.call(html.gsub(MENU, '')).each do |href|
    next unless href.start_with?("#{base}/")

    target = href.delete_prefix(base).sub(/[#?].*/, '')
    next unless pages.key?(target)
    next if folder_of.call(target) == folder_of.call(path)

    # The one link that may leave the language: the same page elsewhere, such as
    # the binding text of a translated legal page.
    problems << "#{path}: leaves its language to #{href}" unless plain.call(target) == plain.call(path)
  end
  html.scan(/<link rel="alternate" hreflang="[^"]*" href="([^"]*)"/).flatten.each do |href|
    target = href.sub(%r{\Ahttps?://[^/]+}, '').delete_prefix(base)
    problems << "#{path}: no page for hreflang #{href}" unless pages.key?(target)
  end
end

if ENV['ALL_LANGUAGES'] == '1'
  problems << 'no language menu on the home page' if folders.size < 2
  # The error page of the site is /404.html, that of a language /de/404/.
  names = pages.keys.group_by { |path| path == '/404.html' ? '/404/' : plain.call(path) }
  names.each do |name, found|
    missing = folders.values - found.map(&folder_of)
    problems << "#{name}: missing in #{missing.map { |folder| folders.key(folder) }.join(', ')}" if missing.any?
  end
end

puts problems.uniq.sort
exit problems.empty?
