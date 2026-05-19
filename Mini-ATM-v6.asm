org 100h

; =========================
; LOGIN SCREEN
; =========================
LOGIN_SCREEN:
call clear_screen

mov dx, offset TITLE_MSG
mov ah,09h
int 21h

mov dx, offset MSG_PASS
mov ah,09h
int 21h

call read_password_masked

cmp ax, REAL_PASS
je MAIN_MENU

dec ATTEMPTS

cmp ATTEMPTS,0
je CARD_BLOCKED

mov dx, offset MSG_WRONG_TRY
mov ah,09h
int 21h

mov ax,0
mov al,ATTEMPTS
call print_num

mov dx, offset MSG_TRIES_LEFT
mov ah,09h
int 21h

mov ah,08h
int 21h

jmp LOGIN_SCREEN

; =========================
; CARD BLOCKED
; =========================
CARD_BLOCKED:
call clear_screen

mov dx, offset TITLE_MSG
mov ah,09h
int 21h

mov dx, offset MSG_BLOCKED
mov ah,09h
int 21h

jmp EXIT_PROGRAM

; =========================
; MAIN MENU
; =========================
MAIN_MENU:
call clear_screen

mov dx, offset TITLE_MSG
mov ah,09h
int 21h

mov dx, offset MENU_TITLE
mov ah,09h
int 21h

mov dx, offset MENU_MSG
mov ah,09h
int 21h

mov dx, offset PROMPT_MSG
mov ah,09h
int 21h

call read_number

cmp ax,1
je SHOW_BALANCE

cmp ax,2
je WITHDRAW

cmp ax,3
je DEPOSIT

cmp ax,4
je SHOW_HISTORY

cmp ax,5
je EXIT_PROGRAM

mov dx, offset MSG_INVALID
mov ah,09h
int 21h

jmp WAIT_KEY

; =========================
; SHOW BALANCE
; =========================
SHOW_BALANCE:
call clear_screen

mov dx, offset TITLE_MSG
mov ah,09h
int 21h

mov dx, offset MSG_BAL
mov ah,09h
int 21h

mov ax,BALANCE
call print_num

mov al,'B'
mov bx,0
call ADD_HISTORY

jmp WAIT_KEY

; =========================
; WITHDRAW
; =========================
WITHDRAW:
call clear_screen

mov dx, offset TITLE_MSG
mov ah,09h
int 21h

mov dx, offset MSG_WITH
mov ah,09h
int 21h

call read_number
mov bx,ax

mov ax,BALANCE
cmp ax,bx
jb NOT_ENOUGH

sub ax,bx
mov BALANCE,ax

mov LAST_AMOUNT,bx
mov LAST_BALANCE,ax
mov byte ptr LAST_OP,'W'

mov al,'W'
call ADD_HISTORY

call SHOW_RECEIPT
jmp WAIT_KEY

NOT_ENOUGH:
mov dx, offset MSG_ERR
mov ah,09h
int 21h

jmp WAIT_KEY

; =========================
; DEPOSIT
; =========================
DEPOSIT:
call clear_screen

mov dx, offset TITLE_MSG
mov ah,09h
int 21h

mov dx, offset MSG_DEP
mov ah,09h
int 21h

call read_number
mov bx,ax

mov ax,BALANCE
add ax,bx
mov BALANCE,ax

mov LAST_AMOUNT,bx
mov LAST_BALANCE,ax
mov byte ptr LAST_OP,'D'

mov al,'D'
call ADD_HISTORY

call SHOW_RECEIPT
jmp WAIT_KEY

; =========================
; ADD HISTORY
; Input:
; AL = operation
; BX = amount
; =========================
ADD_HISTORY proc
    push ax
    push bx
    push cx
    push si
    push di

    cmp HIST_COUNT,5
    jae ADD_DONE

    mov TEMP_OP,al
    mov TEMP_AMOUNT,bx

    mov al,HIST_COUNT
    mov ah,0

    mov si,ax             ; SI = operation index

    mov di,ax
    add di,di             ; DI = amount index * 2

    mov al,TEMP_OP
    mov HIST_OP[si],al

    mov ax,TEMP_AMOUNT
    mov HIST_AMT[di],ax

    inc HIST_COUNT

ADD_DONE:
    pop di
    pop si
    pop cx
    pop bx
    pop ax
    ret
