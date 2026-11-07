;===========================================================================
; game.asm - Game Loop, Transitions, Life/Death, Screens & Victory for MSX1
;===========================================================================

title_str_1:        db "   WAKE UP WILLY    "; db "   JET SET WILLY    " 
title_str_2:        db "     THE MSX ADVENTURE     " ;db "ORIGINALLY BY MATTHEW SMITH"
title_str_sep:      db "----------------------------"
title_str_goal:     db "COLLECT ALL ITEMS IN MANSION"
title_str_start:    db "> > PRESS ENTER TO START < <"
title_str_ctrl_hdr: db "CONTROLS:"
;title_str_ctrl_1:   db "O: LEFT       P: RIGHT"
title_str_ctrl_1:   db "ARROWS:MOVE SPACE:JUMP"
;title_str_ctrl_2:   db "Z: JUMP   ENTER: START"
title_str_ctrl_2:   db "ENTER: START          "
title_str_credit:   db "2026 8BIT SOFTWARE PROJECT"
title_str_standard: db "< WILLY: STANDARD >"
title_str_pyjama:   db "< WILLY: PYJAMAS  >"

game_over_str:      db "GAME OVER"

play_again_str:     db " CONTINUE? (Y/N) "

victory_str_1:      db "CONGRATULATIONS!"
victory_str_2:      db "WILLY HAS CLEANED THE MANSION!"
victory_str_3:      db "NOW HE CAN GO TO BED!"

;---------------------------------------------------------------------------
; VDP_ClearScreenBlack
; Pulisce completamente lo schermo SCREEN 2 a nero
;---------------------------------------------------------------------------
VDP_ClearScreenBlack:
    push af
    push bc
    push de
    push hl
    ; 1. Pulisci PGT (6144 byte da $0000)
    ld   hl, VRAM_PGT
    ld   bc, $1800
    xor  a
    call FILVRM

    ; 2. Pulisci PCT (6144 byte da $2000) con colore nero su nero ($11)
    ld   hl, VRAM_PCT
    ld   bc, $1800
    ld   a, $11
    call FILVRM

    pop  hl
    pop  de
    pop  bc
    pop  af
    ret

;---------------------------------------------------------------------------
; ShowTitleScreen
PrintStringTable:
    ; HL = tabella: db Row, Col, Len, Color, dw StrPtr. Termina con $FF
.pst_loop:
    ld   a, (hl)
    cp   $FF
    ret  z
    ld   b, a
    inc  hl
    ld   c, (hl)
    inc  hl
    ld   e, (hl)
    inc  hl
    ld   d, (hl)
    inc  hl
    push hl
    ld   a, (hl)
    inc  hl
    ld   h, (hl)
    ld   l, a
    call VDP_PrintString
    pop  hl
    inc  hl
    inc  hl
    jr   .pst_loop

TitleTable1:
    db 1, 6, 20, $A1
    dw title_str_1
    db 3, 2, 27, $71
    dw title_str_2
    db 4, 2, 28, $51
    dw title_str_sep
    db $FF

TitleTable2:
    db 10, 2, 28, $31
    dw title_str_goal
    db 12, 2, 28, $B1
    dw title_str_start
    db 14, 2, 28, $51
    dw title_str_sep
    db 15, 11, 9, $F1
    dw title_str_ctrl_hdr
    db 16, 5, 22, $B1
    dw title_str_ctrl_1
    db 17, 5, 22, $B1
    dw title_str_ctrl_2
    db 19, 2, 28, $51
    dw title_str_sep
    db 22, 3, 26, $71
    dw title_str_credit
    db $FF

GameOverTable:
    db 5, 11, 9, $61
    dw game_over_str
    db 8, 7, 17, $B1
    dw play_again_str
    db $FF

VictoryTable:
    db 6, 8, 16, $B1
    dw victory_str_1
    db 9, 1, 30, $F1
    dw victory_str_2
    db 12, 5, 21, $71
    dw victory_str_3
    db $FF

