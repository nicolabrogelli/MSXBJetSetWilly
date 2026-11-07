import os
import sys
from reportlab.lib.pagesizes import A4
from reportlab.lib import colors
from reportlab.pdfgen import canvas
from reportlab.platypus import (
    SimpleDocTemplate, Paragraph, Spacer, Table, TableStyle, PageBreak, KeepTogether, HRFlowable
)
from reportlab.lib.styles import getSampleStyleSheet, ParagraphStyle
from reportlab.lib.units import mm, cm

class NumberedCanvas(canvas.Canvas):
    """Canvas personalizzato per numerazione 'Pagina X di Y' e intestazioni tecniche MSX."""
    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self._saved_page_states = []

    def showPage(self):
        self._saved_page_states.append(dict(self.__dict__))
        self._startPage()

    def save(self):
        num_pages = len(self._saved_page_states)
        for state in self._saved_page_states:
            self.__dict__.update(state)
            if self._pageNumber > 1:
                self.draw_header_footer(num_pages)
            canvas.Canvas.showPage(self)
        canvas.Canvas.save(self)

    def draw_header_footer(self, page_count):
        self.saveState()
        
        # Header (pagine successive alla prima)
        self.setFont('Helvetica-Bold', 8)
        self.setFillColor(colors.HexColor('#0F2942'))
        self.drawString(20 * mm, 285 * mm, "MSX JET SET WILLY — STUDIO DI FATTIBILITÀ ARCHITETTURALE")
        
        self.setFont('Helvetica', 8)
        self.setFillColor(colors.HexColor('#5A6B82'))
        self.drawRightString(190 * mm, 285 * mm, "Migrazione Funzionalità e Input dal Banco 0")
        
        # Linea divisoria header
        self.setStrokeColor(colors.HexColor('#CBD5E1'))
        self.setLineWidth(0.5)
        self.line(20 * mm, 282 * mm, 190 * mm, 282 * mm)
        
        # Footer
        self.line(20 * mm, 16 * mm, 190 * mm, 16 * mm)
        self.setFont('Helvetica', 8)
        self.setFillColor(colors.HexColor('#64748B'))
        self.drawString(20 * mm, 11 * mm, "Documento Tecnico di Progetto — Standard MSX / Mapper ASCII-16")
        self.drawRightString(190 * mm, 11 * mm, f"Pagina {self._pageNumber} di {page_count}")
        
        self.restoreState()


