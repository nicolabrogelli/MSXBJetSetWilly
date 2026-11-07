;===========================================================================
; WeMustPerformQuirkafleeg.asm
;
; WeMustPerformQuirkafleegLayout       Size 128 Byte, Start Byte   0
; WeMustPerformQuirkafleegTile         Size  32 Byte, Start Byte 128
; WeMustPerformQuirkafleegBackground   Size   9 Byte, Start Byte 160
; WeMustPerformQuirkafleegFloor        Size   9 Byte, Start Byte 169
; WeMustPerformQuirkafleegWall         Size   9 Byte, Start Byte 178
; WeMustPerformQuirkafleegNasty        Size   9 Byte, Start Byte 187
; WeMustPerformQuirkafleegRamp         Size   9 Byte, Start Byte 196
; WeMustPerformQuirkafleegConveyor     Size   9 Byte, Start Byte 205
; WeMustPerformQuirkafleegConveyorData Size   4 Byte, Start Byte 214
; WeMustPerformQuirkafleegRampData     Size   4 Byte, Start Byte 218
; WeMustPerformQuirkafleegBorderColor  Size   1 Byte, Start Byte 222
; WeMustPerformQuirkafleegReserved     Size   4 Byte, Start Byte 223
; WeMustPerformQuirkafleegItem         Size   8 Byte, Start Byte 227
; WeMustPerformQuirkafleegDirection    Size   4 Byte, Start Byte 235
; WeMustPerformQuirkafleegUnused       Size   1 Byte, Start Byte 239
; WeMustPerformQuirkafleegEnemy1       Size   5 Byte, Start Byte 240
; WeMustPerformQuirkafleegEnemy2       Size   5 Byte, Start Byte 245
; WeMustPerformQuirkafleegEnemy3       Size   5 Byte, Start Byte 250
; WeMustPerformQuirkafleegEnemy4       Size   5 Byte, Start Byte 255
; WeMustPerformQuirkafleegEnemy5       Size   5 Byte, Start Byte 260
; WeMustPerformQuirkafleegEnemy6       Size   5 Byte, Start Byte 265
; WeMustPerformQuirkafleegEnemy7       Size   5 Byte, Start Byte 270
; WeMustPerformQuirkafleegEnemy8       Size   5 Byte, Start Byte 275
; WeMustPerformQuirkafleegPosWilly     Size   2 Byte, Start Byte 280
; WeMustPerformQuirkafleegEnemyColors5_8 Size 4 Byte, Start Byte 282
;
;===========================================================================

; Room layout for Room (We must perform a Quirkafleeg)
WeMustPerformQuirkafleegLayout:
	;DEFB 0,0,0,0,0,0,0,0	;Room layout
	;DEFB 0,0,0,0,1,0,0,0
	;DEFB 0,0,0,0,0,0,0,0
	;DEFB 0,0,0,1,0,0,0,0
	;DEFB 0,0,0,0,0,0,0,0
	;DEFB 0,0,0,0,1,0,0,0
	;DEFB 0,0,0,0,0,0,0,0
	;DEFB 0,0,0,0,0,1,0,0
	;DEFB 0,0,0,0,0,0,0,0
	;DEFB 170,66,164,42,164,42,66,170
	;DEFB 170,194,172,42,172,42,194,170
	;DEFB 170,194,172,42,172,42,194,170
	;DEFB 170,194,172,42,172,42,194,170
	;DEFB 170,194,172,42,172,42,194,170
	;DEFB 170,194,172,42,172,42,194,170
	;DEFB 170,170,170,170,170,170,170,170

    ;defb %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000 ; Riga 0
    ;defb %00000000, %00000000, %00000000, %00000000, %00000001, %00000000, %00000000, %00000000 ; Riga 1
    ;defb %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000 ; Riga 2
    ;defb %00000000, %00000000, %00000000, %00000001, %00000000, %00000000, %00000000, %00000000 ; Riga 3
    ;defb %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000 ; Riga 4
    ;defb %00000000, %00000000, %00000000, %00000000, %00000001, %00000000, %00000000, %00000000 ; Riga 5
    ;defb %00000000, %00000000, %00010000, %00000000, %00000000, %00000000, %00000000, %00000000 ; Riga 6
    ;defb %00000000, %00000000, %00000000, %00010000, %01000000, %00000001, %00000000, %00000000 ; Riga 7
    ;defb %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000 ; Riga 8
    ;defb %10101010, %01000000, %00000000, %00000000, %00000001, %00000000, %00000010, %10101010 ; Riga 9
    ;defb %10101010, %00000000, %00000000, %00000000, %00000000, %00000000, %00000010, %10101010 ; Riga 10
    ;defb %10101010, %00000000, %01000000, %00000001, %00000000, %00000000, %00000010, %10101010 ; Riga 11
    ;defb %10101010, %00000000, %00000000, %00000000, %00000000, %00000000, %00000010, %10101010 ; Riga 12
    ;defb %10101010, %00000000, %00000000, %00000000, %00000001, %00000000, %00000010, %10101010 ; Riga 13
    ;defb %10101010, %11111111, %11111111, %11111111, %11111111, %11111111, %11111110, %10101010 ; Riga 14
    ;defb %10101010, %10101010, %10101010, %10101010, %10101010, %10101010, %10101010, %10101010 ; Riga 15

    defb %00000000, %00001111, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000 ; Riga 0
    defb %00000000, %00001111, %00001100, %11000100, %01000000, %00000000, %00000000, %00000000 ; Riga 1
    defb %00000000, %00001111, %00110011, %00010001, %00110000, %00000000, %00000000, %00000000 ; Riga 2
    defb %00000000, %00001111, %00000100, %01000100, %01000000, %00000000, %00000000, %00000000 ; Riga 3
    defb %00000000, %00000011, %00000001, %00010001, %00000000, %00000000, %00000000, %00000000 ; Riga 4
    defb %00000000, %00000011, %00000001, %00010001, %00000000, %11000000, %00000000, %00000000 ; Riga 5
    defb %00000000, %00000100, %01000001, %01010101, %00000011, %00110000, %00000000, %00000000 ; Riga 6
    defb %00000000, %00000101, %00000101, %00010001, %01000011, %00110000, %00000000, %00000000 ; Riga 7
    defb %00000000, %00000001, %01000101, %01010101, %01000000, %01000000, %00000000, %00000000 ; Riga 8
    defb %10101010, %00000001, %01010101, %00000001, %01010100, %01000000, %00000010, %10101010 ; Riga 9
    defb %10101010, %00000000, %01010100, %01000100, %01010101, %01000000, %00000010, %10101010 ; Riga 10
    defb %10101010, %00000000, %00000101, %01010101, %01000101, %01000000, %00000010, %10101010 ; Riga 11
    defb %10101010, %00000000, %00000101, %01000101, %00000000, %01000000, %00000010, %10101010 ; Riga 12
    defb %10101010, %00000000, %00000001, %01010101, %01000000, %01000000, %00000010, %10101010 ; Riga 13
    defb %10101010, %00000011, %11000001, %01000000, %00000000, %01001111, %00000010, %10101010 ; Riga 14
    defb %10101010, %10101010, %10101010, %10101010, %10101010, %10101010, %10101010, %10101010 ; Riga 15



