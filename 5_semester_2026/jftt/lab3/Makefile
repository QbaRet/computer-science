all: zad1

zad1: zad1.y zad1.l
	bison -d zad1.y
	flex -o zad1.lex.c zad1.l
	gcc -Wall -o zad1 zad1.tab.c zad1.lex.c

clean:
	rm -f zad1 zad1.tab.c zad1.tab.h zad1.lex.c
