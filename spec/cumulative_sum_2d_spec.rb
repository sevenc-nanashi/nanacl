# frozen_string_literal: true

require "nanacl/cumulative_sum_2d"

RSpec.describe "Nanacl::CumulativeSum2D" do
  it "負数を含む配列の全ての半開区間を集計する" do
    grid = [[1, -2, 3], [4, 5, -6]]
    sums = Nanacl::CumulativeSum2D.new(grid)

    (0..2).each do |top|
      (top..2).each do |bottom|
        (0..3).each do |left|
          (left..3).each do |right|
            expected = grid[top...bottom].sum { |row| row[left...right].sum }
            expect(sums.sum(top, left, bottom, right)).to eq(expected)
          end
        end
      end
    end
  end

  it "閉区間の両端と単一セルを含める" do
    sums = Nanacl::CumulativeSum2D.new([[1, 2, 3], [4, 5, 6]])

    expect(sums.sum_closed(0, 1, 1, 2)).to eq(16)
    expect(sums.sum_closed(1, 2, 1, 2)).to eq(6)
  end

  it "空の配列と幅ゼロの配列を扱う" do
    expect(Nanacl::CumulativeSum2D.new([]).sum(0, 0, 0, 0)).to eq(0)
    expect(Nanacl::CumulativeSum2D.new([[], []]).sum(0, 0, 2, 0)).to eq(0)
  end

  it "不揃いな行や範囲外・逆順の座標を拒否する" do
    expect { Nanacl::CumulativeSum2D.new([[1], []]) }.to raise_error(
      ArgumentError
    )
    sums = Nanacl::CumulativeSum2D.new([[1, 2], [3, 4]])
    [
      [-1, 0, 1, 1],
      [0, -1, 1, 1],
      [0, 0, 3, 1],
      [0, 0, 1, 3],
      [1, 0, 0, 1],
      [0, 1, 1, 0]
    ].each do |coordinates|
      expect { sums.sum(*coordinates) }.to raise_error(ArgumentError)
      expect { sums.sum_closed(*coordinates) }.to raise_error(ArgumentError)
    end
    expect { sums.sum_closed(0, 0, 2, 1) }.to raise_error(ArgumentError)
    expect { sums.sum_closed(0, 0, 1, 2) }.to raise_error(ArgumentError)
  end
end
