;===========================================================================
; enemy.asm
;===========================================================================

; -------------------------------------------------------------------
; Struttura dati per i nemici attivi della stanza corrente (RAM)
; 8 slot, 11 byte ciascuno:
; Offset 0: Flags (Active, Vertical, Phase)
; Offset 1: Sprite Type (0..127)
; Offset 2: Current X
; Offset 3: Current Y
; Offset 4: Min Limit
; Offset 5: Max Limit
; Offset 6: Direction
; Offset 7: Anim State
; Offset 8: Old X
; Offset 9: Old Y
; Offset 10: Color
; -------------------------------------------------------------------
; ActiveEnemies is defined in inc/vars.asm

; -------------------------------------------------------------------
; Carica i nemici della stanza corrente in ActiveEnemies.
; Chiamato quando si entra in una stanza.
; -------------------------------------------------------------------
Enemy_LoadRoom:
    push hl
    push de
    push bc
    push ix
    
    ; 1. Imposta IX all'indirizzo dell'array dei colori in ROM (room_ptr + 223)
    ld   hl, (room_ptr)
    ld   de, 223
    add  hl, de
    push hl
    pop  ix                ; IX = color pointer
    
    ; 2. Imposta HL all'indirizzo dei dati dei nemici (room_ptr + 240)
    ld   hl, (room_ptr)
    ld   de, 240           ; Offset degli enemy nella stanza
    add  hl, de            ; HL = indirizzo di RoomXEnemy1
    
    ld   de, ActiveEnemies
    ld   b, 8              ; 8 slot per stanza
.loop:
    ld   a, b
    cp   4
    jr   nz, .no_color_reset
    
    push hl
    push de
    ld   hl, (room_ptr)
    ld   de, OFFSET_COLORS_5_8
    add  hl, de
    push hl
    pop  ix                ; Reset color pointer to ROM offset for enemies 5-8
    pop  de
    pop  hl
.no_color_reset:

    ; Leggi il colore per questo nemico dal puntatore IX e salvalo sullo stack
    ld   a, (ix+0)
    inc  ix
    push af                ; Salva colore sullo stack
    
    ; 1. Copia Flags (Byte 0), Type (Byte 1), StartX (Byte 2), StartY (Byte 3)
    ld   a, (hl)           ; A = Flags
    bit  7, a              ; Il nemico è attivo?
    jr   z, .store_enemy_flags ; Se non è attivo, memorizza 0

    ; Controlla se siamo nella stanza Master Bedroom
    push hl
    push bc
    ld   hl, (room_ptr)
    ld   bc, MastreBedRoomLayout
    or   a
    sbc  hl, bc
    pop  bc
    pop  hl
    jr   nz, .store_enemy_flags ; Non è Master Bedroom

    ; Siamo nella Master Bedroom: controlla se il tipo di nemico (Byte 1) è VECCHIA
    inc  hl
    ld   a, (hl)           ; A = Type
    dec  hl
    cp   VECCHIA
    jr   nz, .store_enemy_flags ; Non è VECCHIA

    ; È la Vecchia nella Master Bedroom! Controlla se tutti gli item sono stati raccolti
    ld   a, (game_objective_completed)
    or   a
    jr   nz, .disable_master_bedroom_vecchia
    ld   a, (items_collected)
    cp   TOTAL_ITEMS
    jr   c, .store_enemy_flags ; Meno di TOTAL_ITEMS -> mantieni attiva

.disable_master_bedroom_vecchia:
    xor  a                 ; Flags = 0 (disattiva il guardiano)
    jr   .store_enemy_flags_val

.store_enemy_flags:
    ld   a, (hl)           ; Ricarica Flags originali da ROM
