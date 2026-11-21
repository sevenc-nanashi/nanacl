# frozen_string_literal: true

require "pp"

module Nanacl
  def online_judge?
    $_nanacl_is_online_judge ||= [ # rubocop:disable Style/GlobalVars
      # AtCoder
      ENV.fetch("ATCODER", nil) == "1" ,
      # ShareOJ
      Dir.home == "/box",
      # Codeforces
      ENV.fetch("APPDATA", nil)&.start_with?("K:\\codeforces"),
    ].any?
  end
  module_function :online_judge?
end

module Kernel # rubocop:disable Style/OneClassPerFile
  %i[dbg dbgp].each do |kind|
    (1..3).each do |level|
      name = level == 1 ? kind : :"#{kind}#{level}"
      define_method(name) do |value|
        location = caller_locations(1, 1).first
        $stdout.print "#{"[" * level}#{kind} L#{location.lineno}#{"]" * level} "
        kind == :dbg ? $stdout.puts(value.inspect) : PP.pp(value, $stdout)
        value
      end
    end
  end

  module_function :dbg, :dbg2, :dbg3, :dbgp, :dbgp2, :dbgp3
end
