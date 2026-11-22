# Autor: Jakub Retmańczyk
# Lista 3, zadanie 4
include("zad1.jl")
using .MetodyPierwiastkow, Printf

f1(x) = exp(1 - x) - 1
pf1(x) = -exp(1 - x)
f2(x) = x * exp(-x)
pf2(x) = (1 - x) * exp(-x)
d = 1e-5                 # delta = epsilon

wypisz(nazwa, (r, v, it, err)) = @printf("%-28s r = %14.8g  f(r) = %10.3e  it = %4d  err = %d\n", nazwa, r, v, it, err)

for (nazwa, f, pf, ab, x0s, x01s) in (("f1", f1, pf1, (0.0, 3.0), (0.0, 0.5, 1.5), ((0.0, 0.5), (0.5, 1.5), (0.0, 2.0))),
                                      ("f2", f2, pf2, (-1.0, 1.5), (-1.0, -0.5, 0.5), ((-1.0, -0.5), (-0.5, 0.5), (-1.0, 0.5))))
    println("== ", nazwa, " ==")
    wypisz("bisekcja $(ab)", mbisekcji(f, ab..., d, d, 1000))
    for x0 in x0s
        wypisz("Newton x0 = $x0", mstycznych(f, pf, x0, d, d, 1000))
    end
    for (x0, x1) in x01s
        wypisz("sieczne x0 = $x0, x1 = $x1", msiecznych(f, x0, x1, d, d, 1000))
    end
end

println("\n(a) Newton dla f1, x0 > 1")
for x0 in (1.5, 2.0, 3.0, 5.0, 6.0, 7.0, 8.0, 20.0, 37.0, 38.0)
    wypisz("x0 = $x0", mstycznych(f1, pf1, x0, d, d, 1000))
end
println("\n(b) Newton dla f2, x0 = 1 i x0 > 1")
for x0 in (1.0, 1.1, 1.5, 2.0, 5.0, 10.0, 20.0, 40.0)
    wypisz("x0 = $x0", mstycznych(f2, pf2, x0, d, d, 1000))
end

using Plots
# sciezka: punkty łamanej z n krokami metody Newtona
function sciezka(f, pf, x0, n)
    xs = [x0]; ys = [0.0]; x = x0
    for _ in 1:n
        push!(xs, x); push!(ys, f(x))
        x = x - f(x) / pf(x)
        push!(xs, x); push!(ys, 0.0)
    end
    return xs, ys
end
t1 = range(-4, 5, length = 400)
p1 = plot(t1, f1.(t1), label = "f₁(x) = e¹⁻ˣ - 1", color = :steelblue, lw = 1.5, ylims = (-2, 6),
          xlabel = "x", legend = :topright, title = "f₁, Newton dla x₀ = 3", titlefontsize = 10)
hline!(p1, [0], color = :black, lw = 0.5, label = false)
plot!(p1, sciezka(f1, pf1, 3.0, 3)..., color = :red, lw = 1, label = "kroki Newtona")
t2 = range(-1, 16, length = 400)
p2 = plot(t2, f2.(t2), label = "f₂(x) = xe⁻ˣ", color = :steelblue, lw = 1.5, ylims = (-0.5, 0.5),
          xlabel = "x", legend = :topright, title = "f₂, Newton dla x₀ = 2", titlefontsize = 10)
hline!(p2, [0], color = :black, lw = 0.5, label = false)
plot!(p2, sciezka(f2, pf2, 2.0, 5)..., color = :red, lw = 1, label = "kroki Newtona")
vline!(p2, [1], color = :gray, ls = :dash, label = "f₂'(1) = 0")
savefig(plot(p1, p2, layout = (1, 2), size = (1000, 330), bottom_margin = 4Plots.mm, left_margin = 3Plots.mm),
        joinpath(@__DIR__, "zad4.png"))
