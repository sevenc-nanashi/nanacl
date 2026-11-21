# frozen_string_literal: true

require "nanacl/imos_2d"

RSpec.describe "Nanacl::Imos2D" do
  it "重なる長方形への加算と減算を反映する" do
    imos = Nanacl::Imos2D.new(2, 3)
    imos.add(0, 0, 2, 2, 3)
    imos.add_closed(1, 1, 1, 2, -2)

    expect(imos.build).to eq([[3, 3, 0], [3, 1, -2]])
  end

  it "空の領域への加算で値を変えない" do
    imos = Nanacl::Imos2D.new(2, 3)
    imos.add(2, 0, 2, 3, 9)
    imos.add(0, 3, 2, 3, 9)

    expect(imos.build).to eq([[0, 0, 0], [0, 0, 0]])
    expect(Nanacl::Imos2D.new(0, 3).build).to eq([])
    expect(Nanacl::Imos2D.new(2, 0).build).to eq([[], []])
  end

  it "構築結果をキャッシュし、追加後は再構築する" do
    imos = Nanacl::Imos2D.new(1, 2)
    expect { imos.values }.to raise_error(RuntimeError, "call build first")
    expect { imos[0] }.to raise_error(RuntimeError, "call build first")
    imos.add(0, 0, 1, 2, 2)
    first = imos.build

    expect(imos.to_a).to equal(first)
    expect(imos.values).to equal(first)
    expect(imos[0]).to eq([2, 2])
    expect { first << [] }.to raise_error(FrozenError)
    expect { first[0][0] = 10 }.to raise_error(FrozenError)

    imos.add(0, 1, 1, 2, 3)
    expect { imos.values }.to raise_error(RuntimeError, "call build first")
    expect(imos.build).to eq([[2, 5]])
    expect(first).to eq([[2, 2]])
  end

  it "元配列を変更せず差分を適用する" do
    base = [[1, 2].freeze, [3, 4].freeze].freeze
    imos = Nanacl::Imos2D.new(2, 2)
    imos.add_closed(0, 1, 1, 1, 5)

    expect(imos.applied(base)).to eq([[1, 7], [3, 9]])
    expect(base).to eq([[1, 2], [3, 4]])
    expect { imos.applied([[1, 2]]) }.to raise_error(ArgumentError)
    expect { imos.applied([[1, 2], [3]]) }.to raise_error(ArgumentError)
  end

  it "負のサイズと範囲外・逆順の座標を拒否する" do
    expect { Nanacl::Imos2D.new(-1, 2) }.to raise_error(ArgumentError)
    expect { Nanacl::Imos2D.new(2, -1) }.to raise_error(ArgumentError)
    imos = Nanacl::Imos2D.new(2, 2)
    [
      [-1, 0, 1, 1],
      [0, -1, 1, 1],
      [0, 0, 3, 1],
      [0, 0, 1, 3],
      [1, 0, 0, 1],
      [0, 1, 1, 0]
    ].each do |coordinates|
      expect { imos.add(*coordinates, 1) }.to raise_error(ArgumentError)
      expect { imos.add_closed(*coordinates, 1) }.to raise_error(ArgumentError)
    end
    expect { imos.add_closed(0, 0, 2, 1, 1) }.to raise_error(ArgumentError)
    expect { imos.add_closed(0, 0, 1, 2, 1) }.to raise_error(ArgumentError)
  end
end
