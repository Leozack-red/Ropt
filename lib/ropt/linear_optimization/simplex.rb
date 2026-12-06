# frozen_string_literal: true

require_relative "simplex/bland_pivot_rule"
require_relative "simplex/linear_program_validator"
require_relative "simplex/primal_tableau"

module Ropt
  module LinearOptimization
    # Maximizes a linear objective subject to Ax <= b, x >= 0 and b >= 0.
    class Simplex
      def initialize(objective:, constraints:, rhs:)
        @objective = objective
        @constraints = constraints
        @rhs = rhs
      end

      def solve
        LinearProgramValidator.new.validate!(objective, constraints, rhs)
        tableau = PrimalTableau.new(objective, constraints, rhs)
        pivot_rule = BlandPivotRule.new(tableau)

        while (column = pivot_rule.entering_column)
          row = pivot_rule.leaving_row(column)
          return { status: :unbounded } if row.nil?

          tableau.pivot!(row, column)
        end

        optimal_result(tableau)
      end

      private

      attr_reader :objective, :constraints, :rhs

      def optimal_result(tableau)
        { status: :optimal, solution: tableau.solution, objective_value: tableau.objective_value }
      end
    end
  end
end
