# 章の実行タスク。
#   rake            # 全章を順に実行（= rake all）
#   rake ch:03      # 3章だけ
#   rake list       # 章の一覧
require "rake"

CHAPTERS = Dir[File.expand_path("chapters/*.rb", __dir__)].sort

task default: :all

desc "全章を順に実行"
task :all do
  CHAPTERS.each do |f|
    puts "\n#{'=' * 70}\n# #{File.basename(f)}\n#{'=' * 70}"
    ruby f
  end
end

desc "章の一覧"
task :list do
  CHAPTERS.each { |f| puts File.basename(f) }
end

namespace :ch do
  CHAPTERS.each do |f|
    num = File.basename(f)[/\A(\d+)/, 1]
    desc "#{File.basename(f)} を実行"
    task(num) { ruby f }
  end
end
