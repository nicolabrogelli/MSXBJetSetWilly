;===========================================================================
; player.asm - Willy player logic, movement, animation and rendering for MSX1
;===========================================================================

; -------------------------------------------------------------------
; MovePlayer
; Gestisce il movimento orizzontale del player (Willy)
; Input: D = stato dei controlli (bit 0 = sinistra, bit 1 = destra)
; -------------------------------------------------------------------
MovePlayer:
    ; Se in aria, usa la direzione bloccata al momento del salto (jump_dir)
    ld   a, (on_ground)
    or   a
    jr   nz, .on_ground_check

    ld   a, (jump_dir)
    or   a
    ret  z                  ; Salto verticale -> nessun movimento orizzontale

    ; Resetta il flag di aggiornamento movimento
    ld   hl, flags
    res  0, (hl)

    ld   bc, (PlayerPos)
    cp   1
    jr   z, movePlayer_left
    cp   2
    jr   z, movePlayer_right
    ret

.on_ground_check:
    ; Se a terra, muoviti solo se c'è input (bit 0 di flags)
    ld   hl, flags
    bit  0, (hl)
    ret  z

    res  0, (hl)
    ld   bc, (PlayerPos)

.ground_input:
    bit  1, d
    jr   nz, movePlayer_right
    bit  0, d
    ret  z

; ===============================================================
; MOVIMENTO A SINISTRA
; ===============================================================
movePlayer_left:
    ; Impedisci lo spostamento a sinistra se Willy è sul conveyor e il conveyor va a destra
    call CheckWillyOnConveyor
    jr   nc, .continue_left
    ld   a, (conveyor_dir)
    or   a
    ret  nz

.continue_left:
    ld   a, (on_ground)
    or   a
    jr   z, .air_left
    ld   a, (player_speed)
    jr   .speed_left_ok
.air_left:
    ld   a, 2
    ld   hl, jump_frame
    bit  0, (hl)
    jr   z, .speed_left_ok
    inc  a                  ; Alterna 2 e 3 px per frame (media 2.5 px/frame)
.speed_left_ok:
    ld   e, a

    ld   a, c
    sub  e

    ; Limite sinistro
    cp   PLAYER_MIN_X
    jr   c, .clamp_left

    push bc
    ld   c, a
    call CheckWillyWallCollision
    pop  bc
    jr   c, save_x

    ld   a, c
    sub  e
    ld   c, a
    jr   save_x

.clamp_left:
    ; Controlla se c'è una stanza a sinistra
    ld   a, (room_exit_left)
    cp   $FF
    jr   z, .no_left_transition

    ld   c, PLAYER_MAX_X
    jp   TriggerRoomChange

.no_left_transition:
    push bc
    ld   c, PLAYER_MIN_X
    call CheckWillyWallCollision
    pop  bc
    jr   c, save_x
    ld   c, PLAYER_MIN_X
    jr   save_x

; ===============================================================
; MOVIMENTO A DESTRA
; ===============================================================
movePlayer_right:
    ; Impedisci spostamento a destra se il conveyor va a sinistra
    call CheckWillyOnConveyor
    jr   nc, .continue_right
    ld   a, (conveyor_dir)
    or   a
    ret  z

.continue_right:
    ld   a, (on_ground)
    or   a
    jr   z, .air_right
    ld   a, (player_speed)
    jr   .speed_right_ok
.air_right:
    ld   a, 2
    ld   hl, jump_frame
    bit  0, (hl)
    jr   z, .speed_right_ok
    inc  a
.speed_right_ok:
    ld   e, a

    ld   a, c
    add  a, e

    ; Limite destro
    cp   PLAYER_MAX_X
    jr   z, .ok_right
    jr   nc, .clamp_right

.ok_right:
    push bc
    add  a, 7
    ld   c, a
    call CheckWillyWallCollision
    pop  bc
    jr   c, save_x

    ld   a, c
    add  a, e
    ld   c, a
    jr   save_x

.clamp_right:
    ld   a, (room_exit_right)
    cp   $FF
    jr   z, .no_right_transition

    ld   c, PLAYER_MIN_X
    jp   TriggerRoomChange

.no_right_transition:
    push bc
    ld   a, PLAYER_MAX_X
    add  a, 7
    ld   c, a
    call CheckWillyWallCollision
    pop  bc
    jr   c, save_x
    ld   c, PLAYER_MAX_X

; ===============================================================
; Salvataggio coordinate e aggiornamento animazione
; ===============================================================
save_x:
    ld   (PlayerPos), bc

