#!/usr/bin/env python3
"""
Generare documentatie licenta - Medieval Life OS
Popa Alin Nathan, coordonator: Prof. dr. Mihaela Crisan Vida
"""

from docx import Document
from docx.shared import Pt, Cm, Inches, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.style import WD_STYLE_TYPE
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.enum.section import WD_ORIENT
import os

doc = Document()

# ─── Page setup ───
for section in doc.sections:
    section.top_margin = Cm(2.5)
    section.bottom_margin = Cm(2.5)
    section.left_margin = Cm(3)
    section.right_margin = Cm(2)
    section.page_width = Cm(21)
    section.page_height = Cm(29.7)

# ─── Define styles ───
style = doc.styles['Normal']
font = style.font
font.name = 'Times New Roman'
font.size = Pt(12)
style.paragraph_format.line_spacing = 1.5
style.paragraph_format.space_after = Pt(0)
style.paragraph_format.space_before = Pt(0)

# Heading 1
h1 = doc.styles['Heading 1']
h1.font.name = 'Times New Roman'
h1.font.size = Pt(16)
h1.font.bold = True
h1.font.color.rgb = RGBColor(0, 0, 0)
h1.paragraph_format.space_before = Pt(24)
h1.paragraph_format.space_after = Pt(12)
h1.paragraph_format.line_spacing = 1.5

# Heading 2
h2 = doc.styles['Heading 2']
h2.font.name = 'Times New Roman'
h2.font.size = Pt(14)
h2.font.bold = True
h2.font.color.rgb = RGBColor(0, 0, 0)
h2.paragraph_format.space_before = Pt(18)
h2.paragraph_format.space_after = Pt(8)
h2.paragraph_format.line_spacing = 1.5

# Heading 3
h3 = doc.styles['Heading 3']
h3.font.name = 'Times New Roman'
h3.font.size = Pt(13)
h3.font.bold = True
h3.font.italic = True
h3.font.color.rgb = RGBColor(0, 0, 0)
h3.paragraph_format.space_before = Pt(12)
h3.paragraph_format.space_after = Pt(6)
h3.paragraph_format.line_spacing = 1.5

def add_para(text, bold=False, italic=False, align=None, size=None, indent_first=True, space_after=None):
    p = doc.add_paragraph()
    run = p.add_run(text)
    run.font.name = 'Times New Roman'
    if size:
        run.font.size = Pt(size)
    else:
        run.font.size = Pt(12)
    run.bold = bold
    run.italic = italic
    if align == 'center':
        p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    elif align == 'right':
        p.alignment = WD_ALIGN_PARAGRAPH.RIGHT
    elif align == 'justify':
        p.alignment = WD_ALIGN_PARAGRAPH.JUSTIFY
    else:
        p.alignment = WD_ALIGN_PARAGRAPH.JUSTIFY
    if indent_first:
        p.paragraph_format.first_line_indent = Cm(1.25)
    else:
        p.paragraph_format.first_line_indent = Cm(0)
    if space_after is not None:
        p.paragraph_format.space_after = Pt(space_after)
    p.paragraph_format.line_spacing = 1.5
    return p

def add_empty_lines(n=1):
    for _ in range(n):
        p = doc.add_paragraph()
        p.paragraph_format.space_before = Pt(0)
        p.paragraph_format.space_after = Pt(0)
        run = p.add_run('')
        run.font.size = Pt(12)

def add_table(headers, rows):
    table = doc.add_table(rows=1 + len(rows), cols=len(headers))
    table.style = 'Table Grid'
    table.alignment = WD_TABLE_ALIGNMENT.CENTER
    # Header
    for i, h in enumerate(headers):
        cell = table.rows[0].cells[i]
        cell.text = ''
        p = cell.paragraphs[0]
        run = p.add_run(h)
        run.bold = True
        run.font.name = 'Times New Roman'
        run.font.size = Pt(11)
        p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    # Rows
    for r_idx, row in enumerate(rows):
        for c_idx, val in enumerate(row):
            cell = table.rows[r_idx + 1].cells[c_idx]
            cell.text = ''
            p = cell.paragraphs[0]
            run = p.add_run(str(val))
            run.font.name = 'Times New Roman'
            run.font.size = Pt(11)
    add_empty_lines(1)


# ═══════════════════════════════════════════════════════════════
#                          COPERTA
# ═══════════════════════════════════════════════════════════════

add_empty_lines(2)
add_para('UNIVERSITATEA POLITEHNICA TIMIȘOARA', bold=True, size=16, align='center', indent_first=False)
add_para('FACULTATEA DE AUTOMATICĂ ȘI CALCULATOARE', bold=True, size=14, align='center', indent_first=False)
add_para('Departamentul de Calculatoare și Tehnologia Informației', size=13, align='center', indent_first=False)
add_empty_lines(5)
add_para('LUCRARE DE LICENȚĂ', bold=True, size=18, align='center', indent_first=False)
add_empty_lines(2)
add_para('Medieval Life OS', bold=True, size=16, align='center', indent_first=False)
add_para('Aplicație mobilă de planificare personală', size=14, align='center', indent_first=False)
add_para('cu elemente de gamificare', size=14, align='center', indent_first=False)
add_empty_lines(6)

# Author info - left aligned
p = doc.add_paragraph()
p.alignment = WD_ALIGN_PARAGRAPH.LEFT
p.paragraph_format.first_line_indent = Cm(0)
p.paragraph_format.left_indent = Cm(7)
run = p.add_run('Autor: ')
run.font.name = 'Times New Roman'
run.font.size = Pt(13)
run = p.add_run('Popa Alin Nathan')
run.font.name = 'Times New Roman'
run.font.size = Pt(13)
run.bold = True

p = doc.add_paragraph()
p.alignment = WD_ALIGN_PARAGRAPH.LEFT
p.paragraph_format.first_line_indent = Cm(0)
p.paragraph_format.left_indent = Cm(7)
run = p.add_run('Coordonator: ')
run.font.name = 'Times New Roman'
run.font.size = Pt(13)
run = p.add_run('Prof. dr. Mihaela Crișan Vida')
run.font.name = 'Times New Roman'
run.font.size = Pt(13)
run.bold = True

