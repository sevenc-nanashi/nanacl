# frozen_string_literal: true

require "sorted_containers/sorted_array"

module Nanacl
  class IntervalSet
    def initialize
      @intervals = SortedContainers::SortedArray.new
    end

    def intervals
      @intervals.to_a.freeze
    end

    def find(x)
      interval = @intervals.bsearch { |_, right| right > x }
      interval if interval && interval[0] <= x
    end

    # 更新は交差・隣接する k 区間に対して概ね O((k + 1) log n)。
    def add(left, right)
      return 0 if left >= right

      first = @intervals.bsearch_index { |_, r| r >= left } || @intervals.size
      added = right - left
      merged_left = left
      merged_right = right
      while first < @intervals.size && @intervals[first][0] <= merged_right
        l, r = @intervals[first]
        added -= [[right, r].min - [left, l].max, 0].max
        merged_left = [merged_left, l].min
        merged_right = [merged_right, r].max
        @intervals.delete_at(first)
      end
      @intervals.add([merged_left, merged_right].freeze)
      added
    end

    def remove(left, right)
      return 0 if left >= right

      first = @intervals.bsearch_index { |_, r| r > left }
      return 0 unless first

      removed = 0
      remaining = []
      while first < @intervals.size && @intervals[first][0] < right
        l, r = @intervals[first]
        removed += [right, r].min - [left, l].max
        remaining << [l, left].freeze if l < left
        remaining << [right, r].freeze if right < r
        @intervals.delete_at(first)
      end
      remaining.each { |interval| @intervals.add(interval) }
      removed
    end
  end
end