;---------------------------------------------------------------------------
; ShowTitleScreen
; Schermata iniziale: disegna titolo, comandi e attende SPACE o FIRE
;---------------------------------------------------------------------------
ShowTitleScreen:
    ; Imposta Pagina 2 sul Banco 3 (Sprite) per la schermata iniziale
    ld   a, 3
    call Mapper_SetBankPage2

    ; Imposta bordo a nero e pulisci schermo
    ld   a, MSX_BLACK
    call VDP_SetBorderColor
    call VDP_ClearScreenBlack

    ld   a, 1
    ld   (game_over_active), a

    ; Disegna banner e informazioni
    ld   hl, TitleTable1
    call PrintStringTable

    ; Copia in RAM lo sprite selezionato e disegna Willy a X=104, Y=56
    call Title_LoadWillySprite
    call Title_DrawWilly

    ; Una direzione tenuta premuta entrando nel titolo non deve cambiare sprite
    ld   a, 1
    ld   (title_dir_prev), a

    ; Disegna Maria / VecchiaSprite a X=136, Y=56
    ld   bc, $3888
    ld   ix, VecchiaSprite
    call Gfx_DrawPixelSprite16x16
    ld   bc, $3888
    ld   a, YELLOW | $40
    call Gfx_SetEnemyColorAttributes

    ld   hl, TitleTable2
    call PrintStringTable
    call Title_PrintSpriteOption

    ; Un tasto ancora premuto (es. dal Game Over) non deve avviare la partita
.title_wait_release:
    ei
    halt
    call Title_IsStartPressed
    jr   c, .title_wait_release

    ; Ciclo attesa pressione tasto (Space, Return, Joystick Trigger)
.title_wait_loop:
    ei
    halt

    call Title_CheckSpriteToggle

    ; Lampeggia "PRESS SPACE / FIRE KEY"
    ld   d, $B1
    ld   a, (counter)
    and  16
    jr   z, .blink_on
    ld   d, $71
.blink_on:
    ld   hl, title_str_start
    ld   b, 12
    ld   c, 2
    ld   e, 28
    call VDP_PrintString

    call Title_IsStartPressed
    jr   nc, .title_wait_loop

    ; Pulisci schermo e avvia la partita
    call VDP_ClearScreenBlack
    call ResetFullGameState
    jp   LoadRoomAndRestart

;---------------------------------------------------------------------------
; Title_IsStartPressed
; Output: Carry = premuto Space, Return o un pulsante dei joystick
;---------------------------------------------------------------------------
Title_IsStartPressed:
    ; Controlla Space (Row 8, Bit 0)
    ld   a, 8
    call SNSMAT
    bit  0, a
    jr   z, .pressed

    ; Controlla Return (Row 7, Bit 7)
    ld   a, 7
    call SNSMAT
    bit  7, a
    jr   z, .pressed

    ; Controlla Joystick 1 Trigger (Trigger A e B)
    ld   a, 1
    call GTTRIG
    or   a
    jr   nz, .pressed
    ld   a, 3
    call GTTRIG
    or   a
    jr   nz, .pressed

    ; Controlla Joystick 2 Trigger (Trigger A e B)
    ld   a, 2
    call GTTRIG
    or   a
    jr   nz, .pressed
    ld   a, 4
    call GTTRIG
    or   a
    jr   nz, .pressed

    or   a                     ; Carry = 0
    ret

.pressed:
    scf
    ret

;---------------------------------------------------------------------------
; Title_LoadWillySprite
; Copia in RAM (Willy) il set selezionato da willy_sprite_sel.
; Richiede il Banco 3 mappato in Pagina 2.
;---------------------------------------------------------------------------
Title_LoadWillySprite:
    ld   hl, WillySpriteStandard
    ld   a, (willy_sprite_sel)
    or   a
    jr   z, .copy
    ld   hl, WillySpritePyjama
.copy:
    ld   de, Willy
    ld   bc, WILLY_SPRITE_SIZE
    ldir
    ret

;---------------------------------------------------------------------------
; Title_DrawWilly
; Ridisegna Willy nella schermata iniziale a X=104, Y=56
;---------------------------------------------------------------------------
Title_DrawWilly:
    ld   bc, $3868
    call Gfx_ClearPixelSprite8x8
    ld   bc, $4068
    call Gfx_ClearPixelSprite8x8

    ld   bc, $3868
    ld   ix, Willy + (0 * 8)
    call Gfx_DrawPixelSprite8x8
    ld   bc, $4068
    ld   ix, Willy + (1 * 8)
    call Gfx_DrawPixelSprite8x8
    ld   bc, $3868
    ld   a, WHITE | $40
    jp   Gfx_SetEnemyColorAttributes

