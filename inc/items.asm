;===========================================================================
; items.asm - Item management and collision detection for MSX1
;===========================================================================

; -------------------------------------------------------------------
; Tabella Globale degli Oggetti (Items)
; Ciascun item occupa 5 byte:
;   Byte 0: ID della stanza (0..60) calcolato tramite macro ITEM
;   Byte 1: X colonna dello schermo (0..31)
;   Byte 2: Y riga dello schermo (0..15)
;   Byte 3: Attributo colore Spectrum originale
;   Byte 4: Stato (0 = Attivo/Non raccolto, 1 = Raccolto)
; Termina con $FF
; -------------------------------------------------------------------
ItemsTable:
    ; Stanza 0 (The Off Licence)
    ITEM RoomsListTable.TheOffLicenceLayout, 30, 4, YELLOW, 0
    ITEM RoomsListTable.TheOffLicenceLayout, 29, 4, CYAN, 0
    ITEM RoomsListTable.TheOffLicenceLayout, 28, 4, GREEN, 0
    ITEM RoomsListTable.TheOffLicenceLayout, 27, 4, MAGENTA, 0
    ITEM RoomsListTable.TheOffLicenceLayout, 26, 4, YELLOW, 0
    ITEM RoomsListTable.TheOffLicenceLayout, 25, 4, CYAN, 0
    ITEM RoomsListTable.TheOffLicenceLayout, 24, 4, GREEN, 0
    ITEM RoomsListTable.TheOffLicenceLayout, 23, 4, MAGENTA, 0
    ITEM RoomsListTable.TheOffLicenceLayout, 22, 4, YELLOW, 0
    ITEM RoomsListTable.TheOffLicenceLayout, 21, 4, CYAN, 0
    ITEM RoomsListTable.TheOffLicenceLayout, 20, 4, GREEN, 0
    ITEM RoomsListTable.TheOffLicenceLayout, 19, 4, MAGENTA, 0
    
    ; Stanza 2 (Under the MegaTree)
    ITEM RoomsListTable.UnderTheMegaTreeLayout, 22, 0, MAGENTA, 0

    ; Stanza 3 (At The Foot The Mega Tree)
    ITEM RoomsListTable.AtTheFootTheMegaTreeLayout, 1, 11, MAGENTA, 0
    ITEM RoomsListTable.AtTheFootTheMegaTreeLayout, 4, 10, GREEN, 0
    ITEM RoomsListTable.AtTheFootTheMegaTreeLayout, 7, 11, CYAN, 0

    ; Stanza 7 (Cuckoo's Nest)
    ITEM RoomsListTable.CuckoosNestLayout, 15, 7, MAGENTA, 0

    ; Stanza 10 (The Front Door)
    ITEM RoomsListTable.TheFrontDoorLayout, 25, 4, 43, 0                 ; Paper = CYAN (5), Ink = MAGENTA (3)

    ; Stanza 12 (Tree Top)
    ITEM RoomsListTable.TreeTopLayout, 16, 3, GREEN, 0
    ITEM RoomsListTable.TreeTopLayout, 19, 13, MAGENTA, 0
    ITEM RoomsListTable.TreeTopLayout, 22, 4, CYAN, 0

    ; Stanza 13 (Out on a Limb)
    ITEM RoomsListTable.OutALimbLayout, 2, 6, MAGENTA, 0
    ITEM RoomsListTable.OutALimbLayout, 5, 1, GREEN, 0

    ; Stanza 14 (Rescue Esmeralda)
    ITEM RoomsListTable.RescueEsmereldaLayout, 26, 3, MAGENTA, 0
    ITEM RoomsListTable.RescueEsmereldaLayout, 26, 2, GREEN, 0
    
    ; Stanza 15 (I'm sure I've seen this before..)
    ITEM RoomsListTable.IAmSureIHaveSeenThiBeforeLayout, 31, 4, (BLUE * 8) + MAGENTA, 0

    ; Stanza 17 (Up On The Battlements)
    ITEM RoomsListTable.UpOnTheBattlementsLayout, 31, 4, MAGENTA, 0
    
    ; Stanza 19 (The Forgotten Abbey)
    ITEM RoomsListTable.TheForgottenAbbeyLayout, 2, 3, MAGENTA, 0

    ; Stanza 21 (Ballroom West)
    ITEM RoomsListTable.BallRoomWestLayout, 17, 12, MAGENTA, 0
    ITEM RoomsListTable.BallRoomWestLayout, 18, 12, GREEN, 0
    ITEM RoomsListTable.BallRoomWestLayout, 20, 12, CYAN, 0
    ITEM RoomsListTable.BallRoomWestLayout, 22, 12, YELLOW, 0
    ITEM RoomsListTable.BallRoomWestLayout, 23, 12, MAGENTA, 0
    ITEM RoomsListTable.BallRoomWestLayout, 25, 12, MAGENTA, 0
    ITEM RoomsListTable.BallRoomWestLayout, 27, 12, CYAN, 0

    ; Stanza 22 (To the Kitchens Main Stairway)
    ITEM RoomsListTable.TotheKitchensMainStairwayLayout, 2, 9, (BLUE * 8) + GREEN, 0
    ITEM RoomsListTable.TotheKitchensMainStairwayLayout, 9, 6, (BLUE * 8) + MAGENTA, 0

    ; Stanza 25 (Cold Store)
    ITEM RoomsListTable.ColdStoreLayout, 3, 2, (BLUE * 8) + MAGENTA, 0
    ITEM RoomsListTable.ColdStoreLayout, 9, 4, (BLUE * 8) + GREEN, 0
    ITEM RoomsListTable.ColdStoreLayout, 9, 7, (BLUE * 8) + CYAN, 0
    ITEM RoomsListTable.ColdStoreLayout, 17, 9, (BLUE * 8) + YELLOW, 0

    ; Stanza 27 (The Chapel)
    ITEM RoomsListTable.TheChapelLayout, 29, 6, MAGENTA, 0

    ; Stanza 29 (The Nightmare Room)
    ITEM RoomsListTable.TheNightmareRoomLayout, 26, 9, MAGENTA, 0

    ; Stanza 30 (The Banyan Tree)
    ITEM RoomsListTable.TheBanyanTreeLayout, 8, 14, MAGENTA, 0

    ; Stanza 31 (Swimming Pool)
    ITEM RoomsListTable.SwimmingPoolLayout, 4, 11, MAGENTA, 0

    ; Stanza 33 (The Bathroom)
    ITEM RoomsListTable.TheBathroomLayout, 23, 13, CYAN, 0

    ; Stanza 34 (Top Landing)
    ITEM RoomsListTable.TopLandingLayout, 2, 9, MAGENTA, 0

    ; Stanza 37 (Orangery)
    ITEM RoomsListTable.OrangeryLayout, 28, 1, MAGENTA, 0
    ITEM RoomsListTable.OrangeryLayout, 16, 6, GREEN, 0
    ITEM RoomsListTable.OrangeryLayout, 6, 13, CYAN, 0

    ; Stanza 38 (Priest's Hole)
    ITEM RoomsListTable.PriestsHoleLayout, 9, 2, MAGENTA, 0

    ; Stanza 40 (Dr Jones will never believe this)
    ITEM RoomsListTable.DrJonesWillNeverBelieveThisLayout, 19, 7, MAGENTA, 0

    ; Stanza 43 (Conservatory Roof)
    ITEM RoomsListTable.ConservatoryRoofLayout, 21, 8, YELLOW, 0
    ITEM RoomsListTable.ConservatoryRoofLayout, 24, 8, GREEN, 0
    ITEM RoomsListTable.ConservatoryRoofLayout, 27, 8, CYAN, 0
    ITEM RoomsListTable.ConservatoryRoofLayout, 30, 8, MAGENTA, 0

    ; Stanza 44 (On top of the house)
    ITEM RoomsListTable.OnTopOfTheHouseLayout, 18, 4, RED, 0    

    ; Stanza 46 (Tree Root)
    ITEM RoomsListTable.TreeRootLayout, 29, 4, GREEN, 0    

    ; Stanza 49 (The Wine Cellar)
    ITEM RoomsListTable.TheWineCellarLayout, 28, 4, MAGENTA, 0    
    ITEM RoomsListTable.TheWineCellarLayout, 28, 7, GREEN, 0   
    ITEM RoomsListTable.TheWineCellarLayout, 28, 10, MAGENTA, 0
    ITEM RoomsListTable.TheWineCellarLayout, 4, 7, GREEN, 0   
    ITEM RoomsListTable.TheWineCellarLayout, 2, 10, YELLOW, 0   
    ITEM RoomsListTable.TheWineCellarLayout, 4, 13, YELLOW, 0  

    ; Stanza 50 (Watch Tower)
    ITEM RoomsListTable.WatchTowerLayout, 10, 9, CYAN, 0        
    ITEM RoomsListTable.WatchTowerLayout, 20, 9, CYAN, 0 
    ITEM RoomsListTable.WatchTowerLayout, 24, 9, YELLOW, 0 
    ITEM RoomsListTable.WatchTowerLayout, 25, 8, MAGENTA, 0 

    ; Stanza 51 (Tool Shed)
    ITEM RoomsListTable.ToolShedLayout, 7, 14, YELLOW, 0    

    ; Stanza 56 (West Wing Roof)
    ITEM RoomsListTable.WestWingRoofLayout, 6, 10, YELLOW, 0        
    ITEM RoomsListTable.WestWingRoofLayout, 9, 14, MAGENTA, 0 
    ITEM RoomsListTable.WestWingRoofLayout, 18, 13, MAGENTA, 0     
    ITEM RoomsListTable.WestWingRoofLayout, 27, 11, CYAN, 0   

    ; Stanza 57 (Above the West Bedroom)
    ITEM RoomsListTable.AbovetheWestBedroomLayout, 23, 9, MAGENTA, 0    

    ; Stanza 58 (The Beach)
    ITEM RoomsListTable.TheBeachLayout, 22, 13, (BLUE * 8) + CYAN, 0        

    ; Stanza 59 (The Yacht)
    ITEM RoomsListTable.TheYachtLayout, 13, 14, MAGENTA, 0        

    ; Stanza 60 (The Bow)
    ITEM RoomsListTable.TheBowLayout, 26, 8, MAGENTA, 0      

ItemsTableEnd:
    db $FF                        ; Fine tabella

TOTAL_ITEMS: EQU (ItemsTableEnd - ItemsTable) / 4

;---------------------------------------------------------------------------
;---------------------------------------------------------------------------
; DetermineCurrentRoomID
; Restituisce l'indice numerico (0..TOTAL_ROOMS-1) della stanza corrente
; Output: A = current_room (0..TOTAL_ROOMS-1)
; Preserva: BC, DE, HL
;---------------------------------------------------------------------------
DetermineCurrentRoomID:
    ld   a, (current_room)
    ret

;---------------------------------------------------------------------------
; ResetItemsTable
; Ripristina il flag di raccolta di tutti gli item a 0 nella tabella in RAM
;---------------------------------------------------------------------------
ResetItemsTable:
    push hl
    push bc
    ld   hl, item_collected_flags
    ld   b, TOTAL_ITEMS
    xor  a
.reset_loop:
    ld   (hl), a
    inc  hl
    djnz .reset_loop
    pop  bc
    pop  hl
    ret

;---------------------------------------------------------------------------
; Items_DrawRoom
; Popola items_grid e disegna a schermo tutti gli item attivi della stanza corrente
;---------------------------------------------------------------------------
Items_DrawRoom:
    push hl
    push de
    push bc
    push ix

    ; 1. Azzera items_grid (512 byte)
    ld   hl, items_grid
    ld   de, items_grid + 1
    ld   (hl), 0
    ld   bc, 511
    ldir

    ; 2. Inizializza contatore item della stanza
    xor  a
    ld   (num_room_items), a

    ; 3. IX = puntatore bitmap item della stanza corrente (room_ptr + 158)
    ld   hl, (room_ptr)
    ld   de, OFFSET_ITEM_GRAPHIC
    add  hl, de
    push hl
    pop  ix

    ; 4. Scansiona ItemsTable (4 byte per item: RoomID, X, Y, Attr)
    ld   hl, ItemsTable
    ld   d, 0                          ; D = item index (0..TOTAL_ITEMS-1)

.loop:
    ld   a, (hl)                       ; Room ID
    cp   $FF
    jr   z, .done

    ld   a, (current_room)
    cp   (hl)
    jr   nz, .next_item

    ; Controlla se l'item D è già stato raccolto (in RAM)
    push hl
    ld   hl, item_collected_flags
    ld   e, d
    push de
    ld   d, 0
    add  hl, de
    ld   a, (hl)
    pop  de
    pop  hl
    or   a
    jr   nz, .next_item

    ; Item appartiene alla stanza corrente ed è ancora attivo
    inc  hl
    ld   c, (hl)                       ; C = X (colonna 0..31)
    inc  hl
    ld   b, (hl)                       ; B = Y (riga 0..15)
    inc  hl
    ld   a, (hl)                       ; A = Colore
    push hl                            ; Salva puntatore ItemsTable sullo stack
    push de                            ; Salva D = item index sullo stack
    ld   e, a                          ; E = Colore

    ; Disegna l'item sullo schermo
    push ix
    pop  hl                            ; HL = bitmap item
    call DrawItemGraphic

    ; Aggiorna items_grid (Row * 32 + Col)
    ld   h, 0
    ld   l, b                          ; HL = Row
    add  hl, hl
    add  hl, hl
    add  hl, hl
    add  hl, hl
    add  hl, hl                        ; HL = Row * 32
    ld   d, 0
    ld   a, c
    add  a, l
    ld   l, a
    jr   nc, .no_c_grid
    inc  h
.no_c_grid:
    ld   de, items_grid
    add  hl, de
    ld   (hl), e                       ; Salva colore cella (E è ancora il colore)

    pop  de                            ; Ripristina D = item index
    pop  hl                            ; Ripristina HL = puntatore ItemsTable

    ld   a, (num_room_items)
    inc  a
    ld   (num_room_items), a

    inc  hl                            ; HL punta al prossimo item
    inc  d                             ; D = prossimo item index
    jr   .loop

.next_item:
    inc  hl
    inc  hl
    inc  hl
    inc  hl                            ; Salta i 4 byte dell'item
    inc  d                             ; D = prossimo item index
    jr   .loop

.done:
    pop  ix
    pop  bc
    pop  de
    pop  hl
    ret


;---------------------------------------------------------------------------
; DrawItemGraphic
; Disegna un item 8x8 in VRAM SCREEN 2 (Pattern Generator e Pattern Color Table)
; Input:
;   B  = Row (0..15)
;   C  = Col (0..31)
;   HL = Puntatore bitmap item (8 byte)
;   E  = Attributo colore Spectrum originale
; Preserva tutti i registri
;---------------------------------------------------------------------------
DrawItemGraphic:
    push bc
    push de
    push hl
    push ix

    push hl
    pop  ix                    ; IX = bitmap pointer (8 byte)

    ; 1. Calcola indirizzo VRAM PGT: H = B, L = C * 8
    ld   a, c
    rlca
    rlca
    rlca
    and  $F8
    ld   l, a
    ld   h, b                  ; HL = Indirizzo PGT ($0000..$0FFF)

    ; 2. Imposta indirizzo di scrittura PGT
    call VDP_SetWriteAddress

    ; 3. Converti l'attributo Spectrum in colore MSX SCREEN 2
    ld   a, e                  ; E = attributo Spectrum originale
    call VDP_SpectrumAttrToMSXColor
    ld   d, a                  ; D = byte colore MSX (Ink/Paper)

    ; 4. Salva nella cache RAM room_cell_colors (B = Row, C = Col)
    push hl
    push de
    ld   l, b
    ld   h, 0
    add  hl, hl
    add  hl, hl
    add  hl, hl
    add  hl, hl
    add  hl, hl                ; Row * 32
    ld   e, c
    ld   d, 0
    add  hl, de                ; Row * 32 + Col
    ld   de, room_cell_colors
    add  hl, de
    pop  de
    ld   (hl), d               ; Salva colore MSX in room_cell_colors!
    pop  hl

    ; 5. Invia gli 8 byte di bitmap a VRAM PGT
    push hl                    ; Salva indirizzo PGT
    ld   c, VDP_DATA
    ld   b, 8
.pat_loop:
    ld   a, (ix+0)
    out  (c), a
    inc  ix
    djnz .pat_loop
    pop  hl                    ; Ripristina indirizzo PGT in HL

    ; 6. Calcola indirizzo VRAM PCT: HL = PGT_Addr + $2000
    set  5, h                  ; Bit 13 = 1 -> aggiunge $2000

    ; 7. Imposta indirizzo di scrittura PCT
    call VDP_SetWriteAddress

    ; 8. Invia gli 8 byte di colore a VRAM PCT (D = colore MSX)
    ld   c, VDP_DATA
    ld   b, 8
.col_loop:
    out  (c), d
    djnz .col_loop

    pop  ix
    pop  hl
    pop  de
    pop  bc
    ret

;---------------------------------------------------------------------------
; RestoreBackgroundCell
; Ripristina il tile originale della stanza per la cella specificata.
; Usato quando un item viene raccolto per cancellarne la grafica.
; Input:
;   B = Row (0..15)
;   C = Col (0..31)
;---------------------------------------------------------------------------
RestoreBackgroundCell:
    push bc
    push de
    push hl
    push ix

    ; Ottieni tipo tile originale (B = Row, C = Col)
    ld   e, b                  ; E = Row
    ; C = Col
    call GetCellTileType       ; A = tipo tile (0..5: 0=BG, 1=Floor, 2=Wall, 3=Nasty, 4=Ramp, 5=Conveyor)
    ld   de, (room_ptr)
    call GetRoomTilePtr        ; HL = puntatore al tile
    push hl
    pop  ix
    call VDP_DrawTile

.done_restore:
    pop  ix
    pop  hl
    pop  de
    pop  bc
    ret

;---------------------------------------------------------------------------
; CheckWillyItemCollision
; Bounding Box Collision tra Willy (16x16 / 8x16) e Item (8x8)
; Input:
;   A = ItemX (colonna 0..31)
;   H = ItemY (riga 0..15)
; Output:
;   Carry Set   = Collisione rilevata
;   Carry Clear = Nessuna collisione
;---------------------------------------------------------------------------
CheckWillyItemCollision:
    push bc
    push de
    push hl

    ; Calcola bounding box orizzontale item
    ; ItemLeft = ItemX * 8, ItemRight = ItemLeft + 7
    ld   l, a                      ; L = ItemX
    ld   a, l
    add  a, a                      ; *2
    add  a, a                      ; *4
    add  a, a                      ; *8
    ld   e, a                      ; E = ItemLeft
    add  a, 7
    ld   d, a                      ; D = ItemRight

    ; WillyPos: B = WillyY, C = WillyX
    ld   bc, (PlayerPos)

    ; WillyLeft <= ItemRight ?
    ld   a, c                      ; A = WillyLeft
    cp   d
    jr   z, .x_ok
    jr   c, .x_ok
    jr   .no_collision

.x_ok:
    ; WillyRight >= ItemLeft ? (WillyRight = WillyX + 7)
    add  a, 7
    cp   e
    jr   z, .y_check
    jr   nc, .y_check
    jr   .no_collision

.y_check:
    pop  hl
    push hl                        ; H = ItemY

    ; Calcola bounding box verticale item
    ; ItemTop = ItemY * 8, ItemBottom = ItemTop + 7
    ld   a, h
    add  a, a                      ; *2
    add  a, a                      ; *4
    add  a, a                      ; *8
    ld   e, a                      ; E = ItemTop
    add  a, 7
    ld   d, a                      ; D = ItemBottom

    ; WillyTop <= ItemBottom ?
    ld   a, b                      ; WillyTop
    cp   d
    jr   z, .y_ok
    jr   c, .y_ok
    jr   .no_collision

.y_ok:
    ; WillyBottom >= ItemTop ? (WillyBottom = WillyY + 15)
    add  a, 15
    cp   e
    jr   z, .collision
    jr   nc, .collision
    jr   .no_collision

.collision:
    pop  hl
    pop  de
    pop  bc
    scf                            ; Carry = 1
    ret

.no_collision:
    pop  hl
    pop  de
    pop  bc
    or   a                         ; Carry = 0
    ret

;---------------------------------------------------------------------------
; Items_CheckCollision
; Controlla se Willy entra in collisione con gli item attivi nella stanza
; Se raccolto, aggiorna contatore, items_grid, HUD, sfondo e riproduce audio
;---------------------------------------------------------------------------
Items_CheckCollision:
    push hl
    push de
    push bc

    ld   hl, ItemsTable
    ld   d, 0                          ; D = item index (0..TOTAL_ITEMS-1)

.loop:
    ld   a, (hl)                       ; Room ID
    cp   $FF
    jr   z, .done

    ld   a, (current_room)
    cp   (hl)
    jr   nz, .next_item

    ; Controlla se l'item D è già stato raccolto (in RAM)
    push hl
    ld   hl, item_collected_flags
    ld   e, d
    push de
    ld   d, 0
    add  hl, de
    ld   a, (hl)
    pop  de
    pop  hl
    or   a
    jr   nz, .next_item

    ; Item appartiene alla stanza e non è ancora raccolto
    inc  hl
    ld   c, (hl)                       ; C = X
    inc  hl
    ld   b, (hl)                       ; B = Y
    inc  hl                            ; HL ora punta a Color (4° byte)

    push hl                            ; Preserva puntatore ItemsTable (punta al 4° byte)
    push de                            ; Preserva D = item index

    ; Test collisione
    ld   a, c
    ld   h, b
    call CheckWillyItemCollision
    jr   nc, .no_pickup                ; Nessuna collisione

    ; --- ITEM RACCOLTO ---
    ; 1. Marca come raccolto nella tabella in RAM!
    ld   hl, item_collected_flags
    ld   e, d
    ld   d, 0
    add  hl, de
    ld   (hl), 1                       ; Flag raccolto = 1 in RAM

    ; 2. Rimuovi da items_grid
    ld   h, 0
    ld   l, b                          ; HL = Row
    add  hl, hl
    add  hl, hl
    add  hl, hl
    add  hl, hl
    add  hl, hl
    ld   a, c
    add  a, l
    ld   l, a
    jr   nc, .no_c_grid2
    inc  h
.no_c_grid2:
    ld   de, items_grid
    add  hl, de
    ld   (hl), 0                       ; Cella vuota

    ; 3. Incrementa oggetti raccolti
    ld   a, (items_collected)
    inc  a
    ld   (items_collected), a

    cp   TOTAL_ITEMS
    jr   c, .objective_not_yet
    ld   a, 1
    ld   (game_objective_completed), a

.objective_not_yet:
    ; Aggiorna contatore nell'HUD
    call Gfx_UpdateItemsCollectedDisplay

    ; Ridisegna sfondo cancellando l'oggetto (C = X, B = Y)
    call RestoreBackgroundCell

    ; Suono raccolta
    call Audio_PlayCollectSound

.no_pickup:
    pop  de                            ; Ripristina D = item index
    pop  hl                            ; Ripristina HL (punta a Color)

    inc  hl                            ; HL punta al prossimo item (Room ID)
    inc  d                             ; D = prossimo item index
    jr   .loop

.next_item:
    inc  hl
    inc  hl
    inc  hl
    inc  hl                            ; Salta i 4 byte dell'item
    inc  d                             ; D = prossimo item index
    jr   .loop

.done:
    pop  bc
    pop  de
    pop  hl
    ret


;---------------------------------------------------------------------------
; CheckActiveItemAtCell
; Lookup rapido O(1) in items_grid per verificare se c'è un item attivo
; Input:
;   B = Colonna (0..31)
;   C = Riga (0..15)
; Output:
;   Carry Set   = Item attivo presente
;   Carry Clear = Nessun item
;---------------------------------------------------------------------------
CheckActiveItemAtCell:
    push de
    push hl

    ld   h, 0
    ld   l, c                      ; HL = Row
    add  hl, hl
    add  hl, hl
    add  hl, hl
    add  hl, hl
    add  hl, hl                    ; Row * 32

    ld   e, b
    ld   d, 0
    add  hl, de                    ; Row * 32 + Col

    ld   de, items_grid
    add  hl, de
    ld   a, (hl)
    or   a
    jr   z, .not_active

    pop  hl
    pop  de
    scf                            ; Carry = 1
    ret

.not_active:
    pop  hl
    pop  de
    or   a                         ; Carry = 0
    ret
