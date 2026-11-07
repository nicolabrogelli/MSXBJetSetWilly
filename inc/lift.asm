;===========================================================================
; lift.asm - Moving Platform (Elevator) Manager for MSX1 SCREEN 2
; Platform is 3 tiles wide (24 pixels), 1 tile high (8 pixels)
; Uses room's Wall tile bitmap and color
;===========================================================================

lift_draw_row:     EQU sprite_staging_pat + 0   ; Row_Start (0..15)
lift_draw_offset:  EQU sprite_staging_pat + 1   ; Line_Offset (0..7)
lift_draw_col:     EQU sprite_staging_pat + 2   ; Col corrente (0..31)
lift_draw_color:   EQU sprite_staging_pat + 3   ; Colore Wall MSX o colore sfondo
lift_draw_color2:  EQU sprite_staging_pat + 4   ; Colore sfondo parte 2
lift_draw_count:   EQU sprite_staging_pat + 5   ; Contatore scanline (1..8)

;---------------------------------------------------------------------------
; Lift_SetPGTAddress
; Imposta l'indirizzo di scrittura in VRAM PGT ($0000..$0FFF)
; Formula: H = Row (0..15), L = (Col * 8) + Line_Offset
; Input: B = Row (0..15), C = Col (0..31), D = Line_Offset (0..7)
; Distrugge: A, HL
;---------------------------------------------------------------------------
Lift_SetPGTAddress:
    ld   a, c
    rlca
    rlca
    rlca
    and  $F8
    add  a, d
    ld   l, a
    ld   h, b                  ; H = Row (0..15) -> Indirizzo $0000..$0FFF
    jp   VDP_SetWriteAddress

;---------------------------------------------------------------------------
; Lift_SetPCTAddress
; Imposta l'indirizzo di scrittura in VRAM PCT ($2000..$2FFF)
; Formula: H = Row | $20 (32..47), L = (Col * 8) + Line_Offset
; Input: B = Row (0..15), C = Col (0..31), D = Line_Offset (0..7)
; Distrugge: A, HL
;---------------------------------------------------------------------------
Lift_SetPCTAddress:
    ld   a, c
    rlca
    rlca
    rlca
    and  $F8
    add  a, d
    ld   l, a
    ld   a, b
    or   $20                   ; H = Row | $20 -> Indirizzo $2000..$2FFF
    ld   h, a
    jp   VDP_SetWriteAddress

;---------------------------------------------------------------------------
; Lift_InitRoom
; Inizializza l'ascensore per la stanza corrente.
; Chiamata durante LoadRoomAndRestart mentre Pagina 2 contiene il banco ROM
; della stanza corrente.
;---------------------------------------------------------------------------
Lift_InitRoom:
    push hl
    push de
    push bc

    ld   hl, (room_ptr)
    ld   de, OFFSET_LIFT_DATA
    add  hl, de

    ld   a, (hl)               ; Byte 0: Active / Direction (0 = assente, 1 = scende, 2 = sale)
    ld   (lift_active), a
    or   a
    jr   z, .no_lift

    ld   (lift_dir), a         ; 1 = verso il basso, 2 = verso l'alto
    inc  hl

    ; Byte 1: Colonna iniziale (0..31) -> lift_x = Col * 8
    ld   a, (hl)
    rlca
    rlca
    rlca
    and  $F8
    ld   (lift_x), a
    inc  hl

    ; Byte 2: Riga iniziale (0..15) -> lift_min_y = Row * 8
    ld   a, (hl)
    rlca
    rlca
    rlca
    and  $F8
    ld   (lift_min_y), a       ; Limite superiore (top)
    inc  hl

    ; Byte 3: Escursione verticale Delta Y -> lift_max_y = lift_min_y + Delta Y
    ld   a, (hl)
    ld   c, a
    ld   a, (lift_min_y)
    add  a, c
    ld   (lift_max_y), a       ; Limite inferiore (bottom)

    ; Posizione iniziale:
    ; Se lift_dir == 2 (inizia salendo), parte da lift_max_y
    ; Altrimenti (lift_dir == 1, inizia scendendo), parte da lift_min_y
    ld   a, (lift_dir)
    cp   2
    jr   z, .start_at_bottom
    ld   a, (lift_min_y)
    jr   .store_initial_y