;---------------------------------------------------------------------------
; Title_PrintSpriteOption
; Stampa alla riga 13 il nome dello sprite selezionato
;---------------------------------------------------------------------------
Title_PrintSpriteOption:
    ld   hl, title_str_standard
    ld   a, (willy_sprite_sel)
    or   a
    jr   z, .print
    ld   hl, title_str_pyjama
.print:
    ld   b, 13
    ld   c, 6
    ld   e, 19
    ld   d, $F1
    jp   VDP_PrintString

;---------------------------------------------------------------------------
; Title_CheckSpriteToggle
; Frecce sinistra/destra o joystick: alterna lo sprite di Willy.
; Una pressione prolungata conta una sola volta.
;---------------------------------------------------------------------------
Title_CheckSpriteToggle:
    ; Frecce: Row 8, Bit 4 = Sinistra, Bit 7 = Destra (attivi bassi)
    ld   a, 8
    call SNSMAT
    and  $90
    cp   $90
    jr   nz, .pressed

    ld   a, 1
    call .read_stick
    jr   c, .pressed
    ld   a, 2
    call .read_stick
    jr   c, .pressed

    xor  a
    ld   (title_dir_prev), a
    ret

.pressed:
    ld   a, (title_dir_prev)
    or   a
    ret  nz
    inc  a
    ld   (title_dir_prev), a

    ld   a, (willy_sprite_sel)
    xor  1
    ld   (willy_sprite_sel), a

    call Title_LoadWillySprite
    call Title_DrawWilly
    jp   Title_PrintSpriteOption

; Input: A = porta joystick. Output: Carry = direzione sinistra o destra
; (2..4 = destra, 6..8 = sinistra, diagonali comprese)
.read_stick:
    call GTSTCK
    cp   2
    jr   c, .no_stick
    cp   5
    jr   z, .no_stick
    scf
    ret
.no_stick:
    or   a
    ret

;---------------------------------------------------------------------------
; ResetFullGameState
; Inizializza tutte le variabili di gioco per l'inizio di una partita
;---------------------------------------------------------------------------
ResetFullGameState:
    call Audio_Init

    ld   a, INITIAL_LIVES
    ld   (willy_lives), a

    xor  a
    ld   (game_over_active), a
    ld   (items_collected), a
    ld   (body_state), a
    ld   (direction), a
    ld   (velocity_y), a
    ld   (jump_pressed), a
    ld   (coyote_timer), a
    ld   (jump_frame), a
    ld   (jump_dir), a
    ld   (transition_active), a
    ld   (game_objective_completed), a
    ld   a, RESPAWN_SAFETY_TIME
    ld   (willy_safety_timer), a
    ld   a, 1
    ld   (on_ground), a
    ld   (enemy_update_rate), a
    ld   a, 3
    ld   (player_speed), a
    dec  a
    ld   (player_air_speed), a

    ; Reset item
    call ResetItemsTable

    ; Tabella ingressi stanze
    call InitRoomEntryPositions

    ; Stanza iniziale di default: The Bathroom (ID 32)
    ld   a, 32
    ld   (current_room), a
    call Mapper_SelectRoomBank
    ld   hl, TheBathroomLayout
    ld   (room_ptr), hl

    ; Inizializza HUD (orologio, vite, status line)
    call InitHUD

    ; Inizializza sincronizzazione frame counter
    ld   hl, (counter)
    ld   (last_frame_counter), hl
    ret

;---------------------------------------------------------------------------
; TriggerRoomChange
; Gestisce la transizione alla stanza adiacente
; Input: A = nuovo Room ID, C = Willy X, B = Willy Y
;---------------------------------------------------------------------------
TriggerRoomChange:
    cp   TOTAL_ROOMS
    ret  nc

    ld   (current_room), a             ; Salva ID stanza
    push af
    call Mapper_SelectRoomBank         ; Mappa il banco della nuova stanza in Pagina 2
    pop  af

    push bc
    ld   hl, RoomsListTable
    ld   c, a
    ld   b, 0
    add  hl, bc
    add  hl, bc
    ld   e, (hl)
    inc  hl
    ld   d, (hl)                   ; DE = puntatore layout nuova stanza
    pop  bc

    ld   a, d
    or   e
    ret  z                         ; Se NULL, ignora

    ld   (room_ptr), de

    ld   a, (on_ground)
    ld   (room_change_grounded), a

    ; Se Willy si trova in aria / in fase di salto (on_ground == 0),
    ; preserva la traiettoria del salto (velocity_y, jump_dir, jump_frame, jump_start_y).
    or   a
    jr   z, .skip_jump_reset

    ; Reset fisica solo se Willy era a terra
    xor  a
    ld   (velocity_y), a
    ld   (jump_start_y), a
    ld   (jump_frame), a
    ld   (jump_dir), a

