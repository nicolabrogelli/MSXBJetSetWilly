;===========================================================================
; constants.asm - Constants for Jet Set Willy MSX1
;===========================================================================

; --- MSX Hardware I/O Ports ---
VDP_DATA:       EQU $98         ; VDP VRAM data port (Read/Write)
VDP_CMD:        EQU $99         ; VDP Command/Status register port
PSG_REG:        EQU $A0         ; PSG Register select
PSG_DATA_WR:    EQU $A1         ; PSG Register write
PSG_DATA_RD:    EQU $A2         ; PSG Register read
PPI_PORT_A:     EQU $A8         ; Primary slot selection register
PPI_PORT_B:     EQU $A9         ; Keyboard matrix read
PPI_PORT_C:     EQU $AA         ; Keyboard row select (lower 4 bits)

; --- VRAM Addresses for SCREEN 2 (Graphics Mode 2) ---
VRAM_PGT:       EQU $0000       ; Pattern Generator Table (3 banchi da 256 char x 8 byte = 6144B)
VRAM_PNT:       EQU $1800       ; Pattern Name Table (32x24 = 768 byte)
VRAM_PCT:       EQU $2000       ; Pattern Color Table (3 banchi da 256 char x 8 byte = 6144B)
VRAM_SAT:       EQU $1B00       ; Sprite Attribute Table (32 sprite x 4 byte = 128B)
VRAM_SPT:       EQU $3800       ; Sprite Pattern Table (2048B)

; --- Color Mapping: ZX Spectrum (0..7) ---
NONE:           EQU $00
BLUE:           EQU $01
RED:            EQU $02
MAGENTA:        EQU $03
GREEN:          EQU $04
CYAN:           EQU $05
YELLOW:         EQU $06
WHITE:          EQU $07

BLUE_FLASH:     EQU $C1
RED_FLASH:      EQU $C2
MAGENTA_FLASH:  EQU $C3
GREEN_FLASH:    EQU $C4
CYAN_FLASH:     EQU $C5
YELLOW_FLASH:   EQU $C6
WHITE_FLASH:    EQU $C7

; --- TMS9918A MSX Palette (0..15) ---
MSX_TRANSPARENT:    EQU 0
MSX_BLACK:          EQU 1
MSX_MEDIUM_GREEN:   EQU 2
MSX_LIGHT_GREEN:    EQU 3
MSX_DARK_BLUE:      EQU 4
MSX_LIGHT_BLUE:     EQU 5
MSX_DARK_RED:       EQU 6
MSX_CYAN:           EQU 7
MSX_MEDIUM_RED:     EQU 8
MSX_LIGHT_RED:      EQU 9
MSX_DARK_YELLOW:    EQU 10
MSX_LIGHT_YELLOW:   EQU 11
MSX_DARK_GREEN:     EQU 12
MSX_MAGENTA:        EQU 13
MSX_GRAY:           EQU 14
MSX_WHITE:          EQU 15

; --- Game Settings ---
INITIAL_LIVES:      EQU 7
TOTAL_ROOMS:        EQU 59
BLOCK:              EQU $FF
ROOM_MASTER_BEDROOM: EQU (RoomsListTable.MastreBedRoomLayout - RoomsListTable) / 2
ROOM_NIGHTMARE_ROOM: EQU (RoomsListTable.TheNightmareRoomLayout - RoomsListTable) / 2

; Limiti schermo del Player
PLAYER_MIN_X:       EQU 5
PLAYER_MAX_X:       EQU 245

; Offsets all'interno della struttura dati della Stanza (294 byte)
OFFSET_BG:                  EQU 160
OFFSET_FLOOR:               EQU 169
OFFSET_WALL:                EQU 178
OFFSET_NASTY:               EQU 187
OFFSET_RAMP:                EQU 196
OFFSET_CONVEYOR:            EQU 205
OFFSET_CONVEYOR_DATA:       EQU 214
OFFSET_RAMP_DATA:           EQU 218
OFFSET_BORDER_COLOR:        EQU 222
OFFSET_ITEM_GRAPHIC:        EQU 227
OFFSET_PHYSICS_SETTINGS:    EQU 239
OFFSET_POS_WILLY:           EQU 280
OFFSET_COLORS_5_8:          EQU 282
OFFSET_LIFT_DATA:           EQU 286
OFFSET_HLIFT_DATA:          EQU 290

; --- Parametri Ascensore Mobile ---
LIFT_WIDTH_TILES:           EQU 3
LIFT_WIDTH_PIXELS:          EQU 24
LIFT_SPEED:                 EQU 2
HLIFT_SPEED:                EQU 2
LIFT_ID_V:                  EQU 1       ; willy_on_lift: a bordo dell'ascensore verticale
LIFT_ID_H:                  EQU 2       ; willy_on_lift: a bordo dell'ascensore orizzontale

; --- Sprite di Willy ---
WILLY_SPRITE_SIZE:          EQU 64      ; 8 tile da 8 byte

; ID Guardiani / Nemici
LAMETTA:        EQU 0
SEGA:           EQU 1
UCCELLO:        EQU 2
RADAR:          EQU 3
UOVO:           EQU 4
UFO:            EQU 5
FACCIA:         EQU 6
SCIMMIA:        EQU 7
ROBOT:          EQU 8
PALLA:          EQU 9
DOUBLE_BALL:    EQU 10
SOLDATO:        EQU 11
MAIALE:         EQU 12
CANGURO:        EQU 13
FIORE:          EQU 14
FACCIA_PALLA:   EQU 15
CANDELABRO:     EQU 16
FRECCIA:        EQU 17
TRONCHESE:      EQU 18
PERISCOPIO:     EQU 19
NONNINO:        EQU 20
PARRUCCA:       EQU 21
FRATE:          EQU 22
FACE_HL:        EQU 23
FACE_HR:        EQU 24
FACE_LL:        EQU 25
FACE_LR:        EQU 26
PINZA_GHIACCIO: EQU 27
RUOTA:          EQU 28
SALIERA:        EQU 29
GELATO:         EQU 30
PINGUINO:       EQU 31
MURO:           EQU 32
DIAVOLETTO:     EQU 33
VECCHIA:        EQU 34
PIEDE:          EQU 35
CHIP:           EQU 36
IPNOSI:         EQU 37
SWISSARMKIFE:   EQU 38
BOTTE:          EQU 39
ONDA:           EQU 40
PALAZZO:        EQU 41
VATER:          EQU 42  
WC:             EQU 43  
PACMAN:         EQU 44  
BERSAGLIO:      EQU 45  
STREGA:         EQU 46
PESCE:          EQU 47
MAGO:           EQU 48
SVEGLIA:        EQU 49
FANTASMA:       EQU 50
PIPISTRELLO:    EQU 51
GRANCHIO:       EQU 52
SCHELETRO:      EQU 53
PECORA:         EQU 54
RAGNO:          EQU 55
RAGNO_THREAD_DX: EQU 8        ; Distanza X del filo dal bordo sinistro dello sprite
