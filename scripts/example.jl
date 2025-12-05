"""
Example script demonstrating how to use RooFitParser to read and analyze RooFit fit results.

Run with:
    julia --project=.. scripts/example.jl
"""

using RooFitParser
using Printf

# Load fit result (loading happens in constructor)
data_path = joinpath(@__DIR__, "..", "data", "test-1.json")
result = RooFitResult(data_path)

println("="^80)
println("RooFit Parser Example")
println("="^80)

# Display basic fit information
println("\n📊 Fit Summary:")
println("-"^80)
println("  Status: ", result.status)
println("  Covariance Quality: ", result.cov_quality)
println("  Minimum NLL: ", result.min_nll)
println("  EDM: ", result.edm)
println("  Bad NLL Points: ", result.num_bad_nll)
println("  Total Parameters: ", length(result.parameter_names))

# Display parameter information
println("\n📈 Final Parameters:")
println("-"^80)
for (name, par) in pairs(result.final_parameters)
    println("  $(rpad(String(name), 30)) = $(@sprintf("%12.6e", par.value)) ± $(@sprintf("%12.6e", par.error))")
end

# Display constant parameters
println("\n🔒 Constant Parameters:")
println("-"^80)
for (name, par) in pairs(result.const_parameters)
    println("  $(rpad(String(name), 30)) = $(@sprintf("%12.6e", par.value))")
end

# Demonstrate type-stable access
println("\n🎯 Type-Stable Access Examples:")
println("-"^80)
# Direct NamedTuple access (most type-stable)
m0_value = result.final_parameters.m0_PsiPBW.value
m0_error = result.final_parameters.m0_PsiPBW.error
println("  Direct access: m0_PsiPBW = $m0_value ± $m0_error")

# Using Symbol (type-stable)
gamma_par = get_parameter(result, :gamma_PsiPBW)
println("  Symbol access: gamma_PsiPBW = $(gamma_par.value) ± $(gamma_par.error)")

# Using String (convenience)
fraction_value = get_value(result, "fraction_PP_Run2")
fraction_error = get_error(result, "fraction_PP_Run2")
println("  String access: fraction_PP_Run2 = $fraction_value ± $fraction_error")

# Matrix information
println("\n📐 Matrix Information:")
println("-"^80)
if result.covariance !== nothing
    println("  Covariance matrix: $(size(result.covariance))")
    println("  Cov[1,1] (variance of first param) = ", result.covariance[1, 1])
end

if result.correlation !== nothing
    println("  Correlation matrix: $(size(result.correlation))")
    # Get correlation between two parameters
    corr = get_correlation(result, :gamma_PsiPBW, :m0_PsiPBW)
    println("  Corr(gamma_PsiPBW, m0_PsiPBW) = ", corr)

    # Show some correlations
    println("\n  Sample correlations:")
    if length(result.parameter_names) >= 2
        for i in 1:min(3, length(result.parameter_names))
            for j in (i+1):min(4, length(result.parameter_names))
                name1 = result.parameter_names[i]
                name2 = result.parameter_names[j]
                corr_val = result.correlation[i, j]
                println("    Corr($name1, $name2) = $(@sprintf("%.4f", corr_val))")
            end
        end
    end
end

# Parameter indexing
println("\n🔢 Parameter Indexing:")
println("-"^80)
println("  Ordered parameter names (for matrix indexing):")
for (idx, name) in enumerate(result.parameter_names)
    println("    [$idx] $name")
end

# Demonstrate error extraction
println("\n⚠️  Error Extraction:")
println("-"^80)
println("  Parameter errors are extracted from:")
println("    1. _blob[1] field (if available)")
println("    2. sqrt(covariance[i,i]) (fallback)")
for (name, par) in pairs(result.final_parameters)
    if par.error > 0
        println("    $name: error = $(par.error)")
        break  # Just show one example
    end
end

println("\n" * "="^80)
println("✓ Example completed successfully!")
println("="^80)