.store_enemy_flags_val:
    ld   (de), a           ; Offset 0
    inc  hl
    inc  de
    
    ld   a, (hl)           ; A = Type
    ld   (de), a           ; Offset 1
    inc  hl
    inc  de
    
    ld   a, (hl)           ; A = StartX
    ld   (de), a           ; Offset 2: Current X
    inc  hl
    inc  de
    
    ld   a, (hl)           ; A = StartY
    ld   (de), a           ; Offset 3: Current Y
    inc  hl
    inc  de
    
    ; 2. Determina se orizzontale o verticale per calcolare Min e Max Limit (ROM Byte 4: Limit)
    push hl
    push de
    pop  hl
    dec  hl
    dec  hl
    dec  hl
    dec  hl                ; HL points to RAM Offset 0 (Flags)
    ld   a, (hl)           ; A = Flags
    pop  hl                ; Restore HL (points to ROM Byte 4: Limit)
    and  $40               ; Vertical? (Bit 6)
    jr   nz, .is_vert
    
.is_horiz:
    push hl
    push de
    pop  hl
    dec  hl
    dec  hl                ; HL points to RAM Offset 2 (Current X / StartX)
    ld   a, (hl)           ; A = StartX
    pop  hl                ; HL points to ROM Byte 4 (Limit)
    ld   c, (hl)           ; C = Limit (from ROM)
    
    ; Confronta StartX (A) con Limit (C)
    cp   c
    jr   c, .h_start_smaller
    ; StartX >= Limit
    push af                ; Save StartX
    ld   a, c              ; A = Limit
    ld   (de), a           ; Offset 4: Min Limit = Limit
    inc  de
    pop  af                ; Restore StartX
    ld   (de), a           ; Offset 5: Max Limit = StartX
    inc  de
    jr   .done_min_max
    
.h_start_smaller:
    ld   (de), a           ; Offset 4: Min Limit = StartX
    inc  de
    ld   a, c
    ld   (de), a           ; Offset 5: Max Limit = Limit
    inc  de
    jr   .done_min_max
    
.is_vert:
    push hl
    push de
    pop  hl
    dec  hl                ; HL points to RAM Offset 3 (Current Y / StartY)
    ld   a, (hl)           ; A = StartY
    pop  hl                ; HL points to ROM Byte 4 (Limit)
    ld   c, (hl)           ; C = Limit
    
    ; Confronta StartY (A) con Limit (C)
    cp   c
    jr   c, .v_start_smaller
    ; StartY >= Limit
    push af                ; Save StartY
    ld   a, c              ; A = Limit
    ld   (de), a           ; Offset 4: Min Limit = Limit
    inc  de
    pop  af                ; Restore StartY
    ld   (de), a           ; Offset 5: Max Limit = StartY
    inc  de
    jr   .done_min_max
    
.v_start_smaller:
    ld   (de), a           ; Offset 4: Min Limit = StartY
    inc  de
    ld   a, c
    ld   (de), a           ; Offset 5: Max Limit = Limit
    inc  de
    
.done_min_max:
    inc  hl                ; HL = inizio del prossimo slot in ROM
    
    push hl                ; Salva HL
    push iy                ; Salva IY
    
    push de
    pop  iy                ; IY = puntatore a Offset 6 (Direction) in RAM
    
    ; Leggi Flags (Offset 0) per determinare la Fase (Bit 5 e 4)
    ld   a, (iy-6)         ; A = Flags (Offset 0)
    
    ; Estrai Bit 5-4: (Flags >> 4) & 3
    rrca
    rrca
    rrca
    rrca
    and  3                 ; A = Phase (0..3)
    
    cp   0
    jr   z, .phase_0
    cp   1
    jr   z, .phase_1
    cp   2
    jr   z, .phase_2
    
.phase_3:
    ; Phase 3: Pos = Max Limit, Dir = 1
    ld   a, (iy-6)         ; A = Flags
    and  $40
    jr   nz, .p3_vert
.p3_horiz:
    ld   a, (iy-1)         ; Max Limit
    ld   (iy-4), a         ; Current X = Max Limit
    jr   .set_dir_1
