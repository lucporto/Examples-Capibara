using Serialization
using Capibara
using Ket

i3322 = tensor_probability(game_inn22(), (2, 2, 3, 3))

volumes_dir = joinpath(@__DIR__, "..", "..", "..", "..")
ρ = deserialize(joinpath(volumes_dir, "random_states.dat"))

i3322_violation_upper = deserialize(joinpath(@__DIR__, "..", "46_polyhedronisme", "i3322_violation_upper_46polyh.dat"))

M_fixed = measurements_polyhedronisme(61)
tol = 1e-6
for i ∈ eachindex(ρ)
    if 1 + tol < i3322_violation_upper[i]
        println("Computing upper bound on the I3322 score of state $i...")
        score = inequality_score_outer(ρ[i], i3322, M_fixed)
        i3322_violation_upper[i] = min(i3322_violation_upper[i], max(1.0, score))
        println("State $i has I3322 score ≤ $(i3322_violation_upper[i])\n")
    end
end
serialize(joinpath(@__DIR__, "i3322_violation_upper_61polyh.dat"), i3322_violation_upper)
