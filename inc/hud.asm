;===========================================================================
; hud.asm - Heads-Up Display, Status Line, Clock, and Willy Lives for MSX1
;===========================================================================

status_line_template:
    db "Items collected 000 Time  7:00am"

status_line_rem_template:
    db "Items remaining 000  Room 00    "

status_line_attrs:
    db $51, $81, $D1, $31, $71, $F1, $F1, $F1, $F1, $F1, $F1, $F1, $F1, $F1, $F1, $F1, $F1, $F1, $F1, $F1, $F1, $F1, $F1, $F1, $F1, $F1, $B1, $71, $31, $D1, $81, $51

;---------------------------------------------------------------------------
; InitHUD
; Inizializza la riga di stato in RAM, l'orologio e disegna l'HUD iniziale
;---------------------------------------------------------------------------
InitHUD:
    push hl
    push de
    push bc

    ; Copia il template della riga di stato in RAM
    ld   hl, status_line_template
    ld   de, status_line
    ld   bc, 32
    ldir

    ; Copia il template della riga rimanenti in RAM
    ld   hl, status_line_rem_template
    ld   de, status_line_remaining
    ld   bc, 32
    ldir

    ; Calcola e formatta gli item rimanenti iniziali
    ld   a, TOTAL_ITEMS
    ld   hl, items_collected
    sub  (hl)
    ld   hl, status_line_remaining + 16
    call FormatByteTo3Digits

    ; Formatta il numero della stanza corrente iniziale
    ld   a, (current_room)
    ld   hl, status_line_remaining + 26
    call FormatByteTo2Digits

    ; Inizializza l'orologio alle 07:00 AM
    ld   a, 7
    ld   (time_hours), a
    xor  a
    ld   (time_minutes), a
    ld   (time_period), a          ; 0 = AM
    ld   (game_objective_completed), a

    ; Inizializza contatore tick per l'orologio
    ld   hl, (counter)
    ld   (time_last_counter), hl

    ; Disegna le righe di stato iniziali (Righe 18 e 23)
    call Gfx_DrawStatusLineFull

    ; Disegna le icone delle vite di Willy (Righe 20-21)
    call Gfx_PrintWillyLives

    pop  bc
    pop  de
    pop  hl
    ret

;---------------------------------------------------------------------------
; Gfx_DrawStatusLineSegment
; Disegna una porzione della riga di stato a riga 18 con attributi Spectrum->MSX
; Input: C = Colonna iniziale (0..31), B = Numero di caratteri
;---------------------------------------------------------------------------
Gfx_DrawStatusLineSegment:
.seg_loop:
    push bc
    ld   e, c
    ld   d, 0
    ld   hl, status_line
    add  hl, de
    ld   a, (hl)                   ; A = Carattere ASCII

    ld   hl, status_line_attrs
    add  hl, de
    ld   d, (hl)                   ; D = Colore MSX precalcolato

    ld   b, 18                     ; Riga 18
    call VDP_PrintChar

    pop  bc
    inc  c
    djnz .seg_loop
    ret

;---------------------------------------------------------------------------
; Gfx_DrawRemainingLineSegment
; Disegna una porzione della riga items remaining all'ultima riga (Riga 23)
; Input: C = Colonna iniziale (0..31), B = Numero di caratteri
;---------------------------------------------------------------------------
Gfx_DrawRemainingLineSegment:
.rem_loop:
    push bc
    ld   e, c
    ld   d, 0
    ld   hl, status_line_remaining
    add  hl, de
    ld   a, (hl)                   ; A = Carattere ASCII

    ld   hl, status_line_attrs
    add  hl, de
    ld   d, (hl)                   ; D = Colore MSX precalcolato

    ld   b, 23                     ; Riga 23 (Ultima riga)
    call VDP_PrintChar

    pop  bc
    inc  c
    djnz .rem_loop
    ret

;---------------------------------------------------------------------------
; Gfx_DrawStatusLineFull
; Disegna l'intera riga di stato a riga 18 e la riga rimanenti a riga 23
;---------------------------------------------------------------------------
Gfx_DrawStatusLineFull:
    push af
    push bc
    push de
    push hl

    ; Aggiorna il numero della stanza corrente (Riga 23, colonne 26..27)
    ld   a, (current_room)
    ld   hl, status_line_remaining + 26
    call FormatByteTo2Digits

    ld   c, 0                      ; Colonna 0
    ld   b, 32                     ; 32 colonne
    call Gfx_DrawStatusLineSegment

    ld   c, 0                      ; Colonna 0
    ld   b, 32                     ; 32 colonne
    call Gfx_DrawRemainingLineSegment

    pop  hl
    pop  de
    pop  bc
    pop  af
    ret

