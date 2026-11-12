using Serialization
using Capibara
using Ket
using MosekTools

volumes_dir = joinpath(@__DIR__, "..", "..", "..", "..", "..")
ρ = deserialize(joinpath(volumes_dir, "random_states.dat"))
is_ent = deserialize(joinpath(volumes_dir, "entanglement/is_ent.dat"))
lower_visibility = ones(length(ρ))
pol = polytope_spherical_covering(92)
for i ∈ eachindex(ρ)
    if is_ent[i]
        println("Computing lower bound of state $i...")
        lower_visibility[i] = visibility_steering_radius(ρ[i], pol; solver = Mosek.Optimizer)
        println("State $i has steering visibility ≥ $(lower_visibility[i])\n")
    end
end
serialize(joinpath(@__DIR__, "lower_cr_pol92sc.dat"), lower_visibility)