WeMustPerformQuirkafleegTile:
    DEFM "  We must perform a Quirkafleeg "

WeMustPerformQuirkafleegBackground:                    ; Background
    DEFB 7,0,0,0,0,0,0,0,0

WeMustPerformQuirkafleegFloor:
    DEFB 13,39,246,0,220,209,4,119,128   ; Wall Solid
    ;DEFB 56,51,187,221,204,85,153,221,238       ; Floor Solid

WeMustPerformQuirkafleegWall:
    DEFB 13,39,246,0,220,209,4,119,128   ; Wall Solid

WeMustPerformQuirkafleegNasty:
    DEFB 69,64,228,78,68,68,68,238,255  ; Nastry

WeMustPerformQuirkafleegRamp:                       ; Ramp Solid
    DEFB 7,128,64,32,48,168,100,34,17              ; Ramp Solid

WeMustPerformQuirkafleegConveyor:                   ; Conveyor Solid
    DEFB 66,40,170,10,0,85,85,85,255                       ; Conveyor Solid

WeMustPerformQuirkafleegConveyorData:
    DEFB 0
    DEFW 24360
    DEFB 0

WeMustPerformQuirkafleegRampData:
    DEFB 0;0
    DEFW 0;24356
    DEFB 0;1

WeMustPerformQuirkafleegBorderColor:
    DEFB 2

WeMustPerformQuirkafleegReserved:
    DEFB 4, 2, 5, 7     ; Enemy colors

WeMustPerformQuirkafleegItem:
    DEFB 24,36,24,44,94,94,231,102

WeMustPerformQuirkafleegDirection:
	ROOM RoomsListTable.UpOnTheBattlementsLayout			;Room to the left (Up on the Battlements)
	ROOM RoomsListTable.IAmSureIHaveSeenThiBeforeLayout		;Room to the right (I'm sure I've seen this before..)
	ROOM RoomsListTable.WatchTowerLayout				    ;Room above (Watch Tower)
	DEFB BLOCK				                                 ;Room below (Block)

WeMustPerformQuirkafleegUnused:
    DEFB 0                          ; Padding byte to keep Enemy1 offset at 240

WeMustPerformQuirkafleegEnemy1:
    DEFB $B0, UCCELLO, 0, 32, 72
WeMustPerformQuirkafleegEnemy2:
    DEFB 0, 0, 0, 0, 0     
WeMustPerformQuirkafleegEnemy3:
    DEFB 0, 0, 0, 0, 0       
WeMustPerformQuirkafleegEnemy4:
    DEFB 0, 0, 0, 0, 0           
WeMustPerformQuirkafleegEnemy5:
    DEFB 0, 0, 0, 0, 0
WeMustPerformQuirkafleegEnemy6:
    DEFB 0, 0, 0, 0, 0
WeMustPerformQuirkafleegEnemy7:
    DEFB 0, 0, 0, 0, 0
WeMustPerformQuirkafleegEnemy8:
    DEFB 0, 0, 0, 0, 0

WeMustPerformQuirkafleegPosWilly:
    db 230, 56                     ; Posizione di Willy
WeMustPerformQuirkafleegEnemyColors5_8:
    DEFB 2, 3, 4, 7     ; Colori per nemici 5-8

; Offset 286: Lift Data (4 bytes: Active/Dir, Col, Row, Delta Y)
WeMustPerformQuirkafleegLift:
    DEFB 0, 0, 0, 0

; Offset 290: Horizontal Lift Data (4 bytes: Active/Dir, Col, Row, Delta X)
WeMustPerformQuirkafleegHLift:
    DEFB 0, 0, 0, 0
