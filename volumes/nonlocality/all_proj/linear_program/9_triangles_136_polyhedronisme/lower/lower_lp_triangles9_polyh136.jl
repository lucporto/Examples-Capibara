using Serialization
using Capibara
using MosekTools
using Ket: partial_trace
using LinearAlgebra

volumes_dir = joinpath(@__DIR__, "..", "..", "..", "..", "..")
ρ = deserialize(joinpath(volumes_dir, "random_states.dat"))
is_ent = deserialize(joinpath(volumes_dir, "entanglement", "is_ent.dat"))

previous = joinpath(@__DIR__, "..", "..", "8_antiprism_136_polyhedronisme")
lower_visibility = deserialize(joinpath(previous, "lower", "lower_lp_antiprism8_polyh136.dat"))
upper_visibility = deserialize(joinpath(previous, "upper", "upper_lp_antiprism8_polyh136.dat"))

M_small = measurements_equilateral_triangles(ComplexF64)
M_large = measurements_polyhedronisme(136)
tol = 1e-6
for i ∈ eachindex(ρ)
    if is_ent[i] && lower_visibility[i] ≤ 1 + tol && upper_visibility[i] ≥ 1 - tol
        println("Improving lower bound for state $i...")
        noise = kron(I(2) / 2, partial_trace(ρ[i], 1, [2, 2]))
        new_lower1 = visibility_nonlocality_lp(ρ[i], M_small, M_large; noise, time_limit = 120, solver = Mosek.Optimizer)
        new_lower2 = visibility_nonlocality_lp(ρ[i], M_large, M_small; noise, time_limit = 120, solver = Mosek.Optimizer)
        new_lower = max(new_lower1, new_lower2)
        if new_lower > lower_visibility[i]
            lower_visibility[i] = new_lower
        end
        println("State $i has LHV visibility ≥ $(lower_visibility[i])\n")
    end
end
serialize(joinpath(@__DIR__, "lower_lp_triangles9_polyh136.dat"), lower_visibility)
