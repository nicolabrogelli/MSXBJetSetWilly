from pathlib import Path
from reportlab.lib import colors
from reportlab.lib.enums import TA_CENTER
from reportlab.lib.pagesizes import A4
from reportlab.lib.styles import getSampleStyleSheet, ParagraphStyle
from reportlab.lib.units import mm
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.platypus import (SimpleDocTemplate, Paragraph, Spacer, Table,
                                TableStyle, PageBreak, KeepTogether)

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "output" / "pdf" / "mappa_memoria_banchi_segmenti.pdf"
OUT.parent.mkdir(parents=True, exist_ok=True)

font_dir = Path("C:/Windows/Fonts")
pdfmetrics.registerFont(TTFont("Arial", str(font_dir / "arial.ttf")))
pdfmetrics.registerFont(TTFont("Arial-Bold", str(font_dir / "arialbd.ttf")))
pdfmetrics.registerFont(TTFont("Arial-Italic", str(font_dir / "ariali.ttf")))

NAVY = colors.HexColor("#14243A")
BLUE = colors.HexColor("#2864A0")
PALE = colors.HexColor("#EAF1F8")
PALE2 = colors.HexColor("#F4F7FA")
INK = colors.HexColor("#253244")
MUTED = colors.HexColor("#627286")
TEAL = colors.HexColor("#168C86")

styles = getSampleStyleSheet()
styles.add(ParagraphStyle(name="CoverTitle", fontName="Arial-Bold", fontSize=27,
    leading=32, textColor=NAVY, spaceAfter=9*mm))
styles.add(ParagraphStyle(name="SubTitle", fontName="Arial", fontSize=12,
    leading=18, textColor=MUTED, spaceAfter=5*mm))
styles.add(ParagraphStyle(name="H1x", fontName="Arial-Bold", fontSize=18,
    leading=23, textColor=NAVY, spaceAfter=5*mm))
styles.add(ParagraphStyle(name="H2x", fontName="Arial-Bold", fontSize=11,
    leading=14, textColor=BLUE, spaceBefore=3*mm, spaceAfter=2*mm))
styles.add(ParagraphStyle(name="Bodyx", fontName="Arial", fontSize=9.2,
    leading=13.3, textColor=INK, spaceAfter=2.5*mm))
styles.add(ParagraphStyle(name="Smallx", fontName="Arial", fontSize=7.7,
    leading=10.5, textColor=MUTED, spaceAfter=1.5*mm))
styles.add(ParagraphStyle(name="Cellx", fontName="Arial", fontSize=7.8,
    leading=10.2, textColor=INK))
styles.add(ParagraphStyle(name="CellBoldx", fontName="Arial-Bold", fontSize=7.8,
    leading=10.2, textColor=NAVY))
styles.add(ParagraphStyle(name="CodeBlockx", fontName="Arial-Bold", fontSize=9,
    leading=13, textColor=NAVY, alignment=TA_CENTER))
styles.add(ParagraphStyle(name="Calloutx", fontName="Arial", fontSize=9,
    leading=13, textColor=NAVY))

P = lambda s, style="Bodyx": Paragraph(s, styles[style])

def table(rows, widths, header=True, font=7.8):
    t = Table(rows, colWidths=widths, repeatRows=1 if header else 0, hAlign="LEFT")
    commands = [
        ("VALIGN", (0,0), (-1,-1), "TOP"),
        ("LEFTPADDING", (0,0), (-1,-1), 6), ("RIGHTPADDING", (0,0), (-1,-1), 6),
        ("TOPPADDING", (0,0), (-1,-1), 5), ("BOTTOMPADDING", (0,0), (-1,-1), 5),
        ("GRID", (0,0), (-1,-1), 0.35, colors.HexColor("#D6DFE8")),
        ("BACKGROUND", (0,0), (-1,-1), colors.white),
    ]
    if header:
        commands += [("BACKGROUND", (0,0), (-1,0), NAVY),
                     ("TEXTCOLOR", (0,0), (-1,0), colors.white),
                     ("FONTNAME", (0,0), (-1,0), "Arial-Bold")]
    for r in range(1 if header else 0, len(rows)):
        if r % 2 == (1 if header else 0):
            commands.append(("BACKGROUND", (0,r), (-1,r), PALE2))
    t.setStyle(TableStyle(commands))
    return t

