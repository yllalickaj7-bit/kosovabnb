"""Dy raporte Word në Times New Roman 12: Java 6 (progres) dhe Raport jo final. Faqja e parë: studenti majtas, mentori djathtas."""
import os
from docx import Document
from docx.shared import Pt, Cm
from docx.enum.text import WD_ALIGN_PARAGRAPH, WD_BREAK
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.oxml.ns import qn
from docx.oxml import OxmlElement

D = "/home/claude/kosovabnb/docs"
FONT = "Times New Roman"

def setfont(run, size=12, bold=None, italic=None):
    run.font.name = FONT; run.font.size = Pt(size)
    run._element.rPr.rFonts.set(qn("w:eastAsia"), FONT); run._element.rPr.rFonts.set(qn("w:cs"), FONT)
    if bold is not None: run.bold = bold
    if italic is not None: run.italic = italic

class R:
    def __init__(self, title_line, subtitle):
        d = self.doc = Document()
        s = d.sections[0]; s.page_width, s.page_height = Cm(21), Cm(29.7)
        s.left_margin = s.right_margin = Cm(2.5); s.top_margin = s.bottom_margin = Cm(2.5)
        for name in ("Normal", "List Bullet", "List Number"):
            st = d.styles[name]; st.font.name = FONT; st.font.size = Pt(12)
            st.element.rPr.rFonts.set(qn("w:eastAsia"), FONT); st.element.rPr.rFonts.set(qn("w:cs"), FONT)
            st.paragraph_format.line_spacing = 1.15; st.paragraph_format.space_after = Pt(6)
        s.different_first_page_header_footer = True
        # numri i faqes
        fp = s.footer.paragraphs[0]; fp.alignment = WD_ALIGN_PARAGRAPH.CENTER
        r = fp.add_run(); setfont(r, 12)
        for t, txt in (("begin", None), (None, "PAGE"), ("end", None)):
            if t: e = OxmlElement("w:fldChar"); e.set(qn("w:fldCharType"), t)
            else: e = OxmlElement("w:instrText"); e.set(qn("xml:space"), "preserve"); e.text = txt
            r._r.append(e)
        # faqja e parë
        self.c("UNIVERSITETI", 14, True, 0, 30); self.c("FAKULTETI I SHKENCAVE KOMPJUTERIKE", 12, True, 0, 4)
        self.c("Inxhinieri Softuerike", 12, False, 0, 70)
        self.c(title_line, 20, True, 0, 14); self.c(subtitle, 14, False, 0, 14)
        self.c("KosovaBNB – Sistem Inteligjent për Menaxhimin e Hotelit", 14, True, 0, 60)
        self.c("", 12, False, 0, 150)
        t = d.add_table(rows=1, cols=2); t.alignment = WD_TABLE_ALIGNMENT.CENTER; t.autofit = False
        for cell, lines, al in ((t.rows[0].cells[0], ["Studenti:", "Yll Alickaj"], WD_ALIGN_PARAGRAPH.LEFT),
                                (t.rows[0].cells[1], ["Mentori:", "Assoc. Prof. Dr. Engin Melekoğlu"], WD_ALIGN_PARAGRAPH.RIGHT)):
            cell.width = Cm(8)
            for i, ln in enumerate(lines):
                p = cell.paragraphs[0] if i == 0 else cell.add_paragraph()
                p.alignment = al; p.paragraph_format.space_after = Pt(0)
                setfont(p.add_run(ln), 12, bold=(i == 1))
        self.c("", 12, False, 0, 110)
        self.c("Prishtinë, Dhjetor 2026", 12, True, 0, 0)
        d.add_paragraph().add_run().add_break(WD_BREAK.PAGE)

    def c(self, t, size, bold, after, before):
        p = self.doc.add_paragraph(); p.alignment = WD_ALIGN_PARAGRAPH.CENTER
        p.paragraph_format.space_before = Pt(before); p.paragraph_format.space_after = Pt(after)
        setfont(p.add_run(t), size, bold)

    def H(self, t):
        p = self.doc.add_paragraph(); p.paragraph_format.space_before = Pt(12); p.paragraph_format.space_after = Pt(6); p.paragraph_format.keep_with_next = True
        setfont(p.add_run(t), 12, True)

    def P(self, t):
        p = self.doc.add_paragraph(); p.alignment = WD_ALIGN_PARAGRAPH.JUSTIFY; setfont(p.add_run(t), 12)

    def UL(self, items):
        for i in items:
            p = self.doc.add_paragraph(style="List Bullet"); p.alignment = WD_ALIGN_PARAGRAPH.JUSTIFY; setfont(p.add_run(i), 12)

    def IMG(self, path, w, cap):
        p = self.doc.add_paragraph(); p.alignment = WD_ALIGN_PARAGRAPH.CENTER; p.paragraph_format.keep_with_next = True
        p.add_run().add_picture(path, width=Cm(w))
        q = self.doc.add_paragraph(); q.alignment = WD_ALIGN_PARAGRAPH.CENTER; setfont(q.add_run(cap), 12, italic=True)

    def T(self, head, rows, widths):
        t = self.doc.add_table(rows=1, cols=len(head)); t.style = "Table Grid"; t.alignment = WD_TABLE_ALIGNMENT.CENTER
        for i, h in enumerate(head):
            c = t.rows[0].cells[i]; c.width = Cm(widths[i]); c.paragraphs[0].paragraph_format.space_after = Pt(0)
            setfont(c.paragraphs[0].add_run(h), 12, True)
        for row in rows:
            cells = t.add_row().cells
            for i, v in enumerate(row):
                cells[i].width = Cm(widths[i]); cells[i].paragraphs[0].paragraph_format.space_after = Pt(0)
                setfont(cells[i].paragraphs[0].add_run(v), 12)
        self.doc.add_paragraph().paragraph_format.space_after = Pt(2)

    def save(self, p): self.doc.save(p)

