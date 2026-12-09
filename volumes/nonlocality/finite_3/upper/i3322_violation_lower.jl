using Serialization
using Capibara
using Ket

i3322 = tensor_probability(game_inn22(), (2, 2, 3, 3))

volumes_dir = joinpath(@__DIR__, "..", "..", "..")
ρ = deserialize(joinpath(volumes_dir, "random_states.dat"))
is_ent = deserialize(joinpath(volumes_dir, "entanglement", "is_ent.dat"))

all_proj_lower_visibility = deserialize(joinpath(volumes_dir, "nonlocality/all_proj/positive_maps/lower_posmaps.dat"))
i3322_violation_lower = ones(length(ρ))

tol = 1e-6
for i ∈ eachindex(ρ, is_ent, all_proj_lower_visibility)
    if is_ent[i] && all_proj_lower_visibility[i] ≤ 1 + tol
        println("Computing lower bound on theI3322 score of state $i...")
        score = inequality_score_seesaw(ρ[i], i3322; n_trials = 100)
        i3322_violation_lower[i] = max(i3322_violation_lower[i], score)
        println("State $i has I3322 score ≥ $(i3322_violation_lower[i])\n")
    end
end
serialize(joinpath(@__DIR__, "i3322_violation_lower.dat"), i3322_violation_lower)
