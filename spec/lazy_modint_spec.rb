# frozen_string_literal: true

require "nanacl/lazy_modint"

RSpec.describe "Nanacl::LazyModInt" do
  let(:mod) { 998_244_353 }
  let(:limit) { 2**62 }

  before { Nanacl::LazyModInt.set_mod(mod) }

  it "keeps unreduced operands through addition, subtraction and multiplication" do
    result = (mod.to_m + 2) * (1.to_m - (mod + 2).to_m)
    expect(result.send(:raw)).to eq(-(mod + 2) * (mod + 1))
    expect(result.to_i).to eq(mod - 2)
  end

  it "reduces at the first integer above the inline range" do
    value = (limit - 2).to_m + 1
    expect(value.send(:raw)).to eq(limit - 1)
    expect((value + 1).send(:raw)).to eq(limit % mod)
  end

  it "keeps the lower endpoint and reduces below it" do
    value = (-limit / 2).to_m * 2
    expect(value.send(:raw)).to eq(-limit)
    expect((value - 1).send(:raw)).to eq((-limit - 1) % mod)
  end

  it "normalizes negative results for conversion and comparison" do
    value = 1 - 3.to_m
    expect(value.val).to eq(mod - 2)
    expect(value.to_s).to eq((mod - 2).to_s)
    expect(value).to eq((mod - 2).to_m)
  end

  it "uses the same modulus as ModInt for powers and division" do
    value = (mod + 3).to_m
    expect((value**50).val).to eq((3.to_modint**50).val)
    expect((6.to_m / value).val).to eq(2)
    expect((value * value.inv).val).to eq(1)
  end

  it "rejects division by an unreduced multiple of the modulus" do
    expect { 1.to_m / mod.to_m }.to raise_error(RangeError)
  end
end
