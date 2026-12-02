# frozen_string_literal: true

require "ac-library-rb/fenwick_tree"

module AcLibraryRb
  class FenwickTree
    def to_a
      (0...@size).map { |i| sum(i, i + 1) }
    end

    def max_right(left)
      unless (0..@size).cover?(left)
        raise ArgumentError, "left must satisfy 0 <= left <= size"
      end
      raise ArgumentError, "block must be true for 0" unless yield(0)

      base = _sum(left)
      index = 0
      prefix = 0
      step = 1 << @size.bit_length
      while step > 0
        next_index = index + step
        if next_index <= @size
          candidate = prefix + @data[next_index]
          if next_index <= left || yield(candidate - base)
            index = next_index
            prefix = candidate
          end
        end
        step >>= 1
      end
      index
    end

    def min_left(right)
      unless (0..@size).cover?(right)
        raise ArgumentError, "right must satisfy 0 <= right <= size"
      end
      raise ArgumentError, "block must be true for 0" unless yield(0)

      total = _sum(right)
      return 0 if yield(total)

      index = 0
      prefix = 0
      step = 1 << right.bit_length
      while step > 0
        next_index = index + step
        if next_index < right
          candidate = prefix + @data[next_index]
          unless yield(total - candidate)
            index = next_index
            prefix = candidate
          end
        end
        step >>= 1
      end
      index + 1
    end

    def min_right(left, &block)
      unless (0..@size).cover?(left)
        raise ArgumentError, "left must satisfy 0 <= left <= size"
      end
      return left if block.call(0)

      right = max_right(left) { |value| !block.call(value) }
      right + 1 if right < @size
    end

    def max_left(right, &block)
      unless (0..@size).cover?(right)
        raise ArgumentError, "right must satisfy 0 <= right <= size"
      end
      return right if block.call(0)

      left = min_left(right) { |value| !block.call(value) }
      left - 1 if left > 0
    end
  end
end
