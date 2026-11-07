;===========================================================================
; input.asm - MSX Keyboard & Joystick Input Driver for Jet Set Willy
; Supports:
; - MSX Arrow keys (Left, Right) + Space (Jump)
; - MSX Joystick Port 1 & Port 2 (Left, Right, Trigger A/B = Jump)
; - Debug keys: Q (Next Room), A (Prev Room)
;===========================================================================

;---------------------------------------------------------------------------
; Input_CheckCtrl
; Legge tastiera e joystick MSX e popola il registro D con i controlli
; Output:
;   D = bitmask:
;       bit 0 -> Sinistra (Freccia Sinistra / Joystick Sinistra)
;       bit 1 -> Destra (Freccia Destra / Joystick Destra)
;       bit 2 -> Salto (Barra Spaziatrice / Joystick Trigger)
;---------------------------------------------------------------------------
Input_CheckCtrl:
    xor  a
    ld   (current_input_dir), a

    IF ENABLE_ROOM_SKIP_KEYS != 0
    ; --- Controllo Tasto Q (Stanza Successiva) ---
    ; Row 4, Bit 6 = Q
    ld   a, 4
    call SNSMAT
    bit  6, a
    jr   nz, .q_not_pressed

    ; Q è premuto
    ld   a, (q_prev)
    or   a
    jr   nz, .q_handled
    ld   a, 1
    ld   (q_prev), a
    pop  hl                    ; Rimuove indirizzo di ritorno di Input_CheckCtrl
    jp   PerformRoomChangeNext ; Salta al cambio stanza avanti
.q_not_pressed:
    xor  a
    ld   (q_prev), a
.q_handled:

    ; --- Controllo Tasto A (Stanza Precedente) ---
    ; Row 2, Bit 6 = A
    ld   a, 2
    call SNSMAT
    bit  6, a
    jr   nz, .a_not_pressed

    ; A è premuto
    ld   a, (a_prev)
    or   a
    jr   nz, .a_handled
    ld   a, 1
    ld   (a_prev), a
    pop  hl
    jp   PerformRoomChangePrev ; Salta al cambio stanza indietro
.a_not_pressed:
    xor  a
    ld   (a_prev), a
.a_handled:
    ENDIF

    ; --- Lettura Movimento (Sinistra / Destra / Salto) ---
    ld   d, 0                  ; Azzera maschera output D

    ; Legge Row 8 (Frecce e Spazio):
    ; Bit 0 = Space, Bit 4 = Left, Bit 7 = Right
    ld   a, 8
    call SNSMAT
    ld   b, a                  ; B = Row 8

    ; Controllo Sinistra: Freccia Sinistra (Row 8, Bit 4 = 0)
    bit  4, b
    jr   nz, .check_right
    set  0, d                  ; Sinistra attivo

.check_right:
    ; Controllo Destra: Freccia Destra (Row 8, Bit 7 = 0)
    bit  7, b
    jr   nz, .check_jump
    set  1, d                  ; Destra attivo

.check_jump:
    ; Controllo Salto: Barra Spaziatrice (Row 8, Bit 0 = 0)
    bit  0, b
    jr   nz, .check_joysticks
    set  2, d                  ; Salto attivo

.check_joysticks:
    ; Controlla Joystick Porta 1
    ld   a, 1
    call .read_joy_port

    ; Controlla Joystick Porta 2
    ld   a, 2
    call .read_joy_port

.process_direction:
    ; Se Willy si trova in aria (on_ground == 0), la direzione è bloccata per tutta la durata del salto:
    ; non aggiornare direction né current_input_dir da tastiera o joystick
    ld   a, (on_ground)
    or   a
    jr   nz, .ground_dir_input

    ld   hl, flags
    res  0, (hl)
    jr   .check_jump_edge

.ground_dir_input:
    ; Aggiorna direction (1 = Sinistra, 2 = Destra)
    bit  0, d
    jr   z, .not_left
    ld   a, 1
    ld   (direction), a
    ld   (current_input_dir), a
    ld   hl, flags
    set  0, (hl)               ; Movimento rilevato
    jr   .check_jump_edge