.skip_jump_reset:
    xor  a
    ld   (jump_pressed), a
    ld   (coyote_timer), a
    ld   (on_ground), a

    ; Rampa
    ld   a, c
    cp   PLAYER_MIN_X
    jr   z, .set_guard_left
    cp   PLAYER_MAX_X
    jr   z, .set_guard_right

    ; Transizione verticale
    xor  a
    ld   (ramp_entry_guard), a
    ld   (jump_start_y), a
    ld   a, b
    cp   48
    jr   c, .check_vert_ramp
    ld   a, (room_change_grounded)
    or   a
    jr   z, .ramp_done
.check_vert_ramp:
    call Phys_CheckRampOnRoomChange
    jr   .ramp_done

.set_guard_left:
    ld   a, 1
    ld   (ramp_entry_guard), a
    ld   (ramp_entry_guard_dir), a
    ld   a, PLAYER_MIN_X + 16
    ld   (ramp_entry_guard_x), a
    jr   .ramp_done

.set_guard_right:
    ld   a, 1
    ld   (ramp_entry_guard), a
    ld   a, 2
    ld   (ramp_entry_guard_dir), a
    ld   a, PLAYER_MAX_X - 16
    ld   (ramp_entry_guard_x), a

.ramp_done:
    ld   (PlayerPos), bc
    ld   (PlayerPosOld), bc

    ; Salva coordinate di ingresso
    push bc
    call DetermineCurrentRoomID
    ld   hl, room_entry_positions
    ld   e, a
    ld   d, 0
    add  hl, de
    add  hl, de
    pop  bc
    ld   a, c
    ld   (hl), a
    inc  hl
    ld   a, b
    ld   (hl), a

    ld   a, 1
    ld   (transition_active), a

    jp   LoadRoomAndRestart

;---------------------------------------------------------------------------
; LoadRoomAndRestart
; Carica, allestisce e visualizza la stanza corrente (room_ptr)
;---------------------------------------------------------------------------
LoadRoomAndRestart:
    ; 1. Seleziona il banco della stanza corrente (Banco 1 o 2) in Pagina 2
    ld   a, (current_room)
    call Mapper_SelectRoomBank

    ; 2. Sincronizza room_ptr con il layout di current_room
    ld   a, (current_room)
    ld   e, a
    ld   d, 0
    ld   hl, RoomsListTable
    add  hl, de
    add  hl, de
    ld   e, (hl)
    inc  hl
    ld   d, (hl)
    ld   (room_ptr), de

    call DetermineCurrentRoomID
    call Phys_LoadRoomSettings

    ; Disegna layout stanza, nastri, rampe, nome
    call VDP_DrawRoom
    call VDP_DrawConveyorsAndRamps
    call VDP_PrintRoomName
    call Lift_InitRoom

    ; Oggetti e nemici
    call Items_DrawRoom
    call Enemy_LoadRoom

    ; Coordinate Willy
    ld   a, (transition_active)
    or   a
    jr   nz, .skip_default_pos
    call LoadPositionPlayeinRoom
    jr   .after_pos
.skip_default_pos:
    xor  a
    ld   (transition_active), a
