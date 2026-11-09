using Serialization
using Capibara
using Ket
using MosekTools

ρ = deserialize("random_states.dat")
lower_known = deserialize("steering/data/lower_best.dat")
upper_known = deserialize("steering/data/upper_best.dat")

pol = polytope_spherical_covering(192)
for i ∈ eachindex(ρ)
    if (lower_known[i] < 1 && upper_known[i] ≥ 1)
        println("Computing lower bound of state $i...")
        new_lower = visibility_steering_cr(ρ[i], pol; solver = Mosek.Optimizer)
        if new_lower > lower_known[i]
            lower_known[i] = new_lower
            println("State $i has steering visibility ≥ $(lower_known[i])\n")
        else
           println("The steering visibility of the state $i was not improved\n")
	end
    end
end
serialize("steering/data/lower_best.dat", lower_known)
