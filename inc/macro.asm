;===========================================================================
; macro.asm - Macro definitions for Jet Set Willy MSX1
;===========================================================================

; Macro per inserire un oggetto calcolando l'ID della stanza a tempo di compilazione dall'offset in RoomsListTable
; In ROM sono memorizzati solo i 4 byte statici (ID, X, Y, Attr). Lo stato raccolto è gestito in RAM.
    MACRO ITEM room_sublabel, x, y, color, state
        db (room_sublabel - RoomsListTable) / 2, x, y, color
    ENDM

; Macro per collegare le stanze adiacenti calcolando l'ID della stanza
    MACRO ROOM room_sublabel
        db (room_sublabel - RoomsListTable) / 2
    ENDM

