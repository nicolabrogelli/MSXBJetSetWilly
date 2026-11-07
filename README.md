# Jet Set Willy - MSX SamPr Basic Port

Porting completo di **Jet Set Willy** (Matthew Smith, 1984) per computer **MSX1** scritto interamente in **SamPr Basic** (QuickBASIC compiler per MSX).

Il gioco è configurato come cartuccia ad espansione multi-segmento su mapper **ASCII8** (`OPTION TARGET ROM_ASCII8`), compilando tutti i segmenti in un'unica ROM da 112 KB (`WILLY.ROM`).

---

## Caratteristiche Implementate

- **Tutte le 59 Stanze della Villa**: caricate dinamicamente dai banchi ROM con decodifica 2-bit per cella su VRAM SCREEN 2.
- **Tutti i 77 Oggetti Collezionabili**: rilevamento raccolta con rimozione grafica VRAM in tempo reale, conteggio HUD e jingle sonoro PSG.
- **Tutti i Guardiani e Nemici Mobili**: sprite hardware TMS9918A 16x16 animati, pattugliamento orizzontale/verticale e collisioni letali.
- **Ascensori e Nastri Trasportatori**: ascensori verticali e orizzontali, rampe inclinate e nastri trasportatori con spinta inerziale.
- **Fisica Completa di Willy**: camminata reattiva, salto parabolico calibrato a 60 frame, collisioni con pareti e pavimenti.
- **Ciclo Orologio 24 Ore**: inizio alle 07:00 AM, passaggio a 12:00 PM (mezzogiorno continua in PM), Game Over a 12:00 AM (mezzanotte).
- **Sequenza Game Over Monty Python**: Willy con il barile rosso a centro schermo `(120, 96)`, discesa graduale del Piede Gigante da Y=0 a Y=96, schiacciamento di Willy con rumore bianco crunch su PSG, scritta GAME OVER e riavvio con ENTER.
- **Schermata Titoli Interattiva**: fedele alla schermata originale del gioco (`start.png`), con testo colorato su VRAM SCREEN 2, sprite hardware di Willy e Maria, selezione dell'abito con frecce sinistra/destra, joystick o tasto **S** (`< WILLY: STANDARD >` / `< WILLY: PYJAMAS  >`), lampeggio di `> > PRESS ENTER TO START < <` e avvio con ENTER, SPACE o pulsante Fire.

---

## Struttura Multi-Segmento ASCII8

Secondo le specifiche del compilatore SamPr Basic per cartucce multi-segmento (`^(.{5})(\d{3})$`), i file sorgente sono organizzati con prefisso a 5 caratteri (`WILLY000.SPB`..`WILLY012.SPB`):

| File | Segmento | Contenuto |
|---|---|---|
| `WILLY000.SPB` | Seg 0 | Finestra fissa di runtime (`4000h..7FFFh`), stato globale, loop principale, VDP e PSG init |
| `WILLY001.SPB` | Seg 1 | `INCBIN "ROOMS0.BIN"` (Dati binari stanze 00..19) |
| `WILLY002.SPB` | Seg 2 | `INCBIN "ROOMS1.BIN"` (Dati binari stanze 20..39) |
| `WILLY003.SPB` | Seg 3 | `INCBIN "ROOMS2.BIN"` (Dati binari stanze 40..58) |
| `WILLY004.SPB` | Seg 4 | `INCBIN "SPRITE0.BIN"` (Pattern sprite hardware 16x16, Willy e guardiani bancati) |
| `WILLY005.SPB` | Seg 5 | `INCBIN "SPRITE1.BIN"` (Pattern sprite hardware rimanenti) |
| `WILLY006.SPB` | Seg 6 | `INCBIN "DATA.BIN"` (Tabella 77 item e 56 record guardian info) |
| `WILLY007.SPB` | Seg 7 | `SUB load_room`: unpack layout 2-bit, rendering tile, posizionamento entità e nome stanza |
| `WILLY008.SPB` | Seg 8 | `SUB walk`: lettura matrice tastiera PPI diretta (`OUT 170 / INP 169`), joystick, nastri, uscite stanza |
| `WILLY009.SPB` | Seg 9 | `SUB phys`: gravità, parabola di salto, atterraggi CCD, rampe e ascensori |
| `WILLY010.SPB` | Seg 10 | `SUB enem`, `SUB lifts`, `SUB chkhits`: pattuglie nemici, piattaforme, collisioni letali |
| `WILLY011.SPB` | Seg 11 | `SUB pt`, `SUB chk_items`, `SUB upd_clock`, `SUB draw_hud`: font VRAM, raccolta item, orologio e HUD |
| `WILLY012.SPB` | Seg 12 | `SUB show_title`, `SUB willy_die`, `SUB game_over`: splash screen, morte e sequenza Monty Python |

---

## Compilazione

Per compilare la cartuccia ROM utilizzando lo script integrato Node.js e gli strumenti di SamPr Basic:

```powershell
node tools/spb_compile.cjs WILLY000.SPB .
```

Il compilatore riconoscerà automaticamente i segmenti `WILLY001.SPB` fino a `WILLY012.SPB` e genererà il file:
- **`WILLY.ROM`** (114.688 byte / 112 KB, formato ASCII8)

---

## Esecuzione con openMSX

Per testare la ROM sull'emulatore **openMSX** su macchina MSX1 standard (es. `Sony_HB-75P`):

```powershell
openmsx.exe -machine Sony_HB-75P -cart WILLY.ROM -romtype ASCII8
```

### Controlli di Gioco

- **Frecce Direzionali Sinistra / Destra** o **Joystick 1 / 2**: Camminata di Willy
- **Spazio** o **Pulsante Fire (Joystick)**: Salto
- **Frecce Sinistra / Destra**, **Joystick** o **Tasto S** (nella schermata titoli): Cambio abito di Willy (Standard / Pigiama)
- **Tasto ENTER / Return**: Avvio partita e riavvio dopo il Game Over
