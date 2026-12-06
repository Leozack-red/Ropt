# frozen_string_literal: true

module Ropt
  module LinearOptimization
    class Simplex
      # Chooses the entering and leaving variables using Bland's rule.
      class BlandPivotRule
        def initialize(tableau)
          @tableau = tableau
        end

        def entering_column
          # Basic columns have zero objective coefficients, so a negative one is nonbasic.
          tableau.variable_columns.find { |column| tableau.objective_coefficient(column).negative? }
        end

        def leaving_row(column)
          # Only positive entries limit the increase. Break ratio ties by basic variable index.
          candidates = tableau.constraint_row_indices.select { |row| tableau.coefficient_at(row, column).positive? }
          candidates.min_by do |row|
            ratio = tableau.bound_at(row).quo(tableau.coefficient_at(row, column))
            [ratio, tableau.basic_column(row)]
          end
        end

        private

        attr_reader :tableau
      end
    end
  end
end