;---------------------------------------------------------------------------
; FormatByteTo3Digits
; Converte un valore a 8 bit (0..255) in 3 cifre ASCII decimali nel buffer HL
; Input: A = valore numerico (0..255), HL = puntatore a 3 byte in RAM
; Output: buffer a (HL..HL+2) popolato con cifre '0'..'9'
; Modifica: A, C, HL
;---------------------------------------------------------------------------
FormatByteTo3Digits:
    ld   c, '0'
.loop100:
    cp   100
    jr   c, .done100
    sub  100
    inc  c
    jr   .loop100
.done100:
    ld   (hl), c
    inc  hl
    ld   c, '0'
.loop10:
    cp   10
    jr   c, .done10
    sub  10
    inc  c
    jr   .loop10
.done10:
    ld   (hl), c
    inc  hl
    add  a, '0'
    ld   (hl), a
    ret

;---------------------------------------------------------------------------
; FormatByteTo2Digits
; Converte un valore a 8 bit (0..99) in 2 cifre ASCII decimali nel buffer HL
; Input: A = valore numerico (0..99), HL = puntatore a 2 byte in RAM
; Output: buffer a (HL..HL+1) popolato con cifre '0'..'9'
; Modifica: A, C, HL
;---------------------------------------------------------------------------
FormatByteTo2Digits:
    ld   c, '0'
.loop10:
    cp   10
    jr   c, .done10
    sub  10
    inc  c
    jr   .loop10
.done10:
    ld   (hl), c
    inc  hl
    add  a, '0'
    ld   (hl), a
    ret

;---------------------------------------------------------------------------
; Gfx_UpdateItemsCollectedDisplay
; Formatta i contatori raccolti (Riga 18) e rimanenti (Riga 23) e aggiorna video
;---------------------------------------------------------------------------
Gfx_UpdateItemsCollectedDisplay:
    push af
    push bc
    push de
    push hl

    ; 1. Aggiorna Items collected a riga 18
    ld   a, (items_collected)
    ld   hl, status_line + 16
    call FormatByteTo3Digits

    ld   c, 16
    ld   b, 3
    call Gfx_DrawStatusLineSegment

    ; 2. Aggiorna Items remaining a riga 23
    ld   a, TOTAL_ITEMS
    ld   hl, items_collected
    sub  (hl)
    ld   hl, status_line_remaining + 16
    call FormatByteTo3Digits

    ld   c, 16
    ld   b, 3
    call Gfx_DrawRemainingLineSegment

    pop  hl
    pop  de
    pop  bc
    pop  af
    ret


;---------------------------------------------------------------------------
; Gfx_UpdateTimeDisplay
; Formatta e visualizza l'orologio ("Time  H:MMam") a riga 18, colonne 25..31
;---------------------------------------------------------------------------
Gfx_UpdateTimeDisplay:
    push af
    push bc
    push de
    push hl

    ; Formatta le ore (time_hours: 1..12)
    ld   a, (time_hours)
    cp   10
    jr   c, .single_digit_hour

    ; Due cifre (10, 11, 12)
    ld   a, '1'
    ld   (status_line + 25), a
    ld   a, (time_hours)
    sub  10
    add  a, '0'
    ld   (status_line + 26), a
    jr   .hours_done

.single_digit_hour:
    ld   a, ' '
    ld   (status_line + 25), a
    ld   a, (time_hours)
    add  a, '0'
    ld   (status_line + 26), a

.hours_done:
    ; Due punti (:)
    ld   a, ':'
    ld   (status_line + 27), a

    ; Formatta i minuti (time_minutes: 0..59)
    ld   a, (time_minutes)
    ld   c, 0
.loop10_min:
    cp   10
    jr   c, .done10_min
    sub  10
    inc  c
    jr   .loop10_min
.done10_min:
    ld   e, a                      ; Unità dei minuti
    ld   a, c
    add  a, '0'
    ld   (status_line + 28), a     ; Decine dei minuti
    ld   a, e
    add  a, '0'
    ld   (status_line + 29), a     ; Unità dei minuti

    ; Suffisso "am" / "pm"
    ld   a, (time_period)
    or   a
    jr   nz, .is_pm
    ld   a, 'a'
    jr   .suffix_done
.is_pm:
    ld   a, 'p'
