using Ket
using Serialization

n = 10^4
ρ = [random_state(4) for _ in 1:n]
serialize(joinpath(@__DIR__, "random_states.dat"), ρ)