.p3_vert:
    ld   a, (iy-1)         ; Max Limit
    ld   (iy-3), a         ; Current Y = Max Limit
    jr   .set_dir_1

.phase_0:
    ; Phase 0: Tieni la posizione iniziale impostata da ROM, Dir = 2
    jr   .set_dir_2

.phase_1:
    ; Phase 1: Pos = Min Limit + Delta / 4, Dir = 2
    ld   a, (iy-1)         ; A = Max Limit
    sub  (iy-2)            ; A = Delta
    srl  a
    srl  a                 ; A = Delta / 4
    add  a, (iy-2)         ; A = Min Limit + Delta / 4
    ld   c, a              ; C = target pos
    
    ld   a, (iy-6)         ; A = Flags
    and  $40
    jr   nz, .p1_vert
.p1_horiz:
    ld   (iy-4), c         ; Current X = target pos
    jr   .set_dir_2
.p1_vert:
    ld   (iy-3), c         ; Current Y = target pos
    jr   .set_dir_2

.phase_2:
    ; Phase 2: Pos = Min Limit + Delta / 2, Dir = 1
    ld   a, (iy-1)         ; A = Max Limit
    sub  (iy-2)            ; A = Delta
    srl  a                 ; A = Delta / 2
    add  a, (iy-2)         ; A = Min Limit + Delta / 2
    ld   c, a              ; C = target pos
    
    ld   a, (iy-6)         ; A = Flags
    and  $40
    jr   nz, .p2_vert
.p2_horiz:
    ld   (iy-4), c         ; Current X = target pos
    jr   .set_dir_1
.p2_vert:
    ld   (iy-3), c         ; Current Y = target pos
    jr   .set_dir_1

.set_dir_1:
    ld   a, 1
    jr   .store_dir
.set_dir_2:
    ld   a, 2
.store_dir:
    ld   (de), a           ; Offset 6: Direction
    inc  de
    
    pop  iy                ; Ripristina IY
    pop  hl                ; Ripristina HL
    
    ; Imposta Anim State = 0
    xor  a
    ld   (de), a           ; Offset 7: Anim State
    inc  de
    
    ; Imposta Old X = $FF, Old Y = $FF per forzare il rendering iniziale
    ld   a, $FF
    ld   (de), a           ; Offset 8: Old X
    inc  de
    ld   (de), a           ; Offset 9: Old Y
    inc  de

    
    ; Offset 10: Color
    pop  af                ; Ripristina colore dallo stack
    ld   (de), a           ; Offset 10: Color
    inc  de
    
    dec  b
    jp   nz, .loop
    
    pop  ix
    pop  bc
    pop  de
    pop  hl
    ret

; -------------------------------------------------------------------
; Controlla se la posizione (C = X, B = Y) del nemico si sovrappone a Willy
; -------------------------------------------------------------------
CheckEnemyWillyOverlap:
    ld   a, (player_drawn_pos+1)
    cp   $FF
    ret  z                  ; Se Willy non è disegnato, esci
    
    ; 1. Controllo X: (EnemyX & $F8) - (WillyX & $F8) + 16 <= 24
    ld   a, (player_drawn_pos)
    and  $F8
    ld   e, a               ; E = WillyX & $F8
    ld   a, c
    and  $F8                ; A = EnemyX & $F8
    sub  e                  ; A = (EnemyX & $F8) - (WillyX & $F8)
    add  a, 16
    cp   25
    ret  nc                 ; Fuori portata X
    
    ; 2. Controllo Y: WillyY - EnemyY + 15 <= 30
    ld   a, (player_drawn_pos+1) ; A = WillyY
    sub  b                  ; A = WillyY - EnemyY
    add  a, 15
    cp   31
    ret  nc                 ; Fuori portata Y
    
    ; Sovrapposizione confermata! Segnala che Willy deve essere ridisegnato
    ld   a, 1
    ld   (willy_needs_redraw), a
    ret

