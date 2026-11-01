;******************** (C) COPYRIGHT HAW-Hamburg ********************************
;* File Name          : main.s
;* Author             : Martin Becke    
;* Version            : V1.0
;* Date               : 01.06.2021
;* Description        : This is a simple main to demonstrate data transfer
;                     : and manipulation.
;                     : 
;
;*******************************************************************************
    EXTERN initITSboard ; Helper to organize the setup of the board

    EXPORT main         ; we need this for the linker - In this context it set the entry point,too

ConstByteA  EQU 0xaffe
    
;* We need some data to work on
    AREA DATA, DATA, align=2    
VariableA   DCW 0xbeef
VariableB   DCW 0x1234
VariableC   DCW 0x0000

;* We need minimal memory setup of InRootSection placed in Code Section 
    AREA  |.text|, CODE, READONLY, ALIGN = 3    
    ALIGN   
main
    BL initITSboard             ; needed by the board to setup
;* swap memory - Is there another, at least optimized approach?
    ldr     R0,=VariableA   ; Anw01
    ldrb    R2,[R0]         ; Anw02
    ldrb    R3,[R0,#1]      ; Anw03
    lsl     R2, #8          ; 
    mov     R4, #5          ; Anw04
    orr     R2, R3          ; Anw05
    strh    R2,[R0]         ; Anw06 
    
;* const in var
    mov     R5,#ConstByteA  ; Takes value from ConstByteA (hardcoded) and writes it into R5
    ldr     R4,=VariableC   ; Loads hardcoded address of VariableC into R4
    strh    R5,[R4]         ; Stores halfword from R5 into address held in R4
    ldrb    R6,[R4]         ; Loads byte from address in R4 into R6
    ldrb    R7,[R4,#1]      ; Loads byte from address in R4 + 1 into R7
    lsl     R6, #8          ; Shifts R6 left by 8 bits
    orr     R6, R7          ; Combines R6 and R7 into R6
    strh    R5, [R4]        ; Stores halfword from R5 into address held in R4      
    
;* Change value from x1234 to x4321
    ldr     R1,=VariableB   ; Loads hardcoded address of VariableB into R1 
    ldrh    R6,[R1]         ; loads halfword from address in R1 into R6
    rev16   R6, R6          ; Reverses the bytes in R6
    strh    R6,[R1]         ; Stores halfword from R6 into address held in R1
    b .                     ; Anw0E
    
    ALIGN
    END