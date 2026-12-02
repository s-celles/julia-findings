using LinearAlgebra

A = UpperTriangular([1 2; 0 3])
@assert rot180(Matrix(A)) == [3 0; 2 1]
for f in (rot180, A -> rotl90(A, 2), A -> rotr90(A, 2))
    err = try
        f(A)
        nothing
    catch e
        e
    end
    @assert err isa ArgumentError
end
println("REPRODUCED on Julia ", VERSION, ", LinearAlgebra ", pkgversion(LinearAlgebra))
