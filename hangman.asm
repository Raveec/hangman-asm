section .data
    MAX_ATTEMPTS equ 6
    MAX_WORD_LENGTH equ 20
    
    SECRET_WORD db "POTATO", 0
    HIDDEN_WORD times MAX_WORD_LENGTH db '_', 0
    USED_LETTERS times 27 db 0
    
    MSG_WIN db 10, "Congratulations! You guessed the word.", 10, 0
    MSG_LOSE db 10, "Game Over. The word was: ", 0
    MSG_INPUT_PROMPT db 10, "Enter a letter (A-Z): ", 0
    MSG_INVALID_INPUT db 10, "Invalid input. Enter A-Z.", 10, 0
    MSG_ALREADY_USED db 10, "Letter already used.", 10, 0
    MSG_CORRECT db 10, "Correct.", 10, 0
    MSG_WRONG db 10, "Wrong.", 10, 0
    MSG_REMAINING_ATTEMPTS db "Remaining attempts: ", 0
    MSG_CURRENT_WORD db 10, "Word: ", 0
    MSG_USED_LETTERS db "Used letters: ", 0
    
    HANGMAN_STAGES:
        db "  _______     ", 10
        db " |/      |    ", 10
        db " |            ", 10
        db " |            ", 10
        db " |            ", 10
        db " |            ", 10
        db "_|___         ", 10, 0
        
        db "  _______     ", 10
        db " |/      |    ", 10
        db " |      (_)   ", 10
        db " |            ", 10
        db " |            ", 10
        db " |            ", 10
        db "_|___         ", 10, 0
        
        db "  _______     ", 10
        db " |/      |    ", 10
        db " |      (_)   ", 10
        db " |       |    ", 10
        db " |            ", 10
        db " |            ", 10
        db "_|___         ", 10, 0
        
        db "  _______     ", 10
        db " |/      |    ", 10
        db " |      (_)   ", 10
        db " |      /|    ", 10
        db " |            ", 10
        db " |            ", 10
        db "_|___         ", 10, 0
        
        db "  _______     ", 10
        db " |/      |    ", 10
        db " |      (_)   ", 10
        db " |      /|\   ", 10
        db " |            ", 10
        db " |            ", 10
        db "_|___         ", 10, 0
        
        db "  _______     ", 10
        db " |/      |    ", 10
        db " |      (_)   ", 10
        db " |      /|\   ", 10
        db " |       |    ", 10
        db " |            ", 10
        db "_|___         ", 10, 0
        
        db "  _______     ", 10
        db " |/      |    ", 10
        db " |      (_)   ", 10
        db " |      /|\   ", 10
        db " |       |    ", 10
        db " |      /     ", 10
        db "_|___         ", 10, 0
        
        db "  _______     ", 10
        db " |/      |    ", 10
        db " |      (_)   ", 10
        db " |      /|\   ", 10
        db " |       |    ", 10
        db " |      / \   ", 10
        db "_|___         ", 10, 0
    
    NEWLINE db 10, 0

section .bss
    INPUT_BUFFER resb 3
    ATTEMPTS_LEFT resd 1
    WORD_LENGTH resd 1
    WRONG_GUESSES resd 1

section .text
    global _start

_start:
    mov dword [ATTEMPTS_LEFT], MAX_ATTEMPTS
    mov dword [WRONG_GUESSES], 0
    call calculate_word_length
    call initialize_hidden_word
    call game_loop
    
    mov eax, 1
    xor ebx, ebx
    int 0x80

calculate_word_length:
    xor ecx, ecx
    mov esi, SECRET_WORD
.count_loop:
    cmp byte [esi], 0
    je .done
    inc ecx
    inc esi
    jmp .count_loop
.done:
    mov [WORD_LENGTH], ecx
    ret

initialize_hidden_word:
    mov ecx, [WORD_LENGTH]
    mov edi, HIDDEN_WORD
    mov al, '_'
.init_loop:
    mov [edi], al
    inc edi
    loop .init_loop
    mov byte [edi], 0
    ret

game_loop:
.game_iteration:
    call display_game_state
    
    cmp dword [ATTEMPTS_LEFT], 0
    jle .game_lost
    
    call check_win_condition
    test eax, eax
    jnz .game_won
    
    call get_user_input
    call process_input
    
    jmp .game_iteration

