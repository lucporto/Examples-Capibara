using Serialization
using Capibara
using Ket
using MosekTools
using LinearAlgebra

volumes_dir = joinpath(@__DIR__, "..", "..", "..", "..")
ρ = deserialize(joinpath(volumes_dir, "random_states.dat"))
is_ent = deserialize(joinpath(volumes_dir, "entanglement", "is_ent.dat"))

all_proj_lower_visibility = deserialize(joinpath(volumes_dir, "nonlocality/all_proj/positive_maps/lower_posmaps.dat"))
steering4_lower_visibility = deserialize(joinpath(volumes_dir, "steering/finite_4/31_polyhedronisme/lower_finite4_polyh31.dat"))
lower_visibility = [max(all_proj_lower_visibility[i], steering4_lower_visibility[i]) for i ∈ eachindex(ρ)]

M_small = measurements_polyhedronisme(16)
M_large = measurements_polyhedronisme(31)
tol = 1e-6
for i ∈ eachindex(ρ)
    if is_ent[i] && lower_visibility[i] ≤ 1 + tol
        println("Computing lower bound for state $i...")
        new_lower = visibility_nonlocality_finite(ρ[i], 4, M_small, M_large; noise=kron(I(2) / 2, partial_trace(ρ[i], 1, [2, 2])), solver=Mosek.Optimizer)
        lower_visibility[i] = max(lower_visibility[i], new_lower)
        println("State $i has visibility ≥ $(lower_visibility[i])\n")
    end
end
serialize(joinpath(@__DIR__, "lower_finite_4_16polyh_31polyh.dat"), lower_visibility)
