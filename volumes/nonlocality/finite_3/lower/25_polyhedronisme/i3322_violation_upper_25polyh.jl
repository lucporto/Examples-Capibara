using Serialization
using Capibara
using Ket

i3322 = tensor_probability(game_inn22(), (2, 2, 3, 3))

volumes_dir = joinpath(@__DIR__, "..", "..", "..", "..")
ρ = deserialize(joinpath(volumes_dir, "random_states.dat"))
is_ent = deserialize(joinpath(volumes_dir, "entanglement", "is_ent.dat"))

all_proj_lower_visibility = deserialize(joinpath(volumes_dir, "nonlocality/all_proj/positive_maps/lower_posmaps.dat"))
steering3_lower_visibility = deserialize(joinpath(volumes_dir, "steering/finite_3/61_polyhedronisme/lower_finite3_polyh61.dat"))
lower_visibility = [max(all_proj_lower_visibility[i], steering3_lower_visibility[i]) for i ∈ eachindex(ρ)]
i3322_violation_upper = ones(length(ρ))

M_fixed = measurements_polyhedronisme(25)
tol = 1e-6
for i ∈ eachindex(ρ)
    if is_ent[i] && lower_visibility[i] ≤ 1 + tol
        println("Computing upper bound on the I3322 score of state $i...")
        score = inequality_score_outer(ρ[i], i3322, M_fixed)
        i3322_violation_upper[i] = max(1.0, score)
        println("State $i has I3322 score ≤ $(i3322_violation_upper[i])\n")
    end
end
serialize(joinpath(@__DIR__, "i3322_violation_upper_25polyh.dat"), i3322_violation_upper)
