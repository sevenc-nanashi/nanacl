# frozen_string_literal: true

module Nanacl
  class Imos2D
    attr_reader :rows, :cols

    def initialize(rows, cols)
      raise ArgumentError, "size must be non-negative" if rows < 0 || cols < 0

      @rows = rows
      @cols = cols
      @diff = Array.new(rows + 1) { Array.new(cols + 1, 0) }
    end

    def add(top, left, bottom, right, value)
      unless top.between?(0, bottom) && bottom <= @rows && 0 <= left &&
               left <= right && right <= @cols
        raise ArgumentError, "rectangle out of bounds"
      end

      @diff[top][left] += value
      @diff[bottom][left] -= value
      @diff[top][right] -= value
      @diff[bottom][right] += value
      @build = nil
    end

    def add_closed(top, left, bottom, right, value)
      raise ArgumentError, "invalid rectangle" if top > bottom || left > right

      add(top, left, bottom + 1, right + 1, value)
    end

    def build
      @build ||=
        begin
          result = Array.new(@rows) { |y| @diff[y].first(@cols) }
          @rows.times do |y|
            @cols.times do |x|
              result[y][x] += result[y - 1][x] if y > 0
              result[y][x] += result[y][x - 1] if x > 0
              result[y][x] -= result[y - 1][x - 1] if y > 0 && x > 0
            end
          end
          result.each(&:freeze).freeze
        end
    end

    alias to_a build

    def values
      raise "call build first" unless @build

      @build
    end

    def [](row)
      values.fetch(row)
    end

    def applied(base)
      unless base.size == @rows && base.all? { |row| row.size == @cols }
        raise ArgumentError, "grid size must match"
      end

      delta = build
      base.each_with_index.map do |row, y|
        row.each_with_index.map { |value, x| value + delta[y][x] }
      end
    end
  end
end
