# Autor: Jakub Retmańczyk
# Lista 3, zadanie 3
include("zad1.jl")
using .MetodyPierwiastkow, Printf

f(x) = exp(x) - 3x
pf(x) = exp(x) - 3
d = 1e-4              # delta = epsilon
rd = [mstycznych(f, pf, x0, 1e-15, 0.0, 100)[1] for x0 in (0.5, 1.5)]   # pierwiastki dokładne
println("dokładne: ", rd)
blad(r) = minimum(abs.(r .- rd))

println("bisekcja")
for (a, b) in ((0.0, 1.0), (1.0, 2.0))
    r, v, it, err = mbisekcji(f, a, b, d, d, 100)
    @printf("[%g, %g]  r = %.10f  f(r) = %10.3e  it = %2d  err = %d  błąd = %.1e\n", a, b, r, v, it, err, blad(r))
end
println("Newton")
for x0 in (0.0, 0.5, 1.0, 1.1, 1.5, 2.0)
    r, v, it, err = mstycznych(f, pf, x0, d, d, 100)
    @printf("x0 = %3.1f  r = %.10f  f(r) = %10.3e  it = %2d  err = %d  błąd = %.1e\n", x0, r, v, it, err, blad(r))
end

using Plots
xs = range(-0.5, 2.2, length = 300)
p = plot(xs, 3 .* xs, label = "y = 3x", color = :black, lw = 1.5, xlabel = "x", ylabel = "y",
         legend = :topleft, size = (500, 300))
plot!(p, xs, exp.(xs), label = "y = eˣ", color = :steelblue, lw = 1.5)
scatter!(p, rd, 3 .* rd, label = false, color = :red, ms = 4)
vline!(p, [log(3)], label = "x = ln 3 (f'(x) = 0)", color = :gray, ls = :dash)
savefig(p, joinpath(@__DIR__, "zad3.png"))