ADD_HISTORY endp

; =========================
; SHOW TRANSACTION HISTORY
; =========================
SHOW_HISTORY:
call clear_screen

mov dx, offset HISTORY_TITLE
mov ah,09h
int 21h

cmp HIST_COUNT,0
je NO_HISTORY

mov cl,HIST_COUNT
mov ch,0

mov si,0
mov di,0

HISTORY_LOOP:
    mov al,HIST_OP[si]

    cmp al,'W'
    je PRINT_HIST_WITH

    cmp al,'D'
    je PRINT_HIST_DEP

    cmp al,'B'
    je PRINT_HIST_BAL

    jmp NEXT_HISTORY

PRINT_HIST_WITH:
    mov dx, offset HIST_WITH_MSG
    mov ah,09h
    int 21h

    mov ax,HIST_AMT[di]

    push cx
    push si
    push di
    call print_num
    pop di
    pop si
    pop cx

    jmp NEXT_HISTORY

PRINT_HIST_DEP:
    mov dx, offset HIST_DEP_MSG
    mov ah,09h
    int 21h

    mov ax,HIST_AMT[di]

    push cx
    push si
    push di
    call print_num
    pop di
    pop si
    pop cx

    jmp NEXT_HISTORY

PRINT_HIST_BAL:
    mov dx, offset HIST_BAL_MSG
    mov ah,09h
    int 21h

NEXT_HISTORY:
    inc si
    add di,2

    loop HISTORY_LOOP

mov dx, offset HISTORY_END
mov ah,09h
int 21h

jmp WAIT_KEY

NO_HISTORY:
mov dx, offset MSG_NO_HISTORY
mov ah,09h
int 21h

jmp WAIT_KEY

; =========================
; RECEIPT SCREEN
; =========================
SHOW_RECEIPT proc
    call clear_screen

    mov dx, offset RECEIPT_TITLE
    mov ah,09h
    int 21h

    mov al,LAST_OP
    cmp al,'W'
    je RECEIPT_WITHDRAW

    cmp al,'D'
    je RECEIPT_DEPOSIT

    jmp RECEIPT_AMOUNT

RECEIPT_WITHDRAW:
    mov dx, offset RECEIPT_OP_WITH
    mov ah,09h
    int 21h
    jmp RECEIPT_AMOUNT

RECEIPT_DEPOSIT:
    mov dx, offset RECEIPT_OP_DEP
    mov ah,09h
    int 21h

RECEIPT_AMOUNT:
    mov dx, offset RECEIPT_AMOUNT_MSG
    mov ah,09h
    int 21h

    mov ax,LAST_AMOUNT
    call print_num

    mov dx, offset RECEIPT_BAL_MSG
    mov ah,09h
    int 21h

    mov ax,LAST_BALANCE
    call print_num

    mov dx, offset RECEIPT_END
    mov ah,09h
    int 21h

    ret
SHOW_RECEIPT endp

; =========================
; WAIT KEY
; =========================
WAIT_KEY:
mov dx, offset PRESS_KEY
mov ah,09h
int 21h

mov ah,08h
int 21h

jmp MAIN_MENU

; =========================
; EXIT
; =========================
EXIT_PROGRAM:
mov dx, offset MSG_EXIT
mov ah,09h
int 21h

ret

; =========================
; CLEAR SCREEN
; =========================
clear_screen proc
    mov ax,0600h
    mov bh,0Bh
    mov cx,0000h
    mov dx,184Fh
    int 10h

    mov ah,02h
    mov bh,00h
    mov dh,00h
    mov dl,00h
    int 10h

    ret
clear_screen endp

; =========================
; READ PASSWORD MASKED
; =========================
read_password_masked proc
    mov cx,0
    mov bx,10

PASS_LOOP:
    mov ah,08h
    int 21h

    cmp al,13
    je PASS_DONE

    cmp al,'0'
    jb PASS_LOOP

    cmp al,'9'
    ja PASS_LOOP

    sub al,'0'
    mov ah,0

    push ax

    mov dl,'*'
    mov ah,02h
    int 21h

    pop dx

    mov ax,cx
    push dx

    mov dx,0
    mul bx

    pop dx
    add ax,dx

    mov cx,ax

    jmp PASS_LOOP

PASS_DONE:
    mov ax,cx
    ret
read_password_masked endp