def callout(text, color=TEAL):
    t = Table([[P(text, "Calloutx")]], colWidths=[168*mm])
    t.setStyle(TableStyle([
        ("BACKGROUND", (0,0),(-1,-1), PALE),
        ("LINEBEFORE",(0,0),(0,-1),3,color),
        ("LEFTPADDING",(0,0),(-1,-1),9), ("RIGHTPADDING",(0,0),(-1,-1),9),
        ("TOPPADDING",(0,0),(-1,-1),8), ("BOTTOMPADDING",(0,0),(-1,-1),8),
    ]))
    return t

def page(canvas, doc):
    canvas.saveState()
    w, h = A4
    if doc.page > 1:
        canvas.setStrokeColor(colors.HexColor("#D6DFE8"))
        canvas.line(21*mm, h-15*mm, w-21*mm, h-15*mm)
        canvas.setFont("Arial-Bold", 7.5)
        canvas.setFillColor(MUTED)
        canvas.drawString(21*mm, h-11.5*mm, "JET SET WILLY MSX  |  MAPPA DI MEMORIA")
    canvas.setStrokeColor(colors.HexColor("#D6DFE8"))
    canvas.line(21*mm, 14*mm, w-21*mm, 14*mm)
    canvas.setFont("Arial", 7.5)
    canvas.setFillColor(MUTED)
    canvas.drawString(21*mm, 9*mm, "Guida ricavata dai sorgenti e dalla build SjASMPlus")
    canvas.drawRightString(w-21*mm, 9*mm, f"{doc.page}")
    canvas.restoreState()

doc = SimpleDocTemplate(str(OUT), pagesize=A4, rightMargin=21*mm,
    leftMargin=21*mm, topMargin=22*mm, bottomMargin=20*mm,
    title="Mappa di memoria, banchi e dati - Jet Set Willy MSX",
    author="Documentazione del progetto Jet Set Willy MSX")
story = []

# Cover and overview
story += [Spacer(1, 20*mm), P("MAPPA DI MEMORIA", "CoverTitle"),
    P("Banchi ROM, finestre Z80 e organizzazione dei dati", "SubTitle"),
    Spacer(1, 4*mm),
    callout("Il progetto produce una MegaROM ASCII-16 da 64 KB. Il codice principale resta nel Banco 0, mentre la Pagina 2 della CPU viene commutata tra i banchi che contengono stanze o sprite."),
    Spacer(1, 9*mm), P("La distinzione fondamentale", "H2x"),
    P("Nel progetto la parola <b>banco</b> indica una porzione fisica da 16 KB della ROM. La CPU vede invece finestre di indirizzi chiamate <b>pagine</b>. Il mapper decide quale banco ROM appare nella finestra commutabile. La RAM di lavoro e la VRAM del VDP sono memorie distinte, con indirizzi e usi diversi.", "Bodyx")]