.after_pos:

    ; Colore bordo hardware
    ld   hl, (room_ptr)
    ld   de, OFFSET_BORDER_COLOR
    add  hl, de
    ld   a, (hl)
    and  7
    ld   (room_border_color), a
    call VDP_SetBorderColor

    ; 2. Commuta Pagina 2 sul Banco 3 (Sprite Willy e Guardiani) per il gameplay
    ld   a, 3
    call Mapper_SetBankPage2

    ; Riga di stato HUD e icone vite
    call Gfx_DrawStatusLineFull
    call Gfx_PrintWillyLives

    ; Disegna Willy e inizializza stato rendering
    call Lift_Render
    call Gfx_PrintPlayer
    ld   bc, (PlayerPos)
    ld   (player_drawn_pos), bc
    ld   a, (direction)
    ld   (player_old_dir), a
    ld   a, (body_state)
    ld   (player_old_body), a
    xor  a
    ld   (willy_needs_redraw), a

    ; Inizializza sincronizzazione frame counter per il loop
    ld   hl, (counter)
    ld   (last_frame_counter), hl

;---------------------------------------------------------------------------
; MainGameLoop
; Loop principale sincronizzato a 25 fps (ogni 2 tick del VBlank a 50Hz)
;---------------------------------------------------------------------------
MainGameLoop:
.sync_loop:
    ld   hl, (counter)
    ld   de, (last_frame_counter)
    or   a
    sbc  hl, de
    ld   a, l
    cp   2
    jr   nc, .sync_done
    ei
    halt
    jr   .sync_loop

.sync_done:
    ld   hl, (counter)
    ld   (last_frame_counter), hl

    ; Timer invulnerabilità post-morte
    ld   a, (willy_safety_timer)
    or   a
    jr   z, .no_safety_dec
    dec  a
    ld   (willy_safety_timer), a
