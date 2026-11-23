using Serialization
using Capibara
using Ket
using MosekTools
using LinearAlgebra

volumes_dir = joinpath(@__DIR__, "..", "..", "..")
ρ = deserialize(joinpath(volumes_dir, "random_states.dat"))
is_ent = deserialize(joinpath(volumes_dir, "entanglement", "is_ent.dat"))

lower_visibility = deserialize(joinpath(@__DIR__, "..", "181_polyhedronisme", "lower_finite2_polyh181.dat"))
upper_visibility = deserialize(joinpath(@__DIR__, "..", "181_polyhedronisme", "upper_finite2_polyh181.dat"))

M = measurements_polyhedronisme(321)
s = shrinking_factor(M)
tol = 1e-6
for i ∈ eachindex(ρ)
    if is_ent[i] && (lower_visibility[i] ≤ 1 + tol) && (upper_visibility[i] ≥ 1 - tol)
        println("Refining bounds for state $i...")
        new_lower = visibility_steering_finite(ρ[i], 2, M;
            noise = kron(I(2) / 2, partial_trace(ρ[i], 1, [2, 2])),
            solver = Mosek.Optimizer)
        # Rescale this grid's lower bound before combining results from different grids.
        new_upper = new_lower / s
        lower_visibility[i] = max(lower_visibility[i], new_lower)
        upper_visibility[i] = min(upper_visibility[i], new_upper)
        println("State $i has steering visibility ∈ [$(lower_visibility[i]), $(upper_visibility[i])]\n")
    end
end
serialize(joinpath(@__DIR__, "lower_finite2_polyh321.dat"), lower_visibility)
serialize(joinpath(@__DIR__, "upper_finite2_polyh321.dat"), upper_visibility)