overview_rows = [
    [P("Memoria", "CellBoldx"), P("Dimensione / intervallo", "CellBoldx"), P("Ruolo", "CellBoldx")],
    [P("ROM cartuccia", "CellBoldx"), P("64 KB: 4 banchi x 16 KB", "Cellx"), P("Programma fisso, stanze e grafica", "Cellx")],
    [P("Spazio CPU", "CellBoldx"), P("$4000-$7FFF e $8000-$BFFF", "Cellx"), P("Due pagine cartuccia da 16 KB; la seconda è commutabile", "Cellx")],
    [P("RAM", "CellBoldx"), P("$C000-$C8D3 usati", "Cellx"), P("Stato, buffer di gioco e copie dei dati attivi", "Cellx")],
    [P("VRAM TMS9918A", "CellBoldx"), P("Spazio separato da 16 KB", "Cellx"), P("Schermo SCREEN 2, pattern, colori e sprite hardware", "Cellx")],
]
story += [table(overview_rows, [34*mm, 48*mm, 86*mm]), Spacer(1, 8*mm),
    P("Percorso di lettura", "H2x"),
    P("1. La mappa delle quattro ROM. 2. Come le pagine e il mapper rendono accessibili i dati. 3. Com’è fatto un record di stanza. 4. Quali buffer occupano la RAM. 5. Dove si trovano i moduli sorgente e le risorse grafiche.", "Bodyx"),
    P("Riferimenti principali: <b>src/main.asm</b>, <b>inc/mapper.asm</b>, <b>inc/resources.asm</b>, <b>inc/vars.asm</b>, <b>inc/constants.asm</b>, <b>inc/vdp.asm</b> e <b>.vscode/tasks.json</b>.", "Smallx"), PageBreak()]

# ROM map
story += [P("1. Le quattro aree ROM", "H1x"),
    P("La build alloca esattamente quattro banchi ASCII-16. I banchi 1, 2 e 3 sono composti nella ROM in sequenza e vengono esposti alla CPU nella finestra $8000-$BFFF. Il Banco 0 occupa la finestra fissa $4000-$7FFF.", "Bodyx")]
rom_rows = [
 [P("Banco ROM", "CellBoldx"), P("Offset nel file ROM", "CellBoldx"), P("Finestra CPU", "CellBoldx"), P("Contenuto", "CellBoldx")],
 [P("0", "CellBoldx"), P("$0000-$3FFF", "Cellx"), P("$4000-$7FFF (fissa)", "Cellx"), P("Header AB, driver mapper, BIOS symbols, input, audio, VDP, item, HUD, fisica, player, nemici, game, tabelle risorse", "Cellx")],
 [P("1", "CellBoldx"), P("$4000-$7FFF", "Cellx"), P("$8000-$BFFF (commutabile)", "Cellx"), P("Dati delle stanze 00-29", "Cellx")],
 [P("2", "CellBoldx"), P("$8000-$BFFF", "Cellx"), P("$8000-$BFFF (commutabile)", "Cellx"), P("Dati delle stanze 30-58", "Cellx")],
 [P("3", "CellBoldx"), P("$C000-$FFFF", "Cellx"), P("$8000-$BFFF (commutabile)", "Cellx"), P("Grafica di Willy e dei guardiani da datasprite.asm", "Cellx")],
]
story += [table(rom_rows, [19*mm, 34*mm, 43*mm, 72*mm]), Spacer(1, 5*mm),
    P("Riempimento e limiti", "H2x"),
    P("In <b>src/main.asm</b>, il Banco 0 parte da ORG $4000 e viene riempito fino a $8000. Ogni banco successivo riserva lo spazio fino al limite di 16 KB ($C000 nella vista di Pagina 2). Il listing SjASMPlus mostra per i banchi dei dati un indirizzo di caricamento fisico e un indirizzo di visualizzazione: <b>DISP $8000</b> apre la vista CPU della Pagina 2 e <b>ENT</b> ripristina l’indirizzo di output per il banco seguente.", "Bodyx"),
    callout("Perciò $8000 può indicare l’inizio fisico del Banco 1 nel file ROM oppure l’indirizzo CPU in cui un banco selezionato viene visto. Sono coordinate diverse, anche se hanno lo stesso valore esadecimale."),
    Spacer(1, 5*mm), P("Nel file ROM", "H2x"),
    P("L’ordine è Banco 0, Banco 1, Banco 2, Banco 3. Con 16 KB ciascuno, il file risultante occupa 64 KB. Questa mappa descrive l’output definito dagli ORG, DISP, ENT e dalle aree di riempimento del sorgente.", "Bodyx"), PageBreak()]

