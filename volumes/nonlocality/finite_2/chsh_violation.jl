using Serialization
using Capibara
using Printf

volumes_dir = joinpath(@__DIR__, "..", "..")
ρ = deserialize(joinpath(volumes_dir, "random_states.dat"))

chsh_violation = [max_chsh(state) for state ∈ ρ]
serialize(joinpath(@__DIR__, "chsh_violation.dat"), chsh_violation)