.suffix_done:
    ld   (status_line + 30), a
    ld   a, 'm'
    ld   (status_line + 31), a

    ; Ridisegna l'orologio a riga 18, colonne 25..31
    ld   c, 25
    ld   b, 7
    call Gfx_DrawStatusLineSegment

    pop  hl
    pop  de
    pop  bc
    pop  af
    ret


;---------------------------------------------------------------------------
; Time_UpdateClock
; Gestisce lo scorrimento del tempo di gioco.
; 1 minuto di gioco = 40.0 secondi reali = 2000 tick a 50Hz.
; Se l'orologio raggiunge le 12:00 AM senza obiettivo completato, scatena Game Over.
;---------------------------------------------------------------------------
Time_UpdateClock:
    ld   hl, (counter)
    ld   de, (time_last_counter)
    or   a
    sbc  hl, de
    ld   de, CLOCK_TICKS_PER_MINUTE
    or   a
    sbc  hl, de
    ret  c                         ; Non ancora trascorso un minuto

    ; Aggiorna contatore
    ld   hl, (time_last_counter)
    ld   de, CLOCK_TICKS_PER_MINUTE
    add  hl, de
    ld   (time_last_counter), hl

    ; Incrementa minuti
    ld   a, (time_minutes)
    inc  a
    cp   60
    jr   c, .minutes_ok

    xor  a
    ld   (time_minutes), a
    ld   a, (time_hours)
    inc  a
    cp   12
    jr   z, .toggle_period
    cp   13
    jr   c, .hours_ok
    ld   a, 1
    jr   .hours_ok

.toggle_period:
    push af
    ld   a, (time_period)
    xor  1                         ; Commuta AM <-> PM
    ld   (time_period), a
    pop  af

.hours_ok:
    ld   (time_hours), a
    jr   .update_display

.minutes_ok:
    ld   (time_minutes), a

.update_display:
    call Gfx_UpdateTimeDisplay

    ; Controlla se obiettivo completato
    ld   a, (game_objective_completed)
    or   a
    ret  nz

    ; Controlla mezzanotte (12:00 AM) -> Game Over per tempo scaduto!
    ld   a, (time_period)
    or   a
    ret  nz                        ; Periodo PM -> non è mezzanotte
    ld   a, (time_hours)
    cp   12
    ret  nz
    ld   a, (time_minutes)
    or   a
    ret  nz

    ; Mezzanotte raggiunta!
    IF ENABLE_GAME_OVER_RESTART != 0
    jp   TriggerGameOver
    ENDIF
    ret

LifeColorsTable:
    db $40 | YELLOW, $40 | CYAN, $40 | GREEN, $40 | MAGENTA, $40 | RED, $40 | BLUE, $40 | WHITE

;---------------------------------------------------------------------------
; Gfx_PrintWillyLives
; Disegna o cancella le icone delle vite di Willy (fino a 7) nelle righe 20-21
;---------------------------------------------------------------------------
Gfx_PrintWillyLives:
    push hl
    push bc
    push de
    push af

    ld   b, 7                  ; 7 slot (1..7)
    ld   c, 0                  ; Colonna iniziale (0, 2, 4, 6, 8, 10, 12)
    ld   hl, LifeColorsTable
.life_slot_loop:
    ld   a, 8
    sub  b                     ; A = slot index (1..7)
    ld   e, a
    ld   a, (willy_lives)
    cp   e
    jr   c, .erase_slot

    ld   a, (hl)               ; Colore
    call Gfx_DrawWillyLifeIcon
    jr   .next_slot

.erase_slot:
    call Gfx_EraseWillyLifeIcon

.next_slot:
    inc  hl
    inc  c
    inc  c                     ; Colonna += 2
    djnz .life_slot_loop

    pop  af
    pop  de
    pop  bc
    pop  hl
    ret

