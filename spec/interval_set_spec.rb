# frozen_string_literal: true

require "nanacl/interval_set"

RSpec.describe "Nanacl::IntervalSet" do
  it "重複・隣接する区間を統合し、新たな被覆長を返す" do
    set = Nanacl::IntervalSet.new
    expect(set.add(4, 6)).to eq(2)
    expect(set.add(-2, 1)).to eq(3)
    expect(set.add(0, 5)).to eq(3)
    expect(set.add(1, 3)).to eq(0)
    expect(set.add(6, 8)).to eq(2)
    expect(set.intervals).to eq([[-2, 8]])
  end

  it "区間の中央を削除して分割し、複数区間をまたぐ削除も扱う" do
    set = Nanacl::IntervalSet.new
    set.add(0, 10)
    expect(set.remove(3, 7)).to eq(4)
    expect(set.intervals).to eq([[0, 3], [7, 10]])
    expect(set.remove(2, 8)).to eq(2)
    expect(set.intervals).to eq([[0, 2], [8, 10]])
    expect(set.remove(-1, 11)).to eq(4)
    expect(set.intervals).to eq([])
  end

  it "半開区間の左端を含み、右端と区間の隙間を含まない" do
    set = Nanacl::IntervalSet.new
    expect(set.find(0)).to be_nil
    set.add(1, 3)
    set.add(5, 7)
    expect(set.find(1)).to eq([1, 3])
    expect(set.find(2)).to eq([1, 3])
    expect(set.find(5)).to eq([5, 7])
    [0, 3, 4, 7, 8].each { |x| expect(set.find(x)).to be_nil }
  end

  it "空・逆順・被覆のない区間の操作で変更しない" do
    set = Nanacl::IntervalSet.new
    expect(set.remove(0, 1)).to eq(0)
    set.add(1, 3)
    [[1, 1], [3, 1]].each do |left, right|
      expect(set.add(left, right)).to eq(0)
      expect(set.remove(left, right)).to eq(0)
    end
    expect(set.remove(-2, 1)).to eq(0)
    expect(set.remove(3, 5)).to eq(0)
    expect(set.intervals).to eq([[1, 3]])
  end

  it "取得済みの区間を外から変更できず、後続の更新から独立させる" do
    set = Nanacl::IntervalSet.new
    set.add(1, 3)
    intervals = set.intervals
    expect { intervals << [4, 5] }.to raise_error(FrozenError)
    expect { set.find(1)[0] = 0 }.to raise_error(FrozenError)
    set.add(3, 5)
    expect(intervals).to eq([[1, 3]])
    expect(set.intervals).to eq([[1, 5]])
  end

  it "連続する追加・削除の結果が整数集合と一致する" do
    random = Random.new(42)
    set = Nanacl::IntervalSet.new
    covered = []
    200.times do
      left, right = Array.new(2) { random.rand(-10..10) }.sort
      points = (left...right).to_a
      if random.rand(2) == 0
        expect(set.add(left, right)).to eq((points - covered).size)
        covered |= points
      else
        expect(set.remove(left, right)).to eq((points & covered).size)
        covered -= points
      end
      expect(set.intervals.flat_map { |l, r| (l...r).to_a }).to eq(covered.sort)
      expect(set.intervals.each_cons(2).all? { |a, b| a[1] < b[0] }).to be(true)
    end
  end
end