add_empty_lines(4)
add_para('Timișoara, 2026', size=14, align='center', indent_first=False)

# Page break
doc.add_page_break()


# ═══════════════════════════════════════════════════════════════
#                         CUPRINS
# ═══════════════════════════════════════════════════════════════

add_para('CUPRINS', bold=True, size=16, align='center', indent_first=False, space_after=18)
add_empty_lines(1)

cuprins = [
    ('Capitolul 1. Introducere', ''),
    ('   1.1 Contextul general', ''),
    ('   1.2 Motivația alegerii temei', ''),
    ('   1.3 Structura lucrării', ''),
    ('Capitolul 2. Studiul domeniului', ''),
    ('   2.1 Ce este gamificarea', ''),
    ('   2.2 Elemente de gamificare folosite în practică', ''),
    ('   2.3 Aplicații similare existente pe piață', ''),
    ('   2.4 Fundamente psihologice', ''),
    ('Capitolul 3. Specificarea cerințelor', ''),
    ('   3.1 Cerințe funcționale', ''),
    ('   3.2 Cerințe non-funcționale', ''),
    ('   3.3 Publicul țintă', ''),
    ('Capitolul 4. Tehnologii și instrumente de dezvoltare', ''),
    ('   4.1 Flutter și limbajul Dart', ''),
    ('   4.2 Biblioteci și pachete utilizate', ''),
    ('   4.3 Mediul de dezvoltare', ''),
    ('Capitolul 5. Arhitectura aplicației', ''),
    ('   5.1 Prezentare generală', ''),
    ('   5.2 Structura proiectului', ''),
    ('   5.3 Fluxul de navigare', ''),
    ('Capitolul 6. Modelul de date', ''),
    ('Capitolul 7. Implementarea modulelor funcționale', ''),
    ('Capitolul 8. Mecanismul de gamificare', ''),
    ('Capitolul 9. Interfața grafică', ''),
    ('Capitolul 10. Testare și validare', ''),
    ('Capitolul 11. Concluzii și dezvoltări viitoare', ''),
    ('Bibliografie', ''),
]

for title, page in cuprins:
    p = doc.add_paragraph()
    p.paragraph_format.first_line_indent = Cm(0)
    if title.startswith('   '):
        p.paragraph_format.left_indent = Cm(1)
        run = p.add_run(title.strip())
        run.font.size = Pt(12)
    else:
        run = p.add_run(title)
        run.bold = True
        run.font.size = Pt(12)
    run.font.name = 'Times New Roman'
    p.paragraph_format.space_after = Pt(2)

doc.add_page_break()


# ═══════════════════════════════════════════════════════════════
#                  CAPITOLUL 1 - INTRODUCERE
# ═══════════════════════════════════════════════════════════════

doc.add_heading('Capitolul 1. Introducere', level=1)

doc.add_heading('1.1 Contextul general', level=2)

add_para(
    'Trăim într-o perioadă în care telefoanele mobile au ajuns să fie practic o extensie a '
    'vieții noastre de zi cu zi. Le folosim pentru aproape orice — de la comunicare și divertisment '
    'până la organizarea programului și monitorizarea sănătății. Pe măsură ce viața devine tot mai '
    'aglomerată, nevoia de a ne organiza eficient crește, iar piața aplicațiilor de productivitate '
    'a explodat în ultimii ani. Todoist, Google Tasks, Notion, TickTick — opțiunile sunt nenumărate.'
)

add_para(
    'Cu toate acestea, există o problemă recurentă pe care am observat-o atât la mine, cât și la '
    'colegii din jur: instalăm o aplicație de productivitate, o folosim câteva zile cu entuziasm, '
    'iar apoi o abandonăm treptat. Nu pentru că nu funcționează, ci pentru că nu reușește să ne '
    'mențină motivația. Bifarea unor sarcini dintr-o listă nu oferă, de cele mai multe ori, acel '
    'sentiment de satisfacție care să ne facă să revenim a doua zi.'
)

add_para(
    'Aici intervine conceptul de gamificare — adică folosirea unor mecanisme specifice jocurilor '
    '(puncte, nivele, realizări, progresie vizuală) în contexte care nu au legătură cu jocurile. '
    'Ideea nu este nouă, dar aplicarea ei în zona de productivitate personală este încă destul de '
    'limitată. Cel mai cunoscut exemplu este Habitica, o aplicație care transformă obiceiurile '
    'zilnice într-un joc de rol, dar care suferă de o interfață vizuală depășită și de o complexitate '
    'care poate descuraja utilizatorii noi.'
)

add_para(
    'Pornind de la aceste observații, am decis să dezvolt Medieval Life OS — o aplicație mobilă '
    'care combină funcționalitățile practice ale unui planner personal cu un sistem de gamificare '
    'inspirat din lumea medievală. Utilizatorul își creează un personaj, alege o clasă (Knight, '
    'Mage, Ranger sau Cleric), iar activitățile sale zilnice — de la exerciții fizice și lectură '
    'până la hidratare și somn — devin „queste" și „obiceiuri" care aduc puncte de experiență și '
    'avansare în nivel. Pe măsură ce progresează, regatul său virtual evoluează de la o simplă '
    'colibă la un imperiu.'
)

doc.add_heading('1.2 Motivația alegerii temei', level=2)

add_para(
    'Motivația principală a fost una personală. Ca student la Calculatoare, am încercat de-a '
    'lungul anilor diverse metode de organizare — de la agende fizice la aplicații precum Todoist '
    'și Notion. Am constatat că niciuna nu reușea să mă mențină constant motivat pe termen lung. '
    'În schimb, jocurile video reușeau întotdeauna să mă țină angajat ore întregi, tocmai prin '
    'acel feedback continuu al progresului: câștigi experiență, urci în nivel, deblochezi '
    'conținut nou.'
)

