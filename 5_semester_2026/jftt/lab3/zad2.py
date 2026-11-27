import re
import sys

from sly import Lexer, Parser

P = 1234577


class CalcLexer(Lexer):
    tokens = {NUM, NEWLINE}
    literals = {'+', '-', '*', '/', '^', '(', ')'}
    reflags = re.MULTILINE

    ignore = ' \t'
    ignore_comment = r'^\#(.*\\\n)*.*'   # komentarz (może być łamany \)
    ignore_cont = r'\\\n'                # łamanie linii

    NUM = r'\d+'
    NEWLINE = r'\n'

    def error(self, t):
        # nieznany znak przekazujemy dalej, parser zgłosi błąd składni
        t.value = t.value[0]
        self.index += 1
        return t


def inv_p(a):
    """Odwrotność w GF(P) z małego tw. Fermata: a^-1 = a^(P-2), None dla 0."""
    if a == 0:
        return None
    return pow(a, P - 2, P)


def inv_q(a):
    """Odwrotność w Z(P-1) (rozszerzony Euklides), None gdy nie istnieje.
    P-1 nie jest pierwsze, więc tu Fermat nie działa."""
    m = P - 1
    r0, r1, t0, t1 = m, a, 0, 1
    while r1:
        q = r0 // r1
        r0, r1 = r1, r0 - q * r1
        t0, t1 = t1, t0 - q * t1
    if r0 != 1:
        return None
    return t0 % m


class CalcParser(Parser):
    tokens = CalcLexer.tokens

    precedence = (
        ('left', '+', '-'),
        ('left', '*', '/'),
        ('right', '^'),
        ('right', 'NEG'),
    )

    def __init__(self):
        self.reset()

    def reset(self):
        self.rpn = []     # postać ONP bieżącej linii
        self.err = False  # błąd obliczeń (nie składni)

    def put_neg(self, lit, v):
        # minus unarny: przy liczbie poprawiamy samą liczbę, wpp. operator ~
        if lit:
            self.rpn[-1] = str(v)
        else:
            self.rpn.append('~')

    def divide(self, a, b, m):
        i = inv_p(b) if m == P else inv_q(b)
        if i is None:
            self.err = True
            return 0
        return a * i % m

    # --- linie ---

    @_('', 'input line')
    def input(self, p):
        pass

    @_('NEWLINE')
    def line(self, p):
        self.reset()

    @_('expr NEWLINE')
    def line(self, p):
        print(' '.join(self.rpn))
        print('Wynik: Błąd.' if self.err else f'Wynik: {p.expr[0]}')
        self.reset()

    @_('error NEWLINE')
    def line(self, p):
        print('Błąd.')
        self.reset()
        self.errok()

    # --- wyrażenia w GF(P); wartość to para (liczba, czy_sama_liczba) ---

    @_('NUM')
    def expr(self, p):
        v = int(p.NUM) % P
        self.rpn.append(str(v))
        return v, True

    @_('"(" expr ")"')
    def expr(self, p):
        return p.expr[0], False

    @_('"-" expr %prec NEG')
    def expr(self, p):
        v, lit = p.expr
        v = -v % P
        self.put_neg(lit, v)
        return v, lit

    @_('expr "+" expr', 'expr "-" expr', 'expr "*" expr', 'expr "/" expr')
    def expr(self, p):
        a, b = p.expr0[0], p.expr1[0]
        self.rpn.append(p[1])
        if p[1] == '+':
            return (a + b) % P, False
        if p[1] == '-':
            return (a - b) % P, False
        if p[1] == '*':
            return a * b % P, False
        return self.divide(a, b, P), False

    @_('expr "^" exp')
    def expr(self, p):
        self.rpn.append('^')
        return pow(p.expr[0], p.exp[0], P), False

    # --- wykładnik: wyrażenia w Z(P-1), bez potęgowania ---

    @_('NUM')
    def exp(self, p):
        v = int(p.NUM) % (P - 1)
        self.rpn.append(str(v))
        return v, True

    @_('"(" exp ")"')
    def exp(self, p):
        return p.exp[0], False

    @_('"-" exp %prec NEG')
    def exp(self, p):
        v, lit = p.exp
        v = -v % (P - 1)
        self.put_neg(lit, v)
        return v, lit

    @_('exp "+" exp', 'exp "-" exp', 'exp "*" exp', 'exp "/" exp')
    def exp(self, p):
        a, b = p.exp0[0], p.exp1[0]
        self.rpn.append(p[1])
        if p[1] == '+':
            return (a + b) % (P - 1), False
        if p[1] == '-':
            return (a - b) % (P - 1), False
        if p[1] == '*':
            return a * b % (P - 1), False
        return self.divide(a, b, P - 1), False

    @_('exp "^" exp')
    def exp(self, p):
        self.rpn.append('^')
        self.err = True
        return 0, False

    def error(self, t):
        pass


if __name__ == '__main__':
    text = sys.stdin.read()
    if not text.endswith('\n'):
        text += '\n'
    CalcParser().parse(CalcLexer().tokenize(text))