.start_at_bottom:
    ld   a, (lift_max_y)
.store_initial_y:
    ld   (lift_y), a

    ld   a, $FF
    ld   (lift_old_y), a       ; $FF indica che non e' ancora stato disegnato
    xor  a
    ld   (willy_on_lift), a
    jr   .init_done

.no_lift:
    xor  a
    ld   (willy_on_lift), a
    ld   a, $FF
    ld   (lift_old_y), a

.init_done:
    call HLift_InitRoom        ; Ascensore orizzontale (offset 290)
    pop  bc
    pop  de
    pop  hl
    ret

;---------------------------------------------------------------------------
; Lift_Update
; Aggiorna la posizione Y della piattaforma mobile (2 pixel per frame).
; Chiamata ogni frame nel MainGameLoop.
;---------------------------------------------------------------------------
Lift_Update:
    call HLift_Update          ; Ascensore orizzontale
    ld   a, (lift_active)
    or   a
    ret  z

    ; Salva posizione Y corrente per la cancellazione del frame precedente
    ld   a, (lift_y)
    ld   (lift_old_y), a

    ; Controlla direzione corrente: 1 = scende, 2 = sale
    ld   a, (lift_dir)
    cp   2
    jr   z, .move_up

.move_down:
    ld   a, (lift_y)
    add  a, LIFT_SPEED         ; +2 pixel
    ld   c, a
    ld   a, (lift_max_y)
    cp   c
    jr   nc, .down_within_limit ; lift_max_y >= C -> OK
    ld   c, a                  ; Clamp a lift_max_y
    ld   a, 2
    ld   (lift_dir), a         ; Inverti direzione -> ora sale!
.down_within_limit:
    ld   a, c
    ld   (lift_y), a
    ret

.move_up:
    ld   a, (lift_y)
    sub  LIFT_SPEED         ; -2 pixel
    ld   c, a
    ld   a, (lift_min_y)
    cp   c
    jr   c, .up_within_limit   ; lift_min_y < C -> OK
    ld   c, a                  ; Clamp a lift_min_y
    ld   a, 1
    ld   (lift_dir), a         ; Inverti direzione -> ora scende!
.up_within_limit:
    ld   a, c
    ld   (lift_y), a
    ret

;===========================================================================
; FISICA ASCENSORI (verticale + orizzontale)
; willy_on_lift: 0 = a terra/in aria, LIFT_ID_V = ascensore verticale,
;                LIFT_ID_H = ascensore orizzontale
; Le routine Lift_Probe* sono generiche: ricevono la piattaforma in
; E = X pixel (bordo sinistro), D = Y pixel (superficie superiore).
;===========================================================================

;---------------------------------------------------------------------------
; Lift_CheckOverlapE
; Sovrapposizione orizzontale tra Willy (8 px) e una piattaforma (24 px):
; liftX <= PlayerX + 7  E  PlayerX < liftX + 24
; (calcolata come differenza, senza overflow per liftX fino a 232)
; Input: C = PlayerX, E = X piattaforma
; Output: Carry SET se sovrapposti. Distrugge solo A.
;---------------------------------------------------------------------------
Lift_CheckOverlapE:
    ld   a, c
    sub  e                     ; A = PlayerX - liftX
    jr   c, .left_side
    cp   LIFT_WIDTH_PIXELS     ; Carry SET se PlayerX - liftX < 24
    ret
.left_side:
    cp   $F9                   ; PlayerX < liftX: sovrapposto se liftX - PlayerX <= 7
    ccf                        ; Carry SET se A >= $F9
    ret

;---------------------------------------------------------------------------
; Lift_CheckHorizontalOverlap
; Sovrapposizione con l'ascensore VERTICALE.
; Input: C = PlayerX. Output: Carry SET se sovrapposto. Preserva BC, DE, HL.
;---------------------------------------------------------------------------
Lift_CheckHorizontalOverlap:
    push de
    ld   a, (lift_x)
    ld   e, a
    call Lift_CheckOverlapE
    pop  de
    ret

