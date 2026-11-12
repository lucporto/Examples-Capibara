using Serialization
using Capibara
using Ket
using MosekTools
using LinearAlgebra

volumes_dir = joinpath(@__DIR__, "..", "..", "..", "..", "..")
ρ = deserialize(joinpath(volumes_dir, "random_states.dat"))
is_ent = deserialize(joinpath(volumes_dir, "entanglement", "is_ent.dat"))

lower_visibility = deserialize(joinpath(@__DIR__, "..", "..", "181_polyhedronisme_432_spherical_covering", "lower", "lower_lp_polyh181_pol432sc.dat"))
upper_visibility = deserialize(joinpath(@__DIR__, "..", "..", "181_polyhedronisme_432_spherical_covering", "upper", "upper_lp_polyh181_pol432sc.dat"))

M = measurements_polyhedronisme(321)
pol = polytope_spherical_covering(612)
tol = 1e-6
for i ∈ eachindex(ρ)
    if is_ent[i] && (lower_visibility[i] ≤ 1 + tol) && (upper_visibility[i] ≥ 1 - tol)
        println("Improving lower bound of state $i...")
        ρ_BA = permute_systems(ρ[i], [2, 1], [2, 2])
        new_lower = visibility_steering_lp(ρ_BA, M, pol;
            noise = kron(I(2) / 2, partial_trace(ρ_BA, 1, [2, 2])),
            time_limit = 200, solver = Mosek.Optimizer)
        if new_lower > lower_visibility[i]
            lower_visibility[i] = new_lower
            println("State $i has visibility ≥ $(lower_visibility[i])\n")
        else
            println("The lower bound $(lower_visibility[i]) was not improved\n")
        end
    end
end
serialize(joinpath(@__DIR__, "lower_lp_polyh321_pol612sc.dat"), lower_visibility)