; -------------------------------------------------------------------
; Aggiorna e disegna i nemici in due passate (prima cancella tutti i vecchi, poi disegna tutti i nuovi)
; -------------------------------------------------------------------
Enemy_EraseRoom:
Enemy_DrawRoom:
Enemy_RenderRoom:
    push hl
    push de
    push bc
    push ix
    
    ; ---------------------------------------------------------------
    ; PASSATA 1: Cancella la vecchia posizione di tutti i nemici che si sono mossi o aggiornati
    ; ---------------------------------------------------------------
    ld   ix, ActiveEnemies
    ld   b, 8              ; 8 slot
.erase_loop:
    ld   a, (ix+0)         ; Flags
    and  $80               ; Active?
    jr   z, .next_erase
    
    ; Se Old X == $FF (nuova stanza o non ancora disegnato), non c'è nulla da cancellare
    ld   a, (ix+8)         ; Old X
    cp   $FF
    jr   z, .next_erase
    
    ; Controlla se la posizione è cambiata o se l'animazione/stato si è aggiornato
    ld   a, (ix+8)         ; Old X
    cp   (ix+2)            ; Current X
    jr   nz, .do_erase_slot
    ld   a, (ix+9)         ; Old Y
    cp   (ix+3)            ; Current Y
    jr   nz, .do_erase_slot
    
    ld   a, (enemy_was_updated)
    or   a
    jr   z, .next_erase    ; Nessuna modifica in questo frame, non cancellare!

.do_erase_slot:
    push bc                ; Salva contatore ciclo
    
    ; Controlla se la VECCHIA posizione del guardiano sovrascrive Willy
    ld   c, (ix+8)         ; C = Old X
    ld   b, (ix+9)         ; B = Old Y
    call CheckEnemyWillyOverlap

    ; Cancella il nemico nella VECCHIA posizione
    call Gfx_ErasePixelSprite16x16
    call Gfx_RestoreEnemyColorAttributes


    pop  bc

.next_erase:
    ld   de, 11
    add  ix, de            ; Prossimo slot (11 byte)
    dec  b
    jr   nz, .erase_loop

    ; ---------------------------------------------------------------
    ; PASSATA 2: Disegna la nuova posizione di tutti i nemici
    ; ---------------------------------------------------------------
    ld   ix, ActiveEnemies
    ld   b, 8              ; 8 slot
.draw_loop:
    ld   a, (ix+0)         ; Flags
    and  $80               ; Active?
    jr   z, .next_draw
    
    ; Se Old X == $FF, deve essere disegnato (prima volta)
    ld   a, (ix+8)         ; Old X
    cp   $FF
    jr   z, .do_draw_slot
    
    ; Controlla se si è mosso o se l'animazione/stato si è aggiornato
    ld   a, (ix+8)         ; Old X
    cp   (ix+2)            ; Current X
    jr   nz, .do_draw_slot
    ld   a, (ix+9)         ; Old Y
    cp   (ix+3)            ; Current Y
    jr   nz, .do_draw_slot
    
    ld   a, (enemy_was_updated)
    or   a
    jr   z, .next_draw     ; Nessuna modifica in questo frame, non ridisegnare!

.do_draw_slot:
    push bc                ; Salva contatore ciclo
    
    ; Disegna il nemico nella NUOVA posizione (applica anche gli attributi colore)
    call Enemy_DrawSingleSlot

    ; Ragno: disegna il filo (usa Old X, quindi prima di aggiornarlo)
    ld   a, (ix+1)
    and  $7F
    cp   RAGNO
    call z, Ragno_DrawThread
    
    ; Controlla se la NUOVA posizione del guardiano si sovrappone a Willy
    ld   c, (ix+2)         ; C = Current X
    ld   b, (ix+3)         ; B = Current Y
    call CheckEnemyWillyOverlap

    ; Salva le coordinate effettivamente disegnate
    ld   a, (ix+2)
    ld   (ix+8), a
    ld   a, (ix+3)
    ld   (ix+9), a

    pop  bc

