"""
    get_parameter(result::RooFitResult, name::Symbol) -> Parameter

Get parameter by Symbol (type-stable).

# Arguments
- `result::RooFitResult`: Fit result object
- `name::Symbol`: Parameter name as Symbol

# Returns
- `Parameter`: Parameter struct with value, error, etc.

# Throws
- `KeyError` if parameter not found
"""
function get_parameter(result::RooFitResult, name::Symbol)
    return getfield(result.parameters, name)
end

"""
    get_parameter(result::RooFitResult, name::String) -> Parameter

Get parameter by String (convenience method, converts to Symbol).

# Arguments
- `result::RooFitResult`: Fit result object
- `name::String`: Parameter name as String

# Returns
- `Parameter`: Parameter struct with value, error, etc.
"""
function get_parameter(result::RooFitResult, name::String)
    return get_parameter(result, Symbol(name))
end

"""
    get_value(result::RooFitResult, name::Symbol) -> Float64

Get parameter value (type-stable).

# Arguments
- `result::RooFitResult`: Fit result object
- `name::Symbol`: Parameter name as Symbol

# Returns
- `Float64`: Parameter value
"""
function get_value(result::RooFitResult, name::Symbol)
    return get_parameter(result, name).value
end

"""
    get_value(result::RooFitResult, name::String) -> Float64

Get parameter value (convenience method).

# Arguments
- `result::RooFitResult`: Fit result object
- `name::String`: Parameter name as String

# Returns
- `Float64`: Parameter value
"""
function get_value(result::RooFitResult, name::String)
    return get_value(result, Symbol(name))
end

"""
    get_error(result::RooFitResult, name::Symbol) -> Float64

Get parameter uncertainty (type-stable).

# Arguments
- `result::RooFitResult`: Fit result object
- `name::Symbol`: Parameter name as Symbol

# Returns
- `Float64`: Parameter uncertainty
"""
function get_error(result::RooFitResult, name::Symbol)
    return get_parameter(result, name).error
end

"""
    get_error(result::RooFitResult, name::String) -> Float64

Get parameter uncertainty (convenience method).

# Arguments
- `result::RooFitResult`: Fit result object
- `name::String`: Parameter name as String

# Returns
- `Float64`: Parameter uncertainty
"""
function get_error(result::RooFitResult, name::String)
    return get_error(result, Symbol(name))
end

"""
    get_correlation(result::RooFitResult, name1::Symbol, name2::Symbol) -> Float64

Get correlation coefficient between two parameters.

# Arguments
- `result::RooFitResult`: Fit result object
- `name1::Symbol`: First parameter name
- `name2::Symbol`: Second parameter name

# Returns
- `Float64`: Correlation coefficient

# Throws
- `ErrorException` if correlation matrix not available or parameters not found
"""
function get_correlation(result::RooFitResult, name1::Symbol, name2::Symbol)
    if result.correlation === nothing
        throw(ErrorException("Correlation matrix not available"))
    end
    
    if !haskey(result.parameter_index, String(name1)) || !haskey(result.parameter_index, String(name2))
        throw(ErrorException("Parameter not found in correlation matrix"))
    end
    
    idx1 = result.parameter_index[String(name1)]
    idx2 = result.parameter_index[String(name2)]
    
    return result.correlation[idx1, idx2]
end

"""
    get_correlation(result::RooFitResult, name1::String, name2::String) -> Float64

Get correlation coefficient between two parameters (convenience method).

# Arguments
- `result::RooFitResult`: Fit result object
- `name1::String`: First parameter name
- `name2::String`: Second parameter name

# Returns
- `Float64`: Correlation coefficient
"""
function get_correlation(result::RooFitResult, name1::String, name2::String)
    return get_correlation(result, Symbol(name1), Symbol(name2))
end

"""
    parameter_names(result::RooFitResult) -> Vector{String}

Get ordered list of parameter names (for matrix indexing).

# Arguments
- `result::RooFitResult`: Fit result object

# Returns
- `Vector{String}`: Ordered list of parameter names
"""
parameter_names(result::RooFitResult) = result.parameter_names