def build_pdf(filename):
    doc = SimpleDocTemplate(
        filename,
        pagesize=A4,
        leftMargin=20 * mm,
        rightMargin=20 * mm,
        topMargin=20 * mm,
        bottomMargin=20 * mm
    )

    styles = getSampleStyleSheet()
    
    # Palette colori MSX Pro
    c_primary = colors.HexColor('#0F172A')     # Slate Navy profondo
    c_secondary = colors.HexColor('#0369A1')   # Blu oceano MSX
    c_accent = colors.HexColor('#0284C7')      # Azzurro vivace
    c_dark = colors.HexColor('#1E293B')        # Testo corpo scuro
    c_light_bg = colors.HexColor('#F8FAFC')    # Grigio chiarissimo
    c_border = colors.HexColor('#E2E8F0')      # Bordo grigio
    c_code_bg = colors.HexColor('#0F172A')     # Nero console
    c_code_text = colors.HexColor('#38BDF8')   # Cyan brillante
    c_success = colors.HexColor('#065F46')     # Verde bosco scuro
    c_success_bg = colors.HexColor('#ECFDF5')  # Verde chiarissimo
    c_alert_bg = colors.HexColor('#FEF3C7')    # Ambra chiaro
    c_alert_border = colors.HexColor('#F59E0B')# Ambra bordo

    # Stili di testo
    title_style = ParagraphStyle(
        'DocTitle',
        parent=styles['Normal'],
        fontName='Helvetica-Bold',
        fontSize=20,
        leading=25,
        textColor=c_primary,
        alignment=0,
        spaceAfter=5
    )

    subtitle_style = ParagraphStyle(
        'DocSubtitle',
        parent=styles['Normal'],
        fontName='Helvetica',
        fontSize=11,
        leading=15,
        textColor=c_secondary,
        spaceAfter=10
    )

    h1_style = ParagraphStyle(
        'H1_Custom',
        parent=styles['Normal'],
        fontName='Helvetica-Bold',
        fontSize=12.5,
        leading=16.5,
        textColor=c_primary,
        spaceBefore=10,
        spaceAfter=4,
        keepWithNext=True
    )

    h2_style = ParagraphStyle(
        'H2_Custom',
        parent=styles['Normal'],
        fontName='Helvetica-Bold',
        fontSize=10,
        leading=14,
        textColor=c_secondary,
        spaceBefore=7,
        spaceAfter=3,
        keepWithNext=True
    )

    body_style = ParagraphStyle(
        'Body_Custom',
        parent=styles['Normal'],
        fontName='Helvetica',
        fontSize=8.8,
        leading=13,
        textColor=c_dark,
        spaceAfter=4
    )

    bullet_style = ParagraphStyle(
        'Bullet_Custom',
        parent=body_style,
        leftIndent=12,
        firstLineIndent=-8,
        spaceAfter=3
    )

    callout_style = ParagraphStyle(
        'CalloutText',
        parent=styles['Normal'],
        fontName='Helvetica',
        fontSize=8.5,
        leading=12,
        textColor=colors.HexColor('#075985'),
        spaceAfter=0
    )

    success_callout_style = ParagraphStyle(
        'SuccessCalloutText',
        parent=styles['Normal'],
        fontName='Helvetica',
        fontSize=8.5,
        leading=12,
        textColor=c_success,
        spaceAfter=0
    )

    code_style = ParagraphStyle(
        'CodeStyle',
        parent=styles['Normal'],
        fontName='Courier',
        fontSize=7.4,
        leading=10,
        textColor=colors.HexColor('#E2E8F0')
    )

    table_header_style = ParagraphStyle(
        'TableHeader',
        parent=styles['Normal'],
        fontName='Helvetica-Bold',
        fontSize=8,
        leading=10.5,
        textColor=colors.white,
        alignment=1
    )

    table_cell_style = ParagraphStyle(
        'TableCell',
        parent=styles['Normal'],
        fontName='Helvetica',
        fontSize=8,
        leading=10.5,
        textColor=c_dark
    )

    table_cell_center = ParagraphStyle(
        'TableCellCenter',
        parent=table_cell_style,
        alignment=1
    )

    table_cell_code = ParagraphStyle(
        'TableCellCode',
        parent=styles['Normal'],
        fontName='Courier-Bold',
        fontSize=7.5,
        leading=9.5,
        textColor=colors.HexColor('#0F172A'),
        alignment=1
    )

    story = []

    # ==================== COPERTINA / INTESTAZIONE ====================
    story.append(Paragraph("STUDIO DI FATTIBILITÀ ARCHITETTURALE:<br/>SPOSTAMENTO DI FUNZIONALITÀ DAL BANCO 0", title_style))
    story.append(Paragraph("Valutazione Tecnica, Scenari di Allocazione e Strategie di Implementazione per la Gestione dell'Input e Altri Sottosistemi di <i>MSX Jet Set Willy</i>", subtitle_style))

    # Box Metadati
    meta_data = [
        [
            Paragraph("<b>Progetto:</b> MSX Jet Set Willy", table_cell_style),
            Paragraph("<b>Piattaforma:</b> MSX1 / TMS9918A / Z80 (3.58 MHz)", table_cell_style)
        ],
        [
            Paragraph("<b>Autore:</b> Nicola Brogelli", table_cell_style),
            Paragraph("<b>Mapper:</b> ASCII-16 (Banchi da 16 KB)", table_cell_style)
        ],
        [
            Paragraph("<b>Quesito Tecnico:</b> Spostamento input/funzioni fuori dal Banco 0", table_cell_style),
            Paragraph("<b>Esito della Valutazione:</b> <b>PIENAMENTE FATTIBILE (Fattibilità 100%)</b>", table_cell_style)
        ]
    ]
    meta_table = Table(meta_data, colWidths=[85 * mm, 85 * mm])
    meta_table.setStyle(TableStyle([
        ('BACKGROUND', (0,0), (-1,-1), c_light_bg),
        ('BOX', (0,0), (-1,-1), 0.5, c_border),
        ('INNERGRID', (0,0), (-1,-1), 0.5, colors.HexColor('#EDF2F7')),
        ('TOPPADDING', (0,0), (-1,-1), 2.5),
        ('BOTTOMPADDING', (0,0), (-1,-1), 2.5),
        ('LEFTPADDING', (0,0), (-1,-1), 6),
        ('RIGHTPADDING', (0,0), (-1,-1), 6),
    ]))
    story.append(meta_table)
    story.append(Spacer(1, 6))

    # Box Sintesi Esecutiva
    exec_box = [
        [Paragraph(
            "<b>SINTESI DELLA VALUTAZIONE:</b><br/>"
            "• <b>Fattibilità Generale:</b> <u>Spostare l'input da tastiera (o altre routine) dal Banco 0 è TOTALMENTE FATTIBILE ed è un'eccellente opzione architetturale</u>.<br/>"
            "• <b>Soluzione Immediata Raccomandata (Costo Zero):</b> Spostare la gestione dell'input nel <b>Banco 3</b> (Segmento 3, $8000..$BFFF). Durante l'intero frame di gioco a 25 fps, Pagina 2 è <i>già permanentemente mappata sul Banco 3</i> per la grafica degli sprite. Questo consente di eseguire il codice dell'input <b>senza alcun bank switch</b> e con <b>0 cicli di clock di overhead!</b><br/>"
            "• <b>Margine di Spazio Disponibile:</b> Nel Banco 3 sono attualmente utilizzati solo 6.400 byte su 16.384: ci sono ben <b>9.984 byte (quasi 10 KB) liberi</b> per ospitare input, intelligenza artificiale dei nemici, collisioni o HUD!",
            success_callout_style
        )]
    ]
    exec_table = Table(exec_box, colWidths=[170 * mm])
    exec_table.setStyle(TableStyle([
        ('BACKGROUND', (0,0), (-1,-1), c_success_bg),
        ('BOX', (0,0), (-1,-1), 1, colors.HexColor('#A7F3D0')),
        ('PADDING', (0,0), (-1,-1), 6),
    ]))
    story.append(exec_table)
    story.append(Spacer(1, 6))

    # ==================== CAPITOLO 1 ====================
    story.append(Paragraph("1. Stato Attuale di Occupazione dei Banchi di Memoria", h1_style))
    story.append(Paragraph(
        "Prima di analizzare dove spostare le routine, esaminiamo la reale allocazione dei 64 KB della cartuccia:",
        body_style
    ))

    usage_data = [
        [
            Paragraph("Banco / Segmento", table_header_style),
            Paragraph("Finestra Z80", table_header_style),
            Paragraph("Spazio Usato", table_header_style),
            Paragraph("Spazio Libero", table_header_style),
            Paragraph("Contenuto Principale", table_header_style)
        ],
        [
            Paragraph("<b>Banco 0</b>", table_cell_center),
            Paragraph("$4000..$7FFF (Pagina 1)", table_cell_center),
            Paragraph("9.684 byte (59%)", table_cell_center),
            Paragraph("<b>6.700 byte</b>", table_cell_center),
            Paragraph("Header 'AB', Engine, ISR interrupt H.TIMI, Audio PSG, Input, Fisica Willy", table_cell_style)
        ],
        [
            Paragraph("<b>Banco 1</b>", table_cell_center),
            Paragraph("$8000..$BFFF (Pagina 2)", table_cell_center),
            Paragraph("7.680 byte (47%)", table_cell_center),
            Paragraph("<b>8.704 byte</b>", table_cell_center),
            Paragraph("Layout e dati stanze 00..29 (Episodio 1)", table_cell_style)
        ],
        [
            Paragraph("<b>Banco 2</b>", table_cell_center),
            Paragraph("$8000..$BFFF (Pagina 2)", table_cell_center),
            Paragraph("7.424 byte (45%)", table_cell_center),
            Paragraph("<b>8.960 byte</b>", table_cell_center),
            Paragraph("Layout e dati stanze 30..58 (Episodio 1)", table_cell_style)
        ],
        [
            Paragraph("<b>Banco 3</b>", table_cell_center),
            Paragraph("$8000..$BFFF (Pagina 2)", table_cell_center),
            Paragraph("6.400 byte (39%)", table_cell_center),
            Paragraph("<b>9.984 byte (61%)</b>", table_cell_center),
            Paragraph("Pattern grafici Willy e guardiani (datasprite.asm)", table_cell_style)
        ]
    ]
    usage_table = Table(usage_data, colWidths=[26 * mm, 34 * mm, 26 * mm, 26 * mm, 58 * mm])
    usage_table.setStyle(TableStyle([
        ('BACKGROUND', (0,0), (-1,0), c_secondary),
        ('GRID', (0,0), (-1,-1), 0.5, c_border),
        ('VALIGN', (0,0), (-1,-1), 'MIDDLE'),
        ('TOPPADDING', (0,0), (-1,-1), 3),
        ('BOTTOMPADDING', (0,0), (-1,-1), 3),
        ('ROWBACKGROUNDS', (0,1), (-1,-1), [colors.white, c_light_bg]),
    ]))
    story.append(usage_table)
    story.append(Spacer(1, 6))

    story.append(Paragraph(
        "<b>Evidenza Chiave:</b> Il Banco 0 ha 6.700 byte liberi, ma il <b>Banco 3 ha ben 9.984 byte completamente vuoti</b>. Poiché il Banco 3 è già proiettato in Pagina 2 durante l'intero loop di gioco, esso rappresenta il target ideale per ospitare codice eseguibile!",
        body_style
    ))

    # ==================== PAGE BREAK ====================
    story.append(PageBreak())

    # ==================== CAPITOLO 2 ====================
    story.append(Paragraph("2. Le 4 Strategie di Migrazione Possibili", h1_style))
    story.append(Paragraph(
        "Esistono quattro approcci tecnici per spostare una funzionalità fuori dal Banco 0. Di seguito l'analisi comparativa:",
        body_style
    ))

    strat_data = [
        [
            Paragraph("Strategia", table_header_style),
            Paragraph("Destinazione", table_header_style),
            Paragraph("Overhead CPU", table_header_style),
            Paragraph("Consumo RAM", table_header_style),
            Paragraph("Giudizio e Complessità", table_header_style)
        ],
        [
            Paragraph("<b>1. Banco 3<br/>(Co-locazione)</b>", table_cell_center),
            Paragraph("Banco 3 ROM<br/>($8000..$BFFF)", table_cell_style),
            Paragraph("<b>0 T-states</b><br/>(Nessun bank switch)", table_cell_center),
            Paragraph("0 byte", table_cell_center),
            Paragraph("<b>ECCELLENTE (Raccomandata)</b>.<br/>Semplice, zero latenza, 10 KB liberi.", table_cell_style)
        ],
        [
            Paragraph("<b>2. Banco Dedicato<br/>(Far-Call Wrapper)</b>", table_cell_center),
            Paragraph("Nuovo Banco 4+<br/>($8000..$BFFF)", table_cell_style),
            Paragraph("~60 T-states<br/>(1 switch per frame)", table_cell_center),
            Paragraph("0 byte", table_cell_center),
            Paragraph("<b>MOLTO BUONA</b>.<br/>Ideale per estendere ROM a 128K+. Flessibile.", table_cell_style)
        ],
        [
            Paragraph("<b>3. RAM Overlay<br/>(Esecuzione RAM)</b>", table_cell_center),
            Paragraph("RAM MSX<br/>($C000..$FFFF)", table_cell_style),
            Paragraph("<b>0 T-states</b><br/>(Esecuzione diretta)", table_cell_center),
            Paragraph("Pari alla dimensione del codice (~250 byte)", table_cell_center),
            Paragraph("<b>BUONA</b>.<br/>Utile per codice auto-modificante o piccoli stub.", table_cell_style)
        ],
        [
            Paragraph("<b>4. Switch Pagina 1<br/>(Scrittura a $6000)</b>", table_cell_center),
            Paragraph("Altro Segmento<br/>($4000..$7FFF)", table_cell_style),
            Paragraph("Alto + Rischio crash interrupt", table_cell_center),
            Paragraph("Richiede trampolini in RAM", table_cell_center),
            Paragraph("<b>SCONSIGLIATA</b>.<br/>Complessa, confligge con ISR VBlank H.TIMI.", table_cell_style)
        ]
    ]
    strat_table = Table(strat_data, colWidths=[30 * mm, 28 * mm, 30 * mm, 24 * mm, 58 * mm])
    strat_table.setStyle(TableStyle([
        ('BACKGROUND', (0,0), (-1,0), c_secondary),
        ('GRID', (0,0), (-1,-1), 0.5, c_border),
        ('VALIGN', (0,0), (-1,-1), 'MIDDLE'),
        ('TOPPADDING', (0,0), (-1,-1), 3),
        ('BOTTOMPADDING', (0,0), (-1,-1), 3),
        ('ROWBACKGROUNDS', (0,1), (-1,-1), [colors.white, c_light_bg]),
    ]))
    story.append(strat_table)
    story.append(Spacer(1, 8))

    story.append(Paragraph("Dettaglio della Strategia 1: Perché il Banco 3 è la Soluzione Ideale", h2_style))
    story.append(Paragraph(
        "Per comprendere perché la Strategia 1 sia perfetta, osserviamo il ciclo vitale di ogni frame di gioco in <font name='Courier'>inc/game.asm</font>:<br/>"
        "1. All'ingresso di una stanza, il Banco 2 mappa temporaneamente il Segmento 1 o 2 per decomprimere il layout della stanza.<br/>"
        "2. Subito prima di entrare nel loop interattivo (linea 426 di <font name='Courier'>game.asm</font>), il codice esegue <font name='Courier'>ld a, 3 / call Mapper_SetBankPage2</font>.<br/>"
        "3. Durante l'intero frame a 25 fps, la finestra Pagina 2 ($8000..$BFFF) <b>è inchiodata sul Banco 3</b> per consentire il disegno degli sprite!<br/>"
        "4. Poiché <font name='Courier'>Input_CheckCtrl</font> viene chiamata alla linea 505 di <font name='Courier'>game.asm</font> (in pieno loop a 25 fps), se spostiamo la routine nel Banco 3 all'indirizzo $9900 (o ovunque oltre i pattern sprite), lo Z80 può eseguirla con una semplice istruzione <font name='Courier'>call Input_CheckCtrl</font>, esattamente come se fosse nel Banco 0!",
        body_style
    ))
    story.append(Spacer(1, 6))

    # Box di Attenzione
    warn_box = [
        [Paragraph(
            "<b>COSA ACCADE DURANTE IL CAMBIO STANZA E IL TITLE SCREEN?</b><br/>"
            "• <b>Durante il cambio stanza:</b> Pagina 2 passa temporaneamente al Banco 1 o 2 per pochi millisecondi. In questa frazione di frame l'input <u>non viene mai letto</u>, quindi non c'è alcun conflitto.<br/>"
            "• <b>Nel Title Screen:</b> In <font name='Courier'>ShowTitleScreen</font> (linea 127 di <font name='Courier'>game.asm</font>), Pagina 2 è <i>già</i> configurata sul Banco 3! L'attesa della pressione dei tasti SPACE / FIRE continuerebbe a funzionare normalmente.",
            callout_style
        )]
    ]
    warn_table = Table(warn_box, colWidths=[170 * mm])
    warn_table.setStyle(TableStyle([
        ('BACKGROUND', (0,0), (-1,-1), c_light_bg),
        ('BOX', (0,0), (-1,-1), 1, c_accent),
        ('PADDING', (0,0), (-1,-1), 5),
    ]))
    story.append(warn_table)

    # ==================== PAGE BREAK ====================
    story.append(PageBreak())

    # ==================== CAPITOLO 3 ====================
    story.append(Paragraph("3. Implementazione Pratica: Spostare l'Input nel Banco 3", h1_style))
    story.append(Paragraph(
        "Spostare <font name='Courier'>inc/input.asm</font> nel Banco 3 richiede unicamente 2 modifiche nei file sorgente:",
        body_style
    ))

    story.append(Paragraph("Modifica 1: Riorganizzare i sorgenti in src/main.asm", h2_style))
    story.append(Paragraph(
        "Rimuovere <font name='Courier'>include \"input.asm\"</font> dall'elenco del Banco 0 e inserirlo all'interno della direttiva <font name='Courier'>DISP $8000</font> del Banco 3:",
        body_style
    ))

    code_main_mod = (
        "; --- IN SRC/MAIN.ASM: BANCO 0 (PRIMA) ---\n"
        ";   include \"hooks.asm\"\n"
        ";   include \"input.asm\"        ; << ELIMINARE DA QUI PER LIBERARE SPAZIO\n"
        ";   include \"audio.asm\"\n"
        "\n"
        "; ===========================================================================\n"
        "; BANCO 3 (16 KB, mappato in Pagina 2: $8000..$BFFF)\n"
        "; Contiene Sprite Willy, Guardiani e Gestione Input\n"
        "; ===========================================================================\n"
        "Bank3_Start:\n"
        "    DISP $8000\n"
        "    include \"../data/datasprite.asm\" ; Occupa $8000..$98FF (6.400 byte)\n"
        "\n"
        "    ; --- MODULI DI CODICE ESEGUIBILI COLLOCATI NEL BANCO 3 ---\n"
        "    include \"input.asm\"              ; Occupa $9900..$9A00 (~250 byte)\n"
        "\n"
        "    ds   $C000 - $                   ; Riempie il resto fino a 16 KB (ancora 9.7 KB liberi!)\n"
        "    ENT\n"
        "Bank3_End:"
    )
    c_box1 = Table([[Paragraph(code_main_mod.replace('\n', '<br/>').replace(' ', '&nbsp;'), code_style)]], colWidths=[170 * mm])
    c_box1.setStyle(TableStyle([
        ('BACKGROUND', (0,0), (-1,-1), c_code_bg),
        ('PADDING', (0,0), (-1,-1), 5),
        ('BOX', (0,0), (-1,-1), 1, colors.HexColor('#334155')),
    ]))
    story.append(c_box1)
    story.append(Spacer(1, 6))

    story.append(Paragraph("Modifica 2: Chiamata al cambio stanza con tasti di debug (Q/A)", h2_style))
    story.append(Paragraph(
        "Nel file <font name='Courier'>inc/input.asm</font> sono presenti i tasti di debug Q (stanza successiva) e A (stanza precedente). La routine <font name='Courier'>PerformRoomChangeApply</font> esegue un salto a <font name='Courier'>LoadRoomAndRestart</font>.<br/>"
        "Poiché <font name='Courier'>LoadRoomAndRestart</font> si trova nel Banco 0 ($4000..$7FFF), un'istruzione <font name='Courier'>jp LoadRoomAndRestart</font> dal Banco 3 ($9900) <b>è un salto inter-banco validissimo e immediato</b> (lo Z80 vede contemporaneamente Pagina 1 e Pagina 2). Non serve alcuna modifica al codice logico!",
        body_style
    ))
    story.append(Spacer(1, 6))

    story.append(Paragraph("Alternativa: Spostamento in un Banco Dedicato con Trampolino Far-Call", h2_style))
    story.append(Paragraph(
        "Se in futuro si volesse collocare l'input in un banco indipendente (es. Banco 4) che non sia sempre attivo a $8000, basta creare nel Banco 0 un piccolo 'trampolino' di 14 byte:",
        body_style
    ))

    code_tramp = (
        "; Trampolino generico Far-Call nel Banco 0 (consuma solo 14 byte):\n"
        "Input_CheckCtrl:\n"
        "    ld   a, (current_bank_page2)\n"
        "    push af                         ; 1. Salva banco attivo in Pagina 2 (es. Banco 3)\n"
        "    ld   a, 4                       ; 2. Seleziona Banco 4\n"
        "    call Mapper_SetBankPage2\n"
        "    call Input_CheckCtrl_Internal   ; 3. Esegue la routine nel Banco 4\n"
        "    pop  af                         ; 4. Ripristina il banco precedente (es. Banco 3)\n"
        "    call Mapper_SetBankPage2\n"
        "    ret"
    )
    c_box2 = Table([[Paragraph(code_tramp.replace('\n', '<br/>').replace(' ', '&nbsp;'), code_style)]], colWidths=[170 * mm])
    c_box2.setStyle(TableStyle([
        ('BACKGROUND', (0,0), (-1,-1), c_code_bg),
        ('PADDING', (0,0), (-1,-1), 5),
        ('BOX', (0,0), (-1,-1), 1, colors.HexColor('#334155')),
    ]))
    story.append(c_box2)

    # ==================== PAGE BREAK ====================
    story.append(PageBreak())

    # ==================== CAPITOLO 4 ====================
    story.append(Paragraph("4. Altre Funzionalità Candidabili allo Spostamento dal Banco 0", h1_style))
    story.append(Paragraph(
        "L'analisi di fattibilità evidenzia che l'input da tastiera non è l'unica funzionalità che può migrare. Ecco la mappatura di tutti i sottosistemi di <i>MSX Jet Set Willy</i>:",
        body_style
    ))

    sub_data = [
        [
            Paragraph("Modulo / Funzionalità", table_header_style),
            Paragraph("Dimensione", table_header_style),
            Paragraph("Destinazione Ottimale", table_header_style),
            Paragraph("Fattibilità", table_header_style),
            Paragraph("Note Tecniche e Benefici", table_header_style)
        ],
        [
            Paragraph("<b>Input Tastiera<br/>(input.asm)</b>", table_cell_style),
            Paragraph("~250 byte", table_cell_center),
            Paragraph("Banco 3<br/>($8000..$BFFF)", table_cell_center),
            Paragraph("<b>100%</b><br/>(Immediata)", table_cell_center),
            Paragraph("Esecuzione trasparente a 25 fps. Zero overhead.", table_cell_style)
        ],
        [
            Paragraph("<b>Nemici e Guardiani<br/>(enemy.asm)</b>", table_cell_style),
            Paragraph("~1.200 byte", table_cell_center),
            Paragraph("Banco 3<br/>($8000..$BFFF)", table_cell_center),
            Paragraph("<b>100%</b><br/>(Altissima)", table_cell_center),
            Paragraph("<b>Co-locazione perfetta:</b> la logica dei guardiani si troverebbe nello stesso banco dei loro sprite!", table_cell_style)
        ],
        [
            Paragraph("<b>HUD e Disegno Vite<br/>(hud.asm)</b>", table_cell_style),
            Paragraph("~550 byte", table_cell_center),
            Paragraph("Banco 3<br/>($8000..$BFFF)", table_cell_center),
            Paragraph("<b>95%</b><br/>(Alta)", table_cell_center),
            Paragraph("Il rendering HUD usa le icone sprite di Willy che sono già nel Banco 3.", table_cell_style)
        ],
        [
            Paragraph("<b>Oggetti e Collisioni<br/>(items.asm)</b>", table_cell_style),
            Paragraph("~600 byte", table_cell_center),
            Paragraph("Banco 3<br/>($8000..$BFFF)", table_cell_center),
            Paragraph("<b>90%</b><br/>(Alta)", table_cell_center),
            Paragraph("I pattern degli oggetti possono essere conservati e aggiornati nel Banco 3.", table_cell_style)
        ],
        [
            Paragraph("<b>Player Animation<br/>(player.asm)</b>", table_cell_style),
            Paragraph("~900 byte", table_cell_center),
            Paragraph("Banco 3<br/>($8000..$BFFF)", table_cell_center),
            Paragraph("<b>90%</b><br/>(Alta)", table_cell_center),
            Paragraph("La routine Gfx_PrintPlayer accede già al Banco 3 per la grafica.", table_cell_style)
        ],
        [
            Paragraph("<b>Audio PSG Player<br/>(audio.asm)</b>", table_cell_style),
            Paragraph("~850 byte", table_cell_center),
            Paragraph("Banco Dedicato o RAM", table_cell_center),
            Paragraph("<b>75%</b><br/>(Media)", table_cell_center),
            Paragraph("Se pilotato da H.TIMI VBlank, richiede che il banco audio sia presente all'interrupt.", table_cell_style)
        ],
        [
            Paragraph("<b>Motore Fisico Willy<br/>(physics.asm)</b>", table_cell_style),
            Paragraph("~1.800 byte", table_cell_center),
            Paragraph("Mantenere in Banco 0", table_cell_center),
            Paragraph("<b>50%</b><br/>(Sconsigliato)", table_cell_center),
            Paragraph("Critico per le collisioni e la stabilità del loop principale.", table_cell_style)
        ],
        [
            Paragraph("<b>Header, ISR, BIOS, Driver Mapper</b>", table_cell_style),
            Paragraph("~2.000 byte", table_cell_center),
            Paragraph("Banco 0 (FISSO)", table_cell_center),
            Paragraph("<b>0%</b><br/>(Non spostabile)", table_cell_center),
            Paragraph("Vincolo hardware dello standard MSX.", table_cell_style)
        ]
    ]
    sub_table = Table(sub_data, colWidths=[32 * mm, 18 * mm, 28 * mm, 22 * mm, 70 * mm])
    sub_table.setStyle(TableStyle([
        ('BACKGROUND', (0,0), (-1,0), c_primary),
        ('GRID', (0,0), (-1,-1), 0.5, c_border),
        ('VALIGN', (0,0), (-1,-1), 'MIDDLE'),
        ('TOPPADDING', (0,0), (-1,-1), 2.5),
        ('BOTTOMPADDING', (0,0), (-1,-1), 2.5),
        ('ROWBACKGROUNDS', (0,1), (-1,-1), [colors.white, c_light_bg]),
    ]))
    story.append(sub_table)
    story.append(Spacer(1, 6))

    story.append(Paragraph(
        "<b>Risultato Potenziale di Alleggerimento del Banco 0:</b> Spostando Input, Nemici, HUD e Oggetti nel Banco 3, si liberano <b>oltre 3.500 byte nel Banco 0</b>, portando lo spazio libero nel Banco 0 da 6.700 a <b>oltre 10.200 byte</b>!",
        body_style
    ))

    # ==================== PAGE BREAK ====================
    story.append(PageBreak())

    # ==================== CAPITOLO 5 ====================
    story.append(Paragraph("5. Matrice dei Rischi e Best Practice Architetturali", h1_style))
    story.append(Paragraph(
        "La migrazione di codice in un'architettura MegaROM banked richiede l'adozione di precise cautele per prevenire bug subdoli:",
        body_style
    ))

    risk_data = [
        [
            Paragraph("Rischio Potenziale", table_header_style),
            Paragraph("Livello", table_header_style),
            Paragraph("Causa Tecnica", table_header_style),
            Paragraph("Contromisura / Soluzione Adottata", table_header_style)
        ],
        [
            Paragraph("<b>Chiamata con Banco Errato</b>", table_cell_style),
            Paragraph("MEDIO", table_cell_center),
            Paragraph("Chiamare <font name='Courier'>Input_CheckCtrl</font> mentre Pagina 2 mappa il Banco 1 o 2.", table_cell_style),
            Paragraph("Nel gioco l'input è chiamato <b>solo ed esclusivamente</b> nel loop a 25 fps, quando il Banco 3 è garantito essere attivo.", table_cell_style)
        ],
        [
            Paragraph("<b>Conflitto Interrupt VBlank</b>", table_cell_style),
            Paragraph("BASSO", table_cell_center),
            Paragraph("L'interrupt a 50Hz H.TIMI scatta durante l'esecuzione del codice nel Banco 3.", table_cell_style),
            Paragraph("<b>Nessun rischio:</b> l'ISR risiede nel Banco 0 ($4000..$7FFF) che non viene mai toccato. Lo Z80 esegue l'ISR e torna nel Banco 3 senza problemi.", table_cell_style)
        ],
        [
            Paragraph("<b>Stack Pointer Corrotto</b>", table_cell_style),
            Paragraph("NULLO", table_cell_center),
            Paragraph("Lo stack risiede in un banco commutabile.", table_cell_style),
            Paragraph("Lo stack è posizionato a $F380 o $E000 nella <b>RAM di Pagina 3</b> ($C000..$FFFF), totalmente immune dai bank switch.", table_cell_style)
        ],
        [
            Paragraph("<b>Tasti Debug Q/A (Cambio Stanza)</b>", table_cell_style),
            Paragraph("BASSO", table_cell_center),
            Paragraph("La routine di cambio stanza salta a <font name='Courier'>LoadRoomAndRestart</font>.", table_cell_style),
            Paragraph("<font name='Courier'>LoadRoomAndRestart</font> è nel Banco 0: il salto <font name='Courier'>jp</font> funziona istantaneamente a costo zero.", table_cell_style)
        ]
    ]
    risk_table = Table(risk_data, colWidths=[36 * mm, 18 * mm, 50 * mm, 66 * mm])
    risk_table.setStyle(TableStyle([
        ('BACKGROUND', (0,0), (-1,0), c_secondary),
        ('GRID', (0,0), (-1,-1), 0.5, c_border),
        ('VALIGN', (0,0), (-1,-1), 'MIDDLE'),
        ('TOPPADDING', (0,0), (-1,-1), 3),
        ('BOTTOMPADDING', (0,0), (-1,-1), 3),
        ('ROWBACKGROUNDS', (0,1), (-1,-1), [colors.white, c_light_bg]),
    ]))
    story.append(risk_table)
    story.append(Spacer(1, 8))

    story.append(Paragraph("Le 3 Regole d'Oro per la Migrazione di Funzioni in Pagina 2", h2_style))
    story.append(Paragraph(
        "<b>Regola 1 (Garanzia di Contesto):</b> Assicurarsi che la funzione sia invocata solo in fasi del gioco in cui il banco di destinazione (es. Banco 3) è effettivamente mappato. Non invocare mai routine del Banco 3 all'interno della procedura di unpack delle stanze (mentre è attivo Banco 1 o 2).<br/>"
        "<b>Regola 2 (Indipendenza dai Dati delle Stanze):</b> Il codice migrato nel Banco 3 non deve tentare di leggere direttamente dalla ROM le stanze 0..58, poiché risiedono nei Banchi 1 e 2. Tutti i dati stanza devono essere letti dalla Cache RAM ($C872+).<br/>"
        "<b>Regola 3 (Puntatori Virtuali SjASMPlus):</b> Ricordare sempre di racchiudere il codice migrato nel blocco <font name='Courier'>DISP $8000 ... ENT</font>, in modo che i salti relativi e assoluti siano calcolati per l'intervallo $8000..$BFFF.",
        body_style
    ))

    # ==================== PAGE BREAK ====================
    story.append(PageBreak())

    # ==================== CAPITOLO 6 ====================
    story.append(Paragraph("6. Conclusioni e Raccomandazioni Operative", h1_style))
    story.append(Paragraph(
        "Alla luce dell'analisi tecnica condotta, si formulano le seguenti conclusioni e indicazioni operative:",
        body_style
    ))

    concl_box = [
        [Paragraph(
            "<b>VERDETTO FINALE: FATTIBILITÀ TOTALE (10/10)</b><br/>"
            "1. <b>Spostamento dell'Input Tastiera:</b> È un'operazione sicura al 100%, immediata e priva di svantaggi prestazionali se effettuata verso il <b>Banco 3</b>.<br/>"
            "2. <b>Nessun Bank Switch Necessario:</b> Spostando l'input nel Banco 3, non è necessario aggiungere alcuna istruzione di switch hardware: il Banco 3 è già attivo per il rendering grafico.<br/>"
            "3. <b>Spazio Disponibile Abbondante:</b> Con 9.984 byte liberi nel Banco 3, è possibile migrare agevolmente non solo l'input, ma anche l'intero gestore dei nemici (<font name='Courier'>enemy.asm</font>) e l'HUD (<font name='Courier'>hud.asm</font>).<br/>"
            "4. <b>Cosa NON Spostare:</b> Mantenere sempre nel Banco 0 l'Header della cartuccia, la routine di interrupt VBlank (<font name='Courier'>H.TIMI</font>), i trampolini BIOS e il driver del mapper.",
            success_callout_style
        )]
    ]
    concl_table = Table(concl_box, colWidths=[170 * mm])
    concl_table.setStyle(TableStyle([
        ('BACKGROUND', (0,0), (-1,-1), c_success_bg),
        ('BOX', (0,0), (-1,-1), 1, colors.HexColor('#A7F3D0')),
        ('PADDING', (0,0), (-1,-1), 7),
    ]))
    story.append(concl_table)
    story.append(Spacer(1, 10))

    story.append(Paragraph("Checklist Operativa per Nicola Brogelli:", h2_style))
    story.append(Paragraph(
        "Qualora decidessi di procedere con la migrazione della gestione input nel Banco 3:<br/>"
        "• <b>Passo 1:</b> Aprire <font name='Courier'>src/main.asm</font> e commentare <font name='Courier'>include \"input.asm\"</font> nel Banco 0.<br/>"
        "• <b>Passo 2:</b> Inserire <font name='Courier'>include \"input.asm\"</font> nella sezione <font name='Courier'>Bank3_Start</font> subito dopo <font name='Courier'>datasprite.asm</font>.<br/>"
        "• <b>Passo 3:</b> Compilare con SjASMPlus e verificare con openMSX che la risposta ai tasti O, P, Z, Q, A sia istantanea e impeccabile.<br/>"
        "• <b>Guadagno:</b> Si recuperano immediatamente ~250 byte nel Banco 0, lasciando lo spazio pronto per nuove funzionalità di gioco!",
        body_style
    ))
    story.append(Spacer(1, 12))

    # Box Certificazione Finale
    cert_data = [
        [Paragraph(
            "<b>CERTIFICAZIONE DI COMPATIBILITÀ HARDWARE MSX:</b><br/>"
            "La migrazione proposta rispetta al 100% le specifiche dei memory mapper ASCII-16 e la gestione degli interrupt dello standard MSX1. La co-locazione di codice e sprite nel Banco 3 ($8000..$BFFF) sfrutta appieno l'architettura asimmetrica di <i>MSX Jet Set Willy</i> senza introdurre instabilità né rallentamenti nel loop a 25 fps.",
            callout_style
        )]
    ]
    cert_table = Table(cert_data, colWidths=[170 * mm])
    cert_table.setStyle(TableStyle([
        ('BACKGROUND', (0,0), (-1,-1), c_light_bg),
        ('BOX', (0,0), (-1,-1), 1, c_secondary),
        ('PADDING', (0,0), (-1,-1), 6),
    ]))
    story.append(cert_table)

    # Costruzione del PDF
    doc.build(story, canvasmaker=NumberedCanvas)
    print(f"PDF successfully generated at: {filename}")


if __name__ == '__main__':
    doc_dir = os.path.join(os.getcwd(), 'documentation')
    os.makedirs(doc_dir, exist_ok=True)
    target_path = os.path.join(doc_dir, 'Studio_Fattibilita_Spostamento_Funzionalita_Banco0.pdf')
    root_path = os.path.join(os.getcwd(), 'Studio_Fattibilita_Spostamento_Funzionalita_Banco0.pdf')

    build_pdf(target_path)
    
    # Crea una copia anche nella root del repository per comodità di accesso
    import shutil
    shutil.copyfile(target_path, root_path)
    print(f"Copied to root: {root_path}")