;---------------------------------------------------------------------------
; Lift_CheckRiddenOverlap
; Sovrapposizione con l'ascensore su cui Willy si trova (willy_on_lift).
; Input: C = PlayerX. Output: Carry SET se sovrapposto. Preserva BC, DE, HL.
;---------------------------------------------------------------------------
Lift_CheckRiddenOverlap:
    push de
    ld   a, (willy_on_lift)
    cp   LIFT_ID_H
    ld   a, (lift_x)
    jr   nz, .got_x
    ld   a, (hlift_x)
.got_x:
    ld   e, a
    call Lift_CheckOverlapE
    pop  de
    ret

;---------------------------------------------------------------------------
; Lift_WillyFellOff
; Willy esce dal bordo della piattaforma: inizia a cadere (con coyote time).
; Output: Carry CLEAR
;---------------------------------------------------------------------------
Lift_WillyFellOff:
    xor  a
    ld   (willy_on_lift), a
    ld   (on_ground), a
    ld   (velocity_y), a
    ld   a, (PlayerPos+1)
    ld   (jump_start_y), a
    ld   a, COYOTE_TIME_FRAMES
    ld   (coyote_timer), a
    or   a                     ; Carry CLEAR
    ret

;---------------------------------------------------------------------------
; Lift_UpdateWillyPosition
; Se Willy e' a bordo di un ascensore ne segue il movimento.
; Output: Carry SET se Willy viene schiacciato (il chiamante salta a WillyDies)
;---------------------------------------------------------------------------
Lift_UpdateWillyPosition:
    ld   a, (willy_on_lift)
    or   a
    ret  z                     ; Carry CLEAR
    cp   LIFT_ID_H
    jp   z, HLift_UpdateWillyPosition

    ; --- Ascensore verticale ---
    ld   a, (lift_active)
    or   a
    jr   z, Lift_WillyFellOff

    ; 1. Verifica se Willy e' ancora orizzontalmente sulla piattaforma
    ld   bc, (PlayerPos)       ; C = PlayerX, B = PlayerY
    call Lift_CheckHorizontalOverlap
    jr   nc, Lift_WillyFellOff

    ; 2. Allinea Willy alla quota dell'ascensore: PlayerY = lift_y - 16
    ld   a, (lift_y)
    sub  16
    ld   (PlayerPos+1), a
    ld   a, 1
    ld   (on_ground), a
    xor  a
    ld   (velocity_y), a

    ; 3. Se sale, controlla se la testa di Willy tocca ostacoli solidi
    ld   a, (lift_dir)
    cp   2
    jr   nz, .safe

    ld   bc, (PlayerPos)       ; Angolo testa sinistro
    call Phys_CheckSolid
    ret  c                     ; Schiacciato contro il soffitto!

    ld   bc, (PlayerPos)       ; Angolo testa destro
    ld   a, c
    add  a, 7
    ld   c, a
    jp   Phys_CheckSolid       ; Carry SET = schiacciato

.safe:
    or   a
    ret

;---------------------------------------------------------------------------
; Lift_CheckCrushWilly
; Verifica se un ascensore schiaccia Willy:
;  - orizzontale che lo spinge contro un muro (HLift_PushWilly)
;  - verticale che scende su Willy fermo a terra
; Output: Carry SET se Willy viene schiacciato
;---------------------------------------------------------------------------
Lift_CheckCrushWilly:
    call HLift_PushWilly
    ret  c

    ld   a, (lift_active)
    or   a
    ret  z

    ld   a, (willy_on_lift)
    cp   LIFT_ID_V
    jr   z, .safe              ; Se e' sopra, non e' sotto!

    ld   a, (on_ground)
    or   a
    ret  z                     ; A mezz'aria non viene schiacciato

    ld   a, (lift_dir)
    cp   1
    jr   nz, .safe             ; Solo se scende

    ld   bc, (PlayerPos)
    call Lift_CheckHorizontalOverlap
    ret  nc

    ; Fondo dell'ascensore = lift_y + 8, testa di Willy = PlayerY (B)
    ld   a, (lift_y)
    add  a, 8
    cp   b
    jr   c, .safe              ; Ascensore ancora sopra Willy

    ld   a, b
    add  a, 8
    ld   hl, lift_y
    cp   (hl)
    jr   c, .safe              ; Ascensore gia' oltre

    scf                        ; Schiacciato sotto l'ascensore!
    ret

.safe:
    or   a
    ret