.next_draw:
    ld   de, 11
    add  ix, de            ; Prossimo slot (11 byte)
    dec  b
    jr   nz, .draw_loop

    xor  a
    ld   (enemy_was_updated), a
    
    pop  ix
    pop  bc
    pop  de
    pop  hl
    ret

; -------------------------------------------------------------------
; Disegna un singolo nemico specificato da IX
; -------------------------------------------------------------------
EnemySpriteTable:
    dw LamettaSpriteLeft, LamettaSpriteRight         ; 00 LAMETTA
    dw SegaSprite, SegaSprite + 128                 ; 01 SEGA
    dw UccelloSpriteLeft, UccelloSpriteRight         ; 02 UCCELLO
    dw RadarSprite, RadarSprite                     ; 03 RADAR
    dw EggSpriteLeft, EggSpriteRight                 ; 04 UOVO
    dw UfoSprite, UfoSprite                         ; 05 UFO
    dw FaceSprite, FaceSprite                       ; 06 FACCIA
    dw ScimmiaSprite, ScimmiaSprite                 ; 07 SCIMMIA
    dw RobotSprite, RobotSprite                     ; 08 ROBOT
    dw BallSprite, BallSprite                       ; 09 PALLA
    dw DoubleBallSpriteLeft, DoubleBallSpriteRight   ; 10 DOUBLE_BALL
    dw SoldatoSprite, SoldatoSprite                 ; 11 SOLDATO
    dw MaialeSpriteLeft, MaialeSpriteRight           ; 12 MAIALE
    dw CanguroSpriteLeft, CanguroSpriteRight         ; 13 CANGURO
    dw FioreSprite, FioreSprite                     ; 14 FIORE
    dw FacciaPallaSprite, FacciaPallaSprite         ; 15 FACCIA_PALLA
    dw CandelabroSprite, CandelabroSprite           ; 16 CANDELABRO
    dw FrecciaSpriteLeft, FrecciaSpriteRight         ; 17 FRECCIA
    dw TroncheseSprite, TroncheseSprite             ; 18 TRONCHESE
    dw PeriscopioSprite, PeriscopioSprite + 128     ; 19 PERISCOPIO
    dw NonninoSprite, NonninoSprite                 ; 20 NONNINO
    dw ParruccaSprite, ParruccaSprite               ; 21 PARRUCCA
    dw FrateSprite, FrateSprite + 128               ; 22 FRATE
    dw FaceHellHL, FaceHellHL                       ; 23 FACE_HL
    dw FaceHellHR, FaceHellHR                       ; 24 FACE_HR
    dw FaceHellLL, FaceHellLL                       ; 25 FACE_LL
    dw FaceHellLR, FaceHellLR                       ; 26 FACE_LR
    dw PinzaGiaccioSprite, PinzaGiaccioSprite       ; 27 PINZA_GHIACCIO
    dw RuotaSprite, RuotaSprite                     ; 28 RUOTA
    dw SalieraSprite, SalieraSprite                 ; 29 SALIERA
    dw GelatoSprite, GelatoSprite                   ; 30 GELATO
    dw PinguinoSprite, PinguinoSprite + 128         ; 31 PINGUINO
    dw MuroSprite, MuroSprite                       ; 32 MURO
    dw DiavolettoSprite, DiavolettoSprite           ; 33 DIAVOLETTO
    dw VecchiaSprite, VecchiaSprite                 ; 34 VECCHIA
    dw PiedeSprite, PiedeSprite                     ; 35 PIEDE
    dw ChipSprite, ChipSprite                       ; 36 CHIP
    dw IpnosiSprite, IpnosiSprite                   ; 37 IPNOSI
    dw SwissArmyKife, SwissArmyKife                 ; 38 SWISSARMKIFE
    dw BotteSprite, BotteSprite                     ; 39 BOTTE
    dw OndaSprite, OndaSprite                       ; 40 ONDA
    dw PalazzoSprite, PalazzoSprite                 ; 41 PALAZZO
    dw VaterSpriteLeft, VaterSpriteRight            ; 42 VATER
    dw WCSprite, WCSprite                           ; 43 WC
    dw PacManSpriteLeft, PacManSpriteRight          ; 44 PACMAN
    dw BersaglioSpriteLeft, BersaglioSpriteRight    ; 45 BERSAGLIO 
    dw StregaSpriteLeft, StregaSpriteRight          ; 46 STREGA
    dw PesceSpriteLeft, PesceSpriteRight            ; 47 PESCE
    dw MagoSpriteLeft, MagoSpriteRight              ; 48 MAGO
    dw SvegliaSprite, SvegliaSprite                 ; 49 SVEGLIA
    dw FantasmaSpriteLeft, FantasmaSpriteRight      ; 50 FANTASMA
    dw PipistrelloSprite, PipistrelloSprite         ; 51 PIPISTRELLO
    dw GranchioSprite, GranchioSprite               ; 52 GRANCHIO
    dw ScheletroSpriteLeft, ScheletroSpriteRight    ; 53 SCHELETRO
    dw PecoraSpriteLeft, PecoraSpriteRight          ; 54 PECORA
    dw RagnoSprite, RagnoSprite                     ; 55 RAGNO

