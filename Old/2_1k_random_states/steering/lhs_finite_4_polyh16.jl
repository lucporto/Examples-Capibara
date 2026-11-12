using Serialization
using CAPIBARA
using Ket
using MosekTools

ρ = deserialize("examples/2_1k_random_states/1k_random_states.dat")
is_ent = deserialize("examples/2_1k_random_states/entanglement/is_ent.dat")
lower_visibility = ones(length(ρ))
upper_visibility = ones(length(ρ))
M = measurements_polyhedronisme(16)
s = shrinking_factor(M)
for i ∈ eachindex(ρ)
    if is_ent[i]
        println("Computing visibility for $i state...")
        upper_visibility[i] = visibility_steering_finite(ρ[i], 4, M; upper=true, solver = Mosek.Optimizer)
        lower_visibility[i] = s * upper_visibility[i]
        println("State $i has visibility ∈ [$(lower_visibility[i]), $(upper_visibility[i])]\n")
    end
end
serialize("examples/2_1k_random_states/steering/lhs_finite_4_lower.dat", lower_visibility)
serialize("examples/2_1k_random_states/steering/lhs_finite_4_upper.dat", upper_visibility)