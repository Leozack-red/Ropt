# Ropt Changelog

## [1.1.0] - 2026-12-06

### Added

- `Ropt::CombinatorialOptimization::HungarianAssignment#solve` uses the Hungarian method to return an optimal assignment and its total cost for a square matrix of integer costs.
- `Ropt::LinearOptimization::Simplex#solve` maximizes a linear objective under resource constraints using exact arithmetic and reports unbounded objectives.

### Updated

- Expanded the [README](README.md) to describe Ropt's scope in mathematical optimization and game theory, with an overview of implemented methods, installation instructions, worked examples, and a new logo.

## [1.0.1] - 2025-07-22

### Fixed

- Case when raise exception in Ropt::AntagonisticGames::MatrixGame#solve because Omitting Hash Value was added only in 3.1. ruby version

### Updated

- Rspec tests descriptions
- Gems in development environment
- Matrix gem

## [1.0.0] - 2024-02-19

### Added

- Method 'Ropt::CooperativeGames::ShapleyValue#solve' 
- Method 'Ropt::AntagonisticGames::MatrixGame#solve'
- Method 'Ropt::VectorMatrixMath::OperationVectors#inner_product'
- Rspec tests for basic functionality
