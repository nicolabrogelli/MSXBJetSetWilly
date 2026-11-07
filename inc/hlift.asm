;===========================================================================
; hlift.asm - Ascensore Orizzontale (piattaforma mobile sinistra/destra)
; Piattaforma 3 tile (24 pixel) x 1 tile (8 pixel), Y allineata alla riga,
; X a passi di HLIFT_SPEED pixel (scorrimento software al pixel).
; Grafica: bitmap del tile Wall della stanza; colore: Ink del Wall su Paper
; dello sfondo di ogni cella (evita il blocco di colore nelle celle parziali).
;
; Dati stanza (offset OFFSET_HLIFT_DATA = 290, 4 byte):
;   Byte 0: 0 = assente, 1 = parte a sinistra e va a destra,
;           2 = parte a destra e va a sinistra
;   Byte 1: Colonna sinistra della corsa (0..29) -> hlift_min_x = Col * 8
;   Byte 2: Riga della piattaforma (0..15)       -> hlift_y = Riga * 8
;   Byte 3: Escursione orizzontale Delta X (pixel) -> hlift_max_x = min_x + DX
;           (vincolo: Col*8 + DeltaX <= 232)
;===========================================================================

;---------------------------------------------------------------------------
; HLift_InitRoom
; Legge i 4 byte dell'ascensore orizzontale della stanza corrente.
; Chiamata da Lift_InitRoom (Pagina 2 = banco ROM della stanza).
; Distrugge: A, BC, DE, HL
;---------------------------------------------------------------------------
HLift_InitRoom:
    ld   a, $FF
    ld   (hlift_old_x), a      ; $FF = non ancora disegnato
    xor  a
    ld   (hlift_dx), a

    ld   hl, (room_ptr)
    ld   de, OFFSET_HLIFT_DATA
    add  hl, de

    ld   a, (hl)               ; Byte 0: Active / Direzione
    ld   (hlift_active), a
    or   a
    ret  z
    ld   (hlift_dir), a
    inc  hl

    ld   a, (hl)               ; Byte 1: Colonna -> min_x = Col * 8
    add  a, a
    add  a, a
    add  a, a
    ld   (hlift_min_x), a
    ld   c, a
    inc  hl

    ld   a, (hl)               ; Byte 2: Riga -> Y = Riga * 8
    and  15
    add  a, a
    add  a, a
    add  a, a
    ld   (hlift_y), a
    inc  hl

    ld   a, (hl)               ; Byte 3: Delta X -> max_x = min_x + Delta X
    add  a, c
    ld   (hlift_max_x), a

    ; Posizione iniziale: dir 2 parte da max_x, altrimenti da min_x
    ld   a, (hlift_dir)
    cp   2
    ld   a, (hlift_min_x)
    jr   nz, .store_x
    ld   a, (hlift_max_x)
.store_x:
    ld   (hlift_x), a

    ; Ink del tile Wall (nibble alto del colore MSX)
    ld   a, (room_tiles_data + 18)
    call VDP_SpectrumAttrToMSXColor
    and  $F0
    ld   (hlift_ink), a
    ret

;---------------------------------------------------------------------------
; HLift_Update
; Muove la piattaforma di HLIFT_SPEED pixel e calcola hlift_dx (con segno),
; usato per trasportare Willy. Chiamata da Lift_Update.
;---------------------------------------------------------------------------
HLift_Update:
    ld   a, (hlift_active)
    or   a
    ret  z

    ld   a, (hlift_x)
    ld   (hlift_old_x), a
    ld   b, a                  ; B = X precedente

    ld   a, (hlift_dir)
    cp   2
    jr   z, .move_left

.move_right:
    ld   a, b
    add  a, HLIFT_SPEED
    ld   c, a
    ld   a, (hlift_max_x)
    cp   c
    jr   nc, .store            ; max_x >= nuova X -> OK
    ld   c, a                  ; Clamp a max_x
    ld   a, 2
    ld   (hlift_dir), a        ; Inverti -> ora va a sinistra
    jr   .store

