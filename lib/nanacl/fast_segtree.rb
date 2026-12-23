# frozen_string_literal: true

# FastSegtree：高速版Segment Tree。
# ACLのものと違い、
# - op内のselfが異なる
# - opで第3引数を受け取るとそれを上書きする形にできる（主にタプルのアロケーションを避けるのに使える）
# - 二分探索系のメソッド内の引数は破壊的に変更される（使い回される）

require_relative "segtree_ext"

module Nanacl
  class FastSegtree < AcLibraryRb::Segtree
    # Three-argument blocks overwrite dst; their return value is ignored.
    module Buffered
      def update(i)
        @writer.call(@d[2 * i], @d[(2 * i) + 1], @d[i])
      end

      def all_prod
        @d[1].dup
      end

      private

      def buffer
        @e.dup
      end

      def combine(left, right, dst)
        @writer.call(left, right, dst)
        dst
      end
    end

    private_constant :Buffered

    def initialize(values, identity, &op) # rubocop:disable Lint/MissingSuper
      raise ArgumentError, "operation block required" unless op

      # YJIT optimizes a regular call site; the block's self becomes the operator.
      operator = Class.new
      operator.define_method(:call, op)
      buffered = op.parameters.count { |param| %i[req opt].include?(param[0]) } == 3
      if buffered
        extend Buffered
        @writer = operator.new
        @op = ->(left, right) { combine(left, right, buffer) }
      else
        @op = operator.new
      end
      @e = identity
      @n = values.is_a?(Array) ? values.size : values
      raise ArgumentError, "negative array size" if @n < 0

      @log = (@n - 1).bit_length
      @leaf_size = 1 << @log
      @d = Array.new(@leaf_size * 2, identity)
      if buffered
        (1...@leaf_size).each { |i| @d[i] = identity.dup }
      end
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
      return buffer if left == right

      left += @leaf_size
      right += @leaf_size
      front = buffer
      back = buffer
      tmp = buffer
      while left < right
        if left.odd?
          front, tmp = combine(front, @d[left], tmp), front
          left += 1
        end
        if right.odd?
          right -= 1
          back, tmp = combine(@d[right], back, tmp), back
        end
        left >>= 1
        right >>= 1
      end
      combine(front, back, tmp)
    end

    def max_right(left)
      raise ArgumentError, "left must satisfy 0 <= left <= n" unless left.between?(0, @n)
      return @n if left == @n

      i = left + @leaf_size
      acc = buffer
      tmp = buffer
      while true # rubocop:disable Style/InfiniteLoop
        i >>= 1 while i.even?
        candidate = combine(acc, @d[i], tmp)
        unless yield candidate
          while i < @leaf_size
            i *= 2
            candidate = combine(acc, @d[i], tmp)
            next unless yield candidate
            tmp = acc
            acc = candidate
            i += 1
          end
          return i - @leaf_size
        end
        tmp = acc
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
      acc = buffer
      tmp = buffer
      while true # rubocop:disable Style/InfiniteLoop
        i -= 1
        i >>= 1 while i > 1 && i.odd?
        candidate = combine(@d[i], acc, tmp)
        unless yield candidate
          while i < @leaf_size
            i = (i * 2) + 1
            candidate = combine(@d[i], acc, tmp)
            next unless yield candidate
            tmp = acc
            acc = candidate
            i -= 1
          end
          return i + 1 - @leaf_size
        end
        tmp = acc
        acc = candidate
        break if i.nobits?(i - 1)
      end
      0
    end

    private

    def buffer
      @e
    end

    def combine(left, right, _dst)
      @op.call(left, right)
    end
  end
end
