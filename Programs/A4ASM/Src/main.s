---

### `main.s`

```armasm
; PrimzahlSieb - Woche 4 (nur Kommentare, noch kein Assembler-Code)
; Findet alle Primzahlen von 2 bis 1000 mit dem Sieb des Eratosthenes.

; --- Speicher anlegen ---
; Obergrenze = 1000
; Reihenfolge im RAM (damit 4-Byte-Felder sauber ausgerichtet sind):
; 1. anzahl:     1 Word (4 Byte), startet bei 0
; 2. primzahlen: 500 Words (2000 Byte) fuer die fertigen Primzahlen
; 3. sieb:       1001 Bytes (Index 0 bis 1000), startet auf 0
;                0 = Primzahl, 1 = gestrichen

; --- Hauptprogramm (main) ---
; 1. Teilfunktion "sieben" aufrufen
; 2. Teilfunktion "abspeichern" aufrufen
; 3. Endlosschleife (Programm fertig)

; --- Teil 1: sieben ---
; Startadresse von sieb, Obergrenze (1000) und den Wert 1 in Register laden.
;
; 0 und 1 sind keine Primzahlen:
;   - 1 an sieb[0] schreiben
;   - 1 an sieb[1] schreiben
;
; Alle geraden Zahlen ab 4 streichen:
;   - m = 4
;   - Schleife:
;       - wenn m > 1000 -> raus aus der Schleife
;       - 1 als Byte an sieb[m] schreiben
;       - m = m + 2
;       - Schleife wiederholen
;
; Alle ungeraden Kandidaten pruefen:
;   - p = 3
;   - Aeussere Schleife:
;       - quadrat = p * p
;       - wenn quadrat > 1000 -> fertig mit sieben
;       - Byte aus sieb[p] lesen
;       - wenn Byte nicht 0 ist (schon gestrichen) -> direkt zum naechsten p
;
;       - Sonst Vielfache von p streichen:
;           - m = quadrat (startet bei p * p)
;           - schritt = 2 * p (gerade Vielfache ueberspringen)
;           - Innere Schleife:
;               - wenn m > 1000 -> raus aus der inneren Schleife
;               - 1 als Byte an sieb[m] schreiben
;               - m = m + schritt
;               - Innere Schleife wiederholen
;
;       - Naechstes p:
;           - p = p + 2
;           - Aeussere Schleife wiederholen
;
; Zurueck zu main springen.

; --- Teil 2: abspeichern ---
; Startadressen von sieb und primzahlen sowie Obergrenze (1000) laden.
; Zwei Zaehler starten:
;   - i = 2 (geht durch das sieb)
;   - k = 0 (zaehlt die gefundenen Primzahlen)
;
; Schleife von i = 2 bis 1000:
;   - wenn i > 1000 -> raus aus der Schleife
;   - Byte aus sieb[i] lesen
;   - wenn Byte == 0 (Primzahl gefunden):
;       - Zahl i als 4-Byte-Word in primzahlen speichern
;       - Schreibadresse in primzahlen um 4 Byte weiterschieben
;       - k = k + 1
;   - i = i + 1
;   - Schleife wiederholen
;
; Am Ende k in die Variable "anzahl" schreiben.
; Zurueck zu main springen.

// setup
    LDR R0, =sieb           // base address of sieb
    MOV R1, #1000           // max number
    MOV R2, #1              // 1 = crossed out (not prime)
    STRB R2, [R0, #0]       // 0 is not prime
    STRB R2, [R0, #1]       // 1 is not prime

    // cross out all evens starting at 4
    MOV R3, #4
while1:
    CMP R3, R1
    BHI endwhile1           // stop if past 1000
do1:
    STRB R2, [R0, R3]       // mark as not prime
    ADD R3, R3, #2          // next even
    B while1
endwhile1:

    // cross out multiples of odd numbers
    MOV R3, #3              // p = 3
while2:
    MUL R5, R3, R3          // start at p*p
    CMP R5, R1
    BHI endwhile2           // if p*p > 1000 we're done
do2:
if1:
    LDRB R6, [R0, R3]       // check sieb[p]
    CMP R6, #0
    BNE endif1              // already crossed out, skip it
while3:
    CMP R5, R1
    BHI endwhile3           // stop if past 1000
do3:
    STRB R2, [R0, R5]       // cross out multiple
    ADD R5, R5, R3          // next multiple (+p)
    B while3
endwhile3:
endif1:
    ADD R3, R3, #2          // next odd
    B while2
endwhile2:

    // go through sieb and save all primes (where byte == 0)
    LDR R7, =primes         // base address of primes array
    MOV R8, #2              // read index (also the number itself)
    MOV R10, #0             // write offset for primes
for1:
    CMP R8, R1
    BHI endfor1             // stop if past 1000
dofor1:
if2:
    LDRB R9, [R0, R8]       // check sieb[i]
    CMP R9, #0
    BNE endif2              // not prime, skip
then2:
    STR R8, [R7, R10]       // save prime as 4-byte word
    ADD R10, R10, #4        // move write offset by 4 bytes
endif2:
    ADD R8, R8, #1          // next number
    B for1
endfor1:
    B endfor1               // stop here