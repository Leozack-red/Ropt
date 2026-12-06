# frozen_string_literal: true

RSpec.describe Ropt::CombinatorialOptimization::HungarianAssignment do
  describe "#solve" do
    [
      [nil, "Cost matrix must be an array"],
      [[1], "Cost matrix rows must be arrays of length 1"],
      [[[1, 2]], "Cost matrix rows must be arrays of length 1"],
      [[[1, 2], [3]], "Cost matrix rows must be arrays of length 2"],
      [[[1.0]], "Cost matrix entries must be integers"],
      [[["1"]], "Cost matrix entries must be integers"]
    ].each do |invalid, message|
      it "rejects #{invalid.inspect}" do
        solver = described_class.new(invalid)
        expect { solver.solve }.to raise_error(Ropt::Error, message)
      end
    end

    [
      [[], [], 0],
      [[[9]], [0], 9],
      [[[4, 1, 3], [2, 0, 5], [3, 2, 2]], [1, 0, 2], 5],
      [[[9, 0, 9], [9, 9, 0], [0, 9, 9]], [1, 2, 0], 0],
      [[[-4, -7], [-6, 0]], [1, 0], -13],
      [[[1, 2], [1, 8]], [1, 0], 3]
    ].each do |costs, assignment, total|
      it "finds the optimum for #{costs.inspect} with frozen input" do
        costs.each(&:freeze).freeze
        expect(described_class.new(costs).solve).to eq(assignment: assignment, cost: total)
      end
    end

    it "accepts any optimal permutation when costs tie", :aggregate_failures do
      result = described_class.new([[3, 3], [3, 3]]).solve
      expect(result[:assignment]).to contain_exactly(0, 1)
      expect(result[:cost]).to eq(6)
    end

    it "distinguishes totals differing by one beyond floating-point precision" do
      base = 2**54
      costs = [[base + 1, base], [base, base]]
      expect(described_class.new(costs).solve).to eq(assignment: [1, 0], cost: 2 * base)
    end

    (1..5).each do |size|
      random = Random.new(431 + size)
      20.times do |index|
        costs = Array.new(size) { Array.new(size) { random.rand(-8..8) } }
        it "matches exhaustive search for #{size}x#{size} matrix #{index + 1}", :aggregate_failures do
          result = described_class.new(costs).solve
          columns = costs.each_index.to_a
          expect(result[:assignment].sort).to eq(columns)
          expect(result[:cost]).to eq(cost_of(costs, result[:assignment]))
          expect(result[:cost]).to eq(columns.permutation.map { |order| cost_of(costs, order) }.min)
        end
      end
    end
  end

  def cost_of(costs, order)
    order.each_with_index.sum { |column, row| costs[row][column] }
  end
end