;---------------------------------------------------------------------------
; Gfx_DrawWillyLifeIcon
; Disegna una singola icona di vita (testa a Row 20, corpo animato a Row 21)
; Input: C = Colonna (0..31), A = Attributo colore Spectrum
;---------------------------------------------------------------------------
Gfx_DrawWillyLifeIcon:
    push bc
    push de
    push hl

    ld   d, a                      ; D = Attributo colore
    ld   e, c                      ; E = Colonna

    ; Calcola X pixel = E * 8
    ld   a, e
    add  a, a
    add  a, a
    add  a, a
    ld   c, a                      ; C = X pixel

    push de
    push bc

    ; 1. Cancella testa (Row 20, Y=160) e corpo (Row 21, Y=168)
    ld   b, 160
    call Gfx_ClearPixelSprite8x8
    ld   b, 168
    call Gfx_ClearPixelSprite8x8

    ; 2. Disegna la testa a Row 20 (Y=160)
    ld   b, 160
    ld   ix, Willy + (0 * 8)       ; 1° tile: HEAD_GRAPH_RIGHT
    call Gfx_DrawPixelSprite8x8

    ; 3. Disegna il corpo a Row 21 (Y=168)
    ; Calcola frame animazione
    IF ENABLE_ANIMATE_LIVES != 0
    ld   a, (counter)
    rrca
    rrca
    rrca
    and  3                         ; 0..3
    cp   3
    jr   nz, .not_3
    ld   a, 1                      ; Ciclo: 0, 1, 2, 1
.not_3:
    inc  a                         ; Offset frame corpo: 1, 2, 3
    ELSE
    ld   a, 1
    ENDIF

    ; IX = Willy + (A * 8)
    add  a, a                      ; *2
    add  a, a                      ; *4
    add  a, a                      ; *8
    ld   e, a
    ld   d, 0
    ld   ix, Willy
    add  ix, de

    pop  bc
    push bc                        ; C = X pixel
    ld   b, 168
    call Gfx_DrawPixelSprite8x8
    pop  bc
    pop  de

    ; 4. Imposta i colori per testa e corpo nel Pattern Color Table
    ld   a, d
    call VDP_SpectrumAttrToMSXColor
    ld   d, a                      ; D = Colore MSX (Ink/Paper)

    ; Colore testa: Row 20, Col E
    ld   b, 20
    ld   c, e
    call VDP_SetCellColor

    ; Colore corpo: Row 21, Col E
    ld   b, 21
    call VDP_SetCellColor

    pop  hl
    pop  de
    pop  bc
    ret

;---------------------------------------------------------------------------
; Gfx_EraseWillyLifeIcon
; Cancella l'icona di una vita alla colonna specificata (Righe 20 e 21)
; Input: C = Colonna (0..31)
;---------------------------------------------------------------------------
Gfx_EraseWillyLifeIcon:
    push bc
    push de
    ld   e, c
    ld   a, e
    add  a, a
    add  a, a
    add  a, a
    ld   c, a                      ; C = X pixel

    ld   b, 160                    ; Row 20
    call Gfx_ClearPixelSprite8x8
    ld   b, 168                    ; Row 21
    call Gfx_ClearPixelSprite8x8

    ; Azzera colori
    ld   d, $11                    ; Nero su Nero
    ld   b, 20
    ld   c, e
    call VDP_SetCellColor
    ld   b, 21
    call VDP_SetCellColor

    pop  de
    pop  bc
    ret

;---------------------------------------------------------------------------
; Gfx_ClearPixelSprite8x8
; Pulisce (azzera) una cella 8x8 in VRAM SCREEN 2
; Input: B = Y pixel, C = X pixel
;---------------------------------------------------------------------------
Gfx_ClearPixelSprite8x8:
    push bc
    push de
    push hl

    ; Calcola indirizzo PGT: H = B / 8, L = (C / 8) * 8
    ld   a, b
    srl  a
    srl  a
    srl  a
    ld   h, a                      ; H = Row (0..23)

    ld   a, c
    and  $F8
    ld   l, a                      ; L = Col * 8

    call VDP_SetWriteAddress       ; Imposta indirizzo PGT

    ld   c, VDP_DATA
    ld   b, 8
    xor  a
.clear_pat_loop:
    out  (c), a
    djnz .clear_pat_loop

    pop  hl
    pop  de
    pop  bc
    ret

;---------------------------------------------------------------------------
; VDP_SetCellColor
; Imposta gli 8 byte di colore per una cella (Row B, Col C) in PCT
; Input: B = Row (0..23), C = Col (0..31), D = Colore MSX (Ink/Paper)
;---------------------------------------------------------------------------
VDP_SetCellColor:
    push bc
    push de
    push hl

    ld   a, b
    or   $20                       ; Set bit 5 per PCT ($2000..$37FF)
    ld   h, a

    ld   a, c
    rlca
    rlca
    rlca
    and  $F8
    ld   l, a

    call VDP_SetWriteAddress

    ld   c, VDP_DATA
    ld   b, 8
.col_loop:
    out  (c), d
    djnz .col_loop

    pop  hl
    pop  de
    pop  bc
    ret