;---------------------------------------------------------------------------
; Lift_ProbeSide
; Input: C = X pixel da controllare, B = Y Willy, E = X lift, D = Y lift
; Output: Carry SET se il punto (C, B..B+15) tocca la piattaforma
; Distrugge solo A.
;---------------------------------------------------------------------------
Lift_ProbeSide:
    ld   a, b
    add  a, 15
    cp   d
    jr   c, .no                ; Willy completamente sopra
    ld   a, d
    add  a, 7
    cp   b
    jr   c, .no                ; Willy completamente sotto
    ld   a, c
    sub  e
    jr   c, .no                ; A sinistra della piattaforma
    cp   LIFT_WIDTH_PIXELS     ; Carry SET se dentro [liftX, liftX+23]
    ret
.no:
    or   a
    ret

;---------------------------------------------------------------------------
; Lift_CheckSideCollision
; Verifica se Willy collide orizzontalmente con il lato di un ascensore
; (esclude quello su cui sta viaggiando).
; Input: C = X pixel (da controllare), B = Y pixel
; Output: Carry SET se bloccato. Preserva BC, DE, HL.
;---------------------------------------------------------------------------
Lift_CheckSideCollision:
    push de
    ld   a, (lift_active)
    or   a
    jr   z, .try_h
    ld   a, (willy_on_lift)
    cp   LIFT_ID_V
    jr   z, .try_h
    ld   a, (lift_x)
    ld   e, a
    ld   a, (lift_y)
    ld   d, a
    call Lift_ProbeSide
    jr   c, .hit
.try_h:
    ld   a, (hlift_active)
    or   a
    jr   z, .none
    ld   a, (willy_on_lift)
    cp   LIFT_ID_H
    jr   z, .none
    ld   a, (hlift_x)
    ld   e, a
    ld   a, (hlift_y)
    ld   d, a
    call Lift_ProbeSide
    jr   c, .hit
.none:
    pop  de
    or   a
    ret
.hit:
    pop  de
    scf
    ret

;---------------------------------------------------------------------------
; Lift_ProbeLanding
; Input: C = PlayerX, B = new PlayerY, E = X lift, D = Y lift
; Output: Carry SET se atterrato (B e PlayerPos+1 = Y lift - 16)
;---------------------------------------------------------------------------
Lift_ProbeLanding:
    call Lift_CheckOverlapE
    ret  nc

    ; new_feet deve essere >= Y lift
    ld   a, b
    add  a, 16
    cp   d
    jr   c, .no

    ; old_feet deve essere <= Y lift + 6 (tolleranza)
    ld   a, (PlayerPosOld+1)
    add  a, 16
    ld   e, a
    ld   a, d
    add  a, 6
    cp   e
    jr   c, .no

    ld   a, d
    sub  16
    ld   b, a
    ld   (PlayerPos+1), a
    scf
    ret
.no:
    or   a
    ret

;---------------------------------------------------------------------------
; Phys_CheckLiftLanding
; Verifica se Willy in caduta atterra su un ascensore. Imposta willy_on_lift.
; Input: C = PlayerX, B = new PlayerY
; Output: Carry SET se atterrato (B = nuova Y), RESET altrimenti (BC invariati)
;---------------------------------------------------------------------------
Phys_CheckLiftLanding:
    push de
    ld   a, (lift_active)
    or   a
    jr   z, .try_h
    ld   a, (lift_x)
    ld   e, a
    ld   a, (lift_y)
    ld   d, a
    call Lift_ProbeLanding
    ld   a, LIFT_ID_V
    jr   c, .landed
.try_h:
    ld   a, (hlift_active)
    or   a
    jr   z, .none
    ld   a, (hlift_x)
    ld   e, a
    ld   a, (hlift_y)
    ld   d, a
    call Lift_ProbeLanding
    ld   a, LIFT_ID_H
    jr   c, .landed
.none:
    pop  de
    or   a
    ret
.landed:
    ld   (willy_on_lift), a
    pop  de
    scf
    ret

