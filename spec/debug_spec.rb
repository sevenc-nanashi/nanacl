# frozen_string_literal: true

require "nanacl/debug"
require "rspec/snapshot"

RSpec.describe "Kernel debug" do
  %i[dbg dbg2 dbg3 dbgp dbgp2 dbgp3].each do |name|
    it "#{name} が標準出力に表示し、同じオブジェクトを返す" do
      value = [(1..30).to_a, "first\nsecond"]
      line = nil
      snapshot =
        satisfy do |text|
          expect(text).to include("L#{line}]")
          expect(text.gsub(/L\d+/, "L<line>")).to match_snapshot(name.to_s)
        end
      expect(Kernel.private_instance_methods).to include(name)
      expect do
        line = __LINE__ + 1
        expect(send(name, value)).to equal(value)
      end.to output(snapshot).to_stdout
    end
  end
end
