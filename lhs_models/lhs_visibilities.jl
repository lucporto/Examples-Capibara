using Capibara
using LinearAlgebra
using MosekTools

function part_ent_bisection(θ, low_start = 0., up_start = 1.; noise = I(4) / 4, upper = false, p = 29, q = 80)
    ρ_pure = state_partially_entangled(θ)
    lo, hi = low_start, up_start
    while hi - lo > 1e-4
        η = (lo + hi) / 2
        ρ = η * ρ_pure + (1 - η) * noise
        radius = visibility_steering_radius_sym(ρ, p, q; upper, solver = Mosek.Optimizer)
        if radius >= 1
            lo = η
        else
            hi = η
        end
    end
    return upper ? hi : lo
end
