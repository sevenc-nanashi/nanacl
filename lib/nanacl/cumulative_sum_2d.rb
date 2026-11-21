# frozen_string_literal: true

module Nanacl
  class CumulativeSum2D
    attr_reader :rows, :cols

    def initialize(grid)
      @rows = grid.size
      @cols = grid.empty? ? 0 : grid.first.size
      unless grid.all? { |row| row.size == @cols }
        raise ArgumentError, "grid must be rectangular"
      end

      @prefix = Array.new(@rows + 1) { Array.new(@cols + 1, 0) }
      grid.each_with_index do |row, y|
        row.each_with_index do |value, x|
          @prefix[y + 1][x + 1] = value + @prefix[y][x + 1] +
            @prefix[y + 1][x] - @prefix[y][x]
        end
      end
    end

    def sum(top, left, bottom, right)
      unless top.between?(0, bottom) && bottom <= @rows && 0 <= left &&
               left <= right && right <= @cols
        raise ArgumentError, "rectangle out of bounds"
      end

      @prefix[bottom][right] - @prefix[top][right] - @prefix[bottom][left] +
        @prefix[top][left]
    end

    def sum_closed(top, left, bottom, right)
      raise ArgumentError, "invalid rectangle" if top > bottom || left > right

      sum(top, left, bottom + 1, right + 1)
    end
  end
end
