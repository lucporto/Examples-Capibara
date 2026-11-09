using Serialization
using CAPIBARA
using MosekTools

ρ = deserialize("examples/2_1k_random_states/1k_random_states.dat")
is_ent = deserialize("examples/2_1k_random_states/entanglement/is_ent.dat")
upper_visibility = ones(length(ρ))
Ma = measurements_icosahedron()
Mb = measurements_polyhedronisme(406)
for i ∈ eachindex(ρ)
    if is_ent[i]
        println("Computing upper bound of state $i...")
        upper1 = visibility_nonlocality_lp(ρ[i], Ma, Mb; upper=true, time_limit = 120,solver = Mosek.Optimizer)
        upper2 = visibility_nonlocality_lp(ρ[i], Mb, Ma; upper=true, time_limit = 120, solver = Mosek.Optimizer)
        upper_visibility[i] = min(upper1, upper2)
        println("State $i has visibility ≤ $(upper_visibility[i])\n")
    end
end
serialize("examples/2_1k_random_states/nonlocality/lhv_upper_lp_ico_406polyh.dat", upper_visibility)