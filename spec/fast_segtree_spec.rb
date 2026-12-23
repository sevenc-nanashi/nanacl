# frozen_string_literal: true

require "nanacl/fast_segtree"

RSpec.describe "Nanacl::FastSegtree" do
  let(:tree) { Nanacl::FastSegtree.new(%w[a b c d e], "") { |x, y| x + y } }

  it "元の配列を変更せず、更新後も左から順に結合する" do
    values = %w[a b c d e]
    seg = Nanacl::FastSegtree.new(values, "", &:+)
    seg.set(2, "X")
    seg[4] = "Y"

    expect(values).to eq(%w[a b c d e])
    expect(seg.get(2)).to eq("X")
    expect(seg[4]).to eq("Y")
    expect(seg.prod(1, 5)).to eq("bXdY")
    expect(seg.all_prod).to eq("abXdY")
  end

  it "Rangeの端点と空区間を扱う" do
    expect(tree.prod(1..3)).to eq("bcd")
    expect(tree.prod(1...3)).to eq("bc")
    expect(tree.prod(..2)).to eq("abc")
    expect(tree.prod(2..)).to eq("cde")
    expect(tree.prod(-3..-2)).to eq("cd")
    expect(tree.prod(3, 3)).to eq("")
  end

  it "サイズ指定では単位元で初期化し、木ごとに演算を保持する" do
    mod = 7
    sum = Nanacl::FastSegtree.new(3, 0) { |x, y| (x + y) % mod }
    product = Nanacl::FastSegtree.new(3, 1) { |x, y| x * y }
    [sum, product].each do |seg|
      seg[0] = 3
      seg[2] = 5
    end
    expect(sum.all_prod).to eq(1)
    expect(product.all_prod).to eq(15)
  end

  it "左右どちらから探索しても結合順を保つ" do
    tree[2] = "X"
    expect(tree.max_right(1) { |s| "bXd".start_with?(s) }).to eq(4)
    expect(tree.min_left(4) { |s| "bXd".end_with?(s) }).to eq(1)
    expect(tree.min_right(1) { |s| s.include?("Xd") }).to eq(4)
    expect(tree.max_left(4) { |s| s.include?("bX") }).to eq(1)
  end

  it "条件が変化しない場合は端点またはnilを返す" do
    expect(tree.max_right(1) { true }).to eq(5)
    expect(tree.min_left(4) { true }).to eq(0)
    expect(tree.min_right(1) { false }).to be_nil
    expect(tree.max_left(4) { false }).to be_nil
    expect(tree.min_right(1) { true }).to eq(1)
    expect(tree.max_left(4) { true }).to eq(4)
  end

  it "空の木でも単位元と探索端点を返す" do
    seg = Nanacl::FastSegtree.new([], 0, &:+)
    expect(seg.all_prod).to eq(0)
    expect(seg.prod(0, 0)).to eq(0)
    expect(seg.max_right(0) { true }).to eq(0)
    expect(seg.min_left(0) { true }).to eq(0)
    expect(seg.min_right(0) { false }).to be_nil
    expect(seg.max_left(0) { false }).to be_nil
  end

  it "範囲外の探索端点を拒否する" do
    expect { tree.max_right(-1) { true } }.to raise_error(ArgumentError)
    expect { tree.min_left(6) { true } }.to raise_error(ArgumentError)
  end
end
