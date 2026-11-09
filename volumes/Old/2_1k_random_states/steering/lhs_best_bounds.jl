using Serialization

n = 1000

lower_cr = deserialize("examples/2_1k_random_states/steering/lhs_lower_cr_pol92sc.dat")
lower_lp = deserialize("examples/2_1k_random_states/steering/lhs_lower_lp_polyh136_pol272sc.dat")

upper_cr = deserialize("examples/2_1k_random_states/steering/lhs_upper_cr_pol92sc.dat")
upper_lp = deserialize("examples/2_1k_random_states/steering/lhs_upper_lp_polyh136_pol272sc.dat")
upper_seesaw = deserialize("examples/2_1k_random_states/steering/lhs_upper_seesaw_9bidusmall.dat")

best_lower = ones(n)
best_upper = ones(n)
for i ∈ 1:n
    best_lower[i] = max(lower_cr[i], lower_lp[i])
    best_upper[i] = min(upper_cr[i], upper_lp[i], upper_seesaw[i])
end
serialize("examples/2_1k_random_states/steering/lhs_best_lower.dat", best_lower)
serialize("examples/2_1k_random_states/steering/lhs_best_upper.dat", best_upper)
