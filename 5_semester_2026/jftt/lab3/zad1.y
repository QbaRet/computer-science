%code requires {
#define P 1234577
}

%code {
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

int yylex(void);
void yyerror(const char *s) { (void)s; }

/* bufor z postacią ONP bieżącej linii */
static char *buf;
static size_t len, cap, last;
static int err;

static void put(const char *s) {
    size_t n = strlen(s);
    if (len + n + 2 > cap) {
        cap = 2 * (len + n + 2);
        buf = realloc(buf, cap);
    }
    last = len;
    memcpy(buf + len, s, n);
    len += n;
    buf[len++] = ' ';
    buf[len] = '\0';
}

static void put_num(long v) {
    char s[32];
    sprintf(s, "%ld", v);
    put(s);
}

/* minus unarny: przy liczbie poprawiamy samą liczbę, wpp. operator ~ */
static void put_neg(int lit, long v) {
    if (lit) {
        len = last;
        put_num(v);
    } else {
        put("~");
    }
}

static void reset(void) {
    len = 0;
    if (buf) buf[0] = '\0';
    err = 0;
}

static void finish(long v) {
    if (len) buf[len - 1] = '\0';
    puts(buf);
    if (err) puts("Wynik: Błąd.");
    else printf("Wynik: %ld\n", v);
    reset();
}

static long add(long a, long b, long m) { return (a + b) % m; }
static long sub(long a, long b, long m) { return (a - b + m) % m; }
static long mul(long a, long b, long m) { return a * b % m; }

static long power(long a, long e) {
    long r = 1;
    while (e) {
        if (e & 1) r = mul(r, a, P);
        a = mul(a, a, P);
        e >>= 1;
    }
    return r;
}

/* odwrotność w GF(P) z małego tw. Fermata: a^(P-1) = 1, więc a^-1 = a^(P-2) */
static long inv_p(long a) {
    return a ? power(a, P - 2) : -1;
}

/* odwrotność w Z(P-1) (rozszerzony Euklides), -1 gdy nie istnieje;
   P-1 nie jest pierwsze, więc tu Fermat nie działa */
static long inv_q(long a) {
    long m = P - 1, r0 = m, r1 = a, t0 = 0, t1 = 1;
    while (r1) {
        long q = r0 / r1, t;
        t = r0 - q * r1; r0 = r1; r1 = t;
        t = t0 - q * t1; t0 = t1; t1 = t;
    }
    if (r0 != 1) return -1;
    return (t0 % m + m) % m;
}

static long divide(long a, long b, long m) {
    long i = (m == P) ? inv_p(b) : inv_q(b);
    if (i < 0) {
        err = 1;
        return 0;
    }
    return mul(a, i, m);
}
}

%union {
    struct { long p, q; } num;   /* liczba mod P i mod P-1 */
    struct { long v; int lit; } e;  /* wartość, czy to sama liczba */
}

%token <num> NUM
%type  <e> expr exp

%left '+' '-'
%left '*' '/'
%right '^'
%precedence NEG

%%

input
    : %empty
    | input line
    ;

line
    : '\n'              { reset(); }
    | expr '\n'         { finish($1.v); }
    | error '\n'        { puts("Błąd."); reset(); yyerrok; }
    ;

/* wyrażenia w GF(P) */
expr
    : NUM               { $$.v = $1.p; $$.lit = 1; put_num($$.v); }
    | '(' expr ')'      { $$.v = $2.v; $$.lit = 0; }
    | '-' expr %prec NEG { $$.v = sub(0, $2.v, P); $$.lit = $2.lit; put_neg($2.lit, $$.v); }
    | expr '+' expr     { $$.v = add($1.v, $3.v, P); $$.lit = 0; put("+"); }
    | expr '-' expr     { $$.v = sub($1.v, $3.v, P); $$.lit = 0; put("-"); }
    | expr '*' expr     { $$.v = mul($1.v, $3.v, P); $$.lit = 0; put("*"); }
    | expr '/' expr     { $$.v = divide($1.v, $3.v, P); $$.lit = 0; put("/"); }
    | expr '^' exp      { $$.v = power($1.v, $3.v); $$.lit = 0; put("^"); }
    ;

/* wykładnik: wyrażenia w Z(P-1), bez potęgowania */
exp
    : NUM               { $$.v = $1.q; $$.lit = 1; put_num($$.v); }
    | '(' exp ')'       { $$.v = $2.v; $$.lit = 0; }
    | '-' exp %prec NEG { $$.v = sub(0, $2.v, P - 1); $$.lit = $2.lit; put_neg($2.lit, $$.v); }
    | exp '+' exp       { $$.v = add($1.v, $3.v, P - 1); $$.lit = 0; put("+"); }
    | exp '-' exp       { $$.v = sub($1.v, $3.v, P - 1); $$.lit = 0; put("-"); }
    | exp '*' exp       { $$.v = mul($1.v, $3.v, P - 1); $$.lit = 0; put("*"); }
    | exp '/' exp       { $$.v = divide($1.v, $3.v, P - 1); $$.lit = 0; put("/"); }
    | exp '^' exp       { $$.v = 0; $$.lit = 0; err = 1; put("^"); }
    ;

%%

int main(void) {
    reset();
    yyparse();
    return 0;
}
