using Serialization
using Ket

ρ = deserialize("random_states.dat")
is_ent = zeros(Bool, length(ρ))
for i ∈ eachindex(ρ)
    if det(partial_transpose(ρ[i], 2, [2, 2])) < 0
        is_ent[i] = true
    end
end
serialize("entanglement/is_ent.dat", is_ent)