add_para(
    'Mi-am pus întrebarea: de ce nu ar putea funcționa același mecanism și pentru activitățile '
    'productive din viața reală? Dacă în loc să bifez o sarcină dintr-o listă, aș vedea cum '
    'personajul meu câștigă experiență și avansează, iar regatul meu crește — poate că motivația '
    'de a reveni zilnic ar fi mult mai puternică.'
)

add_para(
    'Pe lângă această motivație, am dorit să aprofundez dezvoltarea cu Flutter, un framework '
    'pe care l-am folosit în câteva proiecte mai mici și care mi s-a părut foarte potrivit pentru '
    'o aplicație de acest tip — unde interfața grafică joacă un rol esențial, iar posibilitatea '
    'de a rula pe mai multe platforme dintr-o singură bază de cod este un avantaj major.'
)

add_para(
    'Un alt aspect care m-a determinat să aleg această temă a fost dorința de a crea ceva '
    'care chiar poate fi folosit. Nu am vrut ca lucrarea de licență să rămână doar un exercițiu '
    'academic, ci să rezulte într-o aplicație funcțională pe care aș putea-o folosi eu însumi și '
    'pe care aș putea-o publica pe Google Play sau App Store.'
)


doc.add_heading('1.3 Structura lucrării', level=2)

add_para(
    'Lucrarea este structurată în 11 capitole, fiecare abordând un aspect diferit al proiectului.'
)

add_para(
    'Capitolul 1 (prezentul capitol) introduce contextul general al lucrării, motivația alegerii '
    'temei și oferă o privire de ansamblu asupra structurii documentului.'
)

add_para(
    'Capitolul 2 prezintă un studiu al domeniului, trecând în revistă conceptul de gamificare, '
    'principalele aplicații concurente existente pe piață și fundamentele psihologice care stau '
    'la baza acestei abordări.'
)

add_para(
    'Capitolul 3 detaliază specificarea cerințelor — atât funcționale, cât și non-funcționale — '
    'și definește publicul țintă al aplicației.'
)

add_para(
    'Capitolele 4 și 5 se concentrează pe aspectele tehnice: tehnologiile utilizate (Flutter, '
    'Dart, bibliotecile principale) și arhitectura generală a aplicației.'
)

add_para(
    'Capitolul 6 descrie modelul de date, iar capitolele 7, 8 și 9 tratează implementarea '
    'efectivă: modulele funcționale, mecanismul de gamificare și interfața grafică.'
)

add_para(
    'Capitolul 10 prezintă strategia de testare, iar capitolul 11 concluzionează lucrarea '
    'și propune direcții de dezvoltare viitoare.'
)


doc.add_page_break()

# ═══════════════════════════════════════════════════════════════
#            CAPITOLUL 2 - STUDIUL DOMENIULUI
# ═══════════════════════════════════════════════════════════════

doc.add_heading('Capitolul 2. Studiul domeniului', level=1)

doc.add_heading('2.1 Ce este gamificarea', level=2)

add_para(
    'Termenul de „gamificare" (în engleză: gamification) se referă la utilizarea elementelor '
    'de design specifice jocurilor într-un context care nu ține de jocuri [1]. Deși cuvântul a '
    'intrat în vocabularul curent abia în jurul anului 2010, principiile din spatele lui sunt '
    'mult mai vechi. Programele de loialitate din aviație (mile de zbor), insignele din '
    'scoutism sau chiar sistemele de notare din educație pot fi considerate forme timpurii de '
    'gamificare.'
)

add_para(
    'Ceea ce a schimbat lucrurile în ultimul deceniu a fost tehnologia mobilă. Odată ce fiecare '
    'persoană a ajuns să aibă un smartphone în buzunar, posibilitatea de a integra mecanisme de '
    'joc în activitățile zilnice a devenit mult mai accesibilă. Aplicații precum Duolingo (pentru '
    'învățarea limbilor străine) sau Nike Run Club (pentru alergare) au demonstrat că gamificarea '
    'poate îmbunătăți semnificativ rata de utilizare și retenția utilizatorilor.'
)

add_para(
    'Deterding et al. [1] definesc gamificarea ca fiind „utilizarea elementelor de game design '
    'în contexte non-game" și subliniază că nu este vorba despre crearea unui joc propriu-zis, '
    'ci despre împrumutarea acelor elemente care fac jocurile atractive — cum ar fi punctele, '
    'insignele, clasamentele, provocările, narațiunea — și aplicarea lor în alte domenii.'
)

add_para(
    'Este important de menționat că gamificarea nu este o soluție universală. Dacă este aplicată '
    'superficial — de exemplu, doar prin adăugarea unor puncte fără un scop clar — poate fi '
    'percepută ca manipulativă sau iritantă. O gamificare eficientă trebuie să fie integrată '
    'natural în experiența utilizatorului și să servească obiectivele reale ale acestuia, nu '
    'doar să creeze o iluzie de progres.'
)


doc.add_heading('2.2 Elemente de gamificare folosite în practică', level=2)

add_para(
    'În proiectarea aplicației Medieval Life OS, am selectat acele elemente de gamificare care '
    'au demonstrat eficiența în cercetările din domeniu și care se potrivesc natural unui '
    'context de productivitate personală. Tabelul de mai jos prezintă aceste elemente și modul '
    'în care au fost integrate în aplicație.'
)

add_table(
    ['Element', 'Ce reprezintă', 'Cum este folosit în aplicație'],
    [
        ['Puncte de experiență (XP)', 'O recompensă numerică imediată pentru fiecare acțiune pozitivă', 'Se acordă la completarea questelor, obiceiurilor, logarea somnului etc.'],
        ['Nivele', 'Un indicator al progresului pe termen lung, ușor de înțeles', 'Personajul avansează prin 40+ nivele, fiecare cu cerințe de XP crescătoare'],
        ['Titluri și ranguri', 'Recunoaștere simbolică a realizărilor', 'Titluri medievale: Peasant, Squire, Knight, Baron, Count, Duke, King, Emperor'],
        ['Avatar / Personaj', 'O reprezentare vizuală cu care utilizatorul se identifică', '4 clase de personaj, fiecare cu bonus-uri diferite de XP'],
        ['Streak-uri', 'Recompensarea consistenței zilnice', 'Bonus XP crescător pentru zilele consecutive de completare'],
        ['Progresie vizuală', 'Schimbări vizibile care marchează progresul', 'Regatul evoluează de la colibă la imperiu pe măsură ce nivelul crește'],
    ]
)

