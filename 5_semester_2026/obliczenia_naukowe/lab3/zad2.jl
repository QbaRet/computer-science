# Autor: Jakub Retmańczyk
# Lista 3, zadanie 2
include("zad1.jl")
using .MetodyPierwiastkow, Printf

f(x) = sin(x) - (x / 2)^2
pf(x) = cos(x) - x / 2
r = 1.9337537628270213   # pierwiastek dokładny
d = 0.5e-5                # delta = epsilon

wyniki = [("bisekcja [1.5, 2]", mbisekcji(f, 1.5, 2.0, d, d, 100)),
          ("Newton x0 = 1.5", mstycznych(f, pf, 1.5, d, d, 100)),
          ("sieczne x0 = 1, x1 = 2", msiecznych(f, 1.0, 2.0, d, d, 100))]
@printf("%-24s %20s %12s %4s %4s %12s\n", "metoda", "r", "f(r)", "it", "err", "|r - r*|")
for (nazwa, (x, v, it, err)) in wyniki
    @printf("%-24s %20.16f %12.4e %4d %4d %12.4e\n", nazwa, x, v, it, err, abs(x - r))
end
