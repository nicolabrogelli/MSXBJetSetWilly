;===========================================================================
; resources.asm - Static game resources: Rooms tables
;===========================================================================

RoomsListTable:
.TheOffLicenceLayout:              dw TheOffLicenceLayout              ; 00
.TheBridgeLayout:                  dw TheBridgeLayout                  ; 01
.UnderTheMegaTreeLayout:           dw UnderTheMegaTreeLayout           ; 02
.AtTheFootTheMegaTreeLayout:       dw AtTheFootTheMegaTreeLayout       ; 03
.TheDriveLayout:                   dw TheDriveLayout                   ; 04
.TheSecurityGuardLayout:           dw TheSecurityGuardLayout           ; 05
.CuckoosNestLayout:                dw CuckoosNestLayout                ; 06
.InsideTheMegaTrunkLayout:         dw InsideTheMegaTrunkLayout         ; 07
.OnABranchOverTheDriveLayout:      dw OnABranchOverTheDriveLayout      ; 08
.TheFrontDoorLayout:               dw TheFrontDoorLayout               ; 09
.TheHallLayout:                    dw TheHallLayout                    ; 10
.TreeTopLayout:                    dw TreeTopLayout                    ; 11
.OutALimbLayout:                   dw OutALimbLayout                   ; 12
.RescueEsmereldaLayout:            dw RescueEsmereldaLayout            ; 13
.IAmSureIHaveSeenThiBeforeLayout:  dw IAmSureIHaveSeenThiBeforeLayout  ; 14
.WeMustPerformQuirkafleegLayout:   dw WeMustPerformQuirkafleegLayout   ; 15
.UpOnTheBattlementsLayout:         dw UpOnTheBattlementsLayout         ; 16
.OntheRoofLayout:                  dw OntheRoofLayout                  ; 17
.TheForgottenAbbeyLayout:          dw TheForgottenAbbeyLayout          ; 18
.BallRoomEastLayout:               dw BallRoomEastLayout               ; 19
.BallRoomWestLayout:               dw BallRoomWestLayout               ; 20
.TotheKitchensMainStairwayLayout:  dw TotheKitchensMainStairwayLayout  ; 21
.TheKitchenLayout:                 dw TheKitchenLayout                 ; 22
.WestOfKitchenLayout:              dw WestOfKitchenLayout              ; 23
.ColdStoreLayout:                  dw ColdStoreLayout                  ; 24
.EastWallBaseLayout:               dw EastWallBaseLayout               ; 25
.TheChapelLayout:                  dw TheChapelLayout                  ; 26
.FirstLandingLayout:               dw FirstLandingLayout               ; 27
.TheNightmareRoomLayout:           dw TheNightmareRoomLayout           ; 28
.TheBanyanTreeLayout               dw TheBanyanTreeLayout              ; 29
.SwimmingPoolLayout:               dw SwimmingPoolLayout               ; 30
.HalfwayUpTheEastWallLayout:       dw HalfwayUpTheEastWallLayout       ; 31
.TheBathroomLayout:                dw TheBathroomLayout                ; 32
.TopLandingLayout:                 dw TopLandingLayout                 ; 33
.MastreBedRoomLayout:              dw MastreBedRoomLayout              ; 34
.ABitOfTreeLayout:                 dw ABitOfTreeLayout                 ; 35
.OrangeryLayout:                   dw OrangeryLayout                   ; 36
.PriestsHoleLayout:                dw PriestsHoleLayout                ; 37
.EmergencyGeneratorLayout:         dw EmergencyGeneratorLayout         ; 38
.DrJonesWillNeverBelieveThisLayout: dw DrJonesWillNeverBelieveThisLayout ; 39
.TheAtticLayout:                   dw TheAtticLayout                   ; 40
.UnderTheRoofLayout:               dw UnderTheRoofLayout               ; 41
.ConservatoryRoofLayout:           dw ConservatoryRoofLayout           ; 42
.OnTopOfTheHouseLayout:            dw OnTopOfTheHouseLayout            ; 43
.UnderTheDriveLayout:              dw UnderTheDriveLayout              ; 44
.TreeRootLayout:                   dw TreeRootLayout                   ; 45
.NomenLuniLayout:                  dw NomenLuniLayout                  ; 46
.TheWineCellarLayout:              dw TheWineCellarLayout              ; 47
.WatchTowerLayout:                 dw WatchTowerLayout                 ; 48
.ToolShedLayout:                   dw ToolShedLayout                   ; 49
.BackStairwayLayout:               dw BackStairwayLayout               ; 50
.BackDoorLayout:                   dw BackDoorLayout                   ; 51
.WestWingLayout:                   dw WestWingLayout                   ; 52
.WestBedroomLayout:                dw WestBedroomLayout                ; 53
.WestWingRoofLayout:               dw WestWingRoofLayout               ; 54
.AbovetheWestBedroomLayout:        dw AbovetheWestBedroomLayout        ; 55
.TheBeachLayout:                   dw TheBeachLayout                   ; 56
.TheYachtLayout:                   dw TheYachtLayout                   ; 57
.TheBowLayout:                     dw TheBowLayout                     ; 58
RoomsListTableEnd:

; Tabella di associazione Stanza -> Banco ASCII-16 (1 o 2)
RoomsBankTable:
    ; Stanze 00..29 -> Banco 1
    db 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    db 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    db 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    ; Stanze 30..58 -> Banco 2
    db 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
    db 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
    db 2, 2, 2, 2, 2, 2, 2, 2, 2
RoomsBankTableEnd:
