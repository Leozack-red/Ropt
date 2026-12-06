# frozen_string_literal: true

require "timeout"

RSpec.describe Ropt::LinearOptimization::Simplex do
  describe "#solve" do
    valid_model = { objective: [1], constraints: [[1]], rhs: [1] }

    [
      [{ objective: nil }, "objective must be a nonempty array"],
      [{ objective: [] }, "objective must be a nonempty array"],
      [{ constraints: 1 }, "constraints must be a nonempty array"],
      [{ constraints: [] }, "constraints must be a nonempty array"],
      [{ constraints: [1] }, "constraints[0] must be an array of length 1"],
      [{ constraints: [[1], [1, 2]] }, "constraints[1] must be an array of length 1"],
      [{ constraints: [[]] }, "constraints[0] must be an array of length 1"],
      [{ rhs: {} }, "rhs must be an array of length 1"],
      [{ rhs: [] }, "rhs must be an array of length 1"],
      [{ rhs: [1, 2] }, "rhs must be an array of length 1"],
      [{ constraints: [[nil]] }, "constraints[0][0] must be an Integer or Rational"],
      [{ objective: [1.0] }, "objective[0] must be an Integer or Rational"],
      [{ rhs: [Float::NAN] }, "rhs[0] must be an Integer or Rational"],
      [{ rhs: [Float::INFINITY] }, "rhs[0] must be an Integer or Rational"],
      [{ objective: [Complex(1, 0)] }, "objective[0] must be an Integer or Rational"],
      [{ constraints: [["1"]] }, "constraints[0][0] must be an Integer or Rational"],
      [{ rhs: [Rational(-1, 2)] }, "rhs[0] must be nonnegative"]
    ].each do |invalid_fields, message|
      it "rejects #{invalid_fields.inspect}" do
        model = valid_model.merge(invalid_fields)
        solver = described_class.new(**model)

        expect { solver.solve }.to raise_error(Ropt::Error, message)
      end
    end

    it "keeps the initial zero plan when the objective cannot improve" do
      solver = described_class.new(objective: [-1, 0], constraints: [[1, -2]], rhs: [1])

      expect(solver.solve).to eq(status: :optimal, solution: [0, 0], objective_value: 0)
    end

    it "finds the optimal production plan" do
      solver = described_class.new(objective: [3, 2], constraints: [[1, 1], [1, 0], [0, 1]], rhs: [4, 2, 3])

      expect(solver.solve).to eq(status: :optimal, solution: [2, 2], objective_value: 10)
    end

    it "returns the exact fractional solution and objective" do
      solver = described_class.new(objective: [1/3r], constraints: [[2]], rhs: [1])

      expect(solver.solve).to eql(status: :optimal, solution: [1/2r], objective_value: 1/6r)
    end

    it "distinguishes constraint coefficients differing by one above floating-point precision" do
      base = 2**54
      solver = described_class.new(objective: [1], constraints: [[base], [base + 1]], rhs: [base, base])
      optimum = Rational(base, base + 1)

      expect(solver.solve).to eql(status: :optimal, solution: [optimum], objective_value: optimum)
    end

    it "reports an objective that can increase without bound" do
      solver = described_class.new(objective: [1], constraints: [[-1]], rhs: [0])

      expect(solver.solve).to eq(status: :unbounded)
    end

    it "finds a finite maximum when the feasible region is unbounded" do
      solver = described_class.new(objective: [1, 0], constraints: [[1, 0]], rhs: [1])

      expect(solver.solve).to eq(status: :optimal, solution: [1, 0], objective_value: 1)
    end

    it "returns one feasible plan when several plans are optimal", :aggregate_failures do
      result = described_class.new(objective: [1, 1], constraints: [[1, 1]], rhs: [1]).solve
      solution = result.fetch(:solution)

      expect(result).to include(status: :optimal, objective_value: 1)
      expect(solution).to match([be >= 0, be >= 0])
      expect(solution.sum).to eq(1)
    end

    it "restarts each solve from the frozen input model" do
      solver = described_class.new(objective: [1].freeze, constraints: [[2].freeze].freeze, rhs: [1].freeze)
      expected = { status: :optimal, solution: [Rational(1, 2)], objective_value: Rational(1, 2) }

      expect([solver.solve, solver.solve]).to eql([expected, expected])
    end

    context "with a degenerate cycling example" do
      let(:objective) { [10, -57, -9, -24] }
      let(:constraints) do
        [
          [Rational(1, 2), Rational(-11, 2), Rational(-5, 2), 9],
          [Rational(1, 2), Rational(-3, 2), Rational(-1, 2), 1],
          [1, 0, 0, 0]
        ]
      end
      let(:rhs) { [0, 0, 1] }
      let(:result) do
        solver = described_class.new(objective: objective, constraints: constraints, rhs: rhs)
        Timeout.timeout(5) { solver.solve }
      end

      it "terminates at a feasible optimum", :aggregate_failures do
        solution = result.fetch(:solution)

        expect(result).to include(status: :optimal, objective_value: 1)
        expect(solution).to match([be >= 0, be >= 0, be >= 0, be >= 0])
        expect(dot_product(objective, solution)).to eq(1)
        constraints.zip(rhs).each { |row, bound| expect(dot_product(row, solution)).to be <= bound }
      end
    end
  end

  def dot_product(coefficients, solution)
    coefficients.zip(solution).sum { |coefficient, value| coefficient * value }
  end
end
