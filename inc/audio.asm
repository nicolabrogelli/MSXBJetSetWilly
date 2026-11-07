;===========================================================================
; audio.asm - MSX PSG (AY-3-8910) Sound Driver for Jet Set Willy
; Replaces 1-bit beeper delay loops with hardware PSG channels
;===========================================================================

;---------------------------------------------------------------------------
; Audio_Init
; Inizializza il PSG: azzera i volumi e abilita i canali tono
;---------------------------------------------------------------------------
Audio_Init:
    ; Mixer (Reg 7): abilita tono su canali A e B, disabilita rumore ($38 = %00111000)
    ld   a, 7
    ld   e, %10111000          ; Canale A e B tono attivo
    call WRTPSG

    ; Volume Canale A = 0 (Muto)
    ld   a, 8
    ld   e, 0
    call WRTPSG

    ; Volume Canale B = 0 (Muto)
    ld   a, 9
    ld   e, 0
    call WRTPSG

    ; Volume Canale C = 0 (Muto)
    ld   a, 10
    ld   e, 0
    call WRTPSG

    ld   a, 18
    ld   (Audio_jump_sound_note), a
    xor  a
    ld   (Audio_jump_sound_timer), a
    ld   (Audio_collect_sound_timer), a
    IF ENABLE_MUSIC != 0
    ld   a, 34
    ld   (Audio_music_note_idx), a
    ld   a, 1
    ld   (Audio_music_frame_counter), a
    ENDIF
    ret

;---------------------------------------------------------------------------
; Audio_UpdateJumpSound
; Gestisce l'effetto sonoro del salto frame-by-frame sul Canale A del PSG
;---------------------------------------------------------------------------
Audio_UpdateJumpSound:
    push af
    push bc
    push de
    push hl

    ld   a, (Audio_jump_sound_note)
    cp   18
    jr   nc, .silence_jump      ; Se >= 18, effetto terminato

    ; Calcola periodo PSG per la nota corrente
    ld   e, a
    ld   d, 0
    ld   hl, Audio_PSG_JumpFrequencies
    add  hl, de
    add  hl, de                ; HL = puntatore word frequenza PSG (2 byte)

    ld   e, (hl)               ; E = low byte periodo
    inc  hl
    ld   d, (hl)               ; D = high byte periodo

    ; Scrivi Periodo Canale A (Reg 0 e 1)
    ld   a, 0                  ; Reg 0: Periodo Fine A
    call WRTPSG

    ld   a, 1                  ; Reg 1: Periodo Coarse A
    ld   e, d
    call WRTPSG

    ; Volume Canale A = 13 (Forte)
    ld   a, 8
    ld   e, 13
    call WRTPSG

    ; Avanza alla nota successiva
    ld   a, (Audio_jump_sound_note)
    inc  a
    ld   (Audio_jump_sound_note), a
    jr   .done

.silence_jump:
    ; Se era appena finito, azzera volume Canale A
    ld   a, 8
    ld   e, 0
    call WRTPSG

.done:
    pop  hl
    pop  de
    pop  bc
    pop  af
    ret

; Tabelle periodi PSG per le 18 note dell'effetto sonoro del salto
; Frequenze adattate al master clock PSG di MSX (1.78977 MHz)
Audio_PSG_JumpFrequencies:
    dw 580, 520, 440, 380, 300, 240, 160, 100
    dw 160, 240, 300, 380, 440, 520, 580, 660, 740, 820

;---------------------------------------------------------------------------
; Audio_UpdateMusic
; Gestisce la melodia in-game sul Canale B del PSG
;---------------------------------------------------------------------------
    IF ENABLE_MUSIC != 0
