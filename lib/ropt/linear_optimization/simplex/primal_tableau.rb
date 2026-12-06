# frozen_string_literal: true

module Ropt
  module LinearOptimization
    class Simplex
      # Owns the equations and basis for one simplex solve.
      class PrimalTableau
        def initialize(objective, constraints, rhs)
          @variable_count = objective.size
          first_slack_column = variable_count
          after_last_slack_column = first_slack_column + constraints.size
          @basic_column_for_row = (first_slack_column...after_last_slack_column).to_a
          @rows = constraint_rows(constraints, rhs)

          slack_coefficients = Array.new(constraints.size, 0)
          rows << [*objective.map(&:-@), *slack_coefficients, 0]
        end

        def solution
          values = Array.new(variable_count, 0)
          basic_column_for_row.each_with_index do |column, row|
            values[column] = bound_at(row) if column < variable_count
          end
          values
        end

        def objective_value
          rows.last.last
        end

        def variable_columns
          0...(variable_count + basic_column_for_row.size)
        end

        def constraint_row_indices
          basic_column_for_row.each_index
        end

        def objective_coefficient(column)
          rows.last[column]
        end

        def coefficient_at(row, column)
          rows[row][column]
        end

        def bound_at(row)
          rows[row].last
        end

        def basic_column(row)
          basic_column_for_row[row]
        end

        def pivot!(pivot_row_index, column)
          pivot_row = rows[pivot_row_index]
          divisor = pivot_row[column]
          pivot_row.map! { |coefficient| coefficient.quo(divisor) }

          # Restore a unit column for the entering variable, including a zero in the objective.
          rows.each_with_index do |row, index|
            eliminate_column!(row, column, pivot_row) if index != pivot_row_index
          end
          basic_column_for_row[pivot_row_index] = column
        end

        private

        attr_reader :variable_count, :basic_column_for_row, :rows

        def eliminate_column!(row, column, pivot_row)
          multiplier = row[column]
          return if multiplier.zero?

          row.each_index { |index| row[index] -= multiplier * pivot_row[index] }
        end

        # Slack columns form the initial identity basis. Each last entry is a right-hand side.
        def constraint_rows(constraints, rhs)
          constraints.map.with_index do |coefficients, row|
            slack_coefficients = Array.new(constraints.size, 0)
            slack_coefficients[row] = 1
            [*coefficients, *slack_coefficients, rhs[row]]
          end
        end
      end
    end
  end
end
