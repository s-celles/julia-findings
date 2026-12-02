# 101: `circshift` cannot shift several structured matrices

- Kind: issue for `JuliaLang/LinearAlgebra.jl`
- Status: not posted

# Body

`circshift` may try to store the shifted entries in a destination with the original structure, even when the result does not have that structure:

```julia-repl
julia> using LinearAlgebra

julia> A = Diagonal([1, 2, 3]);

julia> circshift(Matrix(A), (1, 0))
3×3 Matrix{Int64}:
 0  0  3
 1  0  0
 0  2  0

julia> circshift(A, (1, 0))
ERROR: ArgumentError: cannot set off-diagonal entry (1, 3) to a nonzero value (3)
```

An ordinary row shift of a diagonal matrix is generally not diagonal. Upper-triangular, bidiagonal, symmetric and other structured wrappers also have inputs that fail. This is separate from finding 100's `rot180` path, although both choose a destination with `similar(A)`.

Mechanism: `circshift(a::AbstractArray, shiftamt::DimsInteger)` in `base/abstractarraymath.jl` calls `circshift!(similar(a), a, shiftamt)`. For a `Diagonal`, `similar(a)` is still diagonal; `circshift!` then attempts to write a nonzero off the diagonal. The desired concrete result type is a design choice for maintainers.

Reproduced on Julia 1.13.4 and on Julia 1.15.0-DEV.1120 with LinearAlgebra master at `ae5f7dd2ae86faa7c6a4d704d1a5e054e84d9585`, x86_64 Linux. The standalone `circshift_structured_matrix_destination.jl` asserts the behavior and prints `REPRODUCED`.

Deduplication searches on 2026-12-02: `circshift` and `circular shift` in JuliaLang/LinearAlgebra.jl and this catalogue; `circshift structured` and `circular shift structured` in JuliaLang/julia. No direct report was found in those searches.

Assisted-by: AI