# Paging + runtime
story += [P("2. Pagine CPU e commutazione", "H1x"),
    P("L’ASCII-16 espone due finestre cartuccia da 16 KB. Pagina 1 ospita il codice stabile; Pagina 2 è una finestra mobile. Il mapper scrive il numero del banco nei registri hardware $6000 (Pagina 1) e $7000 (Pagina 2). Il codice usa soprattutto il secondo registro.", "Bodyx")]
page_rows = [
 [P("Finestra CPU", "CellBoldx"), P("Uso nel gioco", "CellBoldx"), P("Commutazione", "CellBoldx")],
 [P("Pagina 1: $4000-$7FFF", "CellBoldx"), P("Banco 0: codice e tabelle sempre accessibili", "Cellx"), P("Inizializzata a Banco 0; resta fissa durante il normale gioco", "Cellx")],
 [P("Pagina 2: $8000-$BFFF", "CellBoldx"), P("Banco 1/2 per i record stanza; Banco 3 per sprite", "Cellx"), P("Mapper_SetBankPage2 e Mapper_SelectRoomBank", "Cellx")],
 [P("RAM: $C000+", "CellBoldx"), P("Stato persistente e buffer di lavoro", "Cellx"), P("Non dipende dal banco ROM selezionato", "Cellx")],
]
story += [table(page_rows, [40*mm, 63*mm, 65*mm]), Spacer(1, 5*mm), P("Sequenza di caricamento stanza", "H2x")]
steps = [
 [P("1", "CellBoldx"), P("current_room contiene l’ID 0-58. RoomsBankTable associa gli ID 0-29 al Banco 1 e gli ID 30-58 al Banco 2.", "Cellx")],
 [P("2", "CellBoldx"), P("Mapper_SelectRoomBank seleziona il banco corretto in Pagina 2; RoomsListTable fornisce l’indirizzo del record della stanza dentro quella finestra.", "Cellx")],
 [P("3", "CellBoldx"), P("VDP_LoadRoomData copia in RAM le parti necessarie, inclusi tile, bitmap item, uscite e nome stanza. I dati attivi restano quindi disponibili anche dopo un cambio banco.", "Cellx")],
 [P("4", "CellBoldx"), P("Per disegnare Willy o i guardiani, il programma seleziona il Banco 3. Le routine di rendering ripristinano il banco precedente o scelgono nuovamente quello necessario.", "Cellx")],
]
story += [table(steps, [12*mm, 156*mm], header=False), Spacer(1, 5*mm),
    P("Perché copiare dati in RAM?", "H2x"),
    P("La finestra Pagina 2 può mostrare una sola ROM alla volta. Il gioco non può tenere visibili contemporaneamente il record stanza del Banco 1/2 e i pattern sprite del Banco 3. La cache in RAM conserva le informazioni della stanza che servono durante il rendering, mentre il banco può essere cambiato per leggere le altre risorse.", "Bodyx"),
    callout("Il contenuto visibile in $8000-$BFFF cambia; un indirizzo puntatore in quella finestra ha senso solo mentre è selezionato il banco a cui appartiene."), PageBreak()]

# Room records and RAM
story += [P("3. Dati delle stanze e RAM", "H1x"),
    P("Ogni file in <b>Rooms/</b> definisce un record stanza di 286 byte. L’ordine dei record segue l’ID usato da RoomsListTable: gli ID 00-29 sono inclusi da rooms_bank1.asm; gli ID 30-58 da rooms_bank2.asm.", "Bodyx"),
    P("Schema di un record stanza", "H2x")]
