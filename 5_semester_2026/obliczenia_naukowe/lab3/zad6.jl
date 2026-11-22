# Autor: Jakub Retmańczyk
# Lista 3, zadanie 6
include("zad1.jl")
using .MetodyPierwiastkow, Printf

f(x) = (x - 1)^3 * cos(x)   # pierwiastek 3-krotny r = 1
pf(x) = 3 * (x - 1)^2 * cos(x) - (x - 1)^3 * sin(x)
r = 1.0
m = 3                        # krotność pierwiastka

# mnewtona_mod: x_{n+1} = x_n - m f(x_n)/f'(x_n), parametry i wynik jak w mstycznych
function mnewtona_mod(f, pf, m, x0::Float64, delta::Float64, epsilon::Float64, maxit::Int; hist = nothing)
    v = f(x0)
    hist === nothing || push!(hist, x0)
    abs(v) <= epsilon && return (x0, v, 0, 0)
    for k in 1:maxit
        d = pf(x0)
        abs(d) < eps(Float64) && return (x0, v, k - 1, 2)
        x1 = x0 - m * v / d
        v = f(x1)
        hist === nothing || push!(hist, x1)
        if abs(x1 - x0) <= delta || abs(v) <= epsilon
            return (x1, v, k, 0)
        end
        x0 = x1
    end
    return (x0, v, maxit, 1)
end

ha, hb = Float64[], Float64[]   # Newton klasyczny, zmodyfikowany
wa = mstycznych(f, pf, 1.2, 1e-12, 0.0, 200; hist = ha)
wb = mnewtona_mod(f, pf, m, 1.2, 1e-12, 0.0, 200; hist = hb)
println("(a) ", wa, "\n(b) ", wb)
C = 1 - 1 / m
Cmod = -sin(r) / (m * cos(r))  # g'(r) / (m g(r))
@printf("C = %.5f, |Cmod| = %.5f\n", C, abs(Cmod))

println("\n(a) |e_{n+1}| / |e_n|")
for n in 1:length(ha)-1
    @printf("n=%2d  |e_n| = %.3e  iloraz = %.6f\n", n - 1, abs(ha[n] - r), abs(ha[n+1] - r) / abs(ha[n] - r))
end
println("\n(b) |e_{n+1}| / |e_n|^2")
for n in 1:length(hb)-1
    en, en1 = abs(hb[n] - r), abs(hb[n+1] - r)
    @printf("n=%2d  |e_n| = %.3e  iloraz = %s\n", n - 1, en, en1 > 0 ? @sprintf("%.6f", en1 / en^2) : "- (e_{n+1} = 0)")
end

using Plots
p = plot(0:length(ha)-1, max.(abs.(ha .- r), 1e-17), yscale = :log10, marker = :circle, ms = 2.5,
         label = "Newton klasyczny", xlabel = "n", ylabel = "|eₙ|", color = :steelblue, size = (520, 300),
         yticks = 10.0 .^ (-16:4:0))
plot!(p, 0:length(hb)-1, max.(abs.(hb .- r), 1e-17), marker = :square, ms = 3, label = "Newton zmodyfikowany (m = 3)",
      color = :red)
savefig(p, joinpath(@__DIR__, "zad6.png"))
