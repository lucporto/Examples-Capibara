using Serialization
using Capibara
using MosekTools
using Ket
using LinearAlgebra

volumes_dir = joinpath(@__DIR__, "..", "..", "..")
ρ = deserialize(joinpath(volumes_dir, "random_states.dat"))
is_ent = deserialize(joinpath(volumes_dir, "entanglement", "is_ent.dat"))

lower_visibility = deserialize(joinpath(@__DIR__, "../linear_program/10_trihexagon_136_polyhedronisme/lower/lower_lp_trihexagon10_polyh136.dat"))
upper_visibility = deserialize(joinpath(@__DIR__, "../linear_program/9_triangles_136_polyhedronisme/upper/upper_lp_triangles9_polyh136.dat"))

lhv_states = states_lhv()
tol = 1e-6
for i ∈ eachindex(ρ)
    if is_ent[i] && lower_visibility[i] ≤ 1 + tol && upper_visibility[i] ≥ 1 - tol
        println("Improving lower bound for state $i...")
        noise_state = kron(I(2) / 2, partial_trace(ρ[i], 1, [2, 2]))
        extra_lhv_state = lower_visibility[i] * ρ[i] + (1 - lower_visibility[i]) * noise_state
        new_lower = visibility_nonlocality_posmap(ρ[i], vcat(lhv_states, [extra_lhv_state]); noise = noise_state, solver=Mosek.Optimizer)
        lower_visibility[i] = max(lower_visibility[i], new_lower)
        println("State $i has LHV visibility ≥ $(lower_visibility[i])\n")
    end
end
serialize(joinpath(@__DIR__, "lower_posmaps_after_10.dat"), lower_visibility)
