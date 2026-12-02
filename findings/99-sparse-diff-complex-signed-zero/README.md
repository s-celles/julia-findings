# 99: Sparse `diff` can change the sign of a complex zero component

- Kind: comment for `JuliaSparse/SparseArrays.jl`
- Status: posted as a [comment on JuliaSparse/SparseArrays.jl#905](https://github.com/JuliaSparse/SparseArrays.jl/issues/905#issuecomment-7360055739) (2026-12-02); the intended signed-zero policy remains under discussion.

# Body

For a complex sparse matrix, `diff` can produce a nonzero result whose imaginary component has a different zero sign from the corresponding dense computation:

```julia-repl
julia> using SparseArrays

julia> A = sparse(ComplexF64[1 0]);

julia> s = diff(A; dims=2)[1]; d = diff(Matrix(A); dims=2)[1];

julia> s, d, isequal(s, d)
(-1.0 - 0.0im, -1.0 + 0.0im, false)

julia> sqrt(s), sqrt(d)
(0.0 - 1.0im, 0.0 + 1.0im)
```

Both input representations contain the same values, including the implicit `0.0 + 0.0im`. The differing sign is in the imaginary component of a **stored nonzero result**, not in a dropped zero entry. The square roots differ because the two results lie on opposite sides of the complex square-root branch cut. Whether sparse operations are expected to preserve this distinction is a policy question for maintainers; JuliaSparse/SparseArrays.jl#905 discusses related signed-zero handling.

In `src/linalg.jl`, `sparse_diff2` uses unary `-nzvalB[ptrB]` when a stored entry in the earlier column has no corresponding stored entry in the next column. Dense `diff` computes `zero(ComplexF64) - nzvalB[ptrB]`; complex unary negation and subtraction give different signs for a zero component. `_sparse_diff1_column!` uses the same negation for the row-difference path.

Reproduced on Julia 1.13.4 (SparseArrays 1.13.0) and Julia 1.15.0-DEV.1120 with SparseArrays main at `9e2c73280e8489ef5551db872baf0b1a6a34834a`. Both run on x86_64 Linux. The standalone `sparse_diff_complex_signed_zero.jl` asserts the behavior and prints `REPRODUCED`.

Deduplication searches on 2026-12-02: `diff`, `diff zero`, `diff negation`, `diff complex`, `diff signed`, `sparse difference sign`, `signed zero`, `signed zeros`, and `negative zero` in JuliaSparse/SparseArrays.jl issues and pull requests; `diff sparse` in JuliaLang/julia; `signed zero`, `diff complex`, and `complex diff` in this catalogue. Related: JuliaSparse/SparseArrays.jl#905 discusses signed zeros generally; JuliaSparse/SparseArrays.jl#1175 concerned `Bool` result promotion; JuliaLang/julia#5853 concerned older sparse `diff` shape and storage errors.

Assisted-by: AI
