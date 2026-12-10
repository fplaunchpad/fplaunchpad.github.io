#!/usr/bin/env ruby
# Regenerates the Projects table of fplaunchpad/public_docs volunteers.md from
# _data/active_projects.yml (projects with `volunteers: true`), so the volunteers page,
# the /projects/ page and blog posts share one source.
#
# Usage: ruby scripts/gen_volunteers.rb ../public_docs/volunteers.md
# Only the "## Projects" section and the "Last updated" line are rewritten; the intro and
# the Developers table are kept as they are.

require "yaml"
require "date"

out = ARGV[0] or abort "usage: ruby scripts/gen_volunteers.rb PATH/TO/volunteers.md"
data = YAML.load_file(File.join(__dir__, "..", "_data", "active_projects.yml"))
mtypes = data["material_types"]
site = "https://fplaunchpad.org"

def abs(url, site)
  url.start_with?("/") ? site + url : url
end

def cell(text)
  text.to_s.gsub("|", "\\|").gsub(/\s+/, " ").strip
end

rows = data["projects"].select { |p| p["volunteers"] }.map do |p|
  first = p["summary"].to_s.strip.split(/(?<=\.)\s+/).first.to_s
  desc = first
  desc += " Currently paused." if p["status"] == "paused" && !first.include?("Paused")
  desc += " Planned." if p["status"] == "planned" && !first.include?("Planned")
  repos = (p["repos"] || []).map { |r| "[#{r["name"]}](#{abs(r["url"], site)})" }
  items = (p["materials"] || []).map { |m| "#{mtypes.dig(m["type"], "icon")} [#{cell(m["title"])}](#{abs(m["url"], site)})" }
  items += (p["contribute"] || []).map { |c| "🛠️ [#{cell(c["title"])}](#{abs(c["url"], site)})" }
  numbered = items.each_with_index.map { |t, i| "#{i + 1}. #{t}" }.join("<br>")
  "| #{cell(p["name"])} | #{cell(desc)} | #{repos.empty? ? "None yet" : repos.join(", ")} | #{numbered} |"
end

table = [
  "## Projects",
  "",
  "Projects open to volunteers. This table is generated from the [project data](https://github.com/fplaunchpad/fplaunchpad.github.io/blob/main/_data/active_projects.yml) behind [fplaunchpad.org/projects](https://fplaunchpad.org/projects/#active), where every project can also be filtered by theme, output type and research group.",
  "",
  "| Project | Description | Repos | Explanatory material |",
  "|---|---|---|---|",
  *rows,
  ""
].join("\n")

doc = File.read(out)
start = doc.index("## Projects") or abort "no '## Projects' section in #{out}"
stop = doc.index("## Developers", start) or abort "no '## Developers' section in #{out}"
doc = doc[0...start] + table + "\n" + doc[stop..]
doc = doc.sub(/_Last updated: [^_]*_/, "_Last updated: #{Date.today.strftime("%-d %B %Y")}_")
File.write(out, doc)
puts "Wrote #{rows.size} projects to #{out}"
