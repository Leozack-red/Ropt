# frozen_string_literal: true

module Ropt
  module LinearOptimization
    class Simplex
      # Checks the shape and exact coefficients of a linear program.
      class LinearProgramValidator
        def validate!(objective, constraints, rhs)
          validate_dimensions!(objective, constraints, rhs)
          validate_coefficients!(objective, "objective")
          constraints.each_with_index { |row, index| validate_coefficients!(row, "constraints[#{index}]") }
          validate_coefficients!(rhs, "rhs")
          validate_rhs_signs!(rhs)
        end

        private

        def validate_dimensions!(objective, constraints, rhs)
          validate_nonempty_array!(objective, "objective")
          validate_nonempty_array!(constraints, "constraints")
          constraints.each_with_index { |row, index| validate_length!(row, objective.size, "constraints[#{index}]") }
          validate_length!(rhs, constraints.size, "rhs")
        end

        def validate_nonempty_array!(values, name)
          return if values.is_a?(Array) && !values.empty?

          raise Error, "#{name} must be a nonempty array"
        end

        def validate_length!(values, length, name)
          return if values.is_a?(Array) && values.size == length

          raise Error, "#{name} must be an array of length #{length}"
        end

        def validate_coefficients!(values, name)
          values.each_with_index do |coefficient, index|
            next if coefficient.is_a?(Integer) || coefficient.is_a?(Rational)

            raise Error, "#{name}[#{index}] must be an Integer or Rational"
          end
        end

        def validate_rhs_signs!(rhs)
          rhs.each_with_index do |bound, index|
            raise Error, "rhs[#{index}] must be nonnegative" if bound.negative?
          end
        end
      end
    end
  end
end
