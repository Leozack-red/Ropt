# frozen_string_literal: true

module Ropt
  module CombinatorialOptimization
    class HungarianAssignment
      # Maintains feasible dual potentials for one assignment problem.
      class DualPotentials
        def initialize(costs)
          @costs = costs
          @row_potentials = costs.map(&:min)
          @column_potentials = Array.new(costs.size, 0)
        end

        def reduced_cost(row, column)
          costs[row][column] - row_potentials[row] - column_potentials[column]
        end

        # The minimum slack bounds the decrease across the tree boundary.
        # Inside the tree the changes cancel, preserving tight edges.
        def shift(tree_rows, tree_columns, delta)
          tree_rows.each { |row| row_potentials[row] += delta }
          tree_columns.each { |column| column_potentials[column] -= delta }
        end

        private

        attr_reader :costs, :row_potentials, :column_potentials
      end
    end
  end
end
