# frozen_string_literal: true

require "spin_mail"

puts "version=#{SpinMail::VERSION}"
puts "init_count=#{SpinMail.init_count}"
puts "ascii=#{SpinMail.label("ruby")}"
puts "trimmed=#{SpinMail.label("  spinel  ")}"
puts "unicode=#{SpinMail.label("ルビー ruby")}"
puts "tags=#{SpinMail.join_tags(["ruby", "", "  ", "ルビー", nil, "native"])}"
puts "empty_tags=#{SpinMail.join_tags([])}"

begin
  SpinMail.label("   ")
  puts "blank_error=missed"
rescue ArgumentError => e
  puts "blank_error=#{e.message}"
end

begin
  SpinMail.label(nil)
  puts "nil_error=missed"
rescue ArgumentError => e
  puts "nil_error=#{e.message}"
end
