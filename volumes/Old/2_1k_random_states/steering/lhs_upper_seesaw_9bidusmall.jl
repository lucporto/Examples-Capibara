using Serialization
using CAPIBARA
using Ket
using MosekTools

ρ = deserialize("examples/2_1k_random_states/1k_random_states.dat")
is_ent = deserialize("examples/2_1k_random_states/entanglement/is_ent.dat")
upper_visibility = ones(length(ρ))
M = measurements_bidu_small()
for i ∈ eachindex(ρ)
    if is_ent[i]
        println("Computing upper bound of state $i...")
        upper_visibility[i] = visibility_steering_seesaw(ρ[i], M; solver = Mosek.Optimizer)
        println("State $i has steering visibility ≤ $(upper_visibility[i])\n")
    end
end
serialize("examples/2_1k_random_states/steering/lhs_upper_seesaw_9bidusmall.dat", upper_visibility)