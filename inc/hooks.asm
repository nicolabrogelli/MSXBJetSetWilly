;===========================================================================
; hooks.asm - MSX VBlank Interrupt Hook (HTIMI)
;===========================================================================

;---------------------------------------------------------------------------
; InstallVBlankHook
; Installa il gestore interrupt su H.TIMI ($FD9F) salvando il vecchio hook
;---------------------------------------------------------------------------
InstallVBlankHook:
    di
    ld   hl, HTIMI
    ld   de, OldHook
    ld   bc, 5
    ldir

    ld   a, $C3                ; JP opcode
    ld   (HTIMI), a
    ld   hl, VBlankISR
    ld   (HTIMI+1), hl
    xor  a
    ld   (HTIMI+3), a
    ld   (HTIMI+4), a
    ei
    ret

;---------------------------------------------------------------------------
; UninstallVBlankHook
; Ripristina il vecchio hook originale del BIOS
;---------------------------------------------------------------------------
UninstallVBlankHook:
    di
    ld   hl, OldHook
    ld   de, HTIMI
    ld   bc, 5
    ldir
    ei
    ret

;---------------------------------------------------------------------------
; VBlankISR - Interrupt Service Routine (50Hz / 60Hz)
;---------------------------------------------------------------------------
VBlankISR:
    push af
    push bc
    push de
    push hl
    push ix
    push iy
    ex   af, af'
    exx
    push af
    push bc
    push de
    push hl

    ; Incrementa il contatore dei frame di gioco (16-bit)
    ld   hl, (counter)
    inc  hl
    ld   (counter), hl

    ; Ripristina tutti i registri
    pop  hl
    pop  de
    pop  bc
    pop  af
    exx
    ex   af, af'
    pop  iy
    pop  ix
    pop  hl
    pop  de
    pop  bc
    pop  af

    jp   OldHook               ; Salta al vecchio gestore (BIOS MSX)
