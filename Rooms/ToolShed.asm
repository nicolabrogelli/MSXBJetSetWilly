;===========================================================================
; ToolShed.asm  
;
; ToolShedLayout            Size 128 Byte, Start Byte   0
; ToolShedTile              Size  32 Byte, Start Byte 128
; ToolShedBackground        Size   9 Byte, Start Byte 160
; ToolShedFloor             Size   9 Byte, Start Byte 169
; ToolShedWall              Size   9 Byte, Start Byte 178
; ToolShedNasty             Size   9 Byte, Start Byte 187
; ToolShedRamp              Size   9 Byte, Start Byte 196
; ToolShedConveyor          Size   9 Byte, Start Byte 205
; ToolShedConveyorData      Size   4 Byte, Start Byte 214
; ToolShedRampData          Size   4 Byte, Start Byte 218
; ToolShedBorderColor       Size   1 Byte, Start Byte 222
; ToolShedReserved          Size   4 Byte, Start Byte 223
; ToolShedItem		        Size   8 Byte, Start Byte 227
; ToolShedDirection         Size   4 Byte, Start Byte 235
; ToolShedUnused            Size   1 Byte, Start Byte 239
; ToolShedEnemy1		    Size   5 Byte, Start Byte 240
; ToolShedEnemy2		    Size   5 Byte, Start Byte 245
; ToolShedEnemy3		    Size   5 Byte, Start Byte 250
; ToolShedEnemy4		    Size   5 Byte, Start Byte 255
; ToolShedEnemy5		    Size   5 Byte, Start Byte 260
; ToolShedEnemy6		    Size   5 Byte, Start Byte 265
; ToolShedEnemy7		    Size   5 Byte, Start Byte 270
; ToolShedEnemy8		    Size   5 Byte, Start Byte 275
; ToolShedPosWilly          Size   2 Byte, Start Byte 280
; ToolShedEnemyColors5_8    Size   4 Byte, Start Byte 282
;
;===========================================================================

; Room layout for Room  (ToolShed)
ToolShedLayout:           
	;DEFB 0,0,2,170,160,0,0,0	;Room layout
	;DEFB 0,0,10,170,160,0,0,0
	;DEFB 0,0,42,170,170,170,170,170
	;DEFB 0,0,0,0,192,0,0,0
	;DEFB 0,0,0,0,0,0,0,0
	;DEFB 0,0,0,0,0,0,0,170
	;DEFB 0,0,0,0,0,0,0,170
	;DEFB 0,0,0,0,0,0,0,170
	;DEFB 170,168,0,65,0,64,42,170
	;DEFB 170,168,0,0,0,0,42,170
	;DEFB 170,168,0,0,0,0,106,170
	;DEFB 170,168,17,0,16,0,42,170
	;DEFB 170,168,0,0,0,64,42,170
	;DEFB 170,168,0,0,0,0,106,170
	;DEFB 170,168,0,0,0,0,234,170
	;DEFB 170,170,170,170,170,170,170,170

    defb %00000000, %00000000, %00000010, %10101010, %10100000, %00000000, %00000000, %00000000 ; Riga 0
    defb %00000000, %00000000, %00001010, %10101010, %10100000, %00000000, %00000000, %00000000 ; Riga 1
    defb %00000000, %00000000, %00101010, %10101010, %10101010, %10101010, %10101010, %10101010 ; Riga 2
    defb %00000000, %00000000, %00000000, %00000000, %11000000, %00000000, %00000000, %00000000 ; Riga 3
    defb %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000 ; Riga 4
    defb %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %10101010 ; Riga 5
    defb %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %10101010 ; Riga 6
    defb %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %10101010 ; Riga 7
    defb %10101010, %10101000, %00000100, %01000001, %00000000, %01000000, %00101010, %10101010 ; Riga 8
    defb %10101010, %10101000, %00000000, %00000000, %00000000, %00000000, %00101010, %10101010 ; Riga 9
    defb %10101010, %10101000, %00000000, %00000000, %00000000, %00000000, %01101010, %10101010 ; Riga 10
    defb %10101010, %10101000, %00010001, %00000000, %00010000, %00000000, %00101010, %10101010 ; Riga 11
    defb %10101010, %10101000, %00000000, %00000000, %00000000, %01000000, %00101010, %10101010 ; Riga 12
    defb %10101010, %10101000, %00000000, %00000000, %00000000, %00000000, %01101010, %10101010 ; Riga 13
    defb %10101010, %10101000, %00000000, %00000000, %00000000, %00000000, %11101010, %10101010 ; Riga 14
    defb %10101010, %10101001, %01010101, %01010101, %01010101, %01010101, %01101010, %10101010 ; Riga 15
	
