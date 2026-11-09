using Serialization
using CAPIBARA
using Ket
using MosekTools

ρ = deserialize("examples/2_1k_random_states/1k_random_states.dat")
is_ent = deserialize("examples/2_1k_random_states/entanglement/is_ent.dat")
lower_visibility = ones(length(ρ))
Ma = measurements_icosahedron()
Mb = measurements_polyhedronisme(406)
for i ∈ eachindex(ρ)
    if is_ent[i]
        println("Computing lower bound of state $i...")
        lower1 = visibility_nonlocality_lp(ρ[i], Ma, Mb; time_limit = 120,solver = Mosek.Optimizer)
        lower2 = visibility_nonlocality_lp(ρ[i], Mb, Ma; time_limit = 120, solver = Mosek.Optimizer)
        lower_visibility[i] = max(lower1, lower2)
        println("State $i has visibility ≥ $(lower_visibility[i])\n")
    end
end
serialize("examples/2_1k_random_states/nonlocality/lhv_lower_lp_ico_406polyh.dat", lower_visibility)