Enemy_DrawSingleSlot:
    push bc
    push de
    push hl

    ; Determina quale sprite usare basato sul tipo (Offset 1, Bit 6-0)
    ld   a, (ix+1)
    and  $7F
    cp   56
    jr   c, .type_ok
    xor  a
.type_ok:
    ld   b, a                  ; Salva tipo in B per controllo statico
    ld   l, a
    ld   h, 0
    add  hl, hl                ; * 2
    add  hl, hl                ; * 4
    ld   a, (ix+6)             ; Direction (1=Left, 2=Right)
    cp   2
    jr   nz, .is_left
    inc  hl
    inc  hl
.is_left:
    ld   de, EnemySpriteTable
    add  hl, de
    ld   e, (hl)
    inc  hl
    ld   d, (hl)
    ex   de, hl                ; HL = puntatore sprite

    ; Tipi 23..26 (FACE_HL..FACE_LR) sono quadranti statici della faccia infernale
    ld   a, b
    cp   23
    jr   c, .is_animated
    cp   27
    jr   c, .got_static_sprite

.is_animated:
    ; Calcola frame animazione: HL + (AnimState * 32)
    ld   a, (ix+7)
    and  3
    add  a, a                  ; *2
    add  a, a                  ; *4
    add  a, a                  ; *8
    add  a, a                  ; *16
    add  a, a                  ; *32
    ld   e, a
    ld   d, 0
    add  hl, de

.got_static_sprite:
    ld   c, (ix+2)             ; C = Current X
    ld   b, (ix+3)             ; B = Current Y

    push ix
    push hl
    pop  ix
    call Gfx_DrawPixelSprite16x16
    pop  ix

    ld   c, (ix+2)
    ld   b, (ix+3)
    ld   a, (ix+10)            ; Color
    call Gfx_SetEnemyColorAttributes

    pop  hl
    pop  de
    pop  bc
    ret

; -------------------------------------------------------------------
; Aggiorna le posizioni dei nemici attivi per il prossimo frame
; -------------------------------------------------------------------
Enemy_Update:
    push hl
    push de
    push bc
    push ix
    
    ; Controlla il tasso di aggiornamento dei nemici (speed divider)
    ld   a, (enemy_update_rate)
    cp   1
    jr   z, .do_update             ; Se 1, aggiorna ad ogni frame (velocità normale)
    
    ld   a, (enemy_update_timer)
    inc  a
    ld   b, a                      ; B = timer + 1
    ld   a, (enemy_update_rate)
    cp   b
    jr   z, .reset_timer
    jr   c, .reset_timer
    
    ; Salva contatore incrementato e salta l'aggiornamento
    ld   a, b
    ld   (enemy_update_timer), a
    
