                   AREA MyData, DATA, align = 4
Base
sieb               SPACE 1001, 0              ; 1001 bytes for the sieve
primes             SPACE 168 * 4, 0           ; 168 primes below 1000, each stored as a 4-byte word
;* Beginn des Programms *
;************************************************
    AREA |.text|, CODE, READONLY, ALIGN = 3
; ----- S t a r t des Hauptprogramms -----
                EXPORT main
                EXTERN initITSboard
main            PROC
                bl    initITSboard                  ; Hardware startklar machen

    LDR R0, =sieb           ; base address of sieb
    MOV R1,#1000            ; max number
    MOV R2, #1              ; 1 = crossed out (not prime)
    STRB R2, [R0, #0]       ; 0 is not prime
    STRB R2, [R0, #1]       ; 1 is not prime

    ; cross out all evens starting at 4
    MOV R3, #4
while1
    CMP R3, R1
    BHI endwhile1           ; stop if past 1000
do1
    STRB R2, [R0, R3]       ; mark as not prime
    ADD R3, R3, #2          ; next even
    B while1
endwhile1

    ; cross out multiples of odd numbers
    MOV R3, #3              ; p = 3
while2
    MUL R5, R3, R3          ; start at p*p
    CMP R5, R1
    BHI endwhile2           ; if p*p > 1000 we're done
do2
if1
    LDRB R6, [R0, R3]       ; check sieb[p]
    CMP R6, #0
    BNE endif1              ; already crossed out, skip it
while3
    CMP R5, R1
    BHI endwhile3           ; stop if past 1000
do3
    STRB R2, [R0, R5]       ; cross out multiple
    ADD R5, R5, R3          ; next multiple (+p)
    B while3
endwhile3
endif1
    ADD R3, R3, #2          ; next odd
    B while2
endwhile2

    ; go through sieb and save all primes (where byte == 0)
    LDR R7, =primes         ; base address of primes array
    MOV R8, #2              ; read index (also the number itself)
    MOV R10, #0             ; write offset for primes
for1
    CMP R8, R1
    BHI endfor1             ; stop if past 1000
dofor1
if2
    LDRB R9, [R0, R8]       ; check sieb[i]
    CMP R9, #0
    BNE endif2              ; not prime, skip
then2
    STR R8, [R7, R10]       ; save prime as 4-byte word
    ADD R10, R10, #4        ; move write offset by 4 bytes
endif2
    ADD R8, R8, #1          ; next number
    B for1
endfor1
    B forever               ; stop here
forever         B   forever
                ENDP
    END