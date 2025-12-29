.MODEL SMALL       ;use SMALL memory model
.STACK 100H                       ;allocates 256 bytes stack for push/pop
                                  
.DATA                             ; start data section
    ; --- .MODEL SMALL   MESSAGES ---
    MSA DB ' ==================== WELCOME TO OUR PROJECT ====================$' 
    MSB DB ' ******************** BMI CALCULATOR ********************$'
    MSC DB ' """Info - 1feet= 30cm"""$'
    MSD DB ' Input your height in cm:$'
    MSE DB ' Input your weight in kg:$'
    
    ; --- RESULT MESSAGES ---
    MSF DB ' "Your weight is: OVER WEIGHT"$'
    MSG DB ' "Your weight is: PERFECT"$'
    MSH DB ' "Your weight is: UNDER WEIGHT"$'
    
    ; --- INSTRUCTIONS ---
    MSI DB ' "Press 1 to see instructions for gaining weight (Under-weight) "$'
    MSJ DB ' "Press 2 to see instructions for losing weight (Over-weight) " $'
    
    MSK1 DB ' " 1. Eat more and sleep 8 hours a day."$'
    MSK2 DB ' " 2. Absorb high calorie food (potato, rice, chicken, almonds etc.)"$'
    MSK3 DB ' " 3. Drink at least 3L water per day."$'
    MSK4 DB ' " 4. Eat vegetables, 1 glass of milk and 1 whole egg each day."$'
    
    MSL1 DB ' " 1. Try to follow a low calorie healthy diet."$'
    MSL2 DB ' " 2. Eat high protein, vegetables and avoid fast food."$'
    MSL3 DB ' " 3. Do some workout (walking, running, crunching, skipping)."$' 
    
    MSN DB ' Congratulation..! Keep it up.$'
    
    MSM1 DB ' " Press 1 to Recalculate."$'
    MSM2 DB ' " Press 2 to EXIT."$' 
    MSM3 DB '          ******** THANK YOU ********$'
    MSM4 DB ' " Press any key to continue...."$'
    
    SUM DW ?               ;stores height value

.CODE                      ;code segment for program execution
MAIN PROC                 
    MOV AX, @DATA          ;loads adress of .DATA into DS
    MOV DS, AX

; =============================================================
; START POINT: Clears screen and sets layout
; =============================================================
PROGRAM_START:
    
    ; --- SET MAIN MENU COLOR (Blue Background, Yellow Text) ---
    MOV BH, 1Eh      ; 1=Blue Background, E=Yellow Text
    CALL CLEAR_SCREEN

    ; --- RESET CURSOR TO TOP LEFT (0,0) ---
    MOV AH, 02H
    MOV BH, 00H
    MOV DX, 0000H    ; Row 0, Col 0   BIOS interrupt
    INT 10H

    ; --- PRINT HEADERS ---
    LEA DX, MSA      ; Welcome Message
    MOV AH, 9        ;print string
    INT 21H
    
    CALL NL          ;print new line
    CALL NL
    
    LEA DX, MSB      ; BMI Calculator message
    MOV AH, 9
    INT 21H 
    
    CALL NL
    CALL NL
    
    LEA DX, MSC      ; print info message
    MOV AH, 9
    INT 21H 
    
START:
    CALL NL
    CALL NL
    
    LEA DX, MSD       ; input height message
    MOV AH, 9
    INT 21H 
            
    MOV AX, 0         ;clear registers for garbage values
    MOV BX, 0
    MOV CX, 0
    MOV DX, 0
    MOV SUM,0
    
INPUT:
    AND AX, 000FH     ; convert digit to numeric
    PUSH AX
    MOV AX, 10        ; builds multi digit number
    MUL BX
    MOV BX, AX
    POP AX
    ADD BX, AX
    
    MOV AH, 1          ; reads one character from keyboard
    INT 21H
     
    CMP AL, 0DH        ; if Enter key, stop input
    JE PRINT
    
    JMP INPUT
    
PRINT: 
    CALL NL
    
    LEA DX, MSE          ; print weight message
    MOV AH, 9
    INT 21H
    
    MOV SUM, BX           ; save height into SUM
    MOV BX, 0             ; prepare BX for weight input
    MOV AX, 0
     
INPUT2:
    AND AX, 000FH           ; convert digit to numeric
    PUSH AX
    MOV AX, 10
    MUL BX                  ; builds multi digit number
    MOV BX, AX
    POP AX
    ADD BX, AX
    
    MOV AH, 1
    INT 21H
     
    CMP AL, 0DH
    JE CONVERT
    
    JMP INPUT2

