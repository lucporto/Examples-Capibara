using Ket, Capibara, Serialization

n = 10^7
atol = 1e-7
x = Vector{Float64}(undef, n)
count = 0
while count < n
	ρ = random_state(4)
	chsh_score = max_chsh(ρ)
	if chsh_score > 2 + atol
		global count += 1
		x[count] = chsh_score
	end
end
serialize("chsh/chsh_violations.dat", x)
