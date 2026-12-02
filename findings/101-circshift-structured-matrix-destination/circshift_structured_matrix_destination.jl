using LinearAlgebra

A = Diagonal([1, 2, 3])
@assert circshift(Matrix(A), (1, 0)) == [0 0 3; 1 0 0; 0 2 0]
err = try
    circshift(A, (1, 0))
    nothing
catch e
    e
end
@assert err isa ArgumentError
println("REPRODUCED on Julia ", VERSION, ", LinearAlgebra ", pkgversion(LinearAlgebra))
