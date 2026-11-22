# Autor: Jakub Retmańczyk
# Lista 3, zadanie 5
include("zad1.jl")
using .MetodyPierwiastkow, Printf

# (a) bisekcja dla f(x) = x - 10^8 - π
f(x) = x - 1e8 - pi
r_a, v_a, it_a, err_a = mbisekcji(f, 99_999_999.0, 100_000_005.0, 1e-13, 1e-13, 100)
setprecision(BigFloat, 256)
r_dokl = big(10)^8 + big(pi)   # pierwiastek dokładny
@printf("(a) r = %.10f  f(r) = %.3e  it = %d  err = %d\n", r_a, v_a, it_a, err_a)
@printf("    |r - r_dokl| = %.3e  odstęp Float64 przy 1e8: %.3e\n", Float64(abs(big(r_a) - r_dokl)), eps(1e8))
@printf("    najbliższa liczba Float64: %.10f  jej błąd: %.3e\n", Float64(r_dokl), Float64(abs(big(Float64(r_dokl)) - r_dokl)))

# (b) ilorazy asymptotyczne dla równania z zadania 2
g(x) = sin(x) - (x / 2)^2
pg(x) = cos(x) - x / 2
r = 1.9337537628270213   # pierwiastek dokładny
d = 1e-7                  # delta = epsilon
hb, hn, hs = Float64[], Float64[], Float64[]   # bisekcja, Newton, sieczne
mbisekcji(g, 1.5, 2.0, d, d, 100; hist = hb)
mstycznych(g, pg, 1.5, d, d, 100; hist = hn)
msiecznych(g, 1.0, 2.0, d, d, 100; hist = hs)
fi = (1 + sqrt(5)) / 2

# ilorazy: |e_{n+1}| / |e_n|^p
ilorazy(h, p) = [abs(h[n+1] - r) / abs(h[n] - r)^p for n in 1:length(h)-1]
C = abs(-(sin(r) + 0.5) / (2 * (cos(r) - r / 2)))   # |f''(r) / (2 f'(r))|
@printf("\nstała Newtona C = %.4f, stała siecznych K = C^(1/fi) = %.4f\n", C, C^(1 / fi))
for (nazwa, h, p) in (("bisekcja", hb, 1.0), ("Newton", hn, 2.0), ("sieczne", hs, fi))
    println("\n", nazwa)
    q = ilorazy(h, p)
    for n in 1:length(h)
        @printf("n=%2d  x_n = %.16f  |e_n| = %.3e  %s\n", n - 1, h[n], abs(h[n] - r),
                n < length(h) ? @sprintf("iloraz = %.4f", q[n]) : "")
    end
end
@printf("\nbisekcja: średnia geometryczna ilorazów = %.4f\n", (abs(hb[end] - r) / abs(hb[1] - r))^(1 / (length(hb) - 1)))
