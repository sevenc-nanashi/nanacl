# frozen_string_literal: true

require "ac-library-rb/segtree"

module AcLibraryRb
  class Segtree
    def min_right(left, &block)
      unless (0..@n).cover?(left)
        raise ArgumentError, "left must satisfy 0 <= left <= n"
      end
      return left if block.call(@e)

      right = max_right(left) { |value| !block.call(value) }
      right + 1 if right < @n
    end

    def max_left(right, &block)
      unless (0..@n).cover?(right)
        raise ArgumentError, "right must satisfy 0 <= right <= n"
      end
      return right if block.call(@e)

      left = min_left(right) { |value| !block.call(value) }
      left - 1 if left > 0
    end
  end
end