# ======================= RAPORTI I JAVËS 6 =======================
r = R("RAPORTI I JAVËS 6", "Chatbot-i AI, rekomandimi i çmimit dhe siguria")
r.H("1. Hyrje")
r.P("Në këtë raport shkruaj çfarë kam punuar gjatë Javës 6 dhe sa kam arritur deri tani. Sipas planit, kjo javë ishte për pjesën me AI: chatbot-in, rekomandimin e çmimit dhe sigurinë e sistemit. Raporti nuk është përfundimtar, sepse një pjesë e punës ende ka nevojë për prova në mjedisin e publikuar.")
r.H("2. Çfarë ishte planifikuar")
r.UL(["Chatbot AI që përgjigjet në shqip dhe anglisht dhe kërkon prona të lira.", "Rekomandim çmimi për host-in me shpjegim.", "Forcimi i sigurisë, sidomos paneli i vjetër i adminit.", "Lidhja e këtyre pjesëve me ndërfaqen."])
r.H("3. Çfarë është bërë")
r.P("Chatbot-i është një funksion në server që flet me një model gjuhësor. Modelit i jap tri mjete: kërko prona, kontrollo disponueshmërinë dhe krijo rezervim. Çmimin dhe disponueshmërinë nuk i shpik modeli; i merr nga funksionet që pyesin bazën e të dhënave. Rezervimi krijohet vetëm kur mysafiri e konfirmon qartë. Për kontroll, kufizova gjatësinë e mesazheve, numrin e tyre dhe numrin e raundeve të thirrjes së mjeteve.")
r.IMG(f"{D}/diagrams/seq_chat.png", 14.5, "Figura 1. Rrjedha e chatbot-it")
r.P("Rekomandimi i çmimit është hibrid. Së pari llogariten faktorët me rregulla: sezoni, fundjava, festat, zënia e dritares ±7 ditë dhe sa ditë mbeten deri në qëndrim. Çmimi kufizohet midis minimumit dhe maksimumit që e vendos hosti. Modeli gjuhësor shton vetëm një fjali shpjegimi, ndërsa numrin nuk e ndryshon. Hosti e pranon ose e refuzon sugjerimin dhe vendimi ruhet.")
r.IMG(f"{D}/diagrams/seq_price.png", 14.5, "Figura 2. Rekomandimi i çmimit dhe vendimi i host-it")
r.P("Në anën e sigurisë, paneli i vjetër i adminit përdorte fjalëkalim të shkruar në kod dhe nuk e verifikonte token-in. E hoqa dhe e zëvendësova me hyrje me llogari dhe rol admin që kontrollohet në bazë. Fjalëkalimi i vjetër ishte në një repo publike, prandaj e konsideroj të kompromentuar. Çelësat e AI nuk janë në kodin e ndërfaqes, vetëm në ambientin e serverit.")
r.H("4. Problemet e hasura")
r.T(["Problemi", "Zgjidhja"], [
    ["Chatbot-i kërkonte kredite OpenAI", "Kalova te Groq, që ka nivel falas"],
    ["Modelet llama të Groq u mbyllën (model_not_found)", "Kalova te openai/gpt-oss-120b me rezervë gpt-oss-20b"],
    ["Funksionet në Supabase nuk ishin dislokuar", "I kalova si funksione në Vercel dhe shtova diagnostikim"],
    ["Funksioni në Vercel dështonte nga importet ESM", "Importet me shtesën .js dhe kapje gabimesh"],
], [7.5, 8.5])
r.P("Kur AI nuk është e disponueshme, ndërfaqja nuk tregon gabim të zbrazët: kalon në një asistent bazë që kërkon pronat me rregulla të thjeshta dhe tregon arsyen teknike të dështimit.")
r.H("5. Gjendja aktuale")
r.T(["Pjesa", "Gjendja"], [
    ["Chatbot (kodi dhe funksioni)", "I gatshëm dhe i dislokuar në Vercel"],
    ["Chatbot me model real", "Çelësi është vendosur; konfirmimi i plotë në faqen e publikuar mbetet për t'u bërë"],
    ["Rekomandimi i çmimit", "I gatshëm; formulat i kam provuar me teste"],
    ["Paneli i adminit i sigurt", "I gatshëm, me rol në bazë"],
    ["Testet", "15 grupe kontrollesh SQL dhe testet njësie kalojnë në mjedisin tim"],
], [6.5, 9.5])
r.H("6. Hapat e radhës")
r.UL(["Të provoj chatbot-in me disa skenarë në faqen e publikuar dhe të shënoj rezultatet.", "Të ndërroj çelësin e Groq, sepse u shfaq në një bisedë.", "Të plotësoj provat me përdorues realë për Javën 7."])
r.H("7. Përdorimi i mjeteve AI")
r.P("Gjatë punës përdora një asistent AI për të shkruar një pjesë të kodit dhe të dokumenteve. Kërkesat, vendimet për teknologjinë dhe kontrollin e rezultateve i kam bërë vetë. Këtë e deklaroj hapur.")
r.save(f"{D}/Java6_Raporti_KosovaBNB_TNR.docx")