;---------------------------------------------------------------------------
; Lift_ProbeWalkOn
; Input: C = PlayerX, B = PlayerY, E = X lift, D = Y lift
; Output: Carry SET se agganciato (|piedi - Y lift| <= 4)
;---------------------------------------------------------------------------
Lift_ProbeWalkOn:
    call Lift_CheckOverlapE
    ret  nc
    ld   a, b
    add  a, 16
    sub  d
    bit  7, a
    jr   z, .delta_pos
    neg
.delta_pos:
    cp   5
    jr   nc, .no
    ld   a, d
    sub  16
    ld   b, a
    ld   (PlayerPos+1), a
    scf
    ret
.no:
    or   a
    ret

;---------------------------------------------------------------------------
; Phys_CheckLiftWalkOn
; Se Willy e' a terra e cammina su un ascensore alla stessa quota.
; Input: C = PlayerX, B = PlayerY
; Output: Carry SET se agganciato (willy_on_lift impostato)
;---------------------------------------------------------------------------
Phys_CheckLiftWalkOn:
    ld   a, (willy_on_lift)
    or   a
    ret  nz                    ; Gia' sopra, Carry CLEAR
    push de
    ld   a, (lift_active)
    or   a
    jr   z, .try_h
    ld   a, (lift_x)
    ld   e, a
    ld   a, (lift_y)
    ld   d, a
    call Lift_ProbeWalkOn
    ld   a, LIFT_ID_V
    jr   c, .hooked
.try_h:
    ld   a, (hlift_active)
    or   a
    jr   z, .none
    ld   a, (hlift_x)
    ld   e, a
    ld   a, (hlift_y)
    ld   d, a
    call Lift_ProbeWalkOn
    ld   a, LIFT_ID_H
    jr   c, .hooked
.none:
    pop  de
    or   a
    ret
.hooked:
    ld   (willy_on_lift), a
    pop  de
    scf
    ret

;---------------------------------------------------------------------------
; Lift_Render
; Cancella la vecchia posizione dell'ascensore e disegna quella nuova.
; Chiamata all'inizio del MainGameLoop prima dei nemici e di Willy.
;---------------------------------------------------------------------------
Lift_Render:
    call HLift_Render          ; Ascensore orizzontale
    ld   a, (lift_active)
    or   a
    ret  z

    push bc
    push de
    push hl

    ; 1. Se lift_old_y != $FF, cancella la vecchia posizione ripristinando il background
    ld   a, (lift_old_y)
    cp   $FF
    jr   z, .skip_erase
    ld   b, a                  ; B = lift_old_y
    call Lift_Erase

.skip_erase:
    ; 2. Disegna l'ascensore alla posizione Y corrente
    ld   a, (lift_y)
    ld   b, a                  ; B = lift_y
    call Lift_Draw

    pop  hl
    pop  de
    pop  bc
    ret

;---------------------------------------------------------------------------
; Lift_Redraw
; Ridisegna l'ascensore alla posizione corrente (senza cancellare).
; Chiamata dopo il rendering di nemici e Willy: le loro routine di
; cancellazione ripristinano lo sfondo della stanza (che non conosce il lift)
; e possono cancellare alcune linee della piattaforma.
;---------------------------------------------------------------------------
Lift_Redraw:
    call HLift_Redraw          ; Ascensore orizzontale
    ld   a, (lift_active)
    or   a
    ret  z
    push bc
    ld   a, (lift_y)
    ld   b, a
    call Lift_Draw
    pop  bc
    ret

;---------------------------------------------------------------------------
; Lift_Draw
; Disegna la piattaforma larga 3 tile (24 pixel) x 8 scanline a coordinata Y in B.
; Usa il tile Wall della stanza:
;   Bitmap: room_tiles_data + 19 (8 byte)
;   Colore: room_tiles_data + 18 convertito in formato MSX
; Input: B = Y pixel (0..127)
;---------------------------------------------------------------------------
Lift_Draw:
    push bc
    push de
    push hl

    ; Row_Start = Y / 8
    ld   a, b
    rrca
    rrca
    rrca
    and  15
    ld   (lift_draw_row), a

    ; Line_Offset = Y & 7
    ld   a, b
    and  7
    ld   (lift_draw_offset), a

    ; Col_Start = lift_x / 8
    ld   a, (lift_x)
    rrca
    rrca
    rrca
    and  31
    ld   (lift_draw_col), a

    ; Ottieni Colore Wall MSX
    ld   a, (room_tiles_data + 18)
    call VDP_SpectrumAttrToMSXColor
    ld   (lift_draw_color), a

    ; Ciclo sulle 3 colonne
    ld   e, LIFT_WIDTH_TILES       ; E = 3
