# frozen_string_literal: true

require_relative "segtree_ext"

module Nanacl
  class FastSegtree < AcLibraryRb::Segtree
    def initialize(values, identity, &op) # rubocop:disable Lint/MissingSuper
      raise ArgumentError, "operation block required" unless op

      # YJIT optimizes a regular call site; the block's self becomes the operator.
      operator = Class.new
      operator.define_method(:call, op)
      @op = operator.new
      @e = identity
      @n = values.is_a?(Array) ? values.size : values
      raise ArgumentError, "negative array size" if @n < 0

      @log = (@n - 1).bit_length
      @leaf_size = 1 << @log
      @d = Array.new(@leaf_size * 2, identity)
      return unless values.is_a?(Array)

      @d[@leaf_size, @n] = values
      i = @leaf_size - 1
      while i > 0
        update(i)
        i -= 1
      end
    end

    def set(i, value)
      i += @leaf_size
      @d[i] = value
      while i > 1
        i >>= 1
        update(i)
      end
    end
    alias []= set

    def prod(first, right = nil)
      if right.nil?
        raise ArgumentError, "range required" unless first.is_a?(Range)

        range = first
        left = range.begin || 0
        left += @n if left < 0
        right = range.end
        if right.nil?
          right = @n
        else
          right += @n if right < 0
          right += 1 unless range.exclude_end?
        end
      else
        left = first #: Integer
      end
      return @e if left == right

      left += @leaf_size
      right += @leaf_size
      front = @e
      back = @e
      while left < right
        if left.odd?
          front = @op.call(front, @d[left])
          left += 1
        end
        if right.odd?
          right -= 1
          back = @op.call(@d[right], back)
        end
        left >>= 1
        right >>= 1
      end
      @op.call(front, back)
    end

    def max_right(left)
      raise ArgumentError, "left must satisfy 0 <= left <= n" unless left.between?(0, @n)
      return @n if left == @n

      i = left + @leaf_size
      acc = @e
      while true # rubocop:disable Style/InfiniteLoop
        i >>= 1 while i.even?
        candidate = @op.call(acc, @d[i])
        unless yield candidate
          while i < @leaf_size
            i *= 2
            candidate = @op.call(acc, @d[i])
            if yield candidate
              acc = candidate
              i += 1
            end
          end
          return i - @leaf_size
        end
        acc = candidate
        i += 1
        break if i.nobits?(i - 1)
      end
      @n
    end

    def min_left(right)
      raise ArgumentError, "right must satisfy 0 <= right <= n" unless right.between?(0, @n)
      return 0 if right == 0

      i = right + @leaf_size
      acc = @e
      while true # rubocop:disable Style/InfiniteLoop
        i -= 1
        i >>= 1 while i > 1 && i.odd?
        candidate = @op.call(@d[i], acc)
        unless yield candidate
          while i < @leaf_size
            i = (i * 2) + 1
            candidate = @op.call(@d[i], acc)
            if yield candidate
              acc = candidate
              i -= 1
            end
          end
          return i + 1 - @leaf_size
        end
        acc = candidate
        break if i.nobits?(i - 1)
      end
      0
    end
  end
end
