using SparseArrays

A = sparse(ComplexF64[1 0])
sparse_result = diff(A; dims=2)[1]
dense_result = diff(Matrix(A); dims=2)[1]

@assert sparse_result == dense_result == -1
@assert signbit(imag(sparse_result))
@assert !signbit(imag(dense_result))
@assert !isequal(sparse_result, dense_result)
@assert sqrt(sparse_result) == -im
@assert sqrt(dense_result) == im

println("REPRODUCED on Julia ", VERSION, ", SparseArrays ", pkgversion(SparseArrays))