.game_won:
    call display_game_state
    mov eax, MSG_WIN
    call print_string
    ret

.game_lost:
    call display_game_state
    mov eax, MSG_LOSE
    call print_string
    mov eax, SECRET_WORD
    call print_string
    mov eax, NEWLINE
    call print_string
    ret

display_game_state:
    mov eax, NEWLINE
    call print_string
    call display_hangman
    
    mov eax, MSG_CURRENT_WORD
    call print_string
    mov eax, HIDDEN_WORD
    call print_string
    
    mov eax, NEWLINE
    call print_string
    mov eax, NEWLINE
    call print_string
    
    mov eax, MSG_USED_LETTERS
    call print_string
    mov eax, USED_LETTERS
    call print_string
    
    mov eax, NEWLINE
    call print_string
    
    mov eax, MSG_REMAINING_ATTEMPTS
    call print_string
    
    mov eax, [ATTEMPTS_LEFT]
    add al, '0'
    mov [INPUT_BUFFER], al
    mov byte [INPUT_BUFFER + 1], 0
    mov eax, INPUT_BUFFER
    call print_string
    
    mov eax, NEWLINE
    call print_string
    
    ret

display_hangman:
    mov eax, [WRONG_GUESSES]
    cmp eax, 7
    jle .valid_stage
    mov eax, 7
.valid_stage:
    mov ebx, 113
    mul ebx
    lea eax, [HANGMAN_STAGES + eax]
    call print_string
    ret

check_win_condition:
    mov esi, HIDDEN_WORD
.check_loop:
    mov al, [esi]
    cmp al, 0
    je .win
    cmp al, '_'
    je .no_win
    inc esi
    jmp .check_loop

.win:
    mov eax, 1
    ret

.no_win:
    xor eax, eax
    ret

get_user_input:
    mov eax, MSG_INPUT_PROMPT
    call print_string
    
    mov eax, 3
    mov ebx, 0
    mov ecx, INPUT_BUFFER
    mov edx, 3
    int 0x80
    
    mov al, [INPUT_BUFFER]
    cmp al, 10
    je .newline_found
    ret
.newline_found:
    mov byte [INPUT_BUFFER], 0
    ret

process_input:
    mov al, [INPUT_BUFFER]
    
    cmp al, 0
    je .invalid_input
    cmp al, 10
    je .invalid_input
    
    cmp al, 'a'
    jl .check_upper
    cmp al, 'z'
    jg .invalid_input
    sub al, 32
    jmp .store_uppercase

.check_upper:
    cmp al, 'A'
    jl .invalid_input
    cmp al, 'Z'
    jg .invalid_input

.store_uppercase:
    mov [INPUT_BUFFER], al
    
    mov esi, USED_LETTERS
.check_used:
    cmp byte [esi], 0
    je .add_letter
    mov bl, [esi]
    cmp bl, al
    je .letter_already_used
    inc esi
    jmp .check_used

.add_letter:
    mov [esi], al
    mov byte [esi + 1], 0
    call check_letter_in_word
    test eax, eax
    jz .wrong_guess
    ret

.wrong_guess:
    dec dword [ATTEMPTS_LEFT]
    inc dword [WRONG_GUESSES]
    ret

.letter_already_used:
    mov eax, MSG_ALREADY_USED
    call print_string
    ret

.invalid_input:
    mov eax, MSG_INVALID_INPUT
    call print_string
    ret

check_letter_in_word:
    xor ecx, ecx
    mov esi, SECRET_WORD
    mov edi, HIDDEN_WORD
    mov dl, [INPUT_BUFFER]
    xor eax, eax

.search_loop:
    cmp byte [esi], 0
    je .end_search
    
    mov bl, [esi]
    cmp bl, dl
    jne .not_found
    
    mov [edi], dl
    inc eax

.not_found:
    inc esi
    inc edi
    jmp .search_loop

.end_search:
    ret

print_string:
    push eax
    push ebx
    push ecx
    push edx
    
    mov ecx, eax
    mov edx, 0
.count_chars:
    cmp byte [eax], 0
    je .print
    inc edx
    inc eax
    jmp .count_chars

.print:
    mov eax, 4
    mov ebx, 1
    int 0x80
    
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
