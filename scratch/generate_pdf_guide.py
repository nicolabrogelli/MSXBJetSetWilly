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
    """Canvas personalizzato per numerazione 'Pagina X di Y' e intestazioni eleganti."""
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
        
        # Header (pagine successive alla copertina)
        self.setFont('Helvetica-Bold', 8)
        self.setFillColor(colors.HexColor('#1A2B4C'))
        self.drawString(20 * mm, 285 * mm, "MSX JET SET WILLY — GUIDA ARCHITETTURA MEGA-ROM ASCII-16")
        
        self.setFont('Helvetica', 8)
        self.setFillColor(colors.HexColor('#5A6B82'))
        self.drawRightString(190 * mm, 285 * mm, "Espansione ROM > 64K fino a 4MB")
        
        # Linea sottile sotto l'header
        self.setStrokeColor(colors.HexColor('#CBD5E1'))
        self.setLineWidth(0.5)
        self.line(20 * mm, 282 * mm, 190 * mm, 282 * mm)
        
        # Footer
        self.line(20 * mm, 16 * mm, 190 * mm, 16 * mm)
        self.setFont('Helvetica', 8)
        self.setFillColor(colors.HexColor('#64748B'))
        self.drawString(20 * mm, 11 * mm, "Documento Tecnico di Progetto — Standard MSX1 / Mapper ASCII-16")
        self.drawRightString(190 * mm, 11 * mm, f"Pagina {self._pageNumber} di {page_count}")
        
        self.restoreState()