room_rows = [
 [P("Offset", "CellBoldx"), P("Dimensione", "CellBoldx"), P("Campo", "CellBoldx")],
 [P("0-127", "CellBoldx"), P("128 B", "Cellx"), P("Layout compresso della stanza (griglia 16 x 32)", "Cellx")],
 [P("128-159", "CellBoldx"), P("32 B", "Cellx"), P("Nome stanza", "Cellx")],
 [P("160-213", "CellBoldx"), P("54 B", "Cellx"), P("6 definizioni tile: sfondo, pavimento, muro, pericolo, rampa e nastro trasportatore; 9 B per tile", "Cellx")],
 [P("214-221", "CellBoldx"), P("8 B", "Cellx"), P("Dati configurazione nastro e rampa", "Cellx")],
 [P("222-226", "CellBoldx"), P("5 B", "Cellx"), P("Colore bordo e 4 colori riservati ai primi nemici", "Cellx")],
 [P("227-238", "CellBoldx"), P("12 B", "Cellx"), P("Bitmap item (8 B) e ID delle quattro stanze adiacenti", "Cellx")],
 [P("239", "CellBoldx"), P("1 B", "Cellx"), P("Impostazioni fisiche: salto e preset gravità", "Cellx")],
 [P("240-279", "CellBoldx"), P("40 B", "Cellx"), P("8 record nemico da 5 byte ciascuno", "Cellx")],
 [P("280-281", "CellBoldx"), P("2 B", "Cellx"), P("Posizione iniziale di Willy", "Cellx")],
 [P("282-285", "CellBoldx"), P("4 B", "Cellx"), P("Colori dei nemici 5-8", "Cellx")],
]
story += [table(room_rows, [25*mm, 22*mm, 121*mm]), Spacer(1, 4*mm),
    P("Aree RAM assegnate", "H2x"),
    P("Le variabili sono definite simbolicamente in <b>inc/vars.asm</b> a partire da $C000. Il programma azzera l’intera area RAM_VARS_SIZE all’avvio. Gli intervalli seguenti sono inclusivi/esclusivi e corrispondono alla build indicata dal listing/sym in out/.", "Bodyx")]
ram_rows = [
 [P("Intervallo", "CellBoldx"), P("Dimensione", "CellBoldx"), P("Contenuto", "CellBoldx")],
 [P("$C000-$C054", "CellBoldx"), P("84 B", "Cellx"), P("Stato Willy, fisica, input, timer, stanza corrente e controlli", "Cellx")],
 [P("$C054-$C0A4", "CellBoldx"), P("80 B", "Cellx"), P("Dati item della stanza corrente", "Cellx")],
 [P("$C0A4-$C11A", "CellBoldx"), P("118 B", "Cellx"), P("Posizioni di ingresso per 59 stanze", "Cellx")],
 [P("$C11A-$C172", "CellBoldx"), P("88 B", "Cellx"), P("Stato degli 8 nemici attivi (11 B ciascuno)", "Cellx")],
 [P("$C172-$C772", "CellBoldx"), P("1.536 B", "Cellx"), P("Layout decompresso, griglia item e cache colori (512 B ciascuno)", "Cellx")],
 [P("$C772-$C7E1", "CellBoldx"), P("111 B", "Cellx"), P("Puntatori tile, grafica item, staging sprite", "Cellx")],
 [P("$C7E1-$C871", "CellBoldx"), P("144 B", "Cellx"), P("HUD (64 B) e flag item raccolti (80 B)", "Cellx")],
 [P("$C871-$C8D4", "CellBoldx"), P("99 B", "Cellx"), P("Banco attivo e cache stanza: tile, item, uscite, nome", "Cellx")],
]
story += [table(ram_rows, [39*mm, 23*mm, 106*mm]), Spacer(1, 2*mm),
    P("Totale allocato: $C000-$C8D3 = 0x08D4 byte = 2.260 byte. L’allocazione termina molto prima dell’inizio dell’area di lavoro del BIOS MSX, che si trova nella parte alta della memoria.", "Smallx"), PageBreak()]

# VRAM and sources
story += [P("4. VRAM e struttura del progetto", "H1x"),
    P("La VRAM è memoria del VDP: non fa parte dei quattro banchi ROM e non è la RAM CPU $C000+. In SCREEN 2 il progetto usa le tabelle del TMS9918A a questi indirizzi.", "Bodyx")]
