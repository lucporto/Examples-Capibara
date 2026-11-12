using Serialization
using Ket
using Capibara

states = deserialize(joinpath(@__DIR__, "..", "random_states.dat"))
is_ent = [!is_separable(ρ) for ρ ∈ states]
serialize(joinpath(@__DIR__, "is_ent.dat"), is_ent)