add_para(
    'Am ales în mod deliberat să nu includ elemente de competiție (clasamente, comparații cu '
    'alți utilizatori) în versiunea curentă a aplicației. Motivul este că, în contextul '
    'productivității personale, competiția poate fi contraproductivă — transformă auto-îmbunătățirea '
    'într-o cursă cu ceilalți, ceea ce poate genera anxietate în loc de motivație. Am preferat '
    'să mă concentrez pe motivarea intrinsecă: progresia personală și satisfacția de a-ți '
    'vedea propriul regat crescând.'
)


doc.add_heading('2.3 Aplicații similare existente pe piață', level=2)

doc.add_heading('2.3.1 Habitica', level=3)

add_para(
    'Habitica este probabil cel mai cunoscut exemplu de aplicație care combină productivitatea '
    'cu gamificarea. Lansată inițial sub numele HabitRPG în 2013, aplicația permite utilizatorilor '
    'să-și creeze un avatar pixelat și să câștige experiență prin completarea obiceiurilor și a '
    'sarcinilor zilnice. Include și un sistem de „pets" (animale de companie virtuale), echipament, '
    'clase de personaj și chiar „boss fights" în grup.'
)

add_para(
    'Am folosit Habitica timp de câteva luni și, deși conceptul mi s-a părut foarte interesant, '
    'am identificat câteva probleme care m-au determinat în cele din urmă să o abandonez. '
    'În primul rând, interfața grafică are un aspect 8-bit care poate fi nostalgic pentru unii, '
    'dar care mi s-a părut învechit și puțin motivant vizual. În al doilea rând, aplicația '
    'necesită o conexiune la internet și un cont, ceea ce înseamnă că datele utilizatorului '
    'sunt stocate pe serverele lor — un aspect care poate ridica probleme de confidențialitate. '
    'În al treilea rând, interfața este destul de aglomerată, cu foarte multe opțiuni și '
    'meniuri, ceea ce poate fi copleșitor pentru un utilizator nou.'
)

doc.add_heading('2.3.2 Todoist', level=3)

add_para(
    'Todoist este una dintre cele mai populare aplicații de gestiune a sarcinilor, cu peste 30 '
    'de milioane de utilizatori la nivel global. Oferă o interfață curată și profesionistă, '
    'suport pentru proiecte, etichete, filtre, date limită și colaborare în echipă. Are și un '
    'sistem simplu de „karma" care oferă un scor bazat pe productivitate, dar acesta este '
    'destul de rudimentar și nu include elemente narative sau vizuale de gamificare.'
)

add_para(
    'Ce am apreciat la Todoist a fost simplitatea de utilizare și viteza aplicației. Ce i-a '
    'lipsit, din perspectiva mea, a fost tocmai acel element de „recompensă" care să facă '
    'completarea sarcinilor mai satisfăcătoare decât simpla lor ștergere din listă.'
)

doc.add_heading('2.3.3 Notion', level=3)

add_para(
    'Notion este o platformă all-in-one care combină note, baze de date, kanban boards, '
    'calendare și wiki-uri într-un singur spațiu de lucru. Flexibilitatea sa este impresionantă '
    '— poți construi practic orice sistem de organizare dorești. Dezavantajele sunt curba '
    'de învățare abruptă (many utilizatori se pierd în posibilități) și faptul că aplicația '
    'mobilă nu este la fel de fluidă ca versiunea web. Notion nu oferă niciun fel de '
    'gamificare.'
)

doc.add_heading('2.3.4 Concluzii ale analizei comparative', level=3)

add_para(
    'Din analiza acestor aplicații, am tras câteva concluzii care au ghidat proiectarea '
    'Medieval Life OS:'
)

# Bullet-like paragraphs
for bullet in [
    'Este nevoie de o interfață vizuală modernă și atractivă — aspectul pixel-art al Habitica nu mai corespunde așteptărilor utilizatorilor actuali.',
    'Funcționarea offline este importantă — nu toți utilizatorii doresc să-și stocheze datele personale pe servere externe.',
    'Simplitatea la prima utilizare este esențială — un onboarding ghidat care nu copleșește utilizatorul.',
    'Gamificarea trebuie să fie integrată natural, nu adăugată superficial — narațiunea medievală trebuie să dea sens fiecărei acțiuni din aplicație.',
]:
    p = doc.add_paragraph()
    p.paragraph_format.first_line_indent = Cm(0)
    p.paragraph_format.left_indent = Cm(1.25)
    run = p.add_run('• ' + bullet)
    run.font.name = 'Times New Roman'
    run.font.size = Pt(12)
    p.alignment = WD_ALIGN_PARAGRAPH.JUSTIFY
    p.paragraph_format.line_spacing = 1.5

add_empty_lines(1)


doc.add_heading('2.4 Fundamente psihologice', level=2)

doc.add_heading('2.4.1 Teoria autodeterminării', level=3)

add_para(
    'Una dintre cele mai citate teorii în contextul gamificării este Teoria Autodeterminării '
    '(Self-Determination Theory), propusă de Ryan și Deci [2]. Conform acestei teorii, '
    'motivația intrinsecă a unei persoane depinde de satisfacerea a trei nevoi psihologice '
    'fundamentale: autonomia, competența și relația socială.'
)

add_para(
    'Autonomia se referă la sentimentul de a avea control asupra propriilor acțiuni. În Medieval '
    'Life OS, utilizatorul decide singur ce queste creează, ce obiceiuri urmărește, ce clasă '
    'de personaj alege — nu există un „plan" impus de aplicație. Competența se referă la '
    'sentimentul de a fi eficient și de a progresa. Sistemul de XP și nivele oferă un feedback '
    'constant și vizibil al acestei progresii. Relația socială — deși nu este adresată direct '
    'în versiunea curentă — ar putea fi integrată în viitor prin funcționalități de grup.'
)

