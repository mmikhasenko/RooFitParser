"""
    Parameter

Represents a single fit parameter with its value, uncertainty, and metadata.

# Fields
- `value::Float64`: Parameter value
- `error::Float64`: Parameter uncertainty (from _blob[1] or sqrt(covariance[i,i]))
- `is_constant::Bool`: Whether parameter was constant during fit
- `title::String`: Parameter title/description
"""
struct Parameter
    value::Float64
    error::Float64
    is_constant::Bool
    title::String
end

"""
    RooFitResult

Represents a complete RooFit fit result with parameters, covariance/correlation matrices,
and fit metadata.

# Fields
- `parameters::NamedTuple`: All parameters (final + const) as NamedTuple where each field is a Parameter
- `final_parameters::NamedTuple`: Only final fit parameters
- `const_parameters::NamedTuple`: Constant parameters
- `covariance::Union{Matrix{Float64}, Nothing}`: Covariance matrix (if available)
- `correlation::Union{Matrix{Float64}, Nothing}`: Correlation matrix (if available)
- `parameter_names::Vector{String}`: Ordered list of parameter names (for matrix indexing)
- `parameter_index::Dict{String, Int}`: Mapping from parameter name to matrix index
- `status::Int`: Fit status code
- `cov_quality::Int`: Covariance quality
- `min_nll::Float64`: Minimum NLL value
- `edm::Float64`: Estimated distance to minimum
- `num_bad_nll::Int`: Number of bad NLL points
"""
struct RooFitResult
    parameters::NamedTuple
    final_parameters::NamedTuple
    const_parameters::NamedTuple
    covariance::Union{Matrix{Float64}, Nothing}
    correlation::Union{Matrix{Float64}, Nothing}
    parameter_names::Vector{String}
    parameter_index::Dict{String, Int}
    status::Int
    cov_quality::Int
    min_nll::Float64
    edm::Float64
    num_bad_nll::Int
end

