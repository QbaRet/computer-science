%option noyywrap nounput noinput
%{
#include "zad1.tab.h"

/* reszta z dzielenia liczby zapisanej dziesiętnie przez m */
static long mod_str(const char *s, long m) {
    long r = 0;
    for (; *s; s++)
        r = (r * 10 + (*s - '0')) % m;
    return r;
}
%}

%%

^#(.*\\\n)*.*   ;                       /* komentarz (może być łamany \) */
\\\n            ;                       /* łamanie linii */
[ \t]+          ;
[0-9]+          { yylval.num.p = mod_str(yytext, P);
                  yylval.num.q = mod_str(yytext, P - 1);
                  return NUM; }
\n              return '\n';
.               return yytext[0];
<<EOF>>         { static int done = 0;      /* ostatnia linia bez \n */
                  return done++ ? 0 : '\n'; }

%%