doc.add_heading('2.4.2 Efectul de progres', level=3)

add_para(
    'Amabile și Kramer [3] au studiat timp de mai mulți ani ce anume îi face pe oameni '
    'productivi și motivați la locul de muncă. Concluzia lor — surprinzător de simplă — a fost '
    'că cel mai puternic motivator zilnic este sentimentul de progres, chiar și atunci când '
    'progresul este mic. Au numit acest fenomen „Principiul Progresului".'
)

add_para(
    'Acest principiu a influențat direct designul barei de XP din Medieval Life OS. Bara este '
    'vizibilă pe ecranul principal, se umple vizibil la fiecare acțiune pozitivă și se '
    'resetează (cu un efect de celebrare) la fiecare level-up. Scopul este ca utilizatorul să '
    'simtă, la fiecare deschidere a aplicației, că a făcut un pas înainte.'
)

doc.add_heading('2.4.3 Formarea obiceiurilor', level=3)

add_para(
    'James Clear, în cartea sa „Atomic Habits" [4], descrie formarea obiceiurilor ca un ciclu '
    'în patru pași: indiciu (cue), dorință (craving), răspuns (response) și recompensă (reward). '
    'Pentru ca un obicei să se formeze și să se mențină, toate cele patru elemente trebuie să '
    'fie prezente.'
)

add_para(
    'Medieval Life OS adresează în special etapele de „indiciu" (prin sistemul de notificări și '
    'reminder-uri) și „recompensă" (prin acordarea de XP și avansarea streak-ului). Ideea este '
    'că, în timp, recompensa virtuală se asociază cu acțiunea reală, iar obiceiul devine autonom.'
)

add_para(
    'Este o abordare pe care am testat-o personal în timpul dezvoltării aplicației — mi-am setat '
    'câteva obiceiuri de test (lectură 30 minute, exerciții fizice, hidratare) și am observat '
    'că sistemul de streak-uri chiar funcționează ca motivator: odată ce ajungi la un streak de '
    '10 sau 15 zile, nu vrei să-l pierzi.'
)


doc.add_page_break()

# ═══════════════════════════════════════════════════════════════
#        CAPITOLUL 3 - SPECIFICAREA CERINȚELOR
# ═══════════════════════════════════════════════════════════════

doc.add_heading('Capitolul 3. Specificarea cerințelor', level=1)

doc.add_heading('3.1 Cerințe funcționale', level=2)

add_para(
    'Cerințele funcționale descriu ce trebuie să facă aplicația din perspectiva utilizatorului. '
    'Le-am grupat pe module, deoarece aplicația este organizată în jurul câtorva zone '
    'funcționale distincte.'
)

doc.add_heading('3.1.1 Modulul de personaj și onboarding', level=3)

for req in [
    'La prima deschidere, aplicația prezintă un flow de onboarding care explică conceptul și funcționalitățile principale.',
    'Utilizatorul trebuie să-și creeze un personaj alegând un nume și o clasă (Knight, Mage, Ranger, Cleric).',
    'Fiecare clasă oferă un bonus diferit de XP, iar utilizatorul trebuie să poată citi descrierea fiecăreia înainte de a alege.',
    'Personajul trebuie să acumuleze XP, să avanseze în nivel și să primească titluri nobiliare corespunzătoare.',
]:
    p = doc.add_paragraph()
    p.paragraph_format.first_line_indent = Cm(0)
    p.paragraph_format.left_indent = Cm(1.25)
    run = p.add_run('• ' + req)
    run.font.name = 'Times New Roman'
    run.font.size = Pt(12)
    p.alignment = WD_ALIGN_PARAGRAPH.JUSTIFY
    p.paragraph_format.line_spacing = 1.5

doc.add_heading('3.1.2 Modulul de queste (sarcini)', level=3)

for req in [
    'Utilizatorul poate crea, edita și șterge queste.',
    'Fiecare quest are: titlu, descriere opțională, categorie, dificultate, prioritate, dată limită opțională.',
    'Un quest poate conține subtask-uri (sub-sarcini) care pot fi bifate individual.',
    'Questele pot fi recurente (zilnice sau săptămânale, cu selectare a zilelor).',
    'La completare, quest-ul acordă XP în funcție de dificultate și prioritate.',
    'Questele expirate (past due date) trebuie evidențiate vizual.',
    'Utilizatorul poate filtra questele după categorie și le poate sorta.',
]:
    p = doc.add_paragraph()
    p.paragraph_format.first_line_indent = Cm(0)
    p.paragraph_format.left_indent = Cm(1.25)
    run = p.add_run('• ' + req)
    run.font.name = 'Times New Roman'
    run.font.size = Pt(12)
    p.alignment = WD_ALIGN_PARAGRAPH.JUSTIFY
    p.paragraph_format.line_spacing = 1.5

doc.add_heading('3.1.3 Modulul de obiceiuri (habits)', level=3)

for req in [
    'Utilizatorul poate crea obiceiuri de trei tipuri: binar (da/nu), numeric (cu valoare țintă) și timer (cu durată).',
    'Fiecare obicei are o categorie, un moment al zilei preferat și un motivator personal.',
    'Obiceiurile pot avea reminder-uri multiple pe zi.',
    'Streak-ul (seria de zile consecutive) se calculează automat și este afișat vizibil.',
    'XP-ul acordat la completare crește proporțional cu streak-ul.',
]:
    p = doc.add_paragraph()
    p.paragraph_format.first_line_indent = Cm(0)
    p.paragraph_format.left_indent = Cm(1.25)
    run = p.add_run('• ' + req)
    run.font.name = 'Times New Roman'
    run.font.size = Pt(12)
    p.alignment = WD_ALIGN_PARAGRAPH.JUSTIFY
    p.paragraph_format.line_spacing = 1.5

doc.add_heading('3.1.4 Modulul de sănătate (Taverna)', level=3)