movePlayer_print:
    ld   a, (body_state)
    inc  a
    cp   3
    jr   nz, .save_state
    ld   a, 0
.save_state:
    ld   (body_state), a
    ret

; -------------------------------------------------------------------
; LoadPositionPlayeinRoom
; Inizializza la posizione di Willy dalle coordinate di default della stanza (OFFSET_POS_WILLY)
; -------------------------------------------------------------------
LoadPositionPlayeinRoom:
    ld   hl, (room_ptr)
    ld   de, OFFSET_POS_WILLY
    add  hl, de
    ld   c, (hl)           ; C = X iniziale
    inc  hl
    ld   b, (hl)           ; B = Y iniziale
    ld   (PlayerPos), bc
    ld   (PlayerPosOld), bc
    ret

; -------------------------------------------------------------------
; InitRoomEntryPositions
; Popola la tabella room_entry_positions (TOTAL_ROOMS stanze) con le coordinate
; di default di ciascuna stanza all'avvio del gioco.
; -------------------------------------------------------------------
InitRoomEntryPositions:
    ; Salva banco corrente
    ld   a, (current_bank_page2)
    push af

    ; 1. Elabora stanze 00..29 nel Banco 1
    ld   a, 1
    call Mapper_SetBankPage2
    ld   hl, RoomsListTable
    ld   de, room_entry_positions
    ld   b, 30
.loop_bank1:
    push bc
    push de
    ld   e, (hl)
    inc  hl
    ld   d, (hl)
    inc  hl
    push hl

    ld   hl, OFFSET_POS_WILLY
    add  hl, de
    ld   c, (hl)           ; X
    inc  hl
    ld   b, (hl)           ; Y

    pop  hl
    pop  de
    ld   a, c
    ld   (de), a
    inc  de
    ld   a, b
    ld   (de), a
    inc  de

    pop  bc
    djnz .loop_bank1

    ; 2. Elabora stanze 30..58 nel Banco 2
    ld   a, 2
    call Mapper_SetBankPage2
    ld   b, 29
.loop_bank2:
    push bc
    push de
    ld   e, (hl)
    inc  hl
    ld   d, (hl)
    inc  hl
    push hl

    ld   hl, OFFSET_POS_WILLY
    add  hl, de
    ld   c, (hl)           ; X
    inc  hl
    ld   b, (hl)           ; Y

    pop  hl
    pop  de
    ld   a, c
    ld   (de), a
    inc  de
    ld   a, b
    ld   (de), a
    inc  de

    pop  bc
    djnz .loop_bank2

    ; Ripristina banco precedente
    pop  af
    call Mapper_SetBankPage2
    ret

; -------------------------------------------------------------------
; Gfx_PrintPlayer
; Disegna lo sprite di Willy a video (in software su SCREEN 2)
; -------------------------------------------------------------------
Gfx_PrintPlayer:
    push ix
    push de
    push hl
    push bc

    ; Controlla se la stanza è The Nightmare Room
    ld   a, (current_room)
    cp   ROOM_NIGHTMARE_ROOM
    jr   nz, .draw_normal_willy

    ; --- THE NIGHTMARE ROOM: Sprite Maiale (16x16) ---
    ld   a, (direction)
    cp   1
    jr   nz, .maiale_right

    ld   hl, MaialeSpriteLeft
    jr   .calc_maiale_frame

.maiale_right:
    ld   hl, MaialeSpriteRight

.calc_maiale_frame:
    ld   a, (body_state)
    and  3
    add  a, a              ; *2
    add  a, a              ; *4
    add  a, a              ; *8
    add  a, a              ; *16
    add  a, a              ; *32
    ld   e, a
    ld   d, 0
    add  hl, de
    push hl
    pop  ix

    ld   bc, (PlayerPos)
    call Gfx_DrawPixelSprite16x16
    jr   .done_print

.draw_normal_willy:
    ; --- STANDARD WILLY (8x16 = testa 8x8 + corpo 8x8) ---
    ; 1. Testa
    ld   a, (direction)
    cp   1
    jr   nz, .right_head

    ld   ix, Willy + (4 * 8)   ; HEAD_GRAPH_LEFT
    jr   .draw_head

.right_head:
    ld   ix, Willy + (0 * 8)   ; HEAD_GRAPH_RIGHT

.draw_head:
    ld   bc, (PlayerPos)
    call Gfx_DrawPixelSprite8x8

    ; 2. Corpo
    ld   a, (direction)
    cp   1
    jr   nz, .right_body

    ; Corpo a sinistra (tile 5, 6, 7)
    ld   a, (body_state)
    add  a, 5
    add  a, a              ; *2
    add  a, a              ; *4
    add  a, a              ; *8
    ld   e, a
    ld   d, 0
    ld   ix, Willy
    add  ix, de
    jr   .draw_body

