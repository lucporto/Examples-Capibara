using Serialization
using Capibara
using Ket
using MosekTools

volumes_dir = joinpath(@__DIR__, "..", "..", "..", "..", "..")
ρ = deserialize(joinpath(volumes_dir, "random_states.dat"))
is_ent = deserialize(joinpath(volumes_dir, "entanglement/is_ent.dat"))
upper_visibility = ones(length(ρ))
pol = polytope_spherical_covering(92)
for i ∈ eachindex(ρ)
    if is_ent[i]
        println("Computing upper bound of state $i...")
        ρ_BA = permute_systems(ρ[i], [2, 1], [2, 2])
        upper_visibility[i] = visibility_steering_radius(ρ_BA, pol; upper=true, solver = Mosek.Optimizer)
        println("State $i has steering visibility ≤ $(upper_visibility[i])\n")
    end
end
serialize(joinpath(@__DIR__, "upper_cr_pol92sc.dat"), upper_visibility)
