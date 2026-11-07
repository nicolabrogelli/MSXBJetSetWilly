;===========================================================================
; vars.asm - RAM Variables for Jet Set Willy MSX1
; Located at 0xC000 (RAM area)
;===========================================================================

    ORG $C000

; --- Posizioni Player ---
PlayerPos:              EQU $                   ; B = Y pixel (0..191), C = X pixel (0..255)
PlayerPosOld:           EQU PlayerPos + 2
bodyPos:                EQU PlayerPosOld + 2

; --- Stato Player ---
body_state:             EQU bodyPos + 2
direction:              EQU body_state + 1      ; 1 = Sinistra, 2 = Destra
flags:                  EQU direction + 1
collision_active:       EQU flags + 1
items_collected:        EQU collision_active + 1
sprite_shift:           EQU items_collected + 1
room_border_color:      EQU sprite_shift + 1
willy_lives:            EQU room_border_color + 1

; --- Fisica e Salto ---
velocity_y:             EQU willy_lives + 1
on_ground:              EQU velocity_y + 1
jump_pressed:           EQU on_ground + 1
jump_prev:              EQU jump_pressed + 1
coyote_timer:           EQU jump_prev + 1
jump_start_y:           EQU coyote_timer + 1
jump_dir:               EQU jump_start_y + 1
jump_frame:             EQU jump_dir + 1
current_input_dir:      EQU jump_frame + 1
q_prev:                 EQU current_input_dir + 1
a_prev:                 EQU q_prev + 1
w_warp_state:           EQU a_prev + 1
w_warp_d1:              EQU w_warp_state + 1
w_warp_d2:              EQU w_warp_d1 + 1
w_key_prev:             EQU w_warp_d2 + 1
enter_key_prev:         EQU w_key_prev + 1
digit_key_prev:         EQU enter_key_prev + 1
room_jump_strength:     EQU digit_key_prev + 1
room_gravity_preset:    EQU room_jump_strength + 1

; --- Contatori e Sincronizzazione ---
counter:                EQU room_gravity_preset + 1 ; 2 byte: incrementato a ogni VBlank (50Hz)
last_music_counter_low: EQU counter + 2
last_frame_counter:     EQU last_music_counter_low + 1 ; 2 byte

; --- Gestione Stanze ---
current_room:           EQU last_frame_counter + 2
conveyor_dir:           EQU current_room + 1
conveyor_len:           EQU conveyor_dir + 1
conveyor_row:           EQU conveyor_len + 1
conveyor_col:           EQU conveyor_row + 1
ramp_dir:               EQU conveyor_col + 1
ramp_len:               EQU ramp_dir + 1
ramp_row:               EQU ramp_len + 1
ramp_col:               EQU ramp_row + 1
num_room_items:         EQU ramp_col + 1
room_ptr:               EQU num_room_items + 1  ; 2 byte: puntatore ai dati della stanza corrente in ROM
enemy_update_rate:      EQU room_ptr + 2
enemy_update_timer:     EQU enemy_update_rate + 1
player_speed:           EQU enemy_update_timer + 1
player_air_speed:       EQU player_speed + 1
transition_active:      EQU player_air_speed + 1
ramp_entry_guard:       EQU transition_active + 1
ramp_entry_guard_x:     EQU ramp_entry_guard + 1
ramp_entry_guard_dir:   EQU ramp_entry_guard_x + 1
room_change_grounded:   EQU ramp_entry_guard_dir + 1
player_drawn_pos:       EQU room_change_grounded + 1 ; 2 byte: X, Y effettivamente disegnate a video
player_old_dir:         EQU player_drawn_pos + 2
player_old_body:        EQU player_old_dir + 1
enemy_was_updated:      EQU player_old_body + 1
willy_safety_timer:     EQU enemy_was_updated + 1
willy_needs_redraw:     EQU willy_safety_timer + 1
willy_on_ramp:          EQU willy_needs_redraw + 1
game_over_active:       EQU willy_on_ramp + 1

; --- Gestione Tempo (Orologio) ---
time_hours:             EQU game_over_active + 1   ; Ora (07..12)
time_minutes:           EQU time_hours + 1      ; Minuti (0..59)
time_period:            EQU time_minutes + 1    ; 0 = AM, 1 = PM
time_last_counter:      EQU time_period + 1     ; 2 byte: contatore tick ultimo scatto
game_objective_completed: EQU time_last_counter + 2

; --- Variabili Audio (PSG) ---
Audio_jump_sound_note:  EQU game_objective_completed + 1
Audio_jump_sound_timer: EQU Audio_jump_sound_note + 1
Audio_music_note_idx:   EQU Audio_jump_sound_timer + 1
Audio_music_frame_counter: EQU Audio_music_note_idx + 1
Audio_collect_sound_timer: EQU Audio_music_frame_counter + 1

; --- Hook VBlank ---
OldHook:                EQU Audio_collect_sound_timer + 1 ; 5 byte: vecchio hook HTIMI BIOS

; --- Buffer Dati ---
current_room_items:     EQU OldHook + 5         ; 80 byte (16 item max * 5 byte per stanza)
room_entry_positions:   EQU current_room_items + 80 ; (TOTAL_ROOMS * 2) byte
ActiveEnemies:          EQU room_entry_positions + (TOTAL_ROOMS * 2) ; 88 byte (8 nemici * 11 byte)
unpacked_layout:        EQU ActiveEnemies + 88  ; 512 byte: griglia 16x32 celle (1 byte per cella: 0..5)
items_grid:             EQU unpacked_layout + 512 ; 512 byte: griglia per collisioni rapide item
room_cell_colors:       EQU items_grid + 512    ; 512 byte: cache colore MSX (Ink/Paper) per cella 16x32
room_tile_table:        EQU room_cell_colors + 512 ; 12 byte: puntatori bitmap tile 0..5 nella stanza
room_item_graphic_ptr:  EQU room_tile_table + 12 ; 2 byte: puntatore bitmap item della stanza
erase_row_count:        EQU room_item_graphic_ptr + 2 ; 1 byte: contatore scanline per cancellazione sprite

