using Plots

# Values transcribed from the table, ordered from θ₀ through θ₁₂.
# CHSH is identical for both states; NaNs represent blank table cells.
chsh = [1.0, 0.9916, 0.9681, 0.9339, 0.8944, 0.8542, 0.8165, 0.7834, 0.7559, 0.7345, 0.7193, 0.7101, 0.7071]

mafalda = (
    lhs_lower = [1.0, 0.9096, 0.8295, 0.7591, 0.6989, 0.6479, 0.6055, 0.5713, 0.5445, 0.5245, 0.5107, 0.5026, 0.5],
    lhs_upper = [1.0, 0.9163, 0.8327, 0.7613, 0.7007, 0.6494, 0.6069, 0.5726, 0.5458, 0.5258, 0.5119, 0.5037, 0.5],
    lhv_lower = [1.0, NaN, NaN, 0.8900, 0.8616, 0.8204, 0.7940, 0.7674, 0.7407, 0.7180, 0.7002, 0.6902, 0.6910],
    lhv_upper = [1.0, 0.9928, 0.9772, 0.9322, 0.8961, 0.8545, 0.8193, 0.7884, 0.7621, 0.7368, 0.7208, 0.7102, 0.7066],
    chsh = chsh,
)

mm = (
    lhs_lower = [1.0, 0.9462, 0.8621, 0.7812, 0.7116, 0.6545, 0.6087, 0.5727, 0.5451, 0.5247, 0.5107, 0.5026, 0.5],
    lhs_upper = [1.0, 0.9470, 0.8632, 0.7824, 0.7129, 0.6558, 0.6100, 0.5758, 0.5463, 0.5259, 0.5119, 0.5038, 0.5],
    lhv_lower = [1.0, NaN, NaN, 0.9281, 0.8893, 0.8485, 0.8117, 0.7779, 0.7471, 0.7212, 0.7023, 0.6913, 0.6910],
    lhv_upper = [1.0, 0.9927, 0.9772, 0.9458, 0.8961, 0.8545, 0.8200, 0.7920, 0.7661, 0.7396, 0.7249, 0.7106, 0.7066],
    chsh = chsh,
)

# θᵢ = iπ/48, with tick labels written as reduced multiples of π.
theta_indices = 0:12
theta_labels = [
    raw"$0$", raw"$\pi/48$", raw"$\pi/24$", raw"$\pi/16$", raw"$\pi/12$",
    raw"$5\pi/48$", raw"$\pi/8$", raw"$7\pi/48$", raw"$\pi/6$",
    raw"$3\pi/16$", raw"$5\pi/24$", raw"$11\pi/48$", raw"$\pi/4$",
]

gr()
lhs_color = "#0072B2"
lhv_color = "#D55E00"
chsh_color = "#3B4248"

# Use the same styles for both panels and the shared legend.
series_keys = (:lhs_lower, :lhs_upper, :lhv_lower, :lhv_upper, :chsh)
series_styles = (
    (label = "LHS - lower bound",
        color = lhs_color, linestyle = :solid, markershape = :circle,
        markercolor = lhs_color, markerstrokecolor = lhs_color),
    (label = "LHS - upper bound",
        color = lhs_color, linestyle = :dash, markershape = :utriangle,
        markercolor = :white, markerstrokecolor = lhs_color),
    (label = "LHV - lower bound",
        color = lhv_color, linestyle = :solid, markershape = :square,
        markercolor = lhv_color, markerstrokecolor = lhv_color),
    (label = "LHV - upper bound",
        color = lhv_color, linestyle = :dash, markershape = :dtriangle,
        markercolor = :white, markerstrokecolor = lhv_color),
    (label = "CHSH",
        color = chsh_color, linestyle = :dot, markershape = :x,
        markercolor = chsh_color, markerstrokecolor = chsh_color),
)

function visibility_panel(title, data; show_ylabels = true)
    yvalues = collect(0.5:0.1:1.0)
    panel = plot(
        title = title,
        titlefontsize = 18,
        ylabel = show_ylabels ? raw"$\eta$" : "",
        yguidefontrotation = -90,
        guidefontsize = 18,
        xticks = (theta_indices[1:2:end], theta_labels[1:2:end]),
        yticks = show_ylabels ? yvalues : (yvalues, fill("", length(yvalues))),
        xlims = (-0.12, 12.12),
        ylims = (0.48, 1.02),
        tickfontsize = 12,
        tick_direction = :out,
        framestyle = :axes,
        xgrid = false,
        ygrid = true,
        gridcolor = "#D5DBE1",
        gridalpha = 1.0,
        foreground_color_axis = "#90959C",
        foreground_color_border = "#90959C",
        legend = false,
        left_margin = (show_ylabels ? 12 : 6) * Plots.mm,
        right_margin = 5Plots.mm,
        top_margin = 7Plots.mm,
        bottom_margin = 3Plots.mm,
    )

    for (key, style) in zip(series_keys, series_styles)
        # Keep NaNs so missing lower-bound values remain gaps in the curve.
        plot!(panel, theta_indices, data[key]; style...,
            linewidth = 2, markersize = 4, markerstrokewidth = 1.2,
        )
    end
    return panel
end

mafalda_panel = visibility_panel("Mafalda", mafalda)
mm_panel = visibility_panel("MM", mm; show_ylabels = false)

# A separate, invisible panel centers one legend beneath both data panels.
legend_panel = plot(
    framestyle = :none, axis = false, grid = false,
    xlims = (0, 1), ylims = (0, 1),
    legend = :top, legend_column = 5, legendfontsize = 14,
    foreground_color_legend = nothing,
    background_color_legend = nothing,
    margin = 0Plots.mm,
)
for style in series_styles
    plot!(legend_panel, [NaN], [NaN]; style...,
        linewidth = 2, markersize = 4, markerstrokewidth = 1.2,
    )
end

# Reserve a little whitespace above the titles, as in the reference figure.
top_spacer = plot(framestyle = :none, axis = false, grid = false,
    legend = false, margin = 0Plots.mm)
fig = plot(top_spacer, mafalda_panel, mm_panel, legend_panel;
    layout = @layout([spacer{0.05h}; [a b]; c{0.12h}]),
    size = (1600, 640),
    dpi = 200,
)

savefig(fig, joinpath(@__DIR__, "visibilities_mafalda_mm.png"))
savefig(fig, joinpath(@__DIR__, "visibilities_mafalda_mm.pdf"))
display(fig)
