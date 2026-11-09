using Serialization
using CAPIBARA
using Ket
using MosekTools

ρ = deserialize("random_states.dat")
is_ent = deserialize("entanglement/is_ent.dat")
upper_visibility = ones(length(ρ))
pol = polytope_spherical_covering(92)
for i ∈ eachindex(ρ)
    if is_ent[i]
        println("Computing upper bound of state $i...")
        upper_visibility[i] = visibility_steering_cr(ρ[i], pol; upper=true, solver = Mosek.Optimizer)
        println("State $i has steering visibility ≤ $(upper_visibility[i])\n")
    end
end
serialize("steering/data/upper_cr_pol92sc.dat", upper_visibility)