.col_loop:
    ; --- PARTE 1: da Line_Offset a 7 alla riga Row_Start ---
    ; Count1 = 8 - Line_Offset
    ld   a, (lift_draw_offset)
    ld   d, a                      ; D = Line_Offset
    ld   a, 8
    sub  d
    ld   (lift_draw_count), a

    ; 1. Imposta indirizzo PGT Parte 1
    ld   a, (lift_draw_row)
    ld   b, a
    ld   a, (lift_draw_col)
    ld   c, a
    call Lift_SetPGTAddress

    ; Invia Count1 byte da room_tiles_data + 19
    push de
    ld   a, (lift_draw_count)
    ld   b, a
    ld   hl, room_tiles_data + 19
    ld   c, VDP_DATA
.pat_p1:
    ld   a, (hl)
    out  (c), a
    inc  hl
    djnz .pat_p1
    pop  de

    ; 2. Imposta indirizzo PCT Parte 1
    ld   a, (lift_draw_row)
    ld   b, a
    ld   a, (lift_draw_col)
    ld   c, a
    ld   a, (lift_draw_offset)
    ld   d, a
    call Lift_SetPCTAddress

    ; Invia Count1 byte di Colore Wall
    ld   a, (lift_draw_count)
    ld   b, a
    ld   a, (lift_draw_color)
    ld   c, VDP_DATA
.col_p1:
    out  (c), a
    djnz .col_p1

    ; --- PARTE 2: se Line_Offset != 0, da linea 0 a Line_Offset - 1 alla riga Row_Start + 1 ---
    ld   a, (lift_draw_offset)
    or   a
    jr   z, .next_col

    ; Row2 = Row_Start + 1
    ld   a, (lift_draw_row)
    inc  a
    cp   16
    jr   nc, .next_col             ; Fuori schermo verticale
    ld   b, a                      ; B = Row2

    ; Count2 = Line_Offset
    ld   a, (lift_draw_offset)
    ld   (lift_draw_count), a

    ; 3. Imposta indirizzo PGT Parte 2 (Offset in cella = 0)
    ld   a, (lift_draw_col)
    ld   c, a
    ld   d, 0                      ; D = Line_Offset = 0
    call Lift_SetPGTAddress

    ; Invia Count2 byte da room_tiles_data + 19 + (8 - Line_Offset)
    push de
    ld   a, 8
    ld   hl, lift_draw_offset
    sub  (hl)                      ; A = 8 - Line_Offset
    ld   l, a
    ld   h, 0
    ld   de, room_tiles_data + 19
    add  hl, de                    ; HL = bitmap Wall offset

    ld   a, (lift_draw_count)
    ld   b, a
    ld   c, VDP_DATA
.pat_p2:
    ld   a, (hl)
    out  (c), a
    inc  hl
    djnz .pat_p2
    pop  de

    ; 4. Imposta indirizzo PCT Parte 2 (Offset in cella = 0)
    ld   a, (lift_draw_row)
    inc  a
    ld   b, a
    ld   a, (lift_draw_col)
    ld   c, a
    ld   d, 0
    call Lift_SetPCTAddress

    ; Invia Count2 byte di Colore Wall
    ld   a, (lift_draw_count)
    ld   b, a
    ld   a, (lift_draw_color)
    ld   c, VDP_DATA
.col_p2:
    out  (c), a
    djnz .col_p2

.next_col:
    ld   hl, lift_draw_col
    inc  (hl)
    dec  e
    jp   nz, .col_loop

    pop  hl
    pop  de
    pop  bc
    ret

;---------------------------------------------------------------------------
; Lift_Erase
; Ripristina il background originale alle coordinate Y precedenti (in B)
; per le 3 colonne occupate dall'ascensore.
; Input: B = lift_old_y (0..127)
;---------------------------------------------------------------------------
Lift_Erase:
    push bc
    push de
    push hl

    ; Row_Start = Y / 8
    ld   a, b
    rrca
    rrca
    rrca
    and  15
    ld   (lift_draw_row), a

    ; Line_Offset = Y & 7
    ld   a, b
    and  7
    ld   (lift_draw_offset), a

    ; Col_Start = lift_x / 8
    ld   a, (lift_x)
    rrca
    rrca
    rrca
    and  31
    ld   (lift_draw_col), a

    ld   e, LIFT_WIDTH_TILES       ; E = 3