.move_left:
    ld   a, b
    sub  HLIFT_SPEED
    jr   c, .clamp_left        ; Underflow sotto X = 0
    ld   c, a
    ld   a, (hlift_min_x)
    cp   c
    jr   c, .store             ; min_x < nuova X -> OK
.clamp_left:
    ld   a, (hlift_min_x)
    ld   c, a                  ; Clamp a min_x
    ld   a, 1
    ld   (hlift_dir), a        ; Inverti -> ora va a destra

.store:
    ld   a, c
    ld   (hlift_x), a
    sub  b
    ld   (hlift_dx), a         ; Spostamento effettivo del frame (-2..+2)
    ret

;---------------------------------------------------------------------------
; HLift_NewRange
; Output: D = prima colonna occupata, E = ultima colonna occupata (posizione
; corrente). Distrugge A, C.
;---------------------------------------------------------------------------
HLift_NewRange:
    ld   a, (hlift_x)
    ld   c, a
    rrca
    rrca
    rrca
    and  31
    ld   d, a
    ld   a, c
    add  a, LIFT_WIDTH_PIXELS - 1
    rrca
    rrca
    rrca
    and  31
    ld   e, a
    ret

;---------------------------------------------------------------------------
; HLift_Render
; Aggiorna a video le celle occupate dalla vecchia e dalla nuova posizione
; (unione), componendo sfondo + piattaforma in un solo passaggio: niente
; cancella-e-ridisegna, quindi niente sfarfallio.
;---------------------------------------------------------------------------
HLift_Render:
    ld   a, (hlift_active)
    or   a
    ret  z
    push bc
    push de
    push hl

    call HLift_NewRange        ; D..E = celle nuove
    ld   a, (hlift_old_x)
    cp   $FF
    jr   z, .draw

    ld   c, a                  ; C = vecchia X
    rrca
    rrca
    rrca
    and  31                    ; A = prima colonna vecchia
    cp   d
    jr   nc, .keep_start
    ld   d, a
.keep_start:
    ld   a, c
    add  a, LIFT_WIDTH_PIXELS - 1
    rrca
    rrca
    rrca
    and  31                    ; A = ultima colonna vecchia
    cp   e
    jr   c, .draw
    ld   e, a

.draw:
    call HLift_DrawCells

    pop  hl
    pop  de
    pop  bc
    ret

