using Serialization
using Capibara
using MosekTools
using Ket: partial_trace
using LinearAlgebra: I

volumes_dir = joinpath(@__DIR__, "..", "..", "..", "..", "..")
ρ = deserialize(joinpath(volumes_dir, "random_states.dat"))
is_ent = deserialize(joinpath(volumes_dir, "entanglement", "is_ent.dat"))


previous = joinpath(@__DIR__, "..", "..", "8_antiprism_136_polyhedronisme")
lower_visibility = deserialize(joinpath(@__DIR__, "..", "lower", "lower_lp_triangles9_polyh136.dat"))
upper_visibility = deserialize(joinpath(previous, "upper", "upper_lp_antiprism8_polyh136.dat"))

M_small = measurements_equilateral_triangles(ComplexF64)
M_large = measurements_polyhedronisme(136)
tol = 1e-6
for i ∈ eachindex(ρ, is_ent, lower_visibility, upper_visibility)
    if is_ent[i] && lower_visibility[i] ≤ 1 + tol && upper_visibility[i] ≥ 1 - tol
        println("Improving upper bound for state $i...")
        noise = kron(I(2) / 2, partial_trace(ρ[i], 1, [2, 2]))
        new_upper1 = visibility_nonlocality_lp(ρ[i], M_small, M_large; noise, upper = true, time_limit = 120, solver = Mosek.Optimizer)
        new_upper2 = visibility_nonlocality_lp(ρ[i], M_large, M_small; noise, upper = true, time_limit = 120, solver = Mosek.Optimizer)
        new_upper = min(new_upper1, new_upper2)
        if new_upper < upper_visibility[i]
            upper_visibility[i] = new_upper
        end
        println("State $i has LHV visibility ≤ $(upper_visibility[i])\n")
    end
end
serialize(joinpath(@__DIR__, "upper_lp_triangles9_polyh136.dat"), upper_visibility)
