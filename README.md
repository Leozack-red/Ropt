# Ropt

![Ropt logo with rubies marking the optimal assignment in a cost matrix](docs/assets/ropt-logo.svg)

**Ropt is a Ruby library for mathematical optimization and game theory.** It includes solvers for game theory, combinatorial optimization, and linear optimization, plus a vector inner product helper.

| Implemented method | Input | Result |
| --- | --- | --- |
| [Maximin and minimax for zero-sum games](#matrix-game) | The row player's payoff matrix | Lower and upper game values, the selected row and column, and whether a pure-strategy equilibrium exists |
| [Shapley value for cooperative games](#shapley-value) | Coalition values and the number of players | Each player's share of the grand coalition's value |
| [Hungarian method for minimum-cost assignment](#assignment) | A square matrix of integer costs | A minimum-cost assignment and its total cost |
| [Simplex method for linear optimization](#simplex) | An objective vector, a constraint matrix, and nonnegative bounds | An exact optimal plan and objective value, or an unbounded status |

## Installation and quick start

The gem requires **Ruby 2.7 or later**. To install it directly, run:

```sh
gem install ropt
```

For a project using Bundler, add `gem "ropt", "~> 1.1"` to your `Gemfile` and run `bundle install`. Open `bundle exec irb` (or `irb` after a standalone installation) and calculate the payoff the row player can guarantee:

```ruby
require "ropt"

game = Ropt::AntagonisticGames::MatrixGame.new([[2, 1], [2, 0]])
game.solve.fetch(:lower_value)
# => 1
```

Ropt 1.1.0 adds the Hungarian assignment and simplex solvers. To try the examples from this source tree, run `bundle install` in the repository root, then start a console with `bundle exec ruby -Ilib bin/console`. [Changelog](CHANGELOG.md)

<a id="matrix-game"></a>

## Matrix games · finding a guaranteed payoff

The row player tries to maximize their payoff. The column player tries to minimize it. Each cell gives the row player's payoff for that pair of choices. Supply a nonempty rectangular array of numbers with at least one column.

| Strategy | Column 1 | Column 2 | Row minimum |
| --- | ---: | ---: | ---: |
| Row 1 | 2 | **1** | **1** |
| Row 2 | 2 | 0 | 0 |
| **Column maximum** | 2 | **1** | |

```ruby
require "ropt"

payoffs = [[2, 1], [2, 0]]
Ropt::AntagonisticGames::MatrixGame.new(payoffs).solve
# => { first_gamer_optimal_strategy: [2, 1],
#      second_gamer_optimal_strategy: [1, 0],
#      lower_value: 1, higher_value: 1, equilibrium: true }
```

Row 1 guarantees at least 1 against either column. Column 2 holds the payoff to at most 1 against either row. The largest row minimum (`lower_value`) equals the smallest column maximum (`higher_value`), so the cell at row 1, column 2 is a saddle point. The game value is **1**.

The strategy fields contain the **entries of the selected row and column**. Ties are resolved by taking the first qualifying row and column. When the bounds differ, `equilibrium` is `false`: the game has no pure-strategy saddle point. The solver does not compute mixed-strategy probabilities.

<a id="shapley-value"></a>

## Shapley value · sharing the proceeds

Three players can earn 10,000 together. The Shapley value assigns each player their average marginal contribution: how much extra value they bring when they join the players before them, averaged over all possible orders of arrival.

```ruby
require "ropt"

coalitions = {
  A: 5_000, B: 5_000, C: 0,
  AB: 7_500, AC: 7_500, BC: 5_000,
  ABC: 10_000
}

Ropt::CooperativeGames::ShapleyValue.new(coalitions, 3).solve
# => { A: 5000.0, B: 3750.0, C: 1250.0 }
```

| Player | Share of proceeds | Shapley value |
| --- | ---: | ---: |
| A | 50% | 5,000 |
| B | 37.5% | 3,750 |
| C | 12.5% | 1,250 |

C earns nothing alone, but joining A raises the coalition's value from 5,000 to 7,500. Contributions like this give C a positive share.

- Use Ruby symbols for coalition keys. Give each player a single-character name (`:A`, `:B`) and keep names in a consistent order in every key (`:AB`, `:ABC`). Supply each singleton's value, the grand coalition's value, and the actual player count. For a complete input table, include every nonempty coalition, including those worth zero.
- The optional third positional argument controls rounding and defaults to three decimal places. For example, `Ropt::CooperativeGames::ShapleyValue.new(coalitions, 3, 7)` rounds each share to seven decimal places.
- After rounding the shares, the solver checks that their sum matches the grand coalition's value to two decimal places. A mismatch raises `Ropt::Error`. Check the coalition table and rounding precision if this happens.
- A player count of 171 or more raises `Ropt::Error`. In practice, table size limits a full calculation much earlier: *n* players have *2ⁿ − 1* nonempty coalitions.

<a id="assignment"></a>

## Hungarian method · assigning jobs

Three workers quote different prices for three jobs. Each worker must take exactly one job, and every job must be filled. The highlighted cells form the lowest-cost assignment. The rubies in the Ropt logo mark those same cells.

| Worker | Job A | Job B | Job C |
| --- | ---: | ---: | ---: |
| Ira | 4 | **1** | 3 |
| Lev | **2** | 0 | 5 |
| Maya | 3 | 2 | **2** |

```ruby
require "ropt"

costs = [[4, 1, 3], [2, 0, 5], [3, 2, 2]]
plan = Ropt::CombinatorialOptimization::HungarianAssignment.new(costs).solve
# => { assignment: [1, 0, 2], cost: 5 }

jobs = %w[A B C]
plan.fetch(:assignment).map { |column| jobs.fetch(column) }
# => ["B", "A", "C"]
```

`assignment[row]` gives the column assigned to that row. Both indices start at zero. Ira takes B, Lev takes A, and Maya takes C, for a total cost of **1 + 2 + 2 = 5**. If several assignments attain the minimum, the solver returns one of them.

Costs must form a square array of integers and may be negative. An empty array yields `{ assignment: [], cost: 0 }`. Invalid matrix shapes or element types cause `solve` to raise `Ropt::Error`.

<a id="simplex"></a>

## Simplex method · planning production

The simplex solver maximizes `cᵀx` subject to `Ax ≤ b` and `x ≥ 0`, with `b ≥ 0`.
Pass `objective: c` as a nonempty array of coefficients, `constraints: a` as a
nonempty array of rows with one coefficient per variable, and `rhs: b` as an
array with one nonnegative bound per row. All entries must be `Integer` or
`Rational`. Calculations are exact, and the variables can take fractional values.
Invalid shapes, coefficient types, or negative bounds cause `solve` to raise
`Ropt::Error` with the affected argument and the reason.

Two products earn 3 and 2 per unit. They share a limit of 4 units, and their
individual limits are 2 and 3 units. Each row represents one of these limits.

```ruby
require "ropt"

plan = Ropt::LinearOptimization::Simplex.new(
  objective: [3, 2],
  constraints: [[1, 1], [1, 0], [0, 1]],
  rhs: [4, 2, 3]
).solve
# => { status: :optimal, solution: [(2/1), (2/1)], objective_value: (10/1) }
```

In the optimal plan both products have volume 2, for a total of 10.
`solution` follows the original column order and `objective_value` gives the
maximum. Both use exact `Integer` or `Rational` values. If several plans are
optimal, the solver returns one of them. When the objective can grow without
bound, `solve` returns `{ status: :unbounded }`.

The solver uses a dense tableau with exact rational arithmetic and is intended
for small models. Larger models can require more memory and time as the
tableau and the numerators and denominators grow.

## Vector inner product

For two numeric vectors of equal length, use `inner_product`. For example, the inner product of quantities and unit prices gives the total cost:

```ruby
require "ropt"

quantities = [2, 3]
prices = [10, 4]
Ropt::VectorMatrixMath::OperationVectors.new(quantities, prices).inner_product
# => 32
```

## Development and contributing

Use **Ruby 3.4.5** for local development. CI uses the latest Ruby 3.4 patch release. From the repository root, run:

```sh
bundle install
bundle exec rake
```

The default Rake task runs RSpec and RuboCop. To run them individually, use `bundle exec rspec` or `bundle exec rubocop`. The [specs](spec/ropt) contain more examples of inputs and expected results.

Report bugs and suggest improvements through [GitHub Issues](https://github.com/Leozack-red/Ropt/issues). For bug reports, include the input, Ruby version, and expected result. Pull requests are welcome. Please follow the [code of conduct](CODE_OF_CONDUCT.md) in discussions and reviews.

## License

Ropt is available under the [MIT License](LICENSE.txt).
