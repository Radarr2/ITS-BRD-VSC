    ldr     R0,=VariableA   ; Loads ADDRESS of Variable A into register 0
    ldrb    R2,[R0]         ; Loads 1byte (half of hexzahl) from VALUE stored in addresse from R0 into register R2 (0xef)
    ldrb    R3,[R0,#1]      ; Loads 1 byte from value stored in address from R0 into R3 with offstet of 1 byte (0xbe)
    lsl     R2, #8          ; Logical shift left 8bits, making value of R2 into 0xef00
    orr     R2, R3          ; adding value from R3 into R2 (sticking it together), end value in R2 is 0xefbe
    strh    R2,[R0]         ; Store halfword from R2 and stores it into ADDRESS that is stored in R0 
    
;* const in var C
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