for req in [
    'Utilizatorul poate loga mesele zilnice cu informații nutriționale (calorii, proteine, carbohidrați, grăsimi).',
    'Poate seta obiective nutriționale zilnice și poate vedea cât a consumat față de obiectiv.',
    'Poate loga orele de somn și calitatea somnului pe o scală de la 1 la 5.',
    'Poate înregistra consumul de apă cu butoane rapide pentru diferite cantități.',
    'Poate înregistra dispoziția zilnică pe o scală de la 1 la 5.',
]:
    p = doc.add_paragraph()
    p.paragraph_format.first_line_indent = Cm(0)
    p.paragraph_format.left_indent = Cm(1.25)
    run = p.add_run('• ' + req)
    run.font.name = 'Times New Roman'
    run.font.size = Pt(12)
    p.alignment = WD_ALIGN_PARAGRAPH.JUSTIFY
    p.paragraph_format.line_spacing = 1.5

doc.add_heading('3.1.5 Modulul de note', level=3)

for req in [
    'Utilizatorul poate crea, edita și șterge note cu titlu și conținut.',
    'Notele pot fi marcate ca „pinned" (fixate sus).',
    'Notele pot avea tag-uri pentru organizare.',
    'Căutare full-text în note.',
]:
    p = doc.add_paragraph()
    p.paragraph_format.first_line_indent = Cm(0)
    p.paragraph_format.left_indent = Cm(1.25)
    run = p.add_run('• ' + req)
    run.font.name = 'Times New Roman'
    run.font.size = Pt(12)
    p.alignment = WD_ALIGN_PARAGRAPH.JUSTIFY
    p.paragraph_format.line_spacing = 1.5


doc.add_heading('3.2 Cerințe non-funcționale', level=2)

add_para(
    'Pe lângă funcționalitățile propriu-zise, am stabilit de la început câteva cerințe care '
    'țin de calitatea generală a aplicației și de experiența utilizatorului.'
)

add_table(
    ['Cerință', 'Descriere', 'Țintă'],
    [
        ['Performanță', 'Aplicația trebuie să pornească rapid și să răspundă fluid', 'Pornire < 2s, răspuns UI < 100ms'],
        ['Funcționare offline', 'Toate funcționalitățile trebuie să funcționeze fără internet', '100% offline'],
        ['Persistența datelor', 'Datele nu se pierd la închiderea aplicației', 'Stocare locală persistentă'],
        ['Compatibilitate', 'Aplicația rulează pe versiuni vechi de Android', 'Android 6.0+ (API 23)'],
        ['Dimensiune', 'Aplicația nu trebuie să ocupe mult spațiu', 'APK < 50 MB'],
        ['Experiență vizuală', 'Interfața trebuie să fie atractivă și consistentă', 'Temă medievală coerentă'],
    ]
)


doc.add_heading('3.3 Publicul țintă', level=2)

add_para(
    'Publicul țintă al aplicației este format din persoane cu vârsta între 16 și 35 de ani care:'
)

for item in [
    'Doresc să-și organizeze mai bine activitățile zilnice, dar nu se regăsesc în aplicațiile tradiționale de to-do.',
    'Au o afinitate pentru jocuri sau pentru estetici narative (medieval, fantasy, RPG).',
    'Preferă o aplicație care funcționează offline și nu necesită cont sau abonament.',
    'Sunt interesați de auto-îmbunătățire (obiceiuri, sănătate, productivitate), dar au nevoie de un stimulent suplimentar pentru a rămâne constanți.',
]:
    p = doc.add_paragraph()
    p.paragraph_format.first_line_indent = Cm(0)
    p.paragraph_format.left_indent = Cm(1.25)
    run = p.add_run('• ' + item)
    run.font.name = 'Times New Roman'
    run.font.size = Pt(12)
    p.alignment = WD_ALIGN_PARAGRAPH.JUSTIFY
    p.paragraph_format.line_spacing = 1.5

add_para(
    'Nu este o aplicație destinată mediului profesional sau corporativ — este gândită pentru '
    'uz personal, pentru acel utilizator care vrea ca organizarea vieții sale de zi cu zi să '
    'fie mai puțin plicticoasă și mai satisfăcătoare.'
)


doc.add_page_break()

# ═══════════════════════════════════════════════════════════════
#      CAPITOLUL 4 - TEHNOLOGII ȘI INSTRUMENTE
# ═══════════════════════════════════════════════════════════════

doc.add_heading('Capitolul 4. Tehnologii și instrumente de dezvoltare', level=1)

doc.add_heading('4.1 Flutter și limbajul Dart', level=2)

add_para(
    'Pentru implementarea aplicației am ales framework-ul Flutter, dezvoltat de Google și '
    'lansat în versiune stabilă în decembrie 2018. Flutter permite construirea de aplicații '
    'native pentru Android, iOS, web și desktop dintr-o singură bază de cod, ceea ce reduce '
    'semnificativ timpul de dezvoltare și costurile de întreținere.'
)

add_para(
    'Spre deosebire de alte soluții cross-platform precum React Native (care folosește un '
    'bridge JavaScript pentru a comunica cu componentele native ale platformei), Flutter '
    'renderizează fiecare pixel al interfeței folosind propriul motor grafic (Skia, respectiv '
    'Impeller în versiunile mai noi). Acest lucru înseamnă că aplicația arată identic pe '
    'toate platformele și oferă o performanță comparabilă cu cea a aplicațiilor native, '
    'deoarece codul Dart este compilat direct în cod mașină ARM.'
)

add_para(
    'Limbajul Dart, de asemenea creat de Google, a fost ales special pentru a se potrivi '
    'nevoilor Flutter. Câteva caracteristici ale limbajului care au fost utile în dezvoltarea '
    'acestui proiect:'
)