.no_safety_dec:

    ; 0. Ascensore mobile: disegna la posizione calcolata nel frame logico
    ;    precedente (Lift_Update viene eseguito insieme alla logica di Willy,
    ;    cosi' lift_y e PlayerPos a video sono sempre coerenti)
    call Lift_Render

    ; 1. Rendering nemici
    call Enemy_RenderRoom

    ; 2. Rendering giocatore
    call Gfx_UpdatePlayer

    ; 2b. Ridisegna l'ascensore: la cancellazione software di Willy/nemici
    ;     ripristina lo sfondo della stanza e puo' bucare le linee del lift
    call Lift_Redraw

    ; 3. Aggiorna orologio
    call Time_UpdateClock

    ; 4. Audio
    IF ENABLE_EFFECTS != 0
    call Audio_UpdateJumpSound
    call Audio_UpdateCollectSound
    ENDIF
    IF ENABLE_MUSIC != 0
    call Audio_UpdateMusic
    ENDIF

    ; 5. Animazione vite
    IF ENABLE_ANIMATE_LIVES != 0
    call Gfx_PrintWillyLives
    ENDIF

    ; 6. Salva posizioni per il prossimo frame
    ld   bc, (PlayerPos)
    ld   (PlayerPosOld), bc

    ; 7. Input controlli
    call Input_CheckCtrl           ; Ritorna D: bit 0 = Sinistra, bit 1 = Destra
    call Lift_Update               ; Muovi il lift PRIMA della fisica di Willy
    call MovePlayer
    call Lift_UpdateWillyPosition
    jp   c, WillyDies              ; Schiacciato contro il soffitto
    call Phys_ApplyGravity
    call Phys_ApplyConveyor
    call Lift_CheckCrushWilly
    jp   c, WillyDies              ; Schiacciato da un ascensore
    call Enemy_Update
    call Items_CheckCollision

    ; 8. Condizione di vittoria
    IF ENABLE_VICTORY_SCREEN != 0
    call CheckVictoryCondition
    jp   c, TriggerVictory
    ENDIF

    ; 9. Morte per contatto Nasty
    IF ENABLE_NASTY_COLLISION_DEATH != 0
    call Phys_CheckNastyCollision
    jr   c, WillyDies
    ENDIF

    ; 10. Morte per collisione con Guardiano
    call CheckCollision
    jr   c, .guardian_collision

    jp   MainGameLoop

.guardian_collision:
    IF ENABLE_GUARDIAN_COLLISION_DEATH != 0
    jr   WillyDies
    ELSE
    jp   MainGameLoop
    ENDIF

;---------------------------------------------------------------------------
; WillyDies
; Gestione morte di Willy: decrementa vite, controlla game over e respawn
;---------------------------------------------------------------------------
WillyDies:
    ld   hl, willy_lives
    ld   a, (hl)
    or   a
    jr   z, .game_over
    dec  (hl)
    jr   z, .game_over
    jr   .normal_respawn

.game_over:
    IF ENABLE_GAME_OVER_RESTART != 0
    jp   TriggerGameOver
    ELSE
    ld   a, 1
    ld   (willy_lives), a
    jr   .normal_respawn
    ENDIF

.normal_respawn:
    ; Schermo e bordo a nero
    ld   a, MSX_BLACK
    call VDP_SetBorderColor
    call VDP_ClearScreenBlack

    ; Pausa respawn (~0.5s = 25 frame)
    ld   b, 25
.death_pause:
    ei
    halt
    djnz .death_pause

    ; Reset fisica
    xor  a
    ld   (velocity_y), a
    ld   (jump_pressed), a
    ld   (coyote_timer), a
    ld   (jump_frame), a
    ld   (jump_dir), a
    ld   a, 1
    ld   (on_ground), a
    ld   a, RESPAWN_SAFETY_TIME
    ld   (willy_safety_timer), a

    ; Riposiziona Willy al punto di ingresso della stanza
    call DetermineCurrentRoomID
    ld   hl, room_entry_positions
    ld   e, a
    ld   d, 0
    add  hl, de
    add  hl, de
    ld   c, (hl)
    inc  hl
    ld   b, (hl)
    ld   (PlayerPos), bc
    ld   (PlayerPosOld), bc

    ld   a, 1
    ld   (transition_active), a

    jp   LoadRoomAndRestart

;---------------------------------------------------------------------------
; TriggerGameOver
; Sequenza Monty Python: discesa del Piede gigante sulla Botte, GAME OVER e Play Again
;---------------------------------------------------------------------------
TriggerGameOver:
    ; Ferma immediatamente la musica e tutti i canali audio PSG
    call Audio_Init

    ld   a, 1
    ld   (game_over_active), a

    ld   a, MSX_BLACK
    call VDP_SetBorderColor
    call VDP_ClearScreenBlack

    ; Disegna Willy immobile a X=124, Y=96
    ld   bc, $607C
    ld   ix, Willy + (0 * 8)
    call Gfx_DrawPixelSprite8x8
    ld   bc, $687C
    ld   ix, Willy + (1 * 8)
    call Gfx_DrawPixelSprite8x8
    ld   bc, $607C
    ld   a, WHITE | $40
    call Gfx_SetEnemyColorAttributes

    ; Disegna BotteSprite a X=120, Y=112
    ld   bc, $7078
    ld   ix, BotteSprite
    call Gfx_DrawPixelSprite16x16
    ld   bc, $7078
    ld   a, RED | $40
    call Gfx_SetEnemyColorAttributes

    ; Nome stanza corrente a riga 16
    call VDP_PrintRoomName

    ; Riga di stato a riga 18
    call Gfx_DrawStatusLineFull

    ; Discesa del Piede (da Y=0 a Y=96 con passo 2 pixel)
    ld   b, 0
.foot_loop:
    push bc

    ; Cancella posizione precedente
    ld   a, b
    or   a
    jr   z, .no_erase_prev
    sub  2
    ld   b, a
    ld   c, 120
    call Gfx_ClearPixelSprite8x8
    ld   c, 128
    call Gfx_ClearPixelSprite8x8
.no_erase_prev:
    pop  bc
    push bc

    ; A Y=96, cancella Willy prima che il piede atterri (copre sia Col 15 che Col 16)
    ld   a, b
    cp   96
    jr   nz, .draw_foot_sprite
    push bc
    ld   b, 96
    ld   c, 120
    call Gfx_ClearPixelSprite8x8
    ld   c, 128
    call Gfx_ClearPixelSprite8x8
    ld   b, 104
    ld   c, 120
    call Gfx_ClearPixelSprite8x8
    ld   c, 128
    call Gfx_ClearPixelSprite8x8
    pop  bc

.draw_foot_sprite:
    ld   c, 120
    ld   ix, PiedeSprite
    call Gfx_DrawPixelSprite16x16
    ld   c, 120
    ld   a, YELLOW | $40
    call Gfx_SetEnemyColorAttributes

    halt
    pop  bc
    ld   a, b
    add  a, 2
    ld   b, a
    cp   98
    jr   c, .foot_loop

    ; Pausa dopo lo schiacciamento
    ld   b, 35
.foot_pause:
    halt
    djnz .foot_pause

    ; Pulisci attributi colore PCT (colonne 15 e 16, righe 0..11) attraversate dal piede
    ld   d, $11
    ld   b, 12
.clean_pct_loop:
    push bc
    dec  b
    ld   c, 15
    call VDP_SetCellColor
    ld   c, 16
    call VDP_SetCellColor
    pop  bc
    djnz .clean_pct_loop

    ld   hl, GameOverTable
    call PrintStringTable


    ; Un tasto tenuto premuto dal gioco (es. Space per il salto) non deve
    ; saltare la domanda: attende il rilascio prima di accettare la scelta
.game_over_release:
    ei
    halt
    call Title_IsStartPressed
    jr   c, .game_over_release

    ; Attesa scelta Y / N / Space / Return
.game_over_choice:
    halt

    ; Tasto 'Y' (Row 5, Bit 6) -> Continua dall'ultima stanza visitata
    ld   a, 5
    call SNSMAT
    bit  6, a
    jr   z, .play_again_yes

    ; Tasto 'N' (Row 4, Bit 3) -> Torna alla schermata iniziale
    ld   a, 4
    call SNSMAT
    bit  3, a
    jr   z, .play_again_no

    ; Return (Row 7, Bit 7) -> Torna alla schermata iniziale
    ld   a, 7
    call SNSMAT
    bit  7, a
    jr   z, .play_again_no

    ; Space (Row 8, Bit 0) -> Torna alla schermata iniziale
    ld   a, 8
    call SNSMAT
    bit  0, a
    jr   z, .play_again_no

    ; Joystick 1 / 2 Trigger -> Torna alla schermata iniziale
    ld   a, 1
    call GTTRIG
    or   a
    jr   nz, .play_again_no
    ld   a, 2
    call GTTRIG
    or   a
    jr   nz, .play_again_no

    ; ESC (Row 7, Bit 2) -> Torna alla schermata del titolo
    ld   a, 7
    call SNSMAT
    bit  2, a
    jp   z, ShowTitleScreen

    jr   .game_over_choice

.play_again_yes:
    call ContinueGameAfterGameOver
    jp   LoadRoomAndRestart

.play_again_no:
    jp   ShowTitleScreen

;---------------------------------------------------------------------------
; ContinueGameAfterGameOver
; Continua la partita dall'ultima stanza visitata mantenendo:
; - Stanza corrente non alterata (room_ptr)
; - Oggetti gia' raccolti preservati (item_collected_flags inalterato)
; - Conteggio items_collected e HUD preservati
; - Orologio coerente (se era mezzanotte, reimposta a 07:00 AM)
; - Ripristino vite a INITIAL_LIVES e reset fisica/sicurezza
;---------------------------------------------------------------------------
ContinueGameAfterGameOver:
    ; 1. Audio PSG mutato e azzerato
    call Audio_Init

    ; 2. Ripristina il numero di vite
    ld   a, INITIAL_LIVES
    ld   (willy_lives), a

    ; 3. Reset delle variabili di movimento e fisica
    xor  a
    ld   (game_over_active), a
    ld   (body_state), a
    ld   (direction), a
    ld   (velocity_y), a
    ld   (jump_pressed), a
    ld   (jump_prev), a
    ld   (coyote_timer), a
    ld   (jump_frame), a
    ld   (jump_dir), a
    ld   (jump_start_y), a
    ld   (ramp_entry_guard), a
    ld   (willy_on_ramp), a
    ld   (willy_on_lift), a
    ld   (w_warp_state), a
    ld   (current_input_dir), a
    ld   a, 1
    ld   (on_ground), a
    ld   (enemy_update_rate), a
    ld   a, RESPAWN_SAFETY_TIME
    ld   (willy_safety_timer), a
    ld   a, 3
    ld   (player_speed), a
    dec  a
    ld   (player_air_speed), a

    ; 4. Coerenza orologio:
    ;    Se il Game Over e' avvenuto per mezzanotte (12:00 AM), ripristina a 07:00 AM.
    ;    Altrimenti preserva ore, minuti e periodo.
    ld   a, (time_period)
    or   a
    jr   nz, .clock_ok
    ld   a, (time_hours)
    cp   12
    jr   nz, .clock_ok
    ld   a, (time_minutes)
    or   a
    jr   nz, .clock_ok
    ld   a, 7
    ld   (time_hours), a
    xor  a
    ld   (time_minutes), a
    ld   (time_period), a
.clock_ok:
    ld   hl, (counter)
    ld   (time_last_counter), hl
    ld   (last_frame_counter), hl

    call Gfx_UpdateTimeDisplay
    call Gfx_UpdateItemsCollectedDisplay

    ; 5. Riposiziona Willy al punto di ingresso della stanza corrente
    call DetermineCurrentRoomID
    ld   hl, room_entry_positions
    ld   e, a
    ld   d, 0
    add  hl, de
    add  hl, de
    ld   c, (hl)
    inc  hl
    ld   b, (hl)
    ld   (PlayerPos), bc
    ld   (PlayerPosOld), bc

    ld   a, 1
    ld   (transition_active), a

    ; 6. Pulisci lo schermo per preparare il ridisegno della stanza
    call VDP_ClearScreenBlack
    ret

;---------------------------------------------------------------------------
; CheckVictoryCondition
; Verifica se si verificano le 3 condizioni di vittoria:
; 1. Tutti gli oggetti raccolti
; 2. Stanza Master Bedroom
; 3. Willy tocca il letto/conveyor
;---------------------------------------------------------------------------
CheckVictoryCondition:
    push bc
    push de
    push hl

    ; 1. Tutti gli item raccolti?
    ld   a, (game_objective_completed)
    or   a
    jr   nz, .check_bedroom
    ld   a, (items_collected)
    cp   TOTAL_ITEMS
    jr   c, .no_victory

.check_bedroom:
    ; 2. Stanza Master Bedroom?
    ld   a, (current_room)
    cp   ROOM_MASTER_BEDROOM
    jr   nz, .no_victory

.check_conveyor:
    ; 3. Su conveyor?
    call CheckWillyOnConveyor
    jr   c, .victory_yes

    ; Check overlap bounding box con conveyor
    ld   a, (conveyor_len)
    or   a
    jr   z, .no_victory

    ld   bc, (PlayerPos)
    ld   a, (conveyor_row)
    add  a, a
    add  a, a
    add  a, a
    ld   e, a
    add  a, 7
    ld   d, a
    ld   a, b
    cp   d
    jr   nc, .no_victory
    add  a, 15
    cp   e
    jr   c, .no_victory

    ld   a, (conveyor_col)
    add  a, a
    add  a, a
    add  a, a
    ld   e, a
    ld   hl, conveyor_len
    ld   a, (conveyor_col)
    add  a, (hl)
    add  a, a
    add  a, a
    add  a, a
    dec  a
    ld   d, a
    ld   a, c
    cp   d
    jr   nc, .no_victory
    add  a, 15
    cp   e
    jr   c, .no_victory

.victory_yes:
    pop  hl
    pop  de
    pop  bc
    scf
    ret

.no_victory:
    pop  hl
    pop  de
    pop  bc
    or   a
    ret

;---------------------------------------------------------------------------
; TriggerVictory
; Schermata di vittoria
;---------------------------------------------------------------------------
TriggerVictory:
    ; Ferma la riproduzione audio/musica
    call Audio_Init

    ld   a, MSX_DARK_BLUE
    call VDP_SetBorderColor
    call VDP_ClearScreenBlack

    ld   hl, VictoryTable
    call PrintStringTable


    ; Disegna Willy che dorme / immobile
    ld   bc, $807C
    ld   ix, Willy + (0 * 8)
    call Gfx_DrawPixelSprite8x8
    ld   bc, $887C
    ld   ix, Willy + (1 * 8)
    call Gfx_DrawPixelSprite8x8
    ld   bc, $807C
    ld   a, WHITE | $40
    call Gfx_SetEnemyColorAttributes

.victory_wait:
    halt
    ; Attende Space o Return o Joystick Trigger
    ld   a, 8
    call SNSMAT
    bit  0, a
    jr   z, .victory_done
    ld   a, 7
    call SNSMAT
    bit  7, a
    jr   z, .victory_done
    ld   a, 1
    call GTTRIG
    or   a
    jr   nz, .victory_done
    ld   a, 2
    call GTTRIG
    or   a
    jr   nz, .victory_done
    jr   .victory_wait

.victory_done:
    jp   ShowTitleScreen