; =========================
; READ NUMBER
; =========================
read_number proc
    mov cx,0
    mov bx,10

NEXT_DIGIT:
    mov ah,01h
    int 21h

    cmp al,13
    je READ_DONE

    cmp al,'0'
    jb NEXT_DIGIT

    cmp al,'9'
    ja NEXT_DIGIT

    sub al,'0'
    mov ah,0
    push ax

    mov ax,cx
    mov dx,0
    mul bx

    pop dx
    add ax,dx

    mov cx,ax

    jmp NEXT_DIGIT

READ_DONE:
    mov ax,cx
    ret
read_number endp

; =========================
; PRINT NUMBER
; =========================
print_num proc
    mov bx,10
    mov cx,0

    cmp ax,0
    jne CONVERT_LOOP

    mov dl,'0'
    mov ah,02h
    int 21h
    ret

CONVERT_LOOP:
    mov dx,0
    div bx
    push dx
    inc cx
    cmp ax,0
    jne CONVERT_LOOP

PRINT_LOOP:
    pop dx
    add dl,'0'
    mov ah,02h
    int 21h
    loop PRINT_LOOP

    ret
print_num endp

; =========================
; DATA
; =========================
REAL_PASS dw 1234
BALANCE   dw 500
ATTEMPTS  db 3

LAST_AMOUNT  dw 0
LAST_BALANCE dw 0
LAST_OP      db 0

TEMP_OP      db 0
TEMP_AMOUNT  dw 0

HIST_COUNT db 0
HIST_OP    db 5 dup(0)
HIST_AMT   dw 5 dup(0)

TITLE_MSG db 13,10
          db "========================================",13,10
          db "           MINI ATM SYSTEM              ",13,10
          db "========================================",13,10,"$"

MENU_TITLE db 13,10
           db "-------------- MAIN MENU ---------------",13,10,"$"

MENU_MSG db "   1. Show Balance",13,10
         db "   2. Withdraw",13,10
         db "   3. Deposit",13,10
         db "   4. Transaction History",13,10
         db "   5. Exit",13,10
         db "----------------------------------------",13,10,"$"

PROMPT_MSG db "Enter Choice (1-5): $"

MSG_PASS db 13,10,"Enter Password: $"

MSG_WRONG_TRY db 13,10,"Wrong Password! Attempts left: $"
MSG_TRIES_LEFT db 13,10,"Press any key to try again...$"

MSG_BLOCKED db 13,10
            db "CARD BLOCKED!",13,10
            db "Too many wrong password attempts.",13,10,"$"

MSG_BAL db 13,10
        db "Current Balance: $"

MSG_WITH db 13,10
         db "Enter Withdraw Amount: $"

MSG_DEP db 13,10
        db "Enter Deposit Amount: $"

MSG_ERR db 13,10
        db "Insufficient Balance!",13,10,"$"

MSG_INVALID db 13,10
            db "Invalid Choice!",13,10,"$"

PRESS_KEY db 13,10,13,10
          db "Press any key to continue...$"

MSG_EXIT db 13,10
         db "Goodbye!$"

; =========================
; HISTORY DATA
; =========================
HISTORY_TITLE db 13,10
              db "========================================",13,10
              db "          TRANSACTION HISTORY           ",13,10
              db "========================================",13,10,"$"

HIST_WITH_MSG db 13,10,"Withdraw Amount : $"
HIST_DEP_MSG  db 13,10,"Deposit Amount  : $"
HIST_BAL_MSG  db 13,10,"Balance Inquiry$"

MSG_NO_HISTORY db 13,10,"No transactions yet.$"

HISTORY_END db 13,10
            db "========================================",13,10,"$"

; =========================
; RECEIPT DATA
; =========================
RECEIPT_TITLE db 13,10
              db "========================================",13,10
              db "              ATM RECEIPT               ",13,10
              db "========================================",13,10,"$"

RECEIPT_OP_WITH db "Operation : Withdraw",13,10,"$"

RECEIPT_OP_DEP db "Operation : Deposit",13,10,"$"

RECEIPT_AMOUNT_MSG db "Amount    : $"

RECEIPT_BAL_MSG db 13,10,"New Balance: $"

RECEIPT_END db 13,10
            db "----------------------------------------",13,10
            db "       Transaction Successful!           ",13,10
            db "========================================",13,10,"$"