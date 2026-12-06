# frozen_string_literal: true

module Ropt
  module CombinatorialOptimization
    class HungarianAssignment
      # Checks the shape and element types of the assignment cost matrix.
      class CostMatrixValidator
        def validate!(costs)
          validate_array!(costs)
          validate_square_shape!(costs)
          validate_integer_costs!(costs)
        end

        private

        def validate_array!(costs)
          return if costs.is_a?(Array)

          raise Error, "Cost matrix must be an array"
        end

        def validate_square_shape!(costs)
          size = costs.size
          return if costs.all? { |row| row.is_a?(Array) && row.size == size }

          raise Error, "Cost matrix rows must be arrays of length #{size}"
        end

        def validate_integer_costs!(costs)
          return if costs.all? { |row| row.all?(Integer) }

          raise Error, "Cost matrix entries must be integers"
        end
      end
    end
  end
end
