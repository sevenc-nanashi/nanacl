# frozen_string_literal: true

class Array
  def next_permutation
    dup.next_permutation!
  end

  def next_permutation!
    # @type self: Array[untyped]
    pivot = size - 2
    pivot -= 1 while pivot >= 0 && (self[pivot] <=> self[pivot + 1]) >= 0
    return nil if pivot < 0

    right = size - 1
    successor = right
    successor -= 1 while (self[pivot] <=> self[successor]) >= 0
    self[pivot], self[successor] = self[successor], self[pivot]

    left = pivot + 1
    while left < right
      self[left], self[right] = self[right], self[left]
      left += 1
      right -= 1
    end
    self
  end
end
