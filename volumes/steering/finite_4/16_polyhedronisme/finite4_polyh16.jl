using Serialization
using Capibara
using Ket
using MosekTools
using LinearAlgebra

volumes_dir = joinpath(@__DIR__, "..", "..", "..")
ρ = deserialize(joinpath(volumes_dir, "random_states.dat"))
is_ent = deserialize(joinpath(volumes_dir, "entanglement", "is_ent.dat"))

lower_visibility = ones(length(ρ))
upper_visibility = ones(length(ρ))

M = measurements_polyhedronisme(16)
s = shrinking_factor(M)
for i ∈ eachindex(ρ)
    if is_ent[i]
        println("Computing bounds for state $i...")
        lower_visibility[i] = visibility_steering_finite(ρ[i], 4, M;
            noise = kron(I(2) / 2, partial_trace(ρ[i], 1, [2, 2])),
            solver = Mosek.Optimizer)
        upper_visibility[i] = lower_visibility[i] / s
        println("State $i has steering visibility ∈ [$(lower_visibility[i]), $(upper_visibility[i])]\n")
    end
end
serialize(joinpath(@__DIR__, "lower_finite4_polyh16.dat"), lower_visibility)
serialize(joinpath(@__DIR__, "upper_finite4_polyh16.dat"), upper_visibility)
