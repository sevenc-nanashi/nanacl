# frozen_string_literal: true
# rubocop:disable Style/GlobalVars
# NOTE: グローバル変数のほうが早いのでグローバル変数を使う

module Nanacl
  class LazyModInt < Numeric
    def self.set_mod(mod) # rubocop:disable Naming/AccessorMethodName
      $_nanacl_lazy_modint_mod = mod
    end

    def self.mod
      $_nanacl_lazy_modint_mod
    end

    def initialize(value = 0)
      super()
      # 64-bit CRuby stores integers in [-2**62, 2**62) inline.
      @raw = value.bit_length > 62 ? value % LazyModInt.mod : value
    end

    def +(other)
      LazyModInt.new(@raw + operand(other))
    end

    def -(other)
      LazyModInt.new(@raw - operand(other))
    end

    def -@
      LazyModInt.new(-@raw)
    end

    def *(other)
      LazyModInt.new(@raw * operand(other))
    end

    def /(other)
      self * inverse(operand(other))
    end

    def inv
      LazyModInt.new(inverse(@raw))
    end

    def **(other)
      LazyModInt.new(@raw.pow(other, LazyModInt.mod))
    end
    alias pow **

    def coerce(other)
      [LazyModInt.new(other), self]
    end

    def to_i
      @raw % LazyModInt.mod
    end
    alias val to_i
    alias to_int to_i

    def to_s
      to_i.to_s
    end

    def ==(other)
      case other
      when LazyModInt then to_i == other.to_i
      when Integer then to_i == other
      else false
      end
    end

    protected

    attr_reader :raw

    private

    def inverse(value)
      mod = LazyModInt.mod
      a = mod
      b = value % mod
      x = 0
      y = 1
      until b.zero?
        q, r = a.divmod(b)
        a = b
        b = r
        x, y = y, x - (q * y)
      end
      raise RangeError, "no inverse" unless a == 1

      x % mod
    end

    def operand(other)
      other.is_a?(LazyModInt) ? other.raw : other
    end
  end
end

class Integer # rubocop:disable Style/OneClassPerFile
  def to_m
    Nanacl::LazyModInt.new(self)
  end
end

# rubocop:enable Style/GlobalVars