.skip_update:
    pop  ix
    pop  bc
    pop  de
    pop  hl
    ret

.reset_timer:
    xor  a
    ld   (enemy_update_timer), a
    jr   .do_update
    
.do_update:
    ld   a, 1
    ld   (enemy_was_updated), a
    
    ld   ix, ActiveEnemies
    ld   b, 8              ; 8 slot
.loop:
    ld   a, (ix+0)         ; Flags
    and  $80               ; Active?
    jp   z, .next
    
    ; 1. Aggiorna Anim State
    ld   a, (ix+1)         ; Sprite Type (Offset 1)
    and  $7F               ; Tipo
    cp   13                ; Tipo 13 = Canguro?
    jr   z, .canguro_anim
    cp   11                ; Tipo 11 = Soldato?
    jr   z, .soldato_anim
    cp   16                ; Tipo 16 = Candelabro?
    jr   z, .soldato_anim
    cp   20                ; Tipo 20 = Nonnino?
    jr   z, .soldato_anim
    cp   21                ; Tipo 21 = Parrucca?
    jr   z, .soldato_anim
    cp   29                ; Tipo 29 = Saliera?
    jr   z, .soldato_anim
    
    ld   a, (ix+7)         ; Anim State (Offset 7)
    inc  a
    and  3                 ; Alterna 0..3
    ld   (ix+7), a
    jr   .anim_done

.soldato_anim:
    ld   a, (ix+7)         ; Anim State
    inc  a
    and  1                 ; Alterna 0..1
    ld   (ix+7), a
    jr   .anim_done

.canguro_anim:
    ld   a, (ix+7)         ; Anim State
    inc  a
    and  7                 ; Alterna 0..7
    ld   (ix+7), a

.anim_done:
    
    ; 3. Determina se orizzontale o verticale
    ld   a, (ix+0)         ; Flags
    and  $40               ; Vertical? (Bit 6)
    jp   nz, .vertical
    
.horizontal:
    ld   a, (ix+6)         ; Direction (1=Left, 2=Right) (Offset 6)
    cp   1
    jr   nz, .horiz_right
    
.horiz_left:
    ld   a, (ix+2)         ; Current X
    sub  2                 ; Muovi a sinistra di 2 pixel
    cp   (ix+4)            ; Min Limit (Offset 4)
    jr   z, .h_rev_right
    jr   c, .h_rev_right
    ld   (ix+2), a
    jp   .next
    
.h_rev_right:
    ld   a, (ix+4)         ; Min Limit
    ld   (ix+2), a
    ld   a, 2
    ld   (ix+6), a         ; Cambia direzione a Destra (Offset 6)
    jp   .next
    
.horiz_right:
    ld   a, (ix+2)         ; Current X
    add  a, 2              ; Muovi a destra di 2 pixel
    cp   (ix+5)            ; Max Limit (Offset 5)
    jr   z, .h_rev_left
    jr   nc, .h_rev_left
    ld   (ix+2), a
    jp   .next
    
.h_rev_left:
    ld   a, (ix+5)         ; Max Limit
    ld   (ix+2), a
    ld   a, 1
    ld   (ix+6), a         ; Cambia direzione a Sinistra
    jp   .next

.vertical:
    ld   a, (ix+6)         ; Direction (1=Up, 2=Down)
    cp   1
    jr   nz, .vert_down
    
.vert_up:
    ld   a, (ix+3)         ; Current Y
    sub  2                 ; Muovi in alto di 2 pixel
    cp   (ix+4)            ; Min Limit (Top)
    jr   z, .v_rev_down
    jr   c, .v_rev_down
    ld   (ix+3), a
    jp   .next
    
