using JSON

"""
    read_json_file(path::String)

Reads and parses a JSON file.

# Arguments
- `path::String`: Path to JSON file

# Returns
- Parsed JSON data as Dict
"""
function read_json_file(path::String)
    f = read(path, String)
    return JSON.parse(f)
end

"""
    extract_parameter_from_roorealvar(par_dict)

Extracts parameter information from a RooRealVar dictionary.

# Arguments
- `par_dict`: Dictionary representing a RooRealVar object

# Returns
- Tuple of (name, value, error, is_constant, title)
"""
function extract_parameter_from_roorealvar(par_dict)
    name = get(par_dict, "fName", "")
    value = get(par_dict, "_value", 0.0)
    title = get(par_dict, "fTitle", "")
    
    # Check if constant from _boolAttrib
    bool_attrib = get(par_dict, "_boolAttrib", [])
    is_constant = "Constant" in bool_attrib
    
    # Try to extract error from _blob[1]
    error = 0.0
    if haskey(par_dict, "_blob") && isa(par_dict["_blob"], Array) && length(par_dict["_blob"]) > 0
        blob = par_dict["_blob"]
        if length(blob) > 0 && isa(blob[1], Number) && blob[1] > 0
            error = blob[1]
        end
    end
    
    return (name, value, error, is_constant, title)
end

"""
    extract_parameters(data, section)

Extracts parameters from a specific section of the RooFit JSON data.

# Arguments
- `data`: Full RooFit JSON data dictionary
- `section`: Section name ("_finalPars", "_constPars", or "_initPars")

# Returns
- Dictionary mapping parameter names to Parameter structs
"""
function extract_parameters(data, section)
    pars_dict = Dict{String, Parameter}()
    
    if !haskey(data, section)
        return pars_dict
    end
    
    section_data = data[section]
    if !haskey(section_data, "_list")
        return pars_dict
    end
    
    for par_dict in section_data["_list"]
        name, value, error, is_constant, title = extract_parameter_from_roorealvar(par_dict)
        if name != ""
            pars_dict[name] = Parameter(value, error, is_constant, title)
        end
    end
    
    return pars_dict
end

"""
    update_parameter_errors!(pars_dict, covariance, parameter_names)

Updates parameter errors from covariance matrix diagonal if not already set from blob.

# Arguments
- `pars_dict`: Dictionary of parameters to update
- `covariance`: Covariance matrix (can be nothing)
- `parameter_names`: Ordered list of parameter names matching matrix indices
"""
function update_parameter_errors!(pars_dict, covariance, parameter_names)
    if covariance === nothing
        return
    end
    
    for (idx, name) in enumerate(parameter_names)
        if haskey(pars_dict, name)
            par = pars_dict[name]
            # Only update if error is zero or negative (not set from blob)
            if par.error <= 0.0 && idx <= size(covariance, 1)
                error = sqrt(max(0.0, covariance[idx, idx]))
                pars_dict[name] = Parameter(par.value, error, par.is_constant, par.title)
            end
        end
    end
end

"""
    parameters_to_namedtuple(pars_dict)

Converts a dictionary of parameters to a NamedTuple for type stability.

# Arguments
- `pars_dict`: Dictionary mapping parameter names (String) to Parameter structs

# Returns
- NamedTuple with Symbol keys and Parameter values
"""
function parameters_to_namedtuple(pars_dict)
    if isempty(pars_dict)
        return NamedTuple()
    end
    
    # Sort by name for consistent ordering
    sorted_names = sort(collect(keys(pars_dict)))
    symbols = [Symbol(name) for name in sorted_names]
    values = [pars_dict[name] for name in sorted_names]
    
    return NamedTuple{Tuple(symbols)}(values)
end

"""
    extract_matrices(data)

Extracts covariance and correlation matrices from RooFit JSON data.

# Arguments
- `data`: Full RooFit JSON data dictionary

# Returns
- Tuple of (covariance, correlation) matrices (both can be nothing)
"""
function extract_matrices(data)
    covariance = nothing
    correlation = nothing
    
    # Extract covariance matrix (_VM)
    if haskey(data, "_VM")
        vm = data["_VM"]
        if haskey(vm, "_blob") && haskey(vm, "fNrows")
            nrows = get(vm, "fNrows", 0)
            if nrows > 0
                blob = vm["_blob"]
                covariance = reconstruct_matrix(blob, nrows)
            end
        end
    end
    
    # Extract correlation matrix (_CM)
    if haskey(data, "_CM")
        cm = data["_CM"]
        if haskey(cm, "_blob") && haskey(cm, "fNrows")
            nrows = get(cm, "fNrows", 0)
            if nrows > 0
                blob = cm["_blob"]
                correlation = reconstruct_matrix(blob, nrows)
            end
        end
    end
    
    return covariance, correlation
end

"""
    extract_metadata(data)

Extracts fit metadata from RooFit JSON data.

# Arguments
- `data`: Full RooFit JSON data dictionary

# Returns
- NamedTuple with metadata fields
"""
function extract_metadata(data)
    status = get(data, "_status", 0)
    cov_quality = get(data, "_covQual", 0)
    min_nll = get(data, "_minNLL", 0.0)
    edm = get(data, "_edm", 0.0)
    num_bad_nll = get(data, "_numBadNLL", 0)
    
    return (; status, cov_quality, min_nll, edm, num_bad_nll)
end