.right_body:
    ; Corpo a destra (tile 1, 2, 3)
    ld   a, (body_state)
    add  a, 1
    add  a, a              ; *2
    add  a, a              ; *4
    add  a, a              ; *8
    ld   e, a
    ld   d, 0
    ld   ix, Willy
    add  ix, de

.draw_body:
    ld   bc, (PlayerPos)
    ld   a, b
    add  a, 8
    ld   b, a              ; PlayerY + 8
    call Gfx_DrawPixelSprite8x8

.done_print:
    pop  bc
    pop  hl
    pop  de
    pop  ix
    ret

; -------------------------------------------------------------------
; Gfx_UpdatePlayer
; Cancella e ridisegna Willy solo se mosso, animato, o sovrascritto
; -------------------------------------------------------------------
Gfx_UpdatePlayer:
    push bc
    push de
    push hl

    ; 1. Determina se Willy deve essere visibile in questo frame:
    ; Se willy_safety_timer == 0 -> sempre visibile
    ; Se willy_safety_timer > 0 -> visibile solo se (counter & 4) != 0
    ld   a, (willy_safety_timer)
    or   a
    jr   z, .target_visible

    ld   a, (counter)
    and  4
    jr   nz, .target_visible

    ; --- TARGET: INVISIBILE (fase off del lampeggio durante safety timer) ---
    ; Se Willy è attualmente a video (player_drawn_pos+1 != $FF), cancellalo
    ld   a, (player_drawn_pos+1)
    cp   $FF
    jr   z, .invisible_done       ; già cancellato, non fare nulla

    call .erase_player_at_drawn_pos
    ld   a, $FF
    ld   (player_drawn_pos+1), a   ; segna come NON a video

.invisible_done:
    pop  hl
    pop  de
    pop  bc
    ret

    ; --- TARGET: VISIBILE ---
.target_visible:
    ; Se Willy non è a video (player_drawn_pos+1 == $FF), disegnalo subito
    ld   a, (player_drawn_pos+1)
    cp   $FF
    jr   z, .draw_and_update_state

    ; Willy è già a video. Controlla se si è mosso o se l'animazione/direzione è cambiata
    ld   bc, (PlayerPos)
    ld   de, (player_drawn_pos)
    ld   a, b
    cp   d
    jr   nz, .moved_or_changed
    ld   a, c
    cp   e
    jr   nz, .moved_or_changed

    ld   a, (direction)
    ld   hl, player_old_dir
    cp   (hl)
    jr   nz, .moved_or_changed

    ld   a, (body_state)
    ld   hl, player_old_body
    cp   (hl)
    jr   nz, .moved_or_changed

    ; Willy non si è mosso. Controlla se deve essere ridisegnato per sovrapposizione nemico
    ld   a, (willy_needs_redraw)
    or   a
    jr   z, .no_change

    ; Sovrapposizione nemico: ridisegna Willy sopra al nemico/sfondo (senza cancellare)
    call Gfx_PrintPlayer
    xor  a
    ld   (willy_needs_redraw), a
    jr   .no_change

.moved_or_changed:
    ; Cancella Willy dalla vecchia posizione
    call .erase_player_at_drawn_pos

.draw_and_update_state:
    ; Disegna Willy nella posizione corrente
    call Gfx_PrintPlayer

    ld   bc, (PlayerPos)
    ld   (player_drawn_pos), bc
    ld   a, (direction)
    ld   (player_old_dir), a
    ld   a, (body_state)
    ld   (player_old_body), a
    xor  a
    ld   (willy_needs_redraw), a

.no_change:
    pop  hl
    pop  de
    pop  bc
    ret

; Helper interno per cancellare Willy dalla posizione (player_drawn_pos)
.erase_player_at_drawn_pos:
    ld   a, (current_room)
    cp   ROOM_NIGHTMARE_ROOM
    jr   nz, .erase_normal

    ; In The Nightmare Room cancella Maiale (16x16)
    ld   bc, (player_drawn_pos)
    jp   Gfx_ErasePixelSprite16x16

.erase_normal:
    ld   bc, (player_drawn_pos)
    call Gfx_ErasePixelSprite8x8    ; Testa
    ld   bc, (player_drawn_pos)
    ld   a, b
    add  a, 8
    ld   b, a
    jp   Gfx_ErasePixelSprite8x8    ; Corpo
