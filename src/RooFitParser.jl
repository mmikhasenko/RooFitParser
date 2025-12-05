"""
    RooFitParser

A lightweight Julia package for parsing RooFit fit results from JSON export files.

Provides type-stable access to fit parameters, covariance/correlation matrices,
and fit metadata using NamedTuples.
"""
module RooFitParser

using JSON

# Include all source files
include("roofit_types.jl")
include("roofit_matrix.jl")
include("roofit_parse.jl")
include("roofit_accessors.jl")

# Export main types and functions
export RooFitResult, Parameter
export get_parameter, get_value, get_error, get_correlation, parameter_names

"""
    RooFitResult(path::String)

Constructor that loads and parses a RooFit JSON export file.

# Arguments
- `path::String`: Path to the JSON file containing RooFit fit results

# Returns
- `RooFitResult`: Fully populated fit result object

# Example
```julia
result = RooFitResult("data/test-1.json")
value = result.final_parameters.m0_PsiPBW.value
```
"""
function RooFitResult(path::String)
    # Read JSON file
    data = read_json_file(path)
    
    # Extract parameters from different sections
    final_pars_dict = extract_parameters(data, "_finalPars")
    const_pars_dict = extract_parameters(data, "_constPars")
    
    # Combine all parameters
    all_pars_dict = merge(final_pars_dict, const_pars_dict)
    
    # Extract matrices
    covariance, correlation = extract_matrices(data)
    
    # Get ordered parameter names from _finalPars for matrix indexing
    parameter_names_vec = String[]
    if haskey(data, "_finalPars") && haskey(data["_finalPars"], "_list")
        for par_dict in data["_finalPars"]["_list"]
            name = get(par_dict, "fName", "")
            if name != ""
                push!(parameter_names_vec, name)
            end
        end
    end
    
    # Create parameter index mapping
    parameter_index_dict = Dict{String, Int}()
    for (idx, name) in enumerate(parameter_names_vec)
        parameter_index_dict[name] = idx
    end
    
    # Update parameter errors from covariance matrix if needed
    update_parameter_errors!(all_pars_dict, covariance, parameter_names_vec)
    update_parameter_errors!(final_pars_dict, covariance, parameter_names_vec)
    update_parameter_errors!(const_pars_dict, covariance, parameter_names_vec)
    
    # Convert to NamedTuples for type stability
    parameters_nt = parameters_to_namedtuple(all_pars_dict)
    final_parameters_nt = parameters_to_namedtuple(final_pars_dict)
    const_parameters_nt = parameters_to_namedtuple(const_pars_dict)
    
    # Extract metadata
    metadata = extract_metadata(data)
    
    # Construct and return RooFitResult
    return RooFitResult(
        parameters_nt,
        final_parameters_nt,
        const_parameters_nt,
        covariance,
        correlation,
        parameter_names_vec,
        parameter_index_dict,
        metadata.status,
        metadata.cov_quality,
        metadata.min_nll,
        metadata.edm,
        metadata.num_bad_nll
    )
end

end # module RooFitParser
