;===========================================================================
; main.asm - Jet Set Willy for MSX1
; Entry Point and Cartridge Header (ASCII-16 64KB MegaROM Cartridge)
; Target: Z80 @ 3.58MHz, TMS9918A VDP SCREEN 2, AY-3-8910 PSG, ASCII-16 Mapper
;===========================================================================

    OUTPUT "out/WakeUpWilly.rom"

; ===========================================================================
; BANCO 0 (16 KB, Pagina 1: $4000..$7FFF) - Fisso
; Contiene Header, Driver Mapper, Engine, Gameplay, Tabelle Stanze e Sprite
; ===========================================================================
    ORG $4000
Bank0_Start:

    ; --- MSX Cartridge Header (16 bytes) ---
    db "AB"                     ; Cartridge ROM ID ("AB" = auto-start cartridge)
    dw Begin                    ; Execution entry point
    db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0   ; Reserved

    ; --- System & Architecture Modules ---
    include "../config/settings.asm"
    include "../config/physics_config.asm"
    include "constants.asm"
    include "macro.asm"
    include "bios.asm"
    include "mapper.asm"
    include "hooks.asm"
    ;include "input.asm"   ;Spostato nel segmento 3
    include "audio.asm"
    include "vdp.asm"

    ; --- Gameplay, Physics, Player, Enemy, HUD & Items Modules ---
    include "items.asm"
    include "hud.asm"
    include "physics.asm"
    include "player.asm"
    include "enemy.asm"
    include "lift.asm"
    include "hlift.asm"
    include "game.asm"

Begin:
    ; 0. Abilita la cartuccia anche in Pagina 2 ($8000..$BFFF)
    ;    Il BIOS MSX all'avvio mappa automaticamente solo Pagina 1 ($4000..$7FFF).
    call RSLREG                ; A = registro slot primari (porta $A8)
    rrca
    rrca
    and  3                     ; A = slot primario di Pagina 1 (0..3)
    ld   c, a
    ld   b, 0
    ld   hl, EXPTBL
    add  hl, bc
    ld   a, (hl)               ; Bit 7 = 1 se lo slot primario e' espanso
    and  $80
    jr   z, .slot_not_exp
    ld   hl, SLTTBL
    add  hl, bc
    ld   a, (hl)               ; Registro mirror dei secondari
    rrca
    rrca
    and  3                     ; Subslot di Pagina 1 (0..3)
    rlca
    rlca                       ; Sposta nei bit 2-3
    or   $80                   ; Imposta flag slot espanso (bit 7)
.slot_not_exp:
    or   c                     ; Combina slot primario (bit 0-1) -> A = Slot ID
    ld   h, $80                ; HL = $8000 (Pagina 2)
    call ENASLT                ; Mappa la cartuccia anche in Pagina 2

    ; 1. Azzera tutta la memoria variabili in RAM ($C000..$C000+RAM_VARS_SIZE-1)
    ld   hl, $C000
    ld   de, $C001
    ld   bc, RAM_VARS_SIZE - 1
    xor  a
    ld   (hl), a
    ldir

    ; 2. Inizializza il mapper ASCII-16 (Pagina 1 -> Banco 0, Pagina 2 -> Banco 1)
    call Mapper_Init

    ; 3. Disabilita il suono del click tastiera
    xor  a
    ld   (CLIKSW), a

    ; 4. Inizializza l'audio PSG (AY-3-8910)
    call Audio_Init

    ; 5. Inizializza il VDP in SCREEN 2 con Name Table lineare 1:1
    call VDP_SetScreen2

    ; 6. Installa l'hook VBlank su H.TIMI ($FD9F) per il timing a 50Hz
    call InstallVBlankHook

    ; 7. Imposta lo sprite di Willy predefinito (modificabile nel titolo)
    ld   a, ENABLE_WILLY_PYJAMA_SPRITE
    ld   (willy_sprite_sel), a

    ; 8. Mostra la schermata iniziale (Title Screen)
    jp   ShowTitleScreen

    ; --- Tabelle Risorse Stanze (RoomsListTable, RoomsBankTable) ---
    include "resources.asm"

; --- Riempimento Banco 0 a 16 KB ($4000..$7FFF) ---
    ds   $8000 - $
Bank0_End:

; ===========================================================================
; BANCO 1 (16 KB, mappabile in Pagina 2: $8000..$BFFF)
; Contiene le Stanze 00..29
; ===========================================================================
Bank1_Start:
    DISP $8000
    include "rooms_bank1.asm"
    ds   $C000 - $
    ENT
Bank1_End:

; ===========================================================================
; BANCO 2 (16 KB, mappabile in Pagina 2: $8000..$BFFF)
; Contiene le Stanze 30..58
; ===========================================================================
Bank2_Start:
    DISP $8000
    include "rooms_bank2.asm"
    ds   $C000 - $
    ENT
Bank2_End:

; ===========================================================================
; BANCO 3 (16 KB, mappabile in Pagina 2: $8000..$BFFF)
; Contiene la Grafica di Willy e di tutti i Guardiani (Sprite)
; ===========================================================================
Bank3_Start:
    DISP $8000
    include "../data/datasprite.asm"    ;Occupa da $8000..$98FF ~6400byte
    include "input.asm"                 ;Occupa da $9900..$9A00 ~250byte
    ds   $C000 - $
    ENT
Bank3_End:

; --- Allocazione Variabili in RAM ($C000+) ---
    include "vars.asm"
