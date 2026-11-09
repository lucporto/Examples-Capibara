using Serialization
using CAPIBARA
using Ket
using MosekTools

ρ = deserialize("examples/2_1k_random_states/1k_random_states.dat")
is_ent = deserialize("examples/2_1k_random_states/entanglement/is_ent.dat")
lower_visibility = ones(length(ρ))
pol = polytope_spherical_covering(92)
for i ∈ eachindex(ρ)
    if is_ent[i]
        println("Computing lower bound of state $i...")
        lower_visibility[i] = visibility_steering_cr(ρ[i], pol; solver = Mosek.Optimizer)
        println("State $i has steering visibility ≥ $(lower_visibility[i])\n")
    end
end
serialize("examples/2_1k_random_states/steering/lhs_lower_cr_pol92sc.dat", lower_visibility)