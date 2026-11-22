# Autor: Jakub Retmańczyk
# Lista 3, zadanie 1
module MetodyPierwiastkow

export mbisekcji, mstycznych, msiecznych

# Parametry wspólne:
#   f - funkcja f(x), delta - dokładność dla argumentu, epsilon - dokładność dla |f(x)|,
#   maxit - maksymalna liczba iteracji, hist - opcjonalny wektor na kolejne przybliżenia
# Wynik: (r, v, it, err) - przybliżenie pierwiastka, f(r), liczba iteracji, kod błędu

# mbisekcji: metoda bisekcji; a, b - końce przedziału początkowego
# err: 0 - sukces, 1 - brak dokładności po maxit iteracjach, 2 - f nie zmienia znaku na [a, b]
function mbisekcji(f, a::Float64, b::Float64, delta::Float64, epsilon::Float64, maxit::Int;
                   hist = nothing)
    u = f(a)
    v = f(b)
    if sign(u) == sign(v)
        return (NaN, NaN, 0, 2)
    end
    e = b - a
    c = a; w = u
    for k in 1:maxit
        e = e / 2
        c = a + e
        w = f(c)
        hist === nothing || push!(hist, c)
        if abs(e) <= delta || abs(w) <= epsilon
            return (c, w, k, 0)
        end
        if sign(w) != sign(u)
            b = c; v = w
        else
            a = c; u = w
        end
    end
    return (c, w, maxit, 1)
end

# mstycznych: metoda Newtona; pf - pochodna f, x0 - przybliżenie początkowe
# err: 0 - sukces, 1 - brak dokładności po maxit iteracjach, 2 - pochodna bliska zeru
function mstycznych(f, pf, x0::Float64, delta::Float64, epsilon::Float64, maxit::Int;
                    hist = nothing)
    v = f(x0)
    hist === nothing || push!(hist, x0)
    if abs(v) <= epsilon
        return (x0, v, 0, 0)
    end
    for k in 1:maxit
        d = pf(x0)
        if abs(d) < eps(Float64)
            return (x0, v, k - 1, 2)
        end
        x1 = x0 - v / d
        v = f(x1)
        hist === nothing || push!(hist, x1)
        if abs(x1 - x0) <= delta || abs(v) <= epsilon
            return (x1, v, k, 0)
        end
        x0 = x1
    end
    return (x0, v, maxit, 1)
end

# msiecznych: metoda siecznych; x0, x1 - przybliżenia początkowe
# err: 0 - sukces, 1 - brak dokładności po maxit iteracjach, 2 - iloraz różnicowy bliski zeru
function msiecznych(f, x0::Float64, x1::Float64, delta::Float64, epsilon::Float64, maxit::Int;
                    hist = nothing)
    a, b = x0, x1  # a - nowsze przybliżenie, b - poprzednie
    fa, fb = f(a), f(b)
    hist === nothing || push!(hist, x0, x1)
    for k in 1:maxit
        if abs(fa) > abs(fb)
            a, b = b, a
            fa, fb = fb, fa
        end
        q = (fb - fa) / (b - a)
        if abs(q) < eps(Float64)
            return (a, fa, k - 1, 2)
        end
        b = a; fb = fa
        a = a - fa / q
        fa = f(a)
        hist === nothing || push!(hist, a)
        if abs(b - a) <= delta || abs(fa) <= epsilon
            return (a, fa, k, 0)
        end
    end
    return (a, fa, maxit, 1)
end

end
