# 100: `rot180` cannot rotate several structured matrices

- Kind: issue for `JuliaLang/LinearAlgebra.jl`
- Status: not posted

# Body

`rot180` throws when the destination returned by `similar(A)` cannot store the rotated entries:

```julia-repl
julia> using LinearAlgebra

julia> A = UpperTriangular([1 2; 0 3]);

julia> rot180(Matrix(A))
2×2 Matrix{Int64}:
 3  0
 2  1

julia> rot180(A)
ERROR: ArgumentError: cannot set index (2, 1) in the lower triangular part of an UpperTriangular matrix to a nonzero value (2)
```

The same input also makes `rotl90(A, 2)` and `rotr90(A, 2)` throw. `Bidiagonal([1, 3], [2], :U)` and `Symmetric([1 2; 2 3])` expose the same failure, while rotating their dense matrices succeeds. A 180-degree rotation of an upper triangular matrix is lower triangular; a destination constrained to the original upper-triangular structure is not generally suitable.

Mechanism: `Base.rot180(A::AbstractMatrix)` in `base/arraymath.jl` allocates `similar(A)` and writes rotated values to it. `similar` preserves the structure for these types, and the write attempts to put an off-structure value into that result. The two-turn forms dispatch to `rot180`. A valid implementation could select a representable destination, but the result type is a design choice for maintainers.

Reproduced on Julia 1.13.4 and on Julia 1.15.0-DEV.1120 with LinearAlgebra master at `ae5f7dd2ae86faa7c6a4d704d1a5e054e84d9585`, x86_64 Linux. The standalone `rot180_structured_matrix_destination.jl` asserts the behavior and prints `REPRODUCED`.

Deduplication searches on 2026-12-02: `rot180`, `rotl90`, `rotr90`, `rot`, and `reverse triangular` in JuliaLang/LinearAlgebra.jl; `rot180 structured` and `rot180 triangular` in JuliaLang/julia; `rot180`, `rotl90`, and `rotr90` in this catalogue. JuliaLang/LinearAlgebra.jl#167 discussed an older missing generic rotation method, whereas this case reaches the existing generic method and fails because its chosen destination cannot represent the result.

Assisted-by: AI
