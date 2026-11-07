;===========================================================================
; mapper.asm - ASCII-16 MegaROM Mapper Driver for MSX1
; Target: ASCII-16 (16KB banks, Page 1: $4000..$7FFF, Page 2: $8000..$BFFF)
;===========================================================================

MAPPER_PAGE1_REG:       EQU $6000   ; Scrittura seleziona il banco per Pagina 1 ($4000..$7FFF)
MAPPER_PAGE2_REG:       EQU $7000   ; Scrittura seleziona il banco per Pagina 2 ($8000..$BFFF)

;---------------------------------------------------------------------------
; Mapper_Init
; Inizializza il mapper ASCII-16:
;   - Pagina 1 ($4000..$7FFF) -> Banco 0 (Fisso)
;   - Pagina 2 ($8000..$BFFF) -> Banco 3 (Sprite Willy e Guardiani)
;---------------------------------------------------------------------------
Mapper_Init:
    ; 1. Seleziona Banco 0 in Pagina 1
    xor  a
    ld   (MAPPER_PAGE1_REG), a

    ; 2. Seleziona Banco 3 in Pagina 2
    ld   a, 3
    ld   (current_bank_page2), a
    ld   (MAPPER_PAGE2_REG), a
    ret

;---------------------------------------------------------------------------
; Mapper_SetBankPage2
; Commuta il banco visibile in Pagina 2 ($8000..$BFFF)
; Input: A = numero del banco (0..3)
; Preserva: BC, DE, HL
;---------------------------------------------------------------------------
Mapper_SetBankPage2:
    push bc
    ld   c, a
    ld   a, (current_bank_page2)
    cp   c
    jr   z, .already_set               ; Se già attivo, evita scritture ridondanti

    ld   a, c
    ld   (current_bank_page2), a
    di
    ld   (MAPPER_PAGE2_REG), a         ; Commuta Pagina 2 al nuovo banco
    ei

.already_set:
    pop  bc
    ret

;---------------------------------------------------------------------------
; Mapper_SelectRoomBank
; Seleziona il banco ASCII-16 associato alla stanza indicata
; Input: A = Room ID (0..TOTAL_ROOMS-1)
; Preserva: BC, DE, HL (o i registri chiamanti)
;---------------------------------------------------------------------------
Mapper_SelectRoomBank:
    push af
    push hl
    push bc
    ld   c, a
    ld   b, 0
    ld   hl, RoomsBankTable
    add  hl, bc
    ld   a, (hl)                       ; A = Banco associato (1 o 2)
    call Mapper_SetBankPage2
    pop  bc
    pop  hl
    pop  af
    ret