# ======================= RAPORT JO FINAL =======================
r = R("RAPORT JO FINAL", "Gjendja e projektit deri në Dhjetor 2026")
r.H("1. Hyrja")
r.P("Pronarët e vegjël të hoteleve, vilave dhe apartamenteve në Kosovë i menaxhojnë ende rezervimet me telefon dhe WhatsApp. Kjo sjell rezervime të dyfishta, përgjigje të vonuara dhe çmime të vendosura me hamendje. Projekti im e zgjeron KosovaBNB, një ndërfaqe që e kisha ndërtuar më parë, në një sistem për menaxhimin e hotelit me rezervim pa mbivendosje, pagesë të simuluar, chatbot AI dhe rekomandim çmimi.")
r.P("Ky është raport jo final: përshkruan çfarë është bërë deri tani dhe çfarë mbetet për raportin përfundimtar.")
r.H("2. Qëllimi dhe kërkesat")
r.UL(["Regjistrim, hyrje dhe role: mysafir, host dhe administrator.", "Menaxhim i pronave dhe dhomave nga host-i.", "Kërkim dhe kontroll i disponueshmërisë sipas datave dhe mysafirëve.", "Rezervim me çmim të llogaritur në server dhe pa mbivendosje.", "Pagesë e simuluar.", "Chatbot AI dhe rekomandim çmimi me shpjegim.", "Panel për host-in."])
r.P("Kërkesat jo-funksionale që i vura vetes: rregulla qasjeje në çdo tabelë, asnjë numër i vërtetë karte, çelësat e AI vetëm në server dhe ndërfaqe që punon edhe në telefon.")
r.H("3. Arkitektura")
r.IMG(f"{D}/diagrams/arch.png", 14.5, "Figura 1. Arkitektura e përgjithshme")
r.P("Klienti është aplikacion React me Vite, TypeScript dhe Tailwind. Të dhënat dhe kyçja janë në Supabase (PostgreSQL me rregulla qasjeje). Logjikën që nuk duhet t'i besohet klientit, si disponueshmëria, çmimi, rezervimi dhe pagesa e simuluar, e kam vendosur në funksione SQL. Chatbot-i, planifikuesi dhe shpjegimet e çmimit janë funksione në server që thërrasin modelin gjuhësor. Aplikacioni publikohet në Vercel nga GitHub.")
r.H("4. Baza e të dhënave")
r.IMG(f"{D}/diagrams/er.png", 14.5, "Figura 2. Diagrami ER")
r.P("Rezervimet e dyfishta i parandalova me një kufizim në bazë (EXCLUDE me gist mbi dhomën dhe periudhën), jo me kod në ndërfaqe. Çmimin e llogarit funksioni `nightly_price` me rregulla sezonale dhe e kufizon midis minimumit dhe maksimumit. Pagesa e simuluar ruan vetëm katër shifrat e fundit të kartës.")
r.H("5. Çfarë është realizuar")
r.T(["Java", "Pjesa", "Gjendja"], [
    ["1–3", "Propozimi, UML, ER, wireframe, plani me Git", "Përfunduar"],
    ["4", "Baza, rolet, rezervimi, disponueshmëria", "Përfunduar"],
    ["5", "Rezervim i plotë me pagesë të simuluar", "Përfunduar"],
    ["6", "Chatbot, rekomandim çmimi, siguria", "Kodi gati; provat në faqen e publikuar mbeten"],
    ["Shtesë", "Planifikues udhëtimi, simulator, Revenue Manager", "Gati si eksperimente"],
    ["Shtesë", "Dizajn i ri, 69 vendbanime shtesë (skedar SQL)", "Dizajni gati; SQL pret ekzekutim në Supabase"],
], [2.2, 8.3, 5.5])
r.H("6. Rezultate të simulimit")
r.P("Simulatori krijon mysafirë sintetikë që rezervojnë një hotel 10-dhomësh për një vit dhe i provon të njëjtët mysafirë me tri strategji. Rezultatet janë mesatare të 100 përsëritjeve.")
r.T(["Strategjia", "Të ardhura në vit", "Zënia"], [["Çmim fiks", "€189,988 ± 989", "65.1%"], ["Rregulla sezonale", "€195,382 ± 1,166", "59.6%"], ["Çmim dinamik", "€196,821 ± 1,135", "60.9%"]], [5.5, 6, 4.5])
r.P("Çmimi dinamik del rreth 3.6% më mirë se çmimi fiks, por vetëm rreth 0.7% më mirë se rregullat sezonale të thjeshta. Kërkesa është sintetike, kështu që këtë e shoh si demonstrim të mekanizmit dhe jo si provë për tregun real.")
r.H("7. Testimi")
r.P("Kam teste njësie për llogaritjet në shfletues dhe 15 grupe kontrollesh SQL që kalojnë në PostgreSQL lokal. Testimi gjeti defekte reale, p.sh. kontrolli i disponueshmërisë nuk shihte rezervimet e përdoruesve të tjerë për shkak të rregullave të qasjes; e rregullova duke e ekzekutuar funksionin me të drejtat e tij. Testimi me 2–3 përdorues realë dhe provat me dorë në shfletues janë ende pa u bërë dhe do të shtohen në raportin final.")
r.H("8. Vështirësitë")
r.P("Pjesa më e madhe e kohës shkoi te publikimi dhe lidhja me AI, jo te funksionet vetë: kalimi nga OpenAI te Groq, modelet që u mbyllën, funksionet që nuk ishin të dislokuara dhe ndërrimi i platformës së publikimit. Këto i dokumentova në raportin e Javës 5.5 dhe 6.")
r.H("9. Çfarë mbetet")
r.UL(["Konfirmimi i chatbot-it në faqen e publikuar dhe ndërrimi i çelësit të Groq.", "Ekzekutimi i skedarit me vendbanimet e reja në Supabase.", "Testimi me përdorues realë dhe plotësimi i rezultateve.", "Mbyllja e faqeve /simulator dhe /host/revenue edhe në server për jo-host.", "Raporti final dhe prezantimi."])
r.H("10. Kufizime")
r.UL(["Pagesa është simulim: pa 3-D Secure, pa rimbursime.", "Simulatori përdor kërkesë sintetike me supozime të miat.", "Ndërfaqja e re është kontrolluar më shumë me kod sesa me përdorim real."])
r.H("11. Përdorimi i mjeteve AI")
r.P("Përdora një asistent AI për të shkruar një pjesë të kodit dhe dokumenteve. Kërkesat, arkitekturën, vendimet dhe kontrollin e rezultateve i kam bërë vetë. Këtë e deklaroj hapur.")
r.H("12. Referencat")
r.UL(["Talluri, K. T. dhe van Ryzin, G. J. (2004). The Theory and Practice of Revenue Management. Springer.", "Law, A. M. (2015). Simulation Modeling and Analysis. McGraw-Hill.", "Dokumentimi i PostgreSQL dhe Supabase (postgresql.org/docs, supabase.com/docs).", "Dokumentimi i React, Vite, Tailwind CSS dhe Vercel."])
r.save(f"{D}/Raport_Jo_Final_KosovaBNB_TNR.docx")
print("ok")
