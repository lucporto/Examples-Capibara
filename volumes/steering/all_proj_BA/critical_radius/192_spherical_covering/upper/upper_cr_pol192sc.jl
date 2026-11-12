using Serialization
using Capibara
using Ket
using MosekTools

volumes_dir = joinpath(@__DIR__, "..", "..", "..", "..", "..")
ρ = deserialize(joinpath(volumes_dir, "random_states.dat"))
is_ent = deserialize(joinpath(volumes_dir, "entanglement/is_ent.dat"))

lower_visibility = deserialize(joinpath(@__DIR__, "..", "lower", "lower_cr_pol192sc.dat"))
upper_visibility = deserialize(joinpath(@__DIR__, "..", "..", "162_spherical_covering", "upper", "upper_cr_pol162sc.dat"))

pol = polytope_spherical_covering(192)
tol = 1e-6
for i ∈ eachindex(ρ)
    if is_ent[i] && (lower_visibility[i] ≤ 1 + tol) && (upper_visibility[i] ≥ 1 - tol)
        println("Improving upper bound of state $i...")
        ρ_BA = permute_systems(ρ[i], [2, 1], [2, 2])
        new_upper = visibility_steering_radius(ρ_BA, pol; upper = true, solver = Mosek.Optimizer)
        if new_upper < upper_visibility[i]
            upper_visibility[i] = new_upper
            println("State $i has visibility ≤ $(upper_visibility[i])\n")
        else
            println("The upper bound $(upper_visibility[i]) was not improved\n")
        end
    end
end
serialize(joinpath(@__DIR__, "upper_cr_pol192sc.dat"), upper_visibility)