.not_left:
    bit  1, d
    jr   z, .not_right
    ld   a, 2
    ld   (direction), a
    ld   (current_input_dir), a
    ld   hl, flags
    set  0, (hl)               ; Movimento rilevato
    jr   .check_jump_edge

.not_right:
    ld   hl, flags
    res  0, (hl)               ; Nessun movimento orizzontale

.check_jump_edge:
    ; Rilevamento fronte di salita (edge detection) per il salto
    bit  2, d
    jr   z, .jump_released

    ld   a, (jump_prev)
    or   a
    jr   nz, .jump_hold
    ld   a, 1
    ld   (jump_pressed), a     ; Salto appena premuto
    ld   (jump_prev), a
    ret

.jump_hold:
    xor  a
    ld   (jump_pressed), a
    ret

.jump_released:
    xor  a
    ld   (jump_pressed), a
    ld   (jump_prev), a
    ret

;---------------------------------------------------------------------------
; .read_joy_port
; Helper: legge direzione e trigger del joystick per la porta in A (1 o 2)
; Input:
;   A = porta joystick (1 o 2)
; Output:
;   D aggiornato con bit 0 (Sinistra), bit 1 (Destra), bit 2 (Salto)
; Registri modificati: A, C (preserva DE)
;---------------------------------------------------------------------------
.read_joy_port:
    ld   c, a                  ; C = porta (1 o 2)
    push de
    call GTSTCK                ; A = direzione (0..8)
    pop  de

    ; Controllo Sinistra: 6 <= A <= 8 (6=Sud-Ovest, 7=Ovest, 8=Nord-Ovest)
    cp   6
    jr   c, .joy_chk_right
    cp   9
    jr   nc, .joy_chk_right
    set  0, d                  ; Sinistra attivo
    jr   .joy_chk_trigger

.joy_chk_right:
    ; Controllo Destra: 2 <= A <= 4 (2=Nord-Est, 3=Est, 4=Sud-Est)
    cp   2
    jr   c, .joy_chk_trigger
    cp   5
    jr   nc, .joy_chk_trigger
    set  1, d                  ; Destra attivo

.joy_chk_trigger:
    ; Se il salto è già attivo, non serve controllare i trigger
    bit  2, d
    ret  nz

    push de
    ld   a, c                  ; A = porta (1 o 2)
    call GTTRIG                ; Trigger A
    pop  de
    or   a
    jr   nz, .joy_trigger_on

    ; Controlla anche Trigger B (A = porta + 2: 3 per porta 1, 4 per porta 2)
    ld   a, c
    add  a, 2
    push de
    call GTTRIG                ; Trigger B
    pop  de
    or   a
    ret  z

.joy_trigger_on:
    set  2, d                  ; Salto attivo
    ret

    IF ENABLE_ROOM_SKIP_KEYS != 0
;---------------------------------------------------------------------------
; PerformRoomChangeNext / PerformRoomChangePrev
; Scorre ciclicamente alla stanza successiva (Q) o precedente (A)
;---------------------------------------------------------------------------
PerformRoomChangeNext:
    ld   a, (current_room)
    inc  a
    cp   TOTAL_ROOMS
    jr   c, PerformRoomChangeApply
    xor  a
    jr   PerformRoomChangeApply

PerformRoomChangePrev:
    ld   a, (current_room)
    sub  1
    jr   nc, PerformRoomChangeApply
    ld   a, TOTAL_ROOMS - 1

PerformRoomChangeApply:
    ld   (current_room), a
    ; Commentato questo codice perchè ridondante
    ;push af
    ;call Mapper_SelectRoomBank
    ;pop  af
    ld   e, a
    ld   d, 0
    ld   hl, RoomsListTable
    add  hl, de
    add  hl, de
    ld   e, (hl)
    inc  hl
    ld   d, (hl)
    ld   (room_ptr), de

    ; Reset variabili di transizione e fisica
    xor  a
    ld   (transition_active), a
    ld   (velocity_y), a
    ld   (jump_pressed), a
    ld   (jump_frame), a
    ld   (coyote_timer), a
    ld   (jump_dir), a
    ld   (ramp_entry_guard), a
    ld   a, 1
    ld   (on_ground), a
    ld   a, RESPAWN_SAFETY_TIME
    ld   (willy_safety_timer), a

    jp   LoadRoomAndRestart
    ENDIF