ToolShedTile:
;The next 32 bytes are copied to 32896 and specify the room name.
    DEFM "           Tool  Shed           "   ;Room name

;The next 54 bytes are copied to 32928 and contain the attributes and graphic data for the tiles used to build the room.
ToolShedBackground:                    
    DEFB 7,0,0,0,0,0,0,0,0	            ;Background

ToolShedFloor:
    DEFB 5,90,255,34,68,34,64,0,0     ; Floor Solid

ToolShedWall:
    DEFB 30,85,170,68,34,85,170,68,34  ; Wall Solid

ToolShedNasty:
    DEFB 6,4,4,4,136,80,32,16,8  ; Nastry

ToolShedRamp:
    DEFB 7,3,3,12,12,48,48,192,192         ; Ramp Solid

ToolShedConveyor:
    DEFB 68,224,170,0,102,102,102,102,102                   ; Conveyor Solid

;The next four bytes are copied to 32982 and specify the direction, location and length of the conveyor.
ToolShedConveyorData:
    DEFB 1	                                ;Direction (right)
    DEFW 24551	                                ;Location in the attribute buffer at 24064: (15,12)
    DEFB 18	                                ;Length

;The next four bytes are copied to 32986 and specify the direction, location and length of the ramp.
ToolShedRampData:
    DEFB 1	                                ;Direction (up to the right)
    DEFW 24291                              ;Location in the attribute buffer at 24064: (14,7)
    DEFB 8	                                ;Length

;The next byte is copied to 32990 and specifies the border colour.
ToolShedBorderColor:
    DEFB 5	                                ;Border colour

;The next two bytes are copied to 32991, but are not used.
ToolShedReserved:
    DEFB GREEN, YELLOW, MAGENTA, NONE     ; Enemy colors

;The next eight bytes are copied to 32993 and define the item graphic.
ToolShedItem:
    DEFB 24,24,24,24,24,155,127,59                ;Item graphic 

;The next four bytes are copied to 33001 and specify the rooms to the left, to the right, above and below.
ToolShedDirection:
	ROOM RoomsListTable.TheBeachLayout		;Room to the left (The Beach)
	ROOM RoomsListTable.TheWineCellarLayout	;Room to the right (The Wine Cellar)
	ROOM RoomsListTable.BackDoorLayout		;Room above (Back Door)
	DEFB BLOCK	                            ;Room below (The Off Licence)

ToolShedUnused:
    DEFB 0                          ; Padding byte to keep Enemy1 offset at 240

;The next eight pairs of bytes are copied to 33008 and specify the entities (ropes, arrows, guardians) in this room.
ToolShedEnemy1:
    DEFB $90, TRONCHESE, 56, 48, 160         
ToolShedEnemy2:
    DEFB $A0, SWISSARMKIFE, 56, 72, 160 
ToolShedEnemy3:
    DEFB $80, SEGA, 56, 104, 176 
ToolShedEnemy4:
    DEFB $0, 0, 0, 0, 0
ToolShedEnemy5:
    DEFB 0, 0, 0, 0, 0
ToolShedEnemy6:
    DEFB 0, 0, 0, 0, 0
ToolShedEnemy7:
    DEFB 0, 0, 0, 0, 0
ToolShedEnemy8:
    DEFB 0, 0, 0, 0, 0

ToolShedPosWilly:
    db 100, 101                     ; Posizione di Willy
    
ToolShedEnemyColors5_8:
    DEFB NONE, NONE, NONE, NONE     ; Colori per nemici 5-8

; Offset 286: Lift Data (4 bytes: Active/Dir, Col, Row, Delta Y)
ToolShedLift:
    DEFB 0, 0, 0, 0

; Offset 290: Horizontal Lift Data (4 bytes: Active/Dir, Col, Row, Delta X)
ToolShedHLift:
    DEFB 0, 0, 0, 0
