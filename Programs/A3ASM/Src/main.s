;************************************************
;* Beginn der globalen Daten *
;************************************************
                   AREA MyData, DATA, align = 2
Base
VariableA          DCW 0x1234
VariableB          DCW 0x4711

VariableC          DCD  0

MeinHalbwortFeld   DCW 0x22 , 0x3e , -52, 78 , 0x27 , 0x45

MeinWortFeld       DCD 0x12345678 , 0x9dca5986
                   DCD -872415232 , 1308622848
                   DCD 0x27000000
                   DCD 0x45000000

MeinTextFeld       DCB "ABab0123",0

                   EXPORT VariableA
                   EXPORT VariableB
                   EXPORT VariableC
                   EXPORT MeinHalbwortFeld
                   EXPORT MeinWortFeld
                   EXPORT MeinTextFeld

;***********************************************
;* Beginn des Programms *
;************************************************
    AREA |.text|, CODE, READONLY, ALIGN = 3
; ----- S t a r t des Hauptprogramms -----
                EXPORT main
                EXTERN initITSboard
main            PROC
                bl    initITSboard                  ; Hardware startklar machen

; Laden von Konstanten in Register
                mov   r0,#0x12                      ; Anw-01: Einfach die Hex-Zahl 0x12 in r0 schreiben
                mov   r1,#-128                      ; Anw-02: -128 in r1 packen (wird intern als Zweierkomplement gespeichert)
                ldr   r2,=0x12345678                ; Anw-03: Zu groß für mov, holt er sich über PC-relativen ldr aus dem Literal Pool

; Zugriff auf Variable
                ldr   r0,=VariableA                 ; Anw-04: Adresse von VariableA holen und in r0 merken
                ldrh  r1,[r0]                       ; Anw-05: ldrh = load halfword. Holt genau 2 Bytes von der Adresse
                ldr   r2,[r0]                       ; Anw-06: ldr = 4 Bytes. Holt VarA und VarB am Stück! (Achtung: Little Endian dreht die Reihenfolge um)
                str   r2,[r0,#VariableC-VariableA]  ; Anw-07: Das 4-Byte-Wort aus r2 jetzt in VariableC ablegen (Adresse über Differenz berechnet)

; Zugriff auf Felder (Speicherzellen)
                ldr   r0,=MeinHalbwortFeld          ; Anw-08: Basisadresse vom Array in r0 laden
                ldrh  r1,[r0]                       ; Anw-09: Erstes Element (Index 0) aus dem Array holen
                ldrh  r2,[r0,#2]                    ; Anw-10: Zweites Element holen (Offset +2 Bytes, weil jedes DCW 2 Bytes belegt)
                mov   r3,#10                        ; Anw-11: Offset von 10 in r3 vorbereiten (10 Bytes = 5 Elemente weiter)
                ldrh  r4,[r0,r3]                    ; Anw-12: Element an Adresse r0 + r3 (also das 6. Element) in r4 laden

                ldrh  r5,[r0,#2]!                   ; Anw-13: Das '!' macht ein Writeback. r0 geht dauerhaft 2 Bytes weiter und lädt DANN das Element.
                ldrh  r6,[r0,#2]!                   ; Anw-14: r0 geht wieder 2 Bytes weiter. Lädt die -52. Da es nicht ldrsh ist, fehlen die Vorzeichen-Bits (wird zu FFCC).
                strh  r6,[r0,#2]!                   ; Anw-15: r0 geht nochmal 2 Bytes aufs 4. Element und überschreibt dort die 78 mit der FFCC aus r6.

; Addition und Subtraktion von unsigned / signed Integer-Werten
                ldr  r0,=MeinWortFeld               ; Anw-16: Basisadresse vom DCD-Array (4 Bytes pro Element) in r0
                ldr  r1,[r0]                        ; Anw-17: Erstes Element holen
                ldr  r2,[r0,#4]                     ; Anw-18: Zweites Element holen (Offset +4 Bytes)
                adds r3,r1,r2                       ; Anw-19: Beide addieren. Das 's' updatet die NZCV-Flags im Statusregister.

                ldr  r4,[r0,#8]                     ; Anw-20: Drittes Element in r4
                ldr  r5,[r0,#12]                    ; Anw-21: Viertes Element in r5
                subs r6,r4,r5                       ; Anw-22: r4 minus r5. Löst hier einen Signed Overflow aus (V-Flag springt auf 1).

                ldr  r7,[r0,#16]                    ; Anw-23: Fünftes Element holen
                ldr  r8,[r0,#20]                    ; Anw-24: Sechstes Element holen
                subs r9,r7,r8                       ; Anw-25: r7 minus r8. Löst hier einen Underflow für unsigned aus (C-Flag geht auf 0).

forever         b   forever                         ; Anw-26: Endlosschleife, damit das Programm nicht abstürzt/weiterläuft.
                ENDP
                END