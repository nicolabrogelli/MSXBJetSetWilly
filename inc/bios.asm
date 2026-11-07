;===========================================================================
; bios.asm - MSX BIOS Routines and System Variables
;===========================================================================

; --- BIOS Routines ---
ENASLT:         EQU $0024       ; Enable slot (A = slot ID, HL = memory address)
WRTVDP:         EQU $0047       ; Write to VDP register (B = data, C = reg 0..7)
VDPTRG:         EQU $0044       ; Read VDP status register (returns in A)
RDVRM:          EQU $004A       ; Read byte from VRAM (HL = address, returns A)
WRTVRM:         EQU $004D       ; Write byte to VRAM (HL = address, A = data)
SETRD:          EQU $0050       ; Set VRAM read address (HL = address)
SETWRT:         EQU $0053       ; Set VRAM write address (HL = address)
FILVRM:         EQU $0056       ; Fill VRAM (HL = start address, BC = length, A = byte)
LDIRMV:         EQU $0059       ; Block transfer VRAM -> RAM (HL = VRAM, DE = RAM, BC = length)
LDIRVM:         EQU $005C       ; Block transfer RAM -> VRAM (HL = RAM, DE = VRAM, BC = length)
CHGMOD:         EQU $005F       ; Changes screen mode (A = mode: 0, 1, 2, 3)
WRTPSG:         EQU $0093       ; Write to PSG register (A = reg 0..15, E = data)
RDPSG:          EQU $0096       ; Read from PSG register (A = reg 0..15, returns A)
CHSNS:          EQU $009C       ; Check keyboard buffer status
CHGET:          EQU $009F       ; Get one character from keyboard (waits)
ERAFNK:         EQU $00CC       ; Erase function key display
TOTEXT:         EQU $00D2       ; Force VDP back to text mode
GTSTCK:         EQU $00D5       ; Read joystick direction (A = 0: cursor, 1: port 1, 2: port 2)
GTTRIG:         EQU $00D8       ; Read joystick trigger (A = 0: space, 1: port 1, 2: port 2)
RSLREG:         EQU $0138       ; Read primary slot register (returns in A)
SNSMAT:         EQU $0141       ; Read keyboard matrix row (A = row 0..10, returns A)
KILBUF:         EQU $0156       ; Clear keyboard buffer

; --- System Variables (MSX Work Area $F380-$FFFF) ---
CLIKSW:         EQU $F3DB       ; Keyboard click sound (0 = off, 1 = on)
RG0SAV:         EQU $F3DF       ; Mirror of VDP register 0
RG1SAV:         EQU $F3E0       ; Mirror of VDP register 1
RG2SAV:         EQU $F3E1       ; Mirror of VDP register 2 (Name Table)
RG3SAV:         EQU $F3E2       ; Mirror of VDP register 3 (Color Table)
RG4SAV:         EQU $F3E3       ; Mirror of VDP register 4 (Pattern Table)
RG5SAV:         EQU $F3E4       ; Mirror of VDP register 5 (Sprite Attr Table)
RG6SAV:         EQU $F3E5       ; Mirror of VDP register 6 (Sprite Pattern Table)
RG7SAV:         EQU $F3E6       ; Mirror of VDP register 7 (Border/Backdrop color)
STATFL:         EQU $F3E7       ; Mirror of VDP status register
FORCLR:         EQU $F3E9       ; Foreground color
BAKCLR:         EQU $F3EA       ; Background color
BDRCLR:         EQU $F3EB       ; Border color
NEWKEY:         EQU $FBE5       ; Keyboard matrix buffer (11 bytes, rows 0..10)
EXPTBL:         EQU $FCC1       ; Expanded slot table (4 bytes, 1 per primary slot)
SLTTBL:         EQU $FCC5       ; Secondary slot register mirrors (4 bytes)
JIFFY:          EQU $FC9E       ; 2-byte software timer counter (incremented every VBlank)
HTIMI:          EQU $FD9F       ; 5-byte hook for timer interrupt (VBlank ISR)
