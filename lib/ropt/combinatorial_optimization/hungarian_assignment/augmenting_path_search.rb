# frozen_string_literal: true

module Ropt
  module CombinatorialOptimization
    class HungarianAssignment
      # Builds one alternating tree and returns its augmenting path.
      class AugmentingPathSearch
        def initialize(matching, potentials, size)
          @matching = matching
          @potentials = potentials
          @unreached_columns = (0...size).to_a
          @tree_rows = []
          @tree_columns = []
          @minimum_slack = Array.new(size)
          @predecessor_row = Array.new(size)
        end

        def find_path(row)
          loop do
            add_row_to_tree(row)
            column = minimum_slack_column
            delta = minimum_slack[column]
            potentials.shift(tree_rows, tree_columns, delta)
            add_column_to_tree(column, delta)
            row = matching.matched_row(column)
            return build_path(column) if row.nil?
          end
        end

        private

        attr_reader :matching, :potentials, :unreached_columns, :tree_rows, :tree_columns,
                    :minimum_slack, :predecessor_row

        def minimum_slack_column
          unreached_columns.min_by { |column| minimum_slack[column] }
        end

        def add_row_to_tree(row)
          tree_rows << row
          unreached_columns.each do |column|
            slack = potentials.reduced_cost(row, column)
            previous_slack = minimum_slack[column]
            next if previous_slack && previous_slack <= slack

            minimum_slack[column] = slack
            predecessor_row[column] = row
          end
        end

        def add_column_to_tree(column, delta)
          unreached_columns.delete(column)
          # Shifting the tree row potentials decreases all remaining slacks by delta.
          unreached_columns.each { |other| minimum_slack[other] -= delta }
          tree_columns << column
        end

        def build_path(column)
          path = []
          until column.nil?
            row = predecessor_row[column]
            path << [row, column]
            column = matching.matched_column(row)
          end
          path.reverse!
        end
      end
    end
  end
end