vdp_rows = [
 [P("Area VRAM", "CellBoldx"), P("Indirizzo", "CellBoldx"), P("Uso", "CellBoldx")],
 [P("Pattern Generator Table (PGT)", "CellBoldx"), P("$0000-$17FF", "Cellx"), P("Bitmap dei caratteri/tile; 6 KB divisi in tre aree grafiche", "Cellx")],
 [P("Pattern Name Table (PNT)", "CellBoldx"), P("$1800-$1AFF", "Cellx"), P("Griglia schermo 32 x 24 (768 B)", "Cellx")],
 [P("Sprite Attribute Table (SAT)", "CellBoldx"), P("$1B00-$1B7F", "Cellx"), P("Attributi dei 32 sprite hardware (128 B)", "Cellx")],
 [P("Pattern Color Table (PCT)", "CellBoldx"), P("da $2000", "Cellx"), P("Colori dei pattern; area per SCREEN 2", "Cellx")],
 [P("Sprite Pattern Table (SPT)", "CellBoldx"), P("$3800-$3FFF", "Cellx"), P("Pattern sprite hardware (2 KB)", "Cellx")],
]
story += [table(vdp_rows, [48*mm, 32*mm, 88*mm]), Spacer(1, 5*mm), P("Dove trovare i componenti", "H2x")]
src_rows = [
 [P("Percorso", "CellBoldx"), P("Responsabilità", "CellBoldx")],
 [P("src/main.asm", "CellBoldx"), P("Punto di ingresso e composizione ROM: include moduli, tabelle e i quattro banchi.", "Cellx")],
 [P("inc/mapper.asm", "CellBoldx"), P("Inizializzazione ASCII-16 e selezione del banco per Pagina 2.", "Cellx")],
 [P("inc/resources.asm", "CellBoldx"), P("Tabella ID stanza -> indirizzo e tabella ID stanza -> banco.", "Cellx")],
 [P("inc/rooms_bank1.asm, inc/rooms_bank2.asm", "CellBoldx"), P("Aggregatori dei record stanza inclusi dalla cartella Rooms/.", "Cellx")],
 [P("Rooms/*.asm", "CellBoldx"), P("Record statici delle singole stanze.", "Cellx")],
 [P("data/datasprite.asm", "CellBoldx"), P("Bitmap di Willy e dei nemici, inclusi nel Banco 3.", "Cellx")],
 [P("inc/vars.asm", "CellBoldx"), P("Mappa RAM CPU $C000+ e dimensionamento dei buffer.", "Cellx")],
 [P("inc/vdp.asm", "CellBoldx"), P("Trasferimento/copia dati stanza e disegno delle tabelle video.", "Cellx")],
 [P("config/*.asm", "CellBoldx"), P("Flag di build e parametri fisici configurabili.", "Cellx")],
 [P(".vscode/tasks.json", "CellBoldx"), P("Comando SjASMPlus: include path, output ROM, listing e simboli.", "Cellx")],
]
story += [table(src_rows, [65*mm, 103*mm]), Spacer(1, 5*mm),
    callout("Per verificare una modifica alla mappa, confrontare src/main.asm e inc/vars.asm con gli artefatti generati out/jsw_msx.lst e out/jsw_msx.sym. Il listing mostra l’ordine assemblato; il file sym espone indirizzi e dimensioni dei simboli."),
    Spacer(1, 4*mm), P("Glossario rapido", "H2x"),
    P("<b>Banco</b>: blocco ROM selezionabile da 16 KB. <b>Pagina/finestra</b>: intervallo di indirizzi CPU in cui un banco è visibile. <b>Mapper</b>: circuito che collega un banco alla finestra. <b>ORG</b>: indirizzo di assemblaggio/output. <b>DISP/ENT</b>: cambiano l’indirizzo di visualizzazione durante l’assemblaggio di un banco. <b>RAM</b>: memoria di lavoro CPU. <b>VRAM</b>: memoria video accessibile al VDP.", "Bodyx")]

doc.build(story, onFirstPage=page, onLaterPages=page)
print(OUT)