; =============================================================
; LOGIC FIX: Handles all ranges (Over, Perfect, Under)
; =============================================================
CONVERT:
    MOV AX, SUM    ; Height
    MOV DX, 0
    
    DIV BX         ; AX = Height / Weight
    
    ; Logic: 
    ; If Result <= 2 -> Overweight
    ; If Result == 3 -> Perfect
    ; If Result >= 4 -> Underweight (Catch-all)
    
    CMP AX, 2      ; if result <=2 Overweight
    JLE OVER       ; Jump if 2, 1, or 0
    
    CMP AX, 3      ; if result==3 , perfect
    JE PERFECT     ; Jump if exactly 3
    
    JMP UNDER      ; Jump for 4, 5, 6, 7... (Anything else, underweight)

OVER:
    ; --- COLOR CHANGE: RED ---
    MOV BH, 4Fh
    CALL CLEAR_SCREEN
    
    MOV AH, 02H      ; Reset Cursor
    MOV DX, 0000H
    INT 10H
    
    LEA DX, MSF      ; "Over weight"
    MOV AH, 9
    INT 21H 
    
    JMP PRESS
    
PERFECT:
    ; --- COLOR CHANGE: GREEN ---
    MOV BH, 2Fh
    CALL CLEAR_SCREEN
    
    MOV AH, 02H      ; Reset Cursor
    MOV DX, 0000H
    INT 10H
     
    LEA DX, MSG      ; "Perfect"
    MOV AH, 9
    INT 21H
    
    CALL NL
    CALL NL
    
    LEA DX, MSN      ; "Congratulations"
    MOV AH, 9
    INT 21H 
     
    JMP EXIT_MENU
     
UNDER:
    ; --- COLOR CHANGE: MAGENTA ---
    MOV BH, 5Fh
    CALL CLEAR_SCREEN
    
    MOV AH, 02H      ; Reset Cursor
    MOV DX, 0000H
    INT 10H
    
    LEA DX, MSH      ; "Under weight"
    MOV AH, 9
    INT 21H 
    
    JMP PRESS
              
PRESS:
    MOV AX, 0 
    
    CALL NL
    CALL NL
    
    LEA DX, MSI        ; press 1 for weight gain instructions
    MOV AH, 9
    INT 21H
    
    CALL NL
    CALL NL
    
    LEA DX, MSJ        ; press 2 for weight loss instructions
    MOV AH, 9
    INT 21H
    
    MOV AH, 1
    INT 21H
    
    CMP AL, '1'         ; jump p1
    JE P1
    
    CMP AL, '2'         ; jump p2
    JE P2
    
P1:   ; gain weight instructions
    CALL NL
    CALL NL
    LEA DX, MSK1
    MOV AH, 9
    INT 21H
    CALL NL
    LEA DX, MSK2
    MOV AH, 9
    INT 21H
    CALL NL
    LEA DX, MSK3
    MOV AH, 9
    INT 21H
    CALL NL
    LEA DX, MSK4
    MOV AH, 9
    INT 21H
    JMP EXIT_MENU
    
P2:   ; lose weight instructions
    CALL NL
    CALL NL
    LEA DX, MSL1
    MOV AH, 9
    INT 21H
    CALL NL
    LEA DX, MSL2
    MOV AH, 9
    INT 21H
    CALL NL
    LEA DX, MSL3
    MOV AH, 9
    INT 21H
    
EXIT_MENU:
    MOV AX, 0
    CALL NL
    CALL NL
    
    LEA DX, MSM4     ; press any key to continue
    MOV AH, 9
    INT 21H    
    
    MOV AH, 1
    INT 21H
        
    CALL NL
    
    LEA DX, MSM1     ; press 1 to recalculate
    MOV AH, 9
    INT 21H
    
    CALL NL
    
    LEA DX, MSM2      ; press 2 to exit
    MOV AH, 9
    INT 21H 
    
    MOV AH, 1
    INT 21H
    
    CMP AL, '1'        ; restart app
    JE RESTART_APP   
    
    JMP FINAL_EXIT

RESTART_APP:
    ; Jump to very start to reset colors and text properly
    JMP PROGRAM_START 

FINAL_EXIT:  
    CALL NL
    CALL NL
    
    LEA DX, MSM3
    MOV AH, 9
    INT 21H
     
    MOV AH, 4CH       ; program termination
    INT 21H
              
MAIN ENDP

; --- HELPER PROCEDURES ---

NL PROC              ; new line
    MOV AH, 2
    MOV DL, 0DH
    INT 21H
    MOV DL, 0AH
    INT 21H
    RET
NL ENDP

CLEAR_SCREEN PROC
    ; Clears screen with color in BH
    MOV AX, 0600H    ; Scroll full screen
    MOV CX, 0000H    ; Upper Left
    MOV DX, 184FH    ; Lower Right
    INT 10H
    RET
CLEAR_SCREEN ENDP

END MAIN