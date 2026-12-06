# frozen_string_literal: true

require_relative "augmenting_path_search"
require_relative "dual_potentials"

module Ropt
  module CombinatorialOptimization
    class HungarianAssignment
      # Maintains both directions of the matching as rows are assigned.
      class Matching
        def initialize(costs)
          @potentials = DualPotentials.new(costs)
          @row_for_column = Array.new(costs.size)
          @column_for_row = Array.new(costs.size)
        end

        def solve
          column_for_row.each_index do |row|
            search = AugmentingPathSearch.new(self, potentials, column_for_row.size)
            apply_path(search.find_path(row))
          end

          column_for_row
        end

        def matched_row(column)
          row_for_column[column]
        end

        def matched_column(row)
          column_for_row[row]
        end

        private

        attr_reader :potentials, :row_for_column, :column_for_row

        def apply_path(path)
          path.each do |row, column|
            row_for_column[column] = row
            column_for_row[row] = column
          end
        end
      end
    end
  end
end