.erase_col_loop:
    ; --- PARTE 1: da Line_Offset a 7 alla riga Row_Start ---
    ld   a, (lift_draw_row)
    ld   b, a
    ld   a, (lift_draw_col)
    ld   c, a
    call Lift_GetCellBgInfo        ; HL = puntatore bitmap (8 byte), A = colore MSX
    ld   (lift_draw_color), a

    ; Aggiungi Line_Offset al puntatore bitmap
    ld   a, (lift_draw_offset)
    ld   d, a                      ; D = Line_Offset
    add  a, l
    ld   l, a
    jr   nc, .no_c_er1
    inc  h
.no_c_er1:
    push hl                        ; Salva puntatore bitmap linea corrente

    ; Count1 = 8 - Line_Offset
    ld   a, 8
    sub  d
    ld   (lift_draw_count), a

    ; 1. Imposta indirizzo PGT Parte 1
    ld   a, (lift_draw_row)
    ld   b, a
    ld   a, (lift_draw_col)
    ld   c, a
    call Lift_SetPGTAddress

    ; Invia Count1 byte bitmap
    pop  hl                        ; Ripristina puntatore bitmap
    push de
    ld   a, (lift_draw_count)
    ld   b, a
    ld   c, VDP_DATA
.er_pat_p1:
    ld   a, (hl)
    out  (c), a
    inc  hl
    djnz .er_pat_p1
    pop  de

    ; 2. Imposta indirizzo PCT Parte 1
    ld   a, (lift_draw_row)
    ld   b, a
    ld   a, (lift_draw_col)
    ld   c, a
    ld   a, (lift_draw_offset)
    ld   d, a
    call Lift_SetPCTAddress

    ; Invia Count1 byte colore originale
    ld   a, (lift_draw_count)
    ld   b, a
    ld   a, (lift_draw_color)
    ld   c, VDP_DATA
.er_col_p1:
    out  (c), a
    djnz .er_col_p1

    ; --- PARTE 2: se Line_Offset != 0 ---
    ld   a, (lift_draw_offset)
    or   a
    jr   z, .erase_next_col

    ; Row2 = Row_Start + 1
    ld   a, (lift_draw_row)
    inc  a
    cp   16
    jr   nc, .erase_next_col
    ld   b, a
    ld   a, (lift_draw_col)
    ld   c, a
    call Lift_GetCellBgInfo        ; HL = puntatore bitmap, A = colore MSX
    ld   (lift_draw_color2), a
    push hl                        ; Salva puntatore bitmap (da linea 0)

    ; Count2 = Line_Offset
    ld   a, (lift_draw_offset)
    ld   (lift_draw_count), a

    ; 3. Imposta indirizzo PGT Parte 2 (Offset = 0)
    ld   a, (lift_draw_row)
    inc  a
    ld   b, a
    ld   a, (lift_draw_col)
    ld   c, a
    ld   d, 0
    call Lift_SetPGTAddress

    ; Invia Count2 byte bitmap
    pop  hl
    push de
    ld   a, (lift_draw_count)
    ld   b, a
    ld   c, VDP_DATA
.er_pat_p2:
    ld   a, (hl)
    out  (c), a
    inc  hl
    djnz .er_pat_p2
    pop  de

    ; 4. Imposta indirizzo PCT Parte 2 (Offset = 0)
    ld   a, (lift_draw_row)
    inc  a
    ld   b, a
    ld   a, (lift_draw_col)
    ld   c, a
    ld   d, 0
    call Lift_SetPCTAddress

    ; Invia Count2 byte colore originale
    ld   a, (lift_draw_count)
    ld   b, a
    ld   a, (lift_draw_color2)
    ld   c, VDP_DATA
.er_col_p2:
    out  (c), a
    djnz .er_col_p2

.erase_next_col:
    ld   hl, lift_draw_col
    inc  (hl)
    dec  e
    jp   nz, .erase_col_loop

    pop  hl
    pop  de
    pop  bc
    ret