def build_pdf(filename):
    doc = SimpleDocTemplate(
        filename,
        pagesize=A4,
        leftMargin=20 * mm,
        rightMargin=20 * mm,
        topMargin=22 * mm,
        bottomMargin=22 * mm
    )

    styles = getSampleStyleSheet()
    
    # Custom Palette
    c_primary = colors.HexColor('#0F172A')     # Navy scurissimo
    c_secondary = colors.HexColor('#0284C7')   # Blu cielo brillante
    c_accent = colors.HexColor('#0369A1')      # Blu medio
    c_dark = colors.HexColor('#1E293B')        # Testo principale
    c_light_bg = colors.HexColor('#F8FAFC')    # Sfondo box
    c_border = colors.HexColor('#E2E8F0')      # Bordo chiaro
    c_code_bg = colors.HexColor('#0F172A')     # Sfondo codice dark
    c_code_text = colors.HexColor('#38BDF8')   # Testo codice cyan

    # Typography Styles
    title_style = ParagraphStyle(
        'DocTitle',
        parent=styles['Normal'],
        fontName='Helvetica-Bold',
        fontSize=24,
        leading=30,
        textColor=c_primary,
        alignment=0,
        spaceAfter=8
    )

    subtitle_style = ParagraphStyle(
        'DocSubtitle',
        parent=styles['Normal'],
        fontName='Helvetica',
        fontSize=13,
        leading=18,
        textColor=c_secondary,
        spaceAfter=15
    )

    h1_style = ParagraphStyle(
        'Heading1_Custom',
        parent=styles['Normal'],
        fontName='Helvetica-Bold',
        fontSize=15,
        leading=20,
        textColor=c_primary,
        spaceBefore=14,
        spaceAfter=6,
        keepWithNext=True
    )

    h2_style = ParagraphStyle(
        'Heading2_Custom',
        parent=styles['Normal'],
        fontName='Helvetica-Bold',
        fontSize=11,
        leading=16,
        textColor=c_accent,
        spaceBefore=10,
        spaceAfter=4,
        keepWithNext=True
    )

    body_style = ParagraphStyle(
        'Body_Custom',
        parent=styles['Normal'],
        fontName='Helvetica',
        fontSize=9.5,
        leading=14.5,
        textColor=c_dark,
        spaceAfter=6
    )

    bullet_style = ParagraphStyle(
        'Bullet_Custom',
        parent=body_style,
        leftIndent=14,
        firstLineIndent=-10,
        spaceAfter=4
    )

    callout_style = ParagraphStyle(
        'CalloutText',
        parent=styles['Normal'],
        fontName='Helvetica',
        fontSize=9,
        leading=13.5,
        textColor=colors.HexColor('#0369A1'),
        spaceAfter=0
    )

    code_style = ParagraphStyle(
        'CodeBlock',
        parent=styles['Normal'],
        fontName='Courier',
        fontSize=8,
        leading=11,
        textColor=colors.HexColor('#E2E8F0')
    )

    table_header_style = ParagraphStyle(
        'TableHeader',
        parent=styles['Normal'],
        fontName='Helvetica-Bold',
        fontSize=8.5,
        leading=11,
        textColor=colors.white,
        alignment=1
    )

    table_cell_style = ParagraphStyle(
        'TableCell',
        parent=styles['Normal'],
        fontName='Helvetica',
        fontSize=8.5,
        leading=11.5,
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
        fontSize=8,
        leading=10,
        textColor=colors.HexColor('#0F172A'),
        alignment=1
    )

    story = []

    # ==================== COPERTINA / HEADER ====================
    story.append(Paragraph("GUIDA ARCHITETTURA MEGA-ROM ASCII-16", title_style))
    story.append(Paragraph("Creazione e Gestione di ROM oltre i 64 KB fino a 4 Megabyte per MSX", subtitle_style))
    
    meta_data = [
        [Paragraph("<b>Progetto:</b> MSX Jet Set Willy", table_cell_style), 
         Paragraph("<b>Target Hardware:</b> MSX1 / TMS9918A / Z80 (3.58 MHz)", table_cell_style)],
        [Paragraph("<b>Autore:</b> Nicola Brogelli", table_cell_style), 
         Paragraph("<b>Mapper Standard:</b> ASCII-16 (Banchi da 16 KB)", table_cell_style)],
        [Paragraph("<b>Dimensione Attuale:</b> 64 KB (4 Banchi)", table_cell_style), 
         Paragraph("<b>Dimensione Massima:</b> 4.096 KB (256 Banchi)", table_cell_style)]
    ]
    t_meta = Table(meta_data, colWidths=[85 * mm, 85 * mm])
    t_meta.setStyle(TableStyle([
        ('BACKGROUND', (0,0), (-1,-1), colors.HexColor('#F1F5F9')),
        ('BOX', (0,0), (-1,-1), 1, colors.HexColor('#CBD5E1')),
        ('VALIGN', (0,0), (-1,-1), 'MIDDLE'),
        ('TOPPADDING', (0,0), (-1,-1), 5),
        ('BOTTOMPADDING', (0,0), (-1,-1), 5),
        ('LEFTPADDING', (0,0), (-1,-1), 8),
        ('RIGHTPADDING', (0,0), (-1,-1), 8),
    ]))
    story.append(t_meta)
    story.append(Spacer(1, 10))

    # Box Introduzione
    box_intro = [
        [Paragraph(
            "<b>SINTESI:</b> Questa guida illustra i principi architetturali, le modifiche al codice Z80, "
            "la configurazione dell'assembler SjASMPlus e le impostazioni degli emulatori (openMSX, Emulicious) "
            "necessarie per espandere la ROM di gioco oltre i 64 KB attuali (es. 128 KB, 256 KB, 512 KB, 1 MB, 2 MB o 4 MB), "
            "sfruttando appieno le specifiche standard del mapper hardware <b>ASCII-16</b>.",
            callout_style
        )]
    ]
    t_box = Table(box_intro, colWidths=[170 * mm])
    t_box.setStyle(TableStyle([
        ('BACKGROUND', (0,0), (-1,-1), colors.HexColor('#E0F2FE')),
        ('BOX', (0,0), (-1,-1), 1, colors.HexColor('#38BDF8')),
        ('TOPPADDING', (0,0), (-1,-1), 6),
        ('BOTTOMPADDING', (0,0), (-1,-1), 6),
        ('LEFTPADDING', (0,0), (-1,-1), 10),
        ('RIGHTPADDING', (0,0), (-1,-1), 10),
    ]))
    story.append(t_box)
    story.append(Spacer(1, 12))

    # ==================== CAPITOLO 1 ====================
    story.append(Paragraph("1. Principi del Mapper ASCII-16 e Spazio di Indirizzamento", h1_style))
    story.append(Paragraph(
        "Il mapper ASCII-16 divide lo spazio d'indirizzamento della cartuccia MSX in due finestre indipendenti da <b>16 KB</b> "
        "situate nello spazio di memoria dello Z80:",
        body_style
    ))
    story.append(Paragraph("• <b>Pagina 1 ($4000..$7FFF):</b> Commutata scrivendo l'indice del banco nel registro hardware <b>$6000</b> (in realtà qualsiasi indirizzo da $6000 a $67FF).", bullet_style))
    story.append(Paragraph("• <b>Pagina 2 ($8000..$BFFF):</b> Commutata scrivendo l'indice del banco nel registro hardware <b>$7000</b> (in realtà qualsiasi indirizzo da $7000 a $77FF).", bullet_style))
    story.append(Paragraph(
        "Poiché l'istruzione dello Z80 <code>ld ($6000), a</code> o <code>ld ($7000), a</code> scrive un registro a <b>8 bit</b>, "
        "il mapper può indirizzare fino a <b>256 banchi distinti</b> da 16 KB (indici da 0 a 255):",
        body_style
    ))
    story.append(Paragraph("<b>256 banchi × 16 KB = 4.096 KB = 4 Megabyte</b>", ParagraphStyle('CenterBold', parent=body_style, alignment=1, textColor=c_accent)))

    # Tabella Dimensioni
    size_table_data = [
        [Paragraph("Dimensione ROM", table_header_style), 
         Paragraph("Numero Banchi", table_header_style), 
         Paragraph("Indici Banchi", table_header_style), 
         Paragraph("Bit Registro", table_header_style),
         Paragraph("Tipico Utilizzo nel Progetto", table_header_style)],
        
        [Paragraph("<b>64 KB</b> (Attuale)", table_cell_style), 
         Paragraph("4 banchi", table_cell_center), 
         Paragraph("0 .. 3", table_cell_code), 
         Paragraph("2 bit (D0-D1)", table_cell_center),
         Paragraph("Gioco completo + 59 stanze + sprite separati", table_cell_style)],
        
        [Paragraph("<b>128 KB</b>", table_cell_style), 
         Paragraph("8 banchi", table_cell_center), 
         Paragraph("0 .. 7", table_cell_code), 
         Paragraph("3 bit (D0-D2)", table_cell_center),
         Paragraph("+ 60 stanze extra (mondo 2), musiche PSG e cutscene", table_cell_style)],
        
        [Paragraph("<b>256 KB</b>", table_cell_style), 
         Paragraph("16 banchi", table_cell_center), 
         Paragraph("0 .. 15", table_cell_code), 
         Paragraph("4 bit (D0-D3)", table_cell_center),
         Paragraph("Multi-episodio, grafica espansa, font e localizzazioni", table_cell_style)],
        
        [Paragraph("<b>512 KB</b>", table_cell_style), 
         Paragraph("32 banchi", table_cell_center), 
         Paragraph("0 .. 31", table_cell_code), 
         Paragraph("5 bit (D0-D4)", table_cell_center),
         Paragraph("Mondi giganti, bitmap Screen 2 full-art, campioni vocali", table_cell_style)],
        
        [Paragraph("<b>1 MB</b>", table_cell_style), 
         Paragraph("64 banchi", table_cell_center), 
         Paragraph("0 .. 63", table_cell_code), 
         Paragraph("6 bit (D0-D5)", table_cell_center),
         Paragraph("Collezioni di mod, editor di livelli su cartuccia", table_cell_style)],
        
        [Paragraph("<b>2 MB</b>", table_cell_style), 
         Paragraph("128 banchi", table_cell_center), 
         Paragraph("0 .. 127", table_cell_code), 
         Paragraph("7 bit (D0-D6)", table_cell_center),
         Paragraph("Animazioni FMV software, tracce audio PCM estese", table_cell_style)],
        
        [Paragraph("<b>4 MB</b> (Massimo)", table_cell_style), 
         Paragraph("256 banchi", table_cell_center), 
         Paragraph("0 .. 255", table_cell_code), 
         Paragraph("8 bit (D0-D7)", table_cell_center),
         Paragraph("Capacità massima teorica consentita dal mapper", table_cell_style)],
    ]
    t_sizes = Table(size_table_data, colWidths=[28 * mm, 24 * mm, 22 * mm, 26 * mm, 70 * mm])
    t_sizes.setStyle(TableStyle([
        ('BACKGROUND', (0,0), (-1,0), c_primary),
        ('ALIGN', (0,0), (-1,-1), 'LEFT'),
        ('VALIGN', (0,0), (-1,-1), 'MIDDLE'),
        ('BOX', (0,0), (-1,-1), 1, colors.HexColor('#94A3B8')),
        ('INNERGRID', (0,0), (-1,-1), 0.5, colors.HexColor('#E2E8F0')),
        ('ROWBACKGROUNDS', (0,1), (-1,-1), [colors.white, colors.HexColor('#F8FAFC')]),
        ('TOPPADDING', (0,0), (-1,-1), 4),
        ('BOTTOMPADDING', (0,0), (-1,-1), 4),
    ]))
    story.append(t_sizes)
    story.append(Spacer(1, 14))

    # ==================== CAPITOLO 2 ====================
    story.append(Paragraph("2. Architettura di Memoria Consigliata (Asimmetrica)", h1_style))
    story.append(Paragraph(
        "Per garantire la massima stabilità ed evitare crash dovuti a interrupt imprevisti o chiamate al BIOS, "
        "si raccomanda la seguente ripartizione dei banchi:",
        body_style
    ))
    
    arch_data = [
        [Paragraph("Finestra Z80", table_header_style), 
         Paragraph("Banco Mappato", table_header_style), 
         Paragraph("Ruolo e Contenuto", table_header_style)],
        
        [Paragraph("<b>Pagina 1</b><br/><code>$4000..$7FFF</code>", table_cell_center),
         Paragraph("<b>Banco 0 (FISSO)</b>", table_cell_style),
         Paragraph("• Header ROM standard MSX (<code>'AB'</code>, INIT, EXEC).<br/>"
                   "• Motore di gioco principale, fisica, loop a 25 fps, collisioni.<br/>"
                   "• Trampolini del BIOS e ISR degli interrupt VBlank (HTIMI).<br/>"
                   "• Driver audio PSG e driver del mapper.<br/>"
                   "<i>Mantenendo Pagina 1 fissa sul Banco 0, il codice di sistema è sempre eseguibile in sicurezza.</i>", table_cell_style)],
        
        [Paragraph("<b>Pagina 2</b><br/><code>$8000..$BFFF</code>", table_cell_center),
         Paragraph("<b>Banchi 1 .. 255<br/>(COMMUTABILI)</b>", table_cell_style),
         Paragraph("• <b>Banco 1:</b> Stanze 00–29 (Episodio 1).<br/>"
                   "• <b>Banco 2:</b> Stanze 30–58 (Episodio 1).<br/>"
                   "• <b>Banco 3:</b> Grafica Willy e Guardiani (<code>datasprite.asm</code>, attivo a 25 fps).<br/>"
                   "• <b>Banchi 4..7:</b> Nuovi mondi/stanze (Episodio 2, 60 nuove stanze).<br/>"
                   "• <b>Banchi 8..15:</b> Cutscene full-screen, colonne sonore, localizzazioni.<br/>"
                   "• <b>Banchi 16..255:</b> Espansioni future modulari.", table_cell_style)],
        
        [Paragraph("<b>Pagina 3</b><br/><code>$C000..$FFFF</code>", table_cell_center),
         Paragraph("<b>RAM MSX (16 KB)</b>", table_cell_style),
         Paragraph("• Stack dello Z80 (inizializzato a <code>$F380</code> o <code>$E000</code>).<br/>"
                   "• Variabili di gioco, stato Willy, orologio HUD, liste nemici attivi.<br/>"
                   "• <b>Cache di Stanza in RAM:</b> 54 byte tile + 8 byte item + 4 byte uscite + 32 byte nome stanza.<br/>"
                   "<i>La cache RAM consente a Pagina 2 di rimanere sul Banco 3 a 25 fps senza cambio banco!</i>", table_cell_style)]
    ]
    t_arch = Table(arch_data, colWidths=[35 * mm, 38 * mm, 97 * mm])
    t_arch.setStyle(TableStyle([
        ('BACKGROUND', (0,0), (-1,0), c_accent),
        ('ALIGN', (0,0), (-1,-1), 'LEFT'),
        ('VALIGN', (0,0), (-1,-1), 'TOP'),
        ('BOX', (0,0), (-1,-1), 1, colors.HexColor('#94A3B8')),
        ('INNERGRID', (0,0), (-1,-1), 0.5, colors.HexColor('#E2E8F0')),
        ('ROWBACKGROUNDS', (0,1), (-1,-1), [colors.white, colors.HexColor('#F8FAFC')]),
        ('TOPPADDING', (0,0), (-1,-1), 5),
        ('BOTTOMPADDING', (0,0), (-1,-1), 5),
    ]))
    story.append(t_arch)
    
    story.append(PageBreak())

    # ==================== CAPITOLO 3 ====================
    story.append(Paragraph("3. Configurazione di SjASMPlus per Grandi ROM (128K - 4MB)", h1_style))
    story.append(Paragraph(
        "L'assembler <b>SjASMPlus</b> supporta la generazione di MegaROM di qualsiasi dimensione. "
        "Per compilare una ROM ASCII-16 corretta, ogni banco deve occupare <b>esattamente 16.384 byte (16 KB)</b> nel file binario, "
        "disposti in sequenza lineare dal Banco 0 al Banco N-1:",
        body_style
    ))

    # Tabella Offset File ROM
    offset_data = [
        [Paragraph("Banco", table_header_style), 
         Paragraph("Offset nel File .ROM", table_header_style), 
         Paragraph("Indirizzo Z80 Esecuzione", table_header_style), 
         Paragraph("Contenuto Tipico", table_header_style)],
        
        [Paragraph("Banco 0", table_cell_code), Paragraph("$000000 - $003FFF", table_cell_center), Paragraph("$4000 - $7FFF (Pagina 1)", table_cell_center), Paragraph("Engine, ISR, BIOS Trampolines, Driver", table_cell_style)],
        [Paragraph("Banco 1", table_cell_code), Paragraph("$004000 - $007FFF", table_cell_center), Paragraph("$8000 - $BFFF (Pagina 2)", table_cell_center), Paragraph("Stanze 00 - 29 (30 stanze)", table_cell_style)],
        [Paragraph("Banco 2", table_cell_code), Paragraph("$008000 - $00BFFF", table_cell_center), Paragraph("$8000 - $BFFF (Pagina 2)", table_cell_center), Paragraph("Stanze 30 - 58 (29 stanze)", table_cell_style)],
        [Paragraph("Banco 3", table_cell_code), Paragraph("$00C000 - $00FFFF", table_cell_center), Paragraph("$8000 - $BFFF (Pagina 2)", table_cell_center), Paragraph("Grafica Sprite Willy e Guardiani", table_cell_style)],
        [Paragraph("Banco 4", table_cell_code), Paragraph("$010000 - $013FFF", table_cell_center), Paragraph("$8000 - $BFFF (Pagina 2)", table_cell_center), Paragraph("Nuove Stanze 59 - 88 (Episodio 2)", table_cell_style)],
        [Paragraph("Banco 5", table_cell_code), Paragraph("$014000 - $017FFF", table_cell_center), Paragraph("$8000 - $BFFF (Pagina 2)", table_cell_center), Paragraph("Nuove Stanze 89 - 118 (Episodio 2)", table_cell_style)],
        [Paragraph("Banco 6", table_cell_code), Paragraph("$018000 - $01BFFF", table_cell_center), Paragraph("$8000 - $BFFF (Pagina 2)", table_cell_center), Paragraph("Musiche PSG / SCC estese", table_cell_style)],
        [Paragraph("Banco 7", table_cell_code), Paragraph("$01C000 - $01FFFF", table_cell_center), Paragraph("$8000 - $BFFF (Pagina 2)", table_cell_center), Paragraph("Cutscene / Schermate Screen 2 Full", table_cell_style)],
        [Paragraph("...", table_cell_center), Paragraph("...", table_cell_center), Paragraph("$8000 - $BFFF (Pagina 2)", table_cell_center), Paragraph("Fino al Banco 255 ($03FC000 - $03FFFFF)", table_cell_style)],
    ]
    t_off = Table(offset_data, colWidths=[22 * mm, 38 * mm, 45 * mm, 65 * mm])
    t_off.setStyle(TableStyle([
        ('BACKGROUND', (0,0), (-1,0), c_primary),
        ('ALIGN', (0,0), (-1,-1), 'LEFT'),
        ('VALIGN', (0,0), (-1,-1), 'MIDDLE'),
        ('BOX', (0,0), (-1,-1), 1, colors.HexColor('#94A3B8')),
        ('INNERGRID', (0,0), (-1,-1), 0.5, colors.HexColor('#E2E8F0')),
        ('ROWBACKGROUNDS', (0,1), (-1,-1), [colors.white, colors.HexColor('#F8FAFC')]),
        ('TOPPADDING', (0,0), (-1,-1), 3.5),
        ('BOTTOMPADDING', (0,0), (-1,-1), 3.5),
    ]))
    story.append(t_off)
    story.append(Spacer(1, 10))

    story.append(Paragraph("Struttura consigliata per <code>src/main.asm</code> con la direttiva <code>DISP</code>:", h2_style))
    story.append(Paragraph(
        "Poiché i banchi secondari (1..255) vengono tutti eseguiti all'indirizzo virtuale <b>$8000</b> in Pagina 2, "
        "in SjASMPlus si utilizza il blocco <code>DISP $8000 ... ENT</code> per calcolare correttamente etichette e salti:",
        body_style
    ))

    code_asm_main = """    OUTPUT "out/jsw_msx.rom"

; ===========================================================================
; BANCO 0 ($4000..$7FFF) - Engine Fisso in Pagina 1
; ===========================================================================
    ORG  $4000
RomStart:
    db   "AB"               ; Header MSX Cartridge
    dw   ProgramStart       ; Entry point
    dw   0, 0, 0, 0, 0, 0
    ; ... Codice Engine, ISR, BIOS trampolines, mapper driver ...
    ALIGN $4000, $FF        ; Riempie esattamente fino a 16.384 byte

; ===========================================================================
; BANCO 1 ($8000..$BFFF) - Stanze 00..29
; ===========================================================================
    DISP $8000
Bank1Start:
    include "rooms_bank1.asm"
Bank1End:
    ENT
    ALIGN $4000, $FF        ; Riempie esattamente il secondo blocco da 16 KB

; ===========================================================================
; BANCO 2 ($8000..$BFFF) - Stanze 30..58
; ===========================================================================
    DISP $8000
Bank2Start:
    include "rooms_bank2.asm"
Bank2End:
    ENT
    ALIGN $4000, $FF        ; Riempie esattamente il terzo blocco da 16 KB

; ===========================================================================
; BANCO 3 ($8000..$BFFF) - Grafica Willy e Guardiani
; ===========================================================================
    DISP $8000
Bank3Start:
    include "../data/datasprite.asm"
Bank3End:
    ENT
    ALIGN $4000, $FF        ; 64 KB completati qui!

; ===========================================================================
; BANCO 4 ($8000..$BFFF) - NUOVO BANCO: Stanze Episodio 2
; ===========================================================================
    DISP $8000
Bank4Start:
    include "rooms_episode2_part1.asm"
Bank4End:
    ENT
    ALIGN $4000, $FF        ; 80 KB

; ===========================================================================
; BANCO 5 .. BANCO 7 - Altri banchi per completare la ROM a 128 KB
; ===========================================================================
    ; ... Ripetere il pattern per ciascun banco aggiuntivo ...
    ALIGN $20000, $FF       ; Padding finale a esattamente 131.072 byte (128 KB)"""

    t_code1 = Table([[Paragraph(code_asm_main.replace('\n', '<br/>').replace(' ', '&nbsp;'), code_style)]], colWidths=[170 * mm])
    t_code1.setStyle(TableStyle([
        ('BACKGROUND', (0,0), (-1,-1), c_code_bg),
        ('BOX', (0,0), (-1,-1), 1, c_secondary),
        ('TOPPADDING', (0,0), (-1,-1), 6),
        ('BOTTOMPADDING', (0,0), (-1,-1), 6),
        ('LEFTPADDING', (0,0), (-1,-1), 8),
        ('RIGHTPADDING', (0,0), (-1,-1), 8),
    ]))
    story.append(t_code1)
    
    story.append(PageBreak())

    # ==================== CAPITOLO 4 ====================
    story.append(Paragraph("4. Aggiornamento del Driver del Mapper (<code>inc/mapper.asm</code>)", h1_style))
    story.append(Paragraph(
        "Il driver del mapper implementato in <code>inc/mapper.asm</code> è già predisposto per indici di banco a 8 bit (0..255). "
        "Ecco il codice ottimizzato con gestione atomica delle interruzioni per supportare qualsiasi dimensione fino a 4 MB:",
        body_style
    ))

    code_mapper = """; ===========================================================================
; mapper.asm - Driver ASCII-16 per ROM da 64 KB fino a 4 Megabyte
; ===========================================================================
MAPPER_PAGE1_REG:       EQU $6000   ; Seleziona il banco per Pagina 1 ($4000..$7FFF)
MAPPER_PAGE2_REG:       EQU $7000   ; Seleziona il banco per Pagina 2 ($8000..$BFFF)

; Inizializza il mapper: Pagina 1 fissa a Banco 0, Pagina 2 a Banco 3 (Sprite)
Mapper_Init:
    xor  a
    ld   (MAPPER_PAGE1_REG), a         ; Banco 0 in Pagina 1
    ld   a, 3
    ld   (current_bank_page2), a       ; Banco 3 in Pagina 2
    ld   (MAPPER_PAGE2_REG), a
    ret

; Commuta il banco visibile in Pagina 2 ($8000..$BFFF)
; Input: A = numero del banco (0..255)
; Preserva: AF, BC, DE, HL
Mapper_SetBankPage2:
    push af
    push bc
    ld   c, a
    ld   a, (current_bank_page2)
    cp   c
    jr   z, .already_set               ; Salta se il banco richiesto è già attivo

    ld   a, c
    ld   (current_bank_page2), a       ; Salva nuovo banco in RAM
    di
    ld   (MAPPER_PAGE2_REG), a         ; Commuta Pagina 2 al nuovo banco hardware
    ei

.already_set:
    pop  bc
    pop  af
    ret

; Seleziona il banco associato alla stanza indicata
; Input: A = Room ID (0..TOTAL_ROOMS-1)
; Preserva: AF, BC, DE, HL
Mapper_SelectRoomBank:
    push af
    push hl
    push bc
    ld   c, a
    ld   b, 0
    ld   hl, RoomsBankTable
    add  hl, bc
    ld   a, (hl)                       ; A = Banco associato (1, 2, 4, 5, ecc.)
    call Mapper_SetBankPage2
    pop  bc
    pop  hl
    pop  af
    ret"""

    t_code2 = Table([[Paragraph(code_mapper.replace('\n', '<br/>').replace(' ', '&nbsp;'), code_style)]], colWidths=[170 * mm])
    t_code2.setStyle(TableStyle([
        ('BACKGROUND', (0,0), (-1,-1), c_code_bg),
        ('BOX', (0,0), (-1,-1), 1, c_secondary),
        ('TOPPADDING', (0,0), (-1,-1), 6),
        ('BOTTOMPADDING', (0,0), (-1,-1), 6),
        ('LEFTPADDING', (0,0), (-1,-1), 8),
        ('RIGHTPADDING', (0,0), (-1,-1), 8),
    ]))
    story.append(t_code2)
    story.append(Spacer(1, 10))

    story.append(Paragraph("Estensione della tabella <code>RoomsBankTable</code> per più di 60 stanze:", h2_style))
    story.append(Paragraph(
        "Se aggiungi nuove stanze in nuovi banchi, basta espandere <code>RoomsBankTable</code> in <code>inc/resources.asm</code>. "
        "Ogni byte indica il banco ROM assegnato a ciascuna stanza:",
        body_style
    ))

    code_tbl = """RoomsBankTable:
    ; Stanze 00..29 -> Banco 1
    db 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    ; Stanze 30..58 -> Banco 2
    db 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
    ; Stanze 59..88 (Episodio 2, Mondo A) -> Banco 4
    db 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4
    ; Stanze 89..118 (Episodio 2, Mondo B) -> Banco 5
    db 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5"""

    t_code3 = Table([[Paragraph(code_tbl.replace('\n', '<br/>').replace(' ', '&nbsp;'), code_style)]], colWidths=[170 * mm])
    t_code3.setStyle(TableStyle([
        ('BACKGROUND', (0,0), (-1,-1), c_code_bg),
        ('BOX', (0,0), (-1,-1), 1, c_secondary),
        ('TOPPADDING', (0,0), (-1,-1), 5),
        ('BOTTOMPADDING', (0,0), (-1,-1), 5),
        ('LEFTPADDING', (0,0), (-1,-1), 8),
        ('RIGHTPADDING', (0,0), (-1,-1), 8),
    ]))
    story.append(t_code3)
    story.append(Spacer(1, 14))

    # ==================== CAPITOLO 5 ====================
    story.append(Paragraph("5. Compatibilità Emulatori e Hardware Reale", h1_style))
    story.append(Paragraph(
        "Il formato ASCII-16 è uno dei mapper più diffusi e universalmente supportati dell'ecosistema MSX:",
        body_style
    ))

    # Emulatori
    story.append(Paragraph("Configurazione in openMSX:", h2_style))
    story.append(Paragraph(
        "In <b>openMSX</b>, il flag <code>-romtype ASCII16</code> riconosce ed emula cartucce ASCII-16 di qualsiasi dimensione "
        "(64K, 128K, 256K, 512K, 1MB, 2MB, 4MB) senza richiedere file di configurazione XML speciali. "
        "Nel file <code>.vscode/tasks.json</code> del progetto:",
        body_style
    ))
    
    code_task = """{
  "label": "start openMSX",
  "type": "shell",
  "command": "\\"C:\\\\Program Files\\\\openMSX\\\\openmsx.exe\\"",
  "args": [
    "-machine", "Sony_HB-75P",
    "-cart", "${workspaceFolder}/out/jsw_msx.rom",
    "-romtype", "ASCII16"
  ]
}"""
    t_code_task = Table([[Paragraph(code_task.replace('\n', '<br/>').replace(' ', '&nbsp;'), code_style)]], colWidths=[170 * mm])
    t_code_task.setStyle(TableStyle([
        ('BACKGROUND', (0,0), (-1,-1), c_code_bg),
        ('BOX', (0,0), (-1,-1), 1, c_secondary),
        ('TOPPADDING', (0,0), (-1,-1), 5),
        ('BOTTOMPADDING', (0,0), (-1,-1), 5),
        ('LEFTPADDING', (0,0), (-1,-1), 8),
        ('RIGHTPADDING', (0,0), (-1,-1), 8),
    ]))
    story.append(t_code_task)
    story.append(Spacer(1, 8))

    story.append(Paragraph("Configurazione in Emulicious:", h2_style))
    story.append(Paragraph(
        "<b>Emulicious</b> riconosce automaticamente il mapper ASCII-16 esaminando le scritture ai registri $6000 e $7000. "
        "La ROM espansa può essere aperta direttamente con <code>Emulicious.exe out/jsw_msx.rom</code>.",
        body_style
    ))
    story.append(Spacer(1, 8))

    story.append(Paragraph("Supporto su Hardware MSX Reale:", h2_style))
    story.append(Paragraph("• <b>Cartucce Flash Multi-funzione:</b> MegaFlashROM SCC+, Carnivore2, Rookie Drive, GR8NET supportano nativamente file ASCII-16 fino a 4 MB senza alcuna conversione.", bullet_style))
    story.append(Paragraph("• <b>Cartucce Autoprodotte (PCB DIY):</b> È possibile costruire cartucce dedicate usando una Flash memory standard da 512 KB o 4 MB (es. AMD AM29F040 o SST39SF040) abbinata a un chip latch (es. 74HC670 o GAL/CPLD) configurato come mapper ASCII-16.", bullet_style))
    story.append(Spacer(1, 10))

    # ==================== CAPITOLO 6 ====================
    story.append(Paragraph("6. Regole d'Oro e Best Practice per MegaROM ASCII-16", h1_style))
    
    rules = [
        ("1. Mai dedurre il banco dall'indirizzo", 
         "In un'architettura multi-banco, più elementi (stanze, grafiche, tabelle) condividono lo stesso identico indirizzo a 16 bit (es. $8D68). Memorizza e consulta sempre identificatori logici diretti (es. current_room in RAM) e non scansionare tabelle di puntatori."),
        
        ("2. Uso strategico della Cache RAM", 
         "Copia all'ingresso della stanza i dati consultati ad alta frequenza durante il frame di gioco (tile pattern, grafiche item, uscite, nome stanza). Questo libera la finestra di Pagina 2 per rimanere fissa sul banco degli sprite o del codice critico a 25 fps senza costosi bank-switch."),
        
        ("3. Stack Z80 sempre in RAM", 
         "Assicurati che lo Stack Pointer (SP) punti sempre all'area di RAM ($C000..$FFFF su MSX1 a 16K, o $E000 su macchine con 64K). Un bank switch non deve mai avvenire nell'area di memoria in cui risiede lo stack!"),
        
        ("4. Protezione con DI / EI nei registri mapper", 
         "Durante la scrittura sui registri hardware $6000 o $7000, disabilita temporaneamente gli interrupt (DI) per evitare che un interrupt VBlank si inserisca prima che il cambio banco e la variabile di stato siano perfettamente sincronizzati."),
        
        ("5. Riempimento esatto con ALIGN", 
         "Gli emulatori e le flash cartridge identificano la dimensione dal numero esatto di byte del file. Usa sempre ALIGN $4000 per ogni singolo banco e ALIGN alla dimensione finale desiderata (131.072 per 128K, 262.144 per 256K, 524.288 per 512K, ecc.).")
    ]

    for title, desc in rules:
        story.append(Paragraph(f"<b>{title}</b>", h2_style))
        story.append(Paragraph(desc, body_style))
        story.append(Spacer(1, 3))

    doc.build(story, canvasmaker=NumberedCanvas)
    print(f"PDF successfully generated at: {filename}")


if __name__ == '__main__':
    out_dir = r"C:\Users\87003101\Documents\Progetti\asm\MSX-JETSETWILLY\documentation"
    os.makedirs(out_dir, exist_ok=True)
    out_pdf1 = os.path.join(out_dir, "Guida_Creazione_ROM_ASCII16_Oltre_64K.pdf")
    out_pdf2 = r"C:\Users\87003101\Documents\Progetti\asm\MSX-JETSETWILLY\Guida_Creazione_ROM_ASCII16_Oltre_64K.pdf"
    
    build_pdf(out_pdf1)
    # copy to root as well
    import shutil
    shutil.copyfile(out_pdf1, out_pdf2)
    print(f"Copied to root: {out_pdf2}")
