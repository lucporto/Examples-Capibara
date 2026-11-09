using Serialization
using CAPIBARA
using Ket
using MosekTools

ρ = deserialize("random_states.dat")
is_ent = deserialize("entanglement/is_ent.dat")
lower_visibility = ones(length(ρ))
pol = polytope_spherical_covering(92)
for i ∈ eachindex(ρ)
    if is_ent[i]
        println("Computing lower bound of state $i...")
        lower_visibility[i] = visibility_steering_cr(ρ[i], pol; solver = Mosek.Optimizer)
        println("State $i has steering visibility ≥ $(lower_visibility[i])\n")
    end
end
serialize("steering/data/lower_cr_pol92sc.dat", lower_visibility)
