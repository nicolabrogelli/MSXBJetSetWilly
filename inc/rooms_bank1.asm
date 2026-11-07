;===========================================================================
; rooms_bank1.asm - Jet Set Willy Rooms 00..29 (Bank 1, 16KB at $8000..$BFFF)
;===========================================================================

RoomsBank1Start:
    include "../rooms/TheOffLicence.asm"               ; ID 00
    include "../rooms/TheBridge.asm"                   ; ID 01
    include "../rooms/UnderTheMegaTree.asm"            ; ID 02
    include "../rooms/AtTheFootTheMegaTree.asm"        ; ID 03
    include "../rooms/TheDrive.asm"                    ; ID 04
    include "../rooms/TheSecurityGuard.asm"            ; ID 05
    include "../rooms/CuckoosNest.asm"                 ; ID 06
    include "../rooms/InsideTheMegaTrunk.asm"          ; ID 07
    include "../rooms/OnABranchOverTheDrive.asm"       ; ID 08
    include "../rooms/TheFrontDoor.asm"                ; ID 09
    include "../rooms/TheHall.asm"                     ; ID 10
    include "../rooms/TreeTop.asm"                     ; ID 11
    include "../rooms/OutALimb.asm"                    ; ID 12
    include "../rooms/RescueEsmerelda.asm"             ; ID 13
    include "../rooms/IAmSureIHaveSeenThiBefore.asm"   ; ID 14
    include "../rooms/WeMustPerformQuirkafleeg.asm"    ; ID 15
    include "../rooms/UpOnTheBattlements.asm"          ; ID 16
    include "../rooms/OntheRoof.asm"                   ; ID 17
    include "../rooms/TheForgottenAbbey.asm"           ; ID 18
    include "../rooms/BallRoomEast.asm"                ; ID 19
    include "../rooms/BallRoomWest.asm"                ; ID 20
    include "../rooms/TotheKitchensMainStairway.asm"   ; ID 21
    include "../rooms/TheKitchen.asm"                  ; ID 22
    include "../rooms/WestofKitchen.asm"               ; ID 23
    include "../rooms/ColdStore.asm"                   ; ID 24
    include "../rooms/EastWallBase.asm"                ; ID 25
    include "../rooms/TheChapel.asm"                   ; ID 26
    include "../rooms/FirstLanding.asm"                ; ID 27
    include "../rooms/TheNightmareRoom.asm"            ; ID 28
    include "../rooms/TheBanyanTree.asm"               ; ID 29
RoomsBank1End:
