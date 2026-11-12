using Serialization
using Ket

ρ = deserialize("examples/2_1k_random_states/1k_random_states.dat")
is_ent = zeros(Bool, length(ρ))
for i ∈ eachindex(ρ)
    if det(partial_transpose(ρ[i], 2, [2, 2])) < 0
        is_ent[i] = true
    end
end
serialize("examples/2_1k_random_states/entanglement/is_ent.dat", is_ent)