for item in [
    'Sound null safety — compilatorul garantează la momentul compilării că variabilele marcate ca non-nullable nu vor fi niciodată null, eliminând o întreagă categorie de erori care în alte limbaje (Java, Kotlin, JavaScript) apar abia la rulare.',
    'Async/await — mecanismul de programare asincronă este integrat natural în limbaj, ceea ce simplifică lucrul cu operații I/O (citirea și scrierea datelor, animații) fără a bloca interfața utilizatorului.',
    'Extension methods — permit adăugarea de metode noi pe clase existente fără a le modifica. Am folosit această funcționalitate extensiv pentru a adăuga logică de prezentare pe enum-uri (de exemplu, fiecare valoare QuestDifficulty are o metodă displayName, o culoare și un xpReward).',
    'Colecții tipizate (generics) — List<Quest>, Map<String, double> etc. — oferă siguranță la compile-time și auto-complete în IDE.',
]:
    p = doc.add_paragraph()
    p.paragraph_format.first_line_indent = Cm(0)
    p.paragraph_format.left_indent = Cm(1.25)
    run = p.add_run('• ' + item)
    run.font.name = 'Times New Roman'
    run.font.size = Pt(12)
    p.alignment = WD_ALIGN_PARAGRAPH.JUSTIFY
    p.paragraph_format.line_spacing = 1.5

add_para(
    'Versiunea minimă de SDK Dart utilizată este 3.0.0, care include suport complet pentru '
    'records, patterns și class modifiers — deși nu toate aceste funcționalități au fost '
    'necesare în proiect.'
)


doc.add_heading('4.2 Biblioteci și pachete utilizate', level=2)

add_para(
    'Flutter dispune de un ecosistem bogat de pachete open-source, găzduite pe registrul '
    'pub.dev. Am ales cu atenție pachetele folosite în proiect, preferându-le pe cele bine '
    'întreținute, cu o comunitate activă și o documentație adecvată. Mai jos prezint '
    'principalele categorii de dependențe.'
)

doc.add_heading('4.2.1 Managementul stării — Provider', level=3)

add_para(
    'Provider (versiunea 6.1.1) este pachetul recomandat oficial de echipa Flutter pentru '
    'gestionarea stării aplicației. Am ales Provider în defavoarea altor soluții (precum '
    'BLoC, Riverpod sau GetX) din mai multe motive: este simplu de înțeles, are o documentație '
    'excelentă, nu adaugă complexitate suplimentară inutilă și se integrează natural cu '
    'ciclul de viață al widget-urilor Flutter.'
)

add_para(
    'Conceptul de bază este următorul: o clasă (în cazul nostru, AppProvider) extinde '
    'ChangeNotifier și expune starea aplicației prin getters. Când starea se modifică, '
    'clasa apelează notifyListeners(), iar toate widget-urile care „ascultă" prin Consumer '
    'sau context.watch se reconstruiesc automat. Este un pattern simplu dar eficient, '
    'inspirat din Observer Pattern.'
)

doc.add_heading('4.2.2 Stocare locală', level=3)

add_para(
    'Pentru persistarea datelor am folosit SharedPreferences (versiunea 2.2.2), un mecanism '
    'de stocare cheie-valoare disponibil nativ pe Android (SharedPreferences) și iOS '
    '(NSUserDefaults). Toate modelele de date sunt serializate în format JSON (folosind '
    'metodele toJson/fromJson implementate pe fiecare clasă) și stocate ca string-uri.'
)

add_para(
    'Am inclus în dependențe și Hive (versiunea 2.2.3, cu hive_flutter 1.1.0) — o bază de '
    'date NoSQL ultraperformantă, implementată complet în Dart. Deși în versiunea curentă '
    'nu este utilizată activ (SharedPreferences s-a dovedit suficient), Hive rămâne '
    'pregătită pentru o eventuală migrare, în cazul în care volumul datelor va crește '
    'semnificativ într-o versiune viitoare.'
)

doc.add_heading('4.2.3 Interfață grafică și animații', level=3)

add_para(
    'Pachetul flutter_animate (versiunea 4.3.0) a fost ales pentru sistemul de animații al '
    'aplicației. Oferă un API declarativ, chainable, care permite definirea animațiilor '
    'direct pe widget-uri, fără a fi nevoie de AnimationController-e explicite pentru cazurile '
    'simple. De exemplu, un card care apare cu fade și slide se scrie într-o singură linie.'
)

add_para(
    'Pentru graficele de statistici am folosit fl_chart (versiunea 0.68.0), un pachet '
    'foarte flexibil care suportă grafice de tip linie, bară, pie și radar, toate '
    'customizabile în detaliu. Percent_indicator (versiunea 4.2.3) este folosit pentru '
    'barele de progres circulare, cum ar fi indicatorul de XP sau de hidratare.'
)

add_para(
    'Google Fonts (versiunea 8.0.2) permite folosirea fonturilor din colecția Google Fonts '
    'fără a le include manual ca asset-uri. Am folosit în special fontul Cinzel pentru '
    'titluri — un font serif cu un aer medieval care se potrivește perfect tematicii.'
)

doc.add_heading('4.2.4 Audio', level=3)

add_para(
    'Audioplayers (versiunea 5.2.1) gestionează redarea efectelor sonore. Aplicația include '
    'sunete pentru câștigul de XP, avansarea în nivel și completarea questelor. Sunetele '
    'pot fi dezactivate din setări, iar serviciul audio este implementat ca Singleton '
    'pentru a evita instanțierea multiplă.'
)

doc.add_heading('4.2.5 Notificări locale', level=3)

add_para(
    'Flutter Local Notifications (versiunea 17.2.1), în combinație cu pachetul timezone '
    '(versiunea 0.9.2), permite trimiterea de notificări locale — fără server push. '
    'Aceasta este funcționalitatea care permite reminder-urile pentru obiceiuri: utilizatorul '
    'setează o oră, iar aplicația programează o notificare locală recurentă.'
)

doc.add_heading('4.3 Mediul de dezvoltare', level=2)

add_para(
    'Dezvoltarea a fost realizată folosind Android Studio ca IDE principal, datorită '
    'integrării excelente cu Flutter (hot reload, inspector widget-uri, debugger, emulator '
    'integrat). Testarea s-a făcut atât pe emulator Android (API 34, Pixel 7 emulat), '
    'cât și pe dispozitive fizice Android pentru a verifica performanța și comportamentul '
    'în condiții reale.'
)

add_para(
    'Controlul versiunilor a fost asigurat prin Git, cu repository-ul găzduit online. '
    'Structura de branching a fost simplă — un branch main pentru versiunea stabilă și '
    'branch-uri temporare pentru funcționalități noi.'
)