Audio_UpdateMusic:
    push af
    push bc
    push de
    push hl

    ; Se il salto sta suonando, muta temporaneamente la musica per chiarezza
    ld   a, (Audio_jump_sound_note)
    cp   18
    jr   c, .done_music

    ; Decrementa contatore frame per la nota corrente
    ld   a, (Audio_music_frame_counter)
    dec  a
    ld   (Audio_music_frame_counter), a
    jr   nz, .keep_playing

    ; Passa alla nota successiva
    ld   a, (Audio_music_note_idx)
    inc  a
    cp   35                    ; 35 note totali
    jr   c, .no_music_wrap
    xor  a
.no_music_wrap:
    ld   (Audio_music_note_idx), a

    ld   e, a
    ld   d, 0
    ld   hl, Audio_Music_Notes
    add  hl, de
    add  hl, de                ; 2 byte per nota
    ld   e, (hl)
    inc  hl
    ld   d, (hl)

    ; Se frequenza == 0, pausa
    ld   a, d
    or   e
    jr   z, .music_pause

    ; Scrivi Periodo Canale B (Reg 2 e Reg 3)
    ld   a, 2
    call WRTPSG
    ld   a, 3
    ld   e, d
    call WRTPSG

    ; Imposta Volume Canale B
    ld   a, 9
    ld   e, 10                 ; Volume moderato di sottofondo
    call WRTPSG
    jr   .reset_duration

.music_pause:
    ld   a, 9
    ld   e, 0
    call WRTPSG

.reset_duration:
    ld   a, 6                  ; Durata nota: ~6 frame
    ld   (Audio_music_frame_counter), a
    jr   .done_music

.keep_playing:
.done_music:
    pop  hl
    pop  de
    pop  bc
    pop  af
    ret

; Tabella note musicali per MSX PSG
Audio_Music_Notes:
    dw 758, 675, 601, 568, 506, 450, 401, 379
    dw 337, 300, 284, 253, 225, 200, 189, 168
    dw 189, 200, 225, 253, 284, 300, 337, 379
    dw 401, 450, 506, 568, 601, 675, 758, 851
    dw 955, 1012, 1136
    ENDIF

;---------------------------------------------------------------------------
; Audio_PlayCollectSound
; Avvia l'effetto sonoro retro per la raccolta di un oggetto su Canale C del PSG
; Non bloccante: imposta la prima nota e avvia il timer per l'aggiornamento a frame
;---------------------------------------------------------------------------
Audio_PlayCollectSound:
    IF ENABLE_EFFECTS != 0
    push af
    push bc
    push de
    push hl

    ; Nota 1: Periodo Canale C = 180 (Reg 4 = 180, Reg 5 = 0)
    ld   a, 4
    ld   e, 180
    call WRTPSG
    ld   a, 5
    ld   e, 0
    call WRTPSG

    ; Volume Canale C = 14 (Reg 10)
    ld   a, 10
    ld   e, 14
    call WRTPSG

    ; Durata effetto: 8 frame totali (4 frame prima nota, 4 frame seconda nota)
    ld   a, 8
    ld   (Audio_collect_sound_timer), a

    pop  hl
    pop  de
    pop  bc
    pop  af
    ENDIF
    ret

;---------------------------------------------------------------------------
; Audio_UpdateCollectSound
; Gestisce l'effetto sonoro di raccolta frame-by-frame sul Canale C del PSG
;---------------------------------------------------------------------------
Audio_UpdateCollectSound:
    IF ENABLE_EFFECTS != 0
    push af
    push bc
    push de
    push hl

    ld   a, (Audio_collect_sound_timer)
    or   a
    jr   z, .done

    dec  a
    ld   (Audio_collect_sound_timer), a
    jr   z, .silence_collect

    cp   4
    jr   nz, .done

    ; Passa alla Nota 2: Periodo Canale C = 110 (tono più acuto)
    ld   a, 4
    ld   e, 110
    call WRTPSG
    ld   a, 5
    ld   e, 0
    call WRTPSG
    jr   .done

.silence_collect:
    ; Silenzia Canale C
    ld   a, 10
    ld   e, 0
    call WRTPSG

.done:
    pop  hl
    pop  de
    pop  bc
    pop  af
    ENDIF
    ret
