using Serialization
using Capibara
using Ket: bound_local

volumes_dir = joinpath(@__DIR__, "..", "..", "..")
ρ = deserialize(joinpath(volumes_dir, "random_states.dat"))
is_ent = deserialize(joinpath(volumes_dir, "entanglement", "is_ent.dat"))

all_proj_lower_visibility = deserialize(joinpath(volumes_dir, "nonlocality/all_proj/positive_maps/lower_posmaps.dat"))

facets = deserialize(joinpath(@__DIR__, "..", "facets_4422.dat"))
local_bounds = [bound_local(ineq) for ineq ∈ facets]
which_facet_is_violated = zeros(Int, length(ρ))
tol = 1e-6
for i ∈ eachindex(ρ, is_ent, all_proj_lower_visibility)
    if is_ent[i] && all_proj_lower_visibility[i] ≤ 1 + tol
        println("Looking for a violation of a facet of the 4422 scenario for state $i...")
        for j ∈ eachindex(facets)
            score = inequality_score_seesaw(ρ[i], facets[j])
            if score > local_bounds[j] + tol
                which_facet_is_violated[i] = j
                println("State $i violates facet $j\n")
                break
            end
        end
        if which_facet_is_violated[i] == 0
            println("Could not find a violation of any facet of the 4422 scenario for state $i\n")
        end
    end
end
serialize(joinpath(@__DIR__, "which_4422facet_is_violated.dat"), which_facet_is_violated)