;---------------------------------------------------------------------------
; HLift_Redraw
; Ridisegna la piattaforma nella posizione corrente (dopo il rendering di
; Willy e dei nemici, la cui cancellazione puo' bucarla).
;---------------------------------------------------------------------------
HLift_Redraw:
    ld   a, (hlift_active)
    or   a
    ret  z
    push bc
    push de
    push hl
    call HLift_NewRange
    call HLift_DrawCells
    pop  hl
    pop  de
    pop  bc
    ret

;---------------------------------------------------------------------------
; HLift_DrawCells
; Ridisegna le celle da colonna D a colonna E (riga hlift_y / 8) componendo
; lo sfondo originale con la piattaforma alla posizione hlift_x.
; Per ogni cella: maschera dei pixel coperti, pattern = sfondo con i pixel
; mascherati sostituiti dal bitmap Wall ruotato di (hlift_x & 7).
; Input: D = colonna iniziale, E = colonna finale (D <= E)
; Distrugge: A, BC, DE, HL
;---------------------------------------------------------------------------
HLift_DrawCells:
    ld   a, d
    ld   (hlift_cur_col), a
    ld   a, e
    ld   (hlift_end_col), a

    ld   a, (hlift_y)
    rrca
    rrca
    rrca
    and  15
    ld   (hlift_row), a

    ld   a, (hlift_x)
    ld   c, a
    rrca
    rrca
    rrca
    and  31
    ld   (hlift_first_col), a  ; Prima colonna occupata

    ld   a, c
    and  7
    ld   c, a                  ; C = shift (0..7)

    ; Maschera prima cella = $FF >> shift
    ld   a, $FF
    ld   b, c
    inc  b
    jr   .m0_test
.m0_loop:
    srl  a
.m0_test:
    djnz .m0_loop
    ld   (hlift_mask0), a

    ; Bitmap Wall ruotato a destra di shift (allineato al bordo della piattaforma)
    ld   hl, room_tiles_data + 19
    ld   de, hlift_pat
    ld   b, 8
.rot_loop:
    ld   a, (hl)
    push bc
    ld   b, c
    inc  b
    jr   .rot_test
.rot_do:
    rrca
.rot_test:
    djnz .rot_do
    pop  bc
    ld   (de), a
    inc  hl
    inc  de
    djnz .rot_loop

.cell_loop:
    ; --- Maschera dei pixel coperti nella cella corrente ---
    ; k = col - first_col: k<0 -> 0, k=0 -> mask0, k=1,2 -> $FF, k=3 -> ~mask0, k>3 -> 0
    ld   a, (hlift_first_col)
    ld   b, a
    ld   a, (hlift_cur_col)
    sub  b
    jr   c, .mask_zero
    jr   z, .mask_first
    cp   3
    jr   c, .mask_full
    jr   nz, .mask_zero
    ld   a, (hlift_mask0)
    cpl
    jr   .mask_ok
.mask_first:
    ld   a, (hlift_mask0)
    jr   .mask_ok
.mask_full:
    ld   a, $FF
    jr   .mask_ok
.mask_zero:
    xor  a
.mask_ok:
    ld   (hlift_mask), a

    ; --- Sfondo originale della cella ---
    ld   a, (hlift_row)
    ld   b, a
    ld   a, (hlift_cur_col)
    ld   c, a
    call Lift_GetCellBgInfo    ; HL = bitmap sfondo, A = colore MSX (BC, DE preservati)
    ld   e, a
    ld   a, (hlift_mask)
    or   a
    ld   a, e
    jr   z, .color_ok          ; Cella non coperta: colore originale
    and  $0F                   ; Paper dello sfondo
    ld   e, a
    ld   a, (hlift_ink)
    or   e                     ; Ink del Wall
.color_ok:
    ld   (hlift_color), a

    ; --- Pattern (PGT) ---
    push hl
    ld   d, 0
    call Lift_SetPGTAddress    ; B = riga, C = colonna, D = 0 (distrugge A, HL)
    pop  hl
    ld   de, hlift_pat
    ld   a, (hlift_mask)
    ld   c, a                  ; C = maschera
    ld   b, 8
.pat_loop:
    ld   a, (de)
    xor  (hl)
    and  c
    xor  (hl)                  ; = sfondo con i pixel mascherati presi dal Wall
    out  (VDP_DATA), a
    inc  hl
    inc  de
    djnz .pat_loop

    ; --- Colore (PCT) ---
    ld   a, (hlift_row)
    ld   b, a
    ld   a, (hlift_cur_col)
    ld   c, a
    ld   d, 0
    call Lift_SetPCTAddress
    ld   a, (hlift_color)
    ld   b, 8
.col_loop:
    out  (VDP_DATA), a
    nop
    nop
    djnz .col_loop

    ; --- Cella successiva ---
    ld   a, (hlift_end_col)
    ld   b, a
    ld   a, (hlift_cur_col)
    cp   b
    ret  z
    inc  a
    ld   (hlift_cur_col), a
    jp   .cell_loop

;---------------------------------------------------------------------------
; HLift_UpdateWillyPosition
; Willy a bordo dell'ascensore orizzontale: viene trasportato di hlift_dx
; (se un muro o il bordo stanza lo impediscono resta fermo e la piattaforma
; gli scivola sotto), la sua Y resta agganciata a hlift_y - 16.
; Output: Carry CLEAR (l'ascensore orizzontale non schiaccia chi sta sopra)
;---------------------------------------------------------------------------
HLift_UpdateWillyPosition:
    ld   a, (hlift_active)
    or   a
    jp   z, Lift_WillyFellOff

    ld   a, (hlift_dx)
    or   a
    jr   z, .check_on
    ld   e, a                  ; E = dx (con segno)
    ld   bc, (PlayerPos)       ; C = X, B = Y
    bit  7, e
    jr   nz, .carry_left

.carry_right:
    ld   a, c
    add  a, e                  ; Nuova X
    cp   PLAYER_MAX_X + 1
    jr   nc, .check_on         ; Oltre il limite destro: non trasportare
    ld   c, a
    push bc
    add  a, 7
    ld   c, a                  ; Bordo destro di Willy
    call CheckWillyWallCollision
    pop  bc
    jr   c, .check_on
    ld   a, c
    ld   (PlayerPos), a
    jr   .check_on

.carry_left:
    ld   a, c
    add  a, e                  ; Nuova X (dx negativo)
    jr   nc, .check_on         ; Underflow sotto 0
    cp   PLAYER_MIN_X
    jr   c, .check_on          ; Oltre il limite sinistro: non trasportare
    ld   c, a
    push bc
    call CheckWillyWallCollision
    pop  bc
    jr   c, .check_on
    ld   a, c
    ld   (PlayerPos), a

.check_on:
    ; Willy e' ancora sopra la piattaforma?
    ld   bc, (PlayerPos)
    ld   a, (hlift_x)
    ld   e, a
    call Lift_CheckOverlapE
    jp   nc, Lift_WillyFellOff

    ld   a, (hlift_y)
    sub  16
    ld   (PlayerPos+1), a
    ld   a, 1
    ld   (on_ground), a
    xor  a                     ; Carry CLEAR
    ld   (velocity_y), a
    ret

;---------------------------------------------------------------------------
; HLift_PushWilly
; Se la piattaforma orizzontale si muove contro Willy (non a bordo), lo spinge
; davanti a se'. Se un muro o il bordo stanza impediscono la spinta, Willy
; viene schiacciato.
; Output: Carry SET se Willy viene schiacciato
;---------------------------------------------------------------------------
HLift_PushWilly:
    ld   a, (hlift_active)
    or   a
    ret  z
    ld   a, (willy_on_lift)
    cp   LIFT_ID_H
    jr   z, .safe
    ld   a, (hlift_dx)
    or   a
    ret  z
    ld   l, a                  ; L = dx

    ; Sovrapposizione verticale: Willy B..B+15, piattaforma Y..Y+7
    ld   bc, (PlayerPos)
    ld   a, (hlift_y)
    ld   d, a
    ld   a, b
    add  a, 15
    cp   d
    jr   c, .safe
    ld   a, d
    add  a, 7
    cp   b
    jr   c, .safe

    ; Sovrapposizione orizzontale
    ld   a, (hlift_x)
    ld   e, a
    call Lift_CheckOverlapE
    jr   nc, .safe

    bit  7, l
    jr   nz, .push_left

.push_right:
    ld   a, e
    add  a, LIFT_WIDTH_PIXELS  ; Willy subito a destra della piattaforma
    jr   c, .crushed
    cp   PLAYER_MAX_X + 1
    jr   nc, .crushed
    ld   c, a
    push bc
    add  a, 7
    ld   c, a
    call CheckWillyWallCollision
    pop  bc
    jr   c, .crushed
    ld   a, c
    ld   (PlayerPos), a
    or   a
    ret

.push_left:
    ld   a, e
    sub  8                     ; Willy subito a sinistra della piattaforma
    jr   c, .crushed
    cp   PLAYER_MIN_X
    jr   c, .crushed
    ld   c, a
    push bc
    call CheckWillyWallCollision
    pop  bc
    jr   c, .crushed
    ld   a, c
    ld   (PlayerPos), a
    or   a
    ret

.crushed:
    scf
    ret
.safe:
    or   a
    ret
