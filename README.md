# RooFitParser

A lightweight Julia package for parsing RooFit fit results from JSON export files. Provides type-stable access to fit parameters, covariance/correlation matrices, and fit metadata using NamedTuples.

## Features

- **Type-stable API**: Parameters stored as NamedTuples for optimal performance
- **Lightweight**: Only depends on `JSON.jl`
- **Constructor-based loading**: Simple `RooFitResult(path)` interface
- **Full matrix support**: Automatic reconstruction of covariance and correlation matrices
- **Error extraction**: Automatically extracts parameter uncertainties from blob or covariance matrix

## Installation

```julia
using Pkg
Pkg.add(path="path/to/RooFitParser")
```

Or if in the same directory structure:

```julia
using Pkg
Pkg.develop(path="RooFitParser")
```

## Quick Start

```julia
using RooFitParser

# Load fit result (loading happens in constructor)
result = RooFitResult("data/test-1.json")

# Access parameters (type-stable with Symbol)
par = get_parameter(result, :m0_PsiPBW)
println("Value: $(par.value) ± $(par.error)")

# Or access directly from NamedTuple (type-stable)
value = result.final_parameters.m0_PsiPBW.value
error = result.final_parameters.m0_PsiPBW.error

# Get correlation between parameters
corr = get_correlation(result, :gamma_PsiPBW, :m0_PsiPBW)
```

## Usage Examples

### Accessing Parameters

```julia
# Using Symbol (type-stable, recommended)
par = get_parameter(result, :m0_PsiPBW)
value = get_value(result, :m0_PsiPBW)
error = get_error(result, :m0_PsiPBW)

# Using String (convenience method)
par = get_parameter(result, "m0_PsiPBW")

# Direct NamedTuple access (most type-stable)
value = result.final_parameters.m0_PsiPBW.value
error = result.final_parameters.m0_PsiPBW.error
```

### Iterating Over Parameters

```julia
# Iterate over final parameters
for (name, par) in pairs(result.final_parameters)
    println("$name = $(par.value) ± $(par.error)")
end

# Iterate over constant parameters
for (name, par) in pairs(result.const_parameters)
    println("$name = $(par.value)")
end
```

### Accessing Matrices

```julia
# Covariance matrix
if result.covariance !== nothing
    cov_matrix = result.covariance
    println("Covariance matrix size: ", size(cov_matrix))
    println("Cov[1,1] = ", cov_matrix[1,1])
end

# Correlation matrix
if result.correlation !== nothing
    corr_matrix = result.correlation
    # Get correlation between two parameters
    corr = get_correlation(result, :gamma_PsiPBW, :m0_PsiPBW)
    println("Correlation = ", corr)
end
```

### Accessing Fit Metadata

```julia
println("Fit status: ", result.status)
println("Covariance quality: ", result.cov_quality)
println("Minimum NLL: ", result.min_nll)
println("EDM: ", result.edm)
println("Bad NLL points: ", result.num_bad_nll)
```

### Parameter Indexing

```julia
# Get ordered parameter names (for matrix indexing)
names = parameter_names(result)

# Get parameter index in matrix
idx = result.parameter_index["m0_PsiPBW"]
cov_value = result.covariance[idx, idx]  # Variance of parameter
```

## API Reference

### Types

- `RooFitResult`: Main result type containing all fit information
- `Parameter`: Individual parameter with value, error, and metadata

### Main Functions

- `RooFitResult(path::String)`: Constructor that loads and parses JSON file
- `get_parameter(result, name)`: Get parameter by Symbol or String
- `get_value(result, name)`: Get parameter value
- `get_error(result, name)`: Get parameter uncertainty
- `get_correlation(result, name1, name2)`: Get correlation coefficient
- `parameter_names(result)`: Get ordered list of parameter names

### RooFitResult Fields

- `parameters::NamedTuple`: All parameters (final + const)
- `final_parameters::NamedTuple`: Only final fit parameters
- `const_parameters::NamedTuple`: Constant parameters
- `covariance::Union{Matrix{Float64}, Nothing}`: Covariance matrix
- `correlation::Union{Matrix{Float64}, Nothing}`: Correlation matrix
- `parameter_names::Vector{String}`: Ordered parameter names
- `parameter_index::Dict{String, Int}`: Name to matrix index mapping
- `status::Int`: Fit status code
- `cov_quality::Int`: Covariance quality
- `min_nll::Float64`: Minimum NLL value
- `edm::Float64`: Estimated distance to minimum
- `num_bad_nll::Int`: Number of bad NLL points

## Type Stability Tips

For best performance, use Symbol-based access:

```julia
# Type-stable (recommended)
value = result.final_parameters.m0_PsiPBW.value
par = get_parameter(result, :m0_PsiPBW)

# Less type-stable (but convenient)
par = get_parameter(result, "m0_PsiPBW")
```

## Notes

- Parameter names in NamedTuples are converted to valid Julia identifiers (Symbols)
- Parameter errors are extracted from `_blob[1]` if available, otherwise from covariance matrix diagonal
- Matrices are automatically reconstructed from the compact blob format
- Missing matrices are represented as `nothing`

## License

See LICENSE file for details.

