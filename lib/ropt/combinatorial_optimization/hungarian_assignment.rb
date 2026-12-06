# frozen_string_literal: true

require_relative "hungarian_assignment/cost_matrix_validator"
require_relative "hungarian_assignment/matching"

module Ropt
  module CombinatorialOptimization
    # Computes a minimum-cost perfect assignment for a square integer matrix.
    class HungarianAssignment
      def initialize(costs)
        @costs = costs
      end

      def solve
        CostMatrixValidator.new.validate!(costs)

        assignment = Matching.new(costs).solve
        cost = assignment.each_with_index.sum { |column, row| costs[row][column] }

        {
          assignment: assignment,
          cost: cost
        }
      end

      private

      attr_reader :costs
    end
  end
end
