"""
    reconstruct_matrix(blob, nrows)

Reconstructs a full symmetric matrix from the compact upper-triangular blob format
used by RooFit.

The blob stores the upper triangular part row by row:
- Row i contains elements from column i to n (n-i+1 elements)

# Arguments
- `blob`: Array of arrays containing the upper triangular matrix data
- `nrows`: Number of rows/columns in the full matrix

# Returns
- `Matrix{Float64}`: Full symmetric matrix
"""
function reconstruct_matrix(blob, nrows)
    matrix = zeros(Float64, nrows, nrows)
    for i in 1:nrows
        row_data = blob[i]
        for (idx, val) in enumerate(row_data)
            j = i + idx - 1  # Column index
            if j <= nrows
                matrix[i, j] = val
                matrix[j, i] = val  # Symmetric
            end
        end
    end
    return matrix
end