; --- Staging Buffer per Sprite Software in RAM (Dirty Rectangles) ---
sprite_staging_pat:     EQU erase_row_count + 1 ; 48 byte (3 col x 16 scanline di pattern)
sprite_staging_col:     EQU sprite_staging_pat + 48 ; 48 byte (3 col x 16 scanline di colore)
status_line:            EQU sprite_staging_col + 48 ; 32 byte: buffer per riga di stato testo
status_line_remaining:  EQU status_line + 32        ; 32 byte: buffer per riga items remaining
item_collected_flags:   EQU status_line_remaining + 32 ; 80 byte: flag raccolto per ogni item (0=no, 1=sì)
current_bank_page2:     EQU item_collected_flags + 80  ; 1 byte: banco attualmente mappato in Pagina 2 ($8000..$BFFF)

; --- Cache Dati Stanza in RAM (permette Pagina 2 = Banco 3 Sprite durante il gameplay) ---
room_tiles_data:        EQU current_bank_page2 + 1     ; 54 byte: 6 tile * 9 byte (1 byte colore + 8 byte bitmap)
room_item_bitmap:       EQU room_tiles_data + 54       ; 8 byte: bitmap 8x8 dell'item della stanza
room_exit_left:         EQU room_item_bitmap + 8       ; 1 byte: ID stanza a sinistra
room_exit_right:        EQU room_exit_left + 1         ; 1 byte: ID stanza a destra
room_exit_up:           EQU room_exit_right + 1        ; 1 byte: ID stanza sopra
room_exit_down:         EQU room_exit_up + 1           ; 1 byte: ID stanza sotto
room_name:              EQU room_exit_down + 1         ; 32 byte: nome della stanza (caratteri ASCII)

; --- Gestione Ascensore Mobile (Piattaforma) ---
lift_active:            EQU room_name + 32  ; 1 byte: 0 = no lift, 1 = scende, 2 = sale
lift_x:                 EQU lift_active + 1 ; 1 byte: coordinata X pixel (0..255)
lift_y:                 EQU lift_x + 1      ; 1 byte: coordinata Y pixel corrente (0..127)
lift_old_y:             EQU lift_y + 1      ; 1 byte: coordinata Y frame precedente ($FF = non ancora disegnato)
lift_min_y:             EQU lift_old_y + 1  ; 1 byte: limite superiore (top)
lift_max_y:             EQU lift_min_y + 1  ; 1 byte: limite inferiore (bottom)
lift_dir:               EQU lift_max_y + 1  ; 1 byte: direzione corrente (1 = scende, 2 = sale)
willy_on_lift:          EQU lift_dir + 1    ; 1 byte: 0 = no, LIFT_ID_V = su verticale, LIFT_ID_H = su orizzontale

; --- Gestione Ascensore Orizzontale ---
hlift_active:           EQU willy_on_lift + 1   ; 1 byte: 0 = assente, 1 = va a destra, 2 = va a sinistra (config)
hlift_dir:              EQU hlift_active + 1    ; 1 byte: direzione corrente (1 = destra, 2 = sinistra)
hlift_x:                EQU hlift_dir + 1       ; 1 byte: X pixel corrente (bordo sinistro)
hlift_old_x:            EQU hlift_x + 1         ; 1 byte: X frame precedente ($FF = non ancora disegnato)
hlift_min_x:            EQU hlift_old_x + 1     ; 1 byte: limite sinistro
hlift_max_x:            EQU hlift_min_x + 1     ; 1 byte: limite destro
hlift_y:                EQU hlift_max_x + 1     ; 1 byte: Y pixel (Riga * 8)
hlift_dx:               EQU hlift_y + 1         ; 1 byte: spostamento dell'ultimo frame (con segno)
hlift_ink:              EQU hlift_dx + 1        ; 1 byte: Ink del tile Wall (nibble alto)
hlift_row:              EQU hlift_ink + 1       ; 1 byte: temp disegno - riga
hlift_first_col:        EQU hlift_row + 1       ; 1 byte: temp disegno - prima colonna occupata
hlift_cur_col:          EQU hlift_first_col + 1 ; 1 byte: temp disegno - colonna corrente
hlift_end_col:          EQU hlift_cur_col + 1   ; 1 byte: temp disegno - ultima colonna da ridisegnare
hlift_mask0:            EQU hlift_end_col + 1   ; 1 byte: temp disegno - maschera prima cella
hlift_mask:             EQU hlift_mask0 + 1     ; 1 byte: temp disegno - maschera cella corrente
hlift_color:            EQU hlift_mask + 1      ; 1 byte: temp disegno - colore cella corrente
hlift_pat:              EQU hlift_color + 1     ; 8 byte: bitmap Wall ruotato

; --- Sprite di Willy selezionato nella schermata iniziale ---
Willy:                  EQU hlift_pat + 8       ; 64 byte: set copiato dal Banco 3
willy_sprite_sel:       EQU Willy + WILLY_SPRITE_SIZE ; 1 byte: 0 = standard, 1 = pigiama
title_dir_prev:         EQU willy_sprite_sel + 1 ; 1 byte: direzione premuta nel frame precedente

__RAM_VARS_END:         EQU title_dir_prev + 1
RAM_VARS_SIZE:          EQU __RAM_VARS_END - $C000