.v_rev_down:
    ld   a, (ix+4)         ; Min Limit
    ld   (ix+3), a
    ld   a, 2
    ld   (ix+6), a         ; Cambia direzione in Basso
    jp   .next
    
.vert_down:
    ld   a, (ix+3)         ; Current Y
    add  a, 2              ; Muovi in basso di 2 pixel
    cp   (ix+5)            ; Max Limit (Bottom)
    jr   z, .v_rev_up
    jr   nc, .v_rev_up
    ld   (ix+3), a
    jp   .next
    
.v_rev_up:
    ld   a, (ix+5)         ; Max Limit
    ld   (ix+3), a
    ld   a, 1
    ld   (ix+6), a         ; Cambia direzione in Alto
    
.next:
    ld   de, 11
    add  ix, de            ; Prossimo slot (11 byte)
    dec  b
    jp   nz, .loop
    
    pop  ix
    pop  bc
    pop  de
    pop  hl
    ret

; -------------------------------------------------------------------
; Ragno_DrawThread
; Disegna il filo del ragno, da Min Limit (punto di aggancio) fino al corpo.
; Input: IX = slot del ragno (chiamare PRIMA di aggiornare Old X/Old Y)
;
; - Primo disegno (Old X = $FF): traccia tutto il filo.
; - Poi aggiunge solo le 2 righe appena sopra il corpo: in risalita il filo
;   in eccesso viene gia' ricoperto dal disegno del ragno.
; - A rotazione ripassa un blocco di 8 righe, per richiudere i buchi lasciati
;   da Willy o dagli altri nemici. Il blocco dipende dalla Y: nessuna RAM.
; Il filo e' solo grafica: CheckCollision usa i riquadri dei nemici.
; -------------------------------------------------------------------
Ragno_DrawThread:
    ld   a, (ix+2)
    add  a, RAGNO_THREAD_DX
    ld   l, a                  ; L = X del filo
    and  $F8
    ld   e, a                  ; E = X della colonna di celle
    ld   a, l
    and  7
    ld   b, a
    ld   a, $80
    jr   z, .mask_ok
.mask_shift:
    rrca
    djnz .mask_shift
.mask_ok:
    ld   c, a                  ; C = maschera del pixel

    ld   a, (ix+3)
    sub  (ix+4)                ; A = lunghezza del filo
    ret  z
    ret  c
    ld   h, a                  ; H = lunghezza del filo

    ld   a, (ix+8)
    cp   $FF
    jr   nz, .incremental
    ld   d, (ix+4)
    ld   b, h
    jr   Ragno_ThreadRows

.incremental:
    ld   b, 2
    ld   a, h
    cp   2
    jr   nc, .new_rows
    ld   b, a
.new_rows:
    ld   a, (ix+3)
    sub  b
    ld   d, a
    call Ragno_ThreadRows

    ; Blocco a rotazione: offset = ((Y / 2) & 15) * 8
    ld   a, (ix+3)
    add  a, a
    add  a, a
    and  $78
    cp   h
    ret  nc                    ; Blocco oltre la fine del filo
    ld   d, a
    ld   a, h
    sub  d
    cp   8
    jr   c, .block_count
    ld   a, 8
.block_count:
    ld   b, a
    ld   a, d
    add  a, (ix+4)
    ld   d, a

; Input: D = prima riga, B = numero righe, E = X colonna, C = maschera
Ragno_ThreadRows:
    push bc
    push de
.row:
    ld   a, e
    call Gfx_GetBackgroundByte
    or   c
    call VDP_WritePixelByte
    inc  d
    djnz .row
    pop  de

    ; Il filo sovrascrive il byte intero: se tocca Willy, va ridisegnato
    push de
    ld   b, d
    ld   c, (ix+2)
    call CheckEnemyWillyOverlap
    pop  de
    pop  bc
    ret