doc.add_page_break()

# ═══════════════════════════════════════════════════════════════
#      CAPITOLUL 5 - ARHITECTURA APLICATIEI
# ═══════════════════════════════════════════════════════════════

doc.add_heading('Capitolul 5. Arhitectura aplicației', level=1)

doc.add_heading('5.1 Prezentare generală', level=2)

add_para(
    'Arhitectura aplicației Medieval Life OS urmează un pattern MVVM (Model-View-ViewModel) '
    'adaptat pentru ecosistemul Flutter. Am ales această arhitectură deoarece separă clar '
    'responsabilitățile: modelele de date nu știu nimic despre interfață, interfața nu '
    'conține logică de business, iar ViewModel-ul (în cazul nostru, AppProvider) face legătura '
    'între cele două.'
)

add_para(
    'Concret, arhitectura se organizează pe trei straturi principale:'
)

add_para(
    'Stratul de prezentare (Presentation Layer) conține toate ecranele (screens), widget-urile '
    'reutilizabile (widgets) și sistemul de temă vizuală (theme). Acest strat este responsabil '
    'exclusiv de afișarea informațiilor și de capturarea interacțiunilor utilizatorului. Nu '
    'conține nicio logică de business — când utilizatorul apasă un buton, ecranul doar '
    'deleghează acțiunea către provider.'
)

add_para(
    'Stratul de stare (State Layer) conține AppProvider — clasa centrală care gestionează '
    'întreaga stare a aplicației. Aici se află logica de CRUD pentru toate entitățile (queste, '
    'obiceiuri, mese, note etc.), algoritmul de acordare a XP-ului, detectarea level-up-urilor '
    'și coordonarea persistenței. AppProvider extinde ChangeNotifier și notifică automat '
    'interfața la fiecare modificare de stare.'
)

add_para(
    'Stratul de date (Data Layer) cuprinde modelele de date (8 clase: Character, Quest, Habit, '
    'Meal, Note, SleepLog, WaterLog, MoodEntry), serviciile auxiliare (AudioService și '
    'NotificationService) și mecanismul de persistență bazat pe SharedPreferences. Fiecare '
    'model implementează metodele toJson() și fromJson() pentru serializare, ceea ce permite '
    'stocarea ca string-uri JSON.'
)

doc.add_heading('5.2 Structura proiectului', level=2)

add_para(
    'Codul sursă al aplicației se află în directorul lib/ și este organizat în subdirectoare '
    'care reflectă straturile arhitecturale descrise mai sus. Am ales o structură simplă, '
    'fără sub-directoare excesive, deoarece proiectul are o dimensiune care nu justifică '
    'o organizare mai complexă.'
)

add_para(
    'Fișierul main.dart servește ca punct de intrare al aplicației. Aici se inițializează '
    'Flutter, se blochează orientarea ecranului în modul portrait, se inițializează serviciul '
    'de notificări și se configurează bara de status. Widget-ul principal, MedievalLifeOSApp, '
    'creează un ChangeNotifierProvider cu AppProvider și un MaterialApp cu tema medievală.'
)

add_para(
    'Un element important din main.dart este widget-ul _AppGate — un Consumer care observă '
    'starea provider-ului și decide automat ce ecran să afișeze:'
)

for item in [
    'Dacă provider-ul încă se încarcă (isLoading = true), se afișează un indicator de încărcare.',
    'Dacă onboarding-ul nu a fost completat, se afișează OnboardingScreen.',
    'Dacă nu există un personaj creat, se afișează CharacterCreationScreen.',
    'În caz contrar, se afișează MainHallScreen — hub-ul principal al aplicației.',
]:
    p = doc.add_paragraph()
    p.paragraph_format.first_line_indent = Cm(0)
    p.paragraph_format.left_indent = Cm(1.25)
    run = p.add_run('• ' + item)
    run.font.name = 'Times New Roman'
    run.font.size = Pt(12)
    p.alignment = WD_ALIGN_PARAGRAPH.JUSTIFY
    p.paragraph_format.line_spacing = 1.5

add_para(
    'Acest mecanism de rutare bazat pe stare (state-based routing) elimină necesitatea '
    'unui router dedicat și face fluxul de navigare complet predictibil — starea determină '
    'întotdeauna ecranul afișat, nu istoricul de navigare.'
)


doc.add_heading('5.3 Fluxul de navigare', level=2)

add_para(
    'Odată ajuns pe MainHallScreen, utilizatorul are acces la toate secțiunile aplicației '
    'prin intermediul unei bare de navigare inferioare. Aceasta conține butoane pentru: '
    'Main Hall (dashboard-ul principal), Quests (gestiunea sarcinilor), Habits (gestiunea '
    'obiceiurilor), Tavern (modulul de sănătate), Kingdom (vizualizarea regatului) și '
    'Stats (statistici și grafice). În plus, din header-ul ecranului principal se poate '
    'accesa ecranul de Note și cel de Setări.'
)

add_para(
    'Navigarea în interiorul fiecărei secțiuni (de exemplu, de la lista de queste la detaliul '
    'unui quest) se face prin Navigator.push standard — adică prin adăugarea unui ecran nou '
    'pe stiva de navigare. Aceasta permite utilizatorului să se întoarcă prin butonul back '
    'sau prin gestul de swipe.'
)

add_para(
    'Am ales să nu folosesc un pachet terț de routing (precum GoRouter sau auto_route) '
    'deoarece complexitatea navigării aplicației nu justifică adăugarea unui alt layer de '
    'abstractizare. Navigarea este simplă, cu maximum două nivele de adâncime (listă → detaliu), '
    'și funcționează fiabil cu mecanismele native ale Flutter.'
)


# ═══════════════════════════════════════════════════════════════
#                       SAVE
# ═══════════════════════════════════════════════════════════════

output_path = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'Documentatie_Licenta_Popa_Alin_Nathan.docx')
doc.save(output_path)
print(f'Document salvat: {output_path}')
print('Gata!')