;---------------------------------------------------------------------------
; Lift_GetCellBgInfo
; Restituisce il puntatore al bitmap (8 byte) e il colore MSX per la cella (Row in B, Col in C)
; Input: B = Row (0..15), C = Col (0..31)
; Output: HL = puntatore bitmap (8 byte in RAM/ROM), A = colore MSX
; Preserva: BC, DE
;---------------------------------------------------------------------------
Lift_GetCellBgInfo:
    push bc
    push de

    ; CellIndex = B * 32 + C
    ld   l, b
    ld   h, 0
    add  hl, hl
    add  hl, hl
    add  hl, hl
    add  hl, hl
    add  hl, hl                ; Row * 32
    ld   e, c
    ld   d, 0
    add  hl, de                ; HL = CellIndex (0..511)

    ; 1. Leggi colore originale MSX dalla cache room_cell_colors
    push hl
    ld   de, room_cell_colors
    add  hl, de
    ld   a, (hl)               ; A = colore MSX
    pop  hl
    push af                    ; Salva colore MSX sullo stack

    ; 2. Controlla se c'e' un item attivo nella cella
    push hl
    ld   de, items_grid
    add  hl, de
    ld   a, (hl)
    pop  hl
    or   a
    jr   z, .cell_not_item

    ; E' un item: usa la bitmap dell'item
    ld   hl, (room_item_graphic_ptr)
    pop  af                    ; A = colore MSX
    pop  de
    pop  bc
    ret

.cell_not_item:
    ; Non e' un item: leggi tipo da unpacked_layout
    push hl
    ld   de, unpacked_layout
    add  hl, de
    ld   a, (hl)               ; A = tipo tile (0..5)
    pop  hl

    ; Ottieni il puntatore al bitmap da room_tile_table (TileIndex * 2)
    add  a, a                  ; *2
    ld   e, a
    ld   d, 0
    ld   hl, room_tile_table
    add  hl, de
    ld   a, (hl)
    inc  hl
    ld   h, (hl)
    ld   l, a                  ; HL = puntatore bitmap tile (8 byte)

    pop  af                    ; A = colore MSX
    pop  de
    pop  bc
    ret

;---------------------------------------------------------------------------
; Lift_ProbeCeiling
; Input: C = PlayerX, B = new PlayerY, E = X lift, D = Y lift
; Output: Carry SET se la testa colpisce il fondo (B = Y lift + 8)
;---------------------------------------------------------------------------
Lift_ProbeCeiling:
    call Lift_CheckOverlapE
    ret  nc
    ld   a, d
    add  a, 8
    ld   d, a                  ; D = fondo piattaforma

    ; old_head deve essere >= fondo - 2 (era sotto o a filo del fondo)
    ld   a, (PlayerPosOld+1)
    add  a, 2
    cp   d
    jr   c, .no

    ; new_head deve aver raggiunto o superato il fondo
    ld   a, d
    cp   b
    jr   c, .no

    ld   b, d                  ; B = fondo (clampata)
    scf
    ret
.no:
    or   a
    ret

;---------------------------------------------------------------------------
; Phys_CheckLiftCeilingCollision
; Controlla se la testa di Willy colpisce il fondo di un ascensore da sotto.
; Input: C = PlayerX, B = new PlayerY
; Output: Carry SET se colpisce (B clampato al fondo), RESET altrimenti
;---------------------------------------------------------------------------
Phys_CheckLiftCeilingCollision:
    ld   a, (willy_on_lift)
    or   a
    ret  nz                    ; Se e' sopra un ascensore, Carry CLEAR
    push de
    ld   a, (lift_active)
    or   a
    jr   z, .try_h
    ld   a, (lift_x)
    ld   e, a
    ld   a, (lift_y)
    ld   d, a
    call Lift_ProbeCeiling
    jr   c, .hit
.try_h:
    ld   a, (hlift_active)
    or   a
    jr   z, .none
    ld   a, (hlift_x)
    ld   e, a
    ld   a, (hlift_y)
    ld   d, a
    call Lift_ProbeCeiling
    jr   c, .hit
.none:
    pop  de
    or   a
    ret
.hit:
    pop  de
    scf
    ret
