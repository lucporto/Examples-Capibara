using Serialization
using Capibara
using Ket
using MosekTools
using LinearAlgebra

volumes_dir = joinpath(@__DIR__, "..", "..", "..", "..", "..")
ρ = deserialize(joinpath(volumes_dir, "random_states.dat"))
is_ent = deserialize(joinpath(volumes_dir, "entanglement", "is_ent.dat"))
upper_visibility = ones(length(ρ))
M = measurements_polyhedronisme(136)
pol = polytope_spherical_covering(272)
for i ∈ eachindex(ρ)
    if is_ent[i]
        println("Computing upper bound of state $i...")
        ρ_BA = permute_systems(ρ[i], [2, 1], [2, 2])
        upper_visibility[i] = visibility_steering_lp(ρ_BA, M, pol; noise = kron(I(2) / 2, partial_trace(ρ_BA, 1, [2, 2])), upper=true, time_limit= 20, solver = Mosek.Optimizer)
        println("State $i has steering visibility ≤ $(upper_visibility[i])\n")
    end
end
serialize(joinpath(@__DIR__, "upper_lp_polyh136_pol272sc.dat"), upper_visibility)
