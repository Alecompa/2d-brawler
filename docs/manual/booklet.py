"""Build the Fuse Cats pocket booklet from the game's stills and original vector art."""
from pathlib import Path
from math import cos, sin, tau
from random import Random
import os

from PIL import Image
from reportlab.lib.colors import HexColor
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.pdfgen.canvas import Canvas
from reportlab.lib.utils import ImageReader
from pypdf import PdfReader
import pypdfium2 as pdfium

HERE = Path(__file__).resolve().parent
FONT = Path(os.getenv("FUSE_FONTS", "/Library/Fonts"))
for name, face in dict(title="BebasNeue-Bold", regular="SourceSans3-SemiBold",
                       bold="SourceSans3-Black", italic="SourceSans3-BlackItalic").items():
    pdfmetrics.registerFont(TTFont(name, str(FONT / (face + ".ttf"))))

W, H = 408, 492
INK, PAPER, SKY, PINK, GOLD = "#15223c", "#fff3d4", "#48cece", "#f54755", "#ffba32"
RED, TEAL, SHADE, WHITE = "#b82e43", "#00666e", "#eeddb1", "#fffdfa"
PDF = HERE / "Fuse-Cats.pdf"
c = Canvas(str(PDF), pagesize=(W, H), pageCompression=1, invariant=True)
c.setTitle("Fuse Cats  /  Instruction Booklet")
c.setAuthor("Fuse Cats")
c.setSubject("1-4 players  /  Controls, rules, moves and scorecard")


def ink(fill, line=None, weight=1):
    if fill:
        c.setFillColor(HexColor(fill))
    if line:
        c.setStrokeColor(HexColor(line))
        c.setLineWidth(weight)
    return dict(stroke=int(bool(line)), fill=int(bool(fill)))


def box(x, y, w, h, fill, line=None, weight=1):
    c.rect(x, y, w, h, **ink(fill, line, weight))


def dot(x, y, r, fill, line=None, weight=1):
    c.circle(x, y, r, **ink(fill, line, weight))


def shape(x, y, *parts, fill=None, edge=INK, wt=2):
    p = c.beginPath()
    p.moveTo(x, y)
    for pt in parts:
        (p.lineTo if len(pt) == 2 else p.curveTo)(*pt)
    if fill:
        p.close()
    c.drawPath(p, **ink(fill, edge, wt))


def type_at(x, y, s, size=12, f="regular", col=INK, align="left", limit=None):
    c.saveState()
    c.translate(x, y)
    c.scale(1, -1)
    c.setFont(f, size)
    ink(col)
    width = pdfmetrics.stringWidth(s, f, size)
    if limit and width > limit + .02:
        raise ValueError(f"{s} needs {width:.1f} pts (available {limit})")
    {"left": c.drawString, "center": c.drawCentredString, "right": c.drawRightString}[align](0, 0, s)
    c.restoreState()


def lines(x, y, width, text, size=12.8, leading=15, max_lines=5, col=INK):
    words, line, total = text.split(), "", 0
    for word in words + [None]:
        trial = f"{line} {word}".strip()
        if word and pdfmetrics.stringWidth(trial, "regular", size) <= width:
            line = trial
        else:
            type_at(x, y + total * leading, line, size, "regular", col, limit=width)
            line = word
            total += 1
    if total > max_lines:
        raise ValueError(f"{text}: {total} lines")
    return total


def pose(x, y, scale=1, angle=0, flip=False):
    c.saveState()
    c.translate(x, y)
    c.rotate(angle)
    c.scale(-scale if flip else scale, scale)


def star(x, y, r, fill=GOLD, points=4, inset=.32, edge=INK, wt=1.6):
    pts = []
    for i in range(points * 2):
        a = i * tau / (points * 2)
        d = r * (inset if i % 2 else 1)
        pts.append((x + d*sin(a), y - d*cos(a)))
    shape(*pts[0], *pts[1:], fill=fill, edge=edge, wt=wt)


def screen(x, y, w, h, color, step=4, radius=.74):
    # Regular spot-colour screen. Offset alternate rows by half a cell.
    p = c.beginPath()
    for j in range(int(h/step)):
        for i in range(int(w/step)):
            p.circle(x+i*step+(j%2)*step/2, y+j*step, radius)
    c.drawPath(p, **ink(color))


def shot(key, x, y, w):
    src = HERE / "frames" / (key + ".png")
    if not src.exists():
        src = HERE.parent / "previews" / (key + ".png")
    with Image.open(src) as im:
        h = w * im.height / im.width
        box(x+1, y+1, w+3, h+3, INK)
        box(x-1, y-1, w+2, h+2, WHITE, INK, 1.4)
        pose(x, y+h)
        c.scale(1, -1)
        c.drawImage(ImageReader(im), 0, 0, width=w, height=h)
        c.restoreState()
    return h


# A visor with animated eyes, folded ears, scarf and stitched seams.
def face(color, mood="focus"):
    dark = RED if color == PINK else TEAL
    shape(-44,-1, (-43,-43), (-21,-27), (-10,-30,10,-30,23,-26),
          (41,-43), (45,-8), (51,20,37,29,3,29), (-24,31,-50,20,-44,-1),
          fill=color, wt=3.1)
    shape(-39,-30, (-38,-16), (-29,-22), fill=PAPER, edge=None)
    shape(37,-29, (37,-17), (30,-22), fill=PAPER, edge=None)
    shape(-40,-5, (-42,12,-10,22,32,17), (22,30,-40,34,-40,-5), fill=dark,edge=None)
    shape(-25,-20, (-16,-23,-10,-24,-4,-23), edge=WHITE,wt=3.6)
    shape(4,-23, (7,-23), edge=WHITE,wt=3)
    shape(-32,-7, (-30,-15,37,-15,42,-10), (48,-2,46,12,39,14),
          (20,18,-22,14,-30,9), (-33,6,-34,-2,-32,-7), fill=INK)
    shape(-29,-4, (-23,-8), (-15,-8), (-25,5), (-29,3), fill="#374173",edge=None)
    for x in (-5,24):
        if mood=="focus":
            a = 1 if x < 0 else -1
            shape(x-6*a,-7, (x+5*a,-1), (x+5*a,7), (x-6*a,7),fill=WHITE,edge=None)
        elif mood=="joy":
            shape(x-6,5,(x-5,-6,x+6,-6,x+6,5),wt=3.8,edge=WHITE)
        elif mood=="fear":
            c.ellipse(x-4,-9,x+5,9,**ink(WHITE))
        else:
            shape(x-5,-4,(x+5,6),wt=3,edge=WHITE)
            shape(x-5,6,(x+5,-4),wt=3,edge=WHITE)
    for y in [4,10]:
        shape(-30,y,(-49,y+(y-7)*1.1),wt=2.2)
        shape(40,y,(53,y+(y-7)*1.1),wt=2.2)


def boot(x, y, angle, color):
    pose(x,y,1,angle)
    shape(-11,-9, (9,-9), (8,-4), (26,-5,27,11,16,12),
          (-12,10), (-11,-9),fill=color,wt=3)
    shape(-10,6,(22,8),(18,13),(-12,11),fill=PAPER)
    shape(2,-3,(0,1),wt=2)
    c.restoreState()


def paw(x,y,scale,angle):
    pose(x,y,scale,angle)
    shape(-12,-7, (-8,-17,0,-12,1,-11), (8,-15,12,-10,11,-6),
          (19,-3,14,9,10,11), (5,15,-9,15,-12,9), (-15,5,-18,-3,-12,-7),
          fill=PAPER,wt=2.6)
    shape(-10,-5,(-5,-10,1,-5,0,1),(-6,2,-7,0,-8,6),wt=1.7)
    shape(2,-10,(4,-6),wt=1.7)
    shape(10,-6,(9,-3),wt=1.7)
    c.restoreState()


def leap(x, y, scale, angle, color, flip=False, mood="focus"):
    pose(x,y,scale,angle,flip)
    dark = RED if color == PINK else TEAL
    scarf = SKY if color == PINK else GOLD
    for stroke,w in [(INK,16),(color,10)]:
        shape(-12,58,(-89,105,-58,22,-92,54),edge=stroke,wt=w)
    shape(-91,53,(-89,51),edge=PAPER,wt=9)
    shape(-5,62,(-30,84),(-60,79),(-58,61),(-37,66),(-18,50),fill=INK,wt=4)
    boot(-61,70,88,dark)
    shape(-9,55,(16,44),(40,62),(42,80),(22,83),(16,69),(-1,66), fill=INK,wt=4)
    boot(34,80,-28,color)
    shape(-20,25,(-40,31),(-65,16),(-56,35),(-67,37),(-29,46),(-11,34),fill=scarf,wt=3)
    shape(-19,16, (-35,43), (-27,58), (9,66), (29,44), (21,19),fill=color,wt=3)
    shape(-6,30,(14,33),(10,60),(-5,57),fill=PAPER)
    shape(-17,27,(-45,29),(-54,46),(-43,57),(-25,40),fill=dark,wt=3)
    paw(-48,47,.87,-5)
    shape(18,34,(46,21),(56,36),(24,49),fill=color,wt=3)
    shape(-31,20,(-5,28,12,29,27,22),(22,36),(4,42),(-21,32),fill=scarf,wt=3)
    face(color,mood)
    paw(52,23,1.42,24)
    c.restoreState()


def bomb(x,y,r):
    pose(x,y,r/25,-19)
    shape(1,-22,(-2,-43,26,-32,23,-46),wt=4)
    box(-8,-30,16,11,INK)
    dot(0,0,25,INK,PAPER,2)
    shape(-18,-5,(-16,-13,-10,-16,-7,-16),edge=WHITE,wt=4)
    star(23,-46,13,GOLD,7,.52)
    dot(23,-46,4,WHITE)
    c.restoreState()


def open_page(n,name,bg=PAPER):
    c.bookmarkPage(str(n))
    c.addOutlineEntry(name,str(n))
    c.setLineJoin(1)
    c.setLineCap(1)
    c.translate(0,H)
    c.scale(1,-1)
    box(0,0,W,H,bg)


def inside(n,kicker,name):
    open_page(n,name)
    box(0,0,408,6,INK)
    box(0,6,408,3,PINK)
    type_at(22,28,kicker,11,"bold",RED)
    type_at(385,28,"FUSE CATS",11,"italic",TEAL,"right")
    type_at(21,68,name,43,"title",limit=363)
    box(22,76,364,2.4,INK)
    box(22,457,364,1.4,INK)
    x=34 if n%2==0 else 374
    dot(x,473,10,INK)
    type_at(x,476.5,str(n),11,"bold",PAPER,"center")
    screen(57,469,296,10,TEAL,3,.62)


def label(x,y,t,col=RED):
    type_at(x,y,t,20,"title",col)


def cover():
    open_page(1,"Fuse Cats",INK)
    box(0,31,W,H-86,PINK)
    # Printed sunburst and a silhouette of the game's neon skyline.
    for i in range(34):
        a = tau*i/34
        shape(210,282,(210+450*cos(a),282+450*sin(a)),
              (210+450*cos(a+.085),282+450*sin(a+.085)),fill="#ff6648",edge=None)
    dot(205,278,155,GOLD)
    for y in range(311,439,13):
        box(0,y,W,3+(y-311)*.045,PINK)
    rng=Random(519)
    for i in range(17):
        x=i*25
        y=int(307+rng.random()*90)
        box(x,y,24,455-y,INK)
        box(x+5,y-8,11,8,INK)
        box(x+6,y-23,1,16,INK)
        dot(x+6,y-24,2,PAPER)
        for j in range(y+5,435,7):
            box(x+3,j,rng.choice([6,16]),2,rng.choice([RED,TEAL,SKY]))
    screen(0,125,62,47,RED,3,.6)
    screen(351,125,61,72,RED,3,.6)
    for x,y,r in [(24,204,10),(240,147,9),(386,228,8),(224,375,12),(160,333,10)]:
        star(x,y,r,WHITE)
    leap(119,202,1.15,12,SKY,False,"fear")
    leap(291,276,1.32,-18,PINK,True)
    bomb(82,365,33)
    box(0,0,408,31,INK)
    type_at(20,20,"FC  /  01",12,"bold",SKY)
    type_at(388,20,"1 - 4 PLAYERS",12,"bold",PAPER,"right")
    pose(0,24,1,-3)
    shape(11,35,(395,35),(377,117),(0,117),fill=INK,wt=4)
    for x,word,color in [(23,"FUSE",SKY),(205,"CATS",PINK)]:
        for dy,inkcol in ((7,color),(0,PAPER)):
            type_at(x,101+dy,word,78,"italic",inkcol)
    c.restoreState()
    box(0,433,W,59,INK)
    box(0,436,W,3,SKY)
    box(0,441,W,2,PINK)
    type_at(204,477,"INSTRUCTION BOOKLET",32,"title",PAPER,"center")
    for x in [57,351]:
        star(x,466,10,GOLD)
    c.showPage()


def join():
    inside(2,"GETTING STARTED","Pick your cat!")
    lines(22,99,356,"One life each. Grab a weapon and knock out your rivals. The last cat standing scores a point. First to five wins the match. You can change the goal in Rules.",14,17,3)
    shot("lobby",23,151,226)
    pose(322,195,1.03,8,True)
    face(SKY,"joy")
    c.restoreState()
    type_at(319,246,"Need a rival?",16,"italic",TEAL,"center")
    type_at(319,263,"Pad Y opens Bots.",12,"bold",INK,"center")
    type_at(319,276,"Key B adds a bot.",11,"regular",INK,"center")
    for n,(tag,body) in enumerate([
        ("Claim a seat","Choose Versus. Press A on your pad, 1 for WASD or 2 for arrows. Friends can join with their own controls."),
        ("Find your colour","Use left or right to pick a cat and up or down for colour. Click the left stick for Wardrobe. Costumes never change your speed."),
        ("Pick a fight","In Arena, pick maps in order or choose All arenas to shuffle. Start or Space begins play. VS Bot adds a rival.")
    ]):
        y=307+n*53
        dot(34,y-5,11,INK)
        type_at(34,y-1,str(n+1),13,"bold",PAPER,"center")
        label(54,y,tag)
        lines(54,y+15,333,body,12,13,2)
    c.showPage()


def controls():
    inside(3,"DEFAULT CONTROLS","Paws on the pad")
    shot("controller-guide",83,93,242)
    for x,color,flip in [(45,PINK,False),(363,SKY,True)]:
        pose(x,174,.57,15 if not flip else -15,flip)
        face(color,"focus")
        c.restoreState()
        pose(x,202,.65,-10,flip)
        paw(0,0,1.08,-20)
        c.restoreState()
    rows=[
        ("Action","Pad","WASD","Arrows"),
        ("Move","Stick / D-pad","A or D","Left or Right"),
        ("Aim up","Up","W","Up"),
        ("Jump","A","Space","Ctrl"),
        ("Dash in air","LB","Shift","L"),
        ("Slide / dive","Down","S","Down"),
        ("Grab / drop","Y","G","Semicolon"),
        ("Fire","X or RT","H","Apostrophe"),
        ("Throw","RB","F","O"),
        ("Meow","B","E","P")
    ]
    for j,row in enumerate(rows):
        y=245+17*j
        box(22,y,364,17, INK if not j else (SHADE if j%2==0 else PAPER))
        for i,s in enumerate(row):
            type_at([29,156,246,336][i],y+12.5,s,12.1,"bold" if i==0 or not j else "regular",
                    PAPER if not j else INK,"left" if not i else "center")
    type_at(22,428,"Let go early to coast. Tap the other way to brake.",12.7,"bold",TEAL)
    lines(22,445,364,"Open Settings for the live Controller guide and Button mapping.",12.1,14,1)
    c.showPage()


def tricks():
    inside(4,"EXPANDED RULES","Three dirty tricks")
    lines(22,99,365,"Watch the pink cat in these pictures. In the lobby, press T for Claw Lab and trade places with a friend after each trick.",13,15,2)
    for j,(key,title,body) in enumerate([
        ("late-catch-20","Perfect catch","Tap Grab just before a thrown weapon hits. See those gold sparks? Your next throw goes faster. Send it straight back!"),
        ("head-stomp-28","Head stomp","Hold Down as you land on a rival’s head. You bounce clear and they see stars. Use the extra height to reach a high ledge."),
        ("fake-out-18","Play dead","Hold Down and Meow to flop beneath a passing bullet. Release Meow to spring up. Watch out for low shots!")
    ]):
        x1,x2=(23,208) if j!=1 else (217,22)
        y=137+105*j-(5 if j==1 else 0)
        w=168
        if j==1:
            w=155
        shot(key,x1,y,w)
        label(x2,y+13,title)
        lines(x2,y+31,177,body,12.25,14.4,5)
    c.showPage()


def blade(x,y,angle,color):
    pose(x,y,.9,angle)
    shape(-26,12,(-21,-1,-5,-19,0,-18),(9,-14,22,1,25,11),
          (17,12,7,0,0,0),(-8,0,-18,14,-26,12),fill=color,wt=2.5)
    shape(-15,-4,(-8,2),edge=INK,wt=2)
    shape(15,-4,(8,2),edge=INK,wt=2)
    c.restoreState()


def weapons():
    inside(5,"EXPANDED RULES","What goes around...")
    label(22,106,"Boomerang Blade")
    lines(22,124,363,"Tap Fire or Throw for a short toss. Hold for 0.7 seconds and release for twice the reach. Try it with the Teleport Ball too!",12.8,15.2,2)
    shot("blade-action-11",23,153,169)
    shot("blade-action-23",215,153,169)
    type_at(107,243,"1   GOLD ON THE WAY OUT",11,"bold",INK,"center")
    type_at(299,243,"2   PINK ON THE WAY BACK",11,"bold",RED,"center")
    pose(61,282,.60,9)
    face(PINK,"fear")
    c.restoreState()
    for y in [270,279,288]:
        shape(146,y,(166,y),edge=RED,wt=1.5)
    blade(120,277,65,PINK)
    lines(184,264,200,"It flies back to your starting spot. Step aside or tap Grab to catch it. Yes, it can hit you too!",12.4,14.4,4)
    box(22,312,364,55,INK)
    type_at(31,332,"AMMO",19,"title",SKY)
    lines(84,327,296,"Scatter fires twice. At zero, throw the gun! Fire lights and tosses your only Bomb. Bat, Katana and Grapple last forever unless One Shot is on.",12,14,3,PAPER)
    shot("bubble-action-26",23,373,177)
    label(217,389,"Bubble trouble")
    lines(217,406,169,"Tap Jump three times to pop the bubble. A shot can free you too. Dodge the next one!",12.3,14,4)
    c.showPage()


def parcel(x,y):
    pose(x,y,1,13)
    box(-27,-22,54,44,GOLD,INK,3)
    box(-27,-12,54,30,"#e7772a",INK,2)
    box(-26,5,52,5,GOLD)
    box(-26,-20,52,4,WHITE)
    box(-13,-22,26,44,RED,INK,2.4)
    type_at(0,12,"?",37,"bold",PAPER,"center")
    c.restoreState()


def delivery():
    inside(6,"LUCKY FREIGHT","Special delivery!")
    shot("freight",23,95,223)
    # Point to the sealed boxes on the two striped platforms.
    for y in (127,171):
        shape(116,y-2,(122,y-2),(122,y-5),(128,y),(122,y+5),
              (122,y+2),(116,y+2),fill=GOLD,edge=INK,wt=1.2)
    pose(325,150,1,11,True)
    face(SKY,"joy")
    c.restoreState()
    parcel(315,185)
    for x in [282,338]:
        paw(x,195,.8,17)
    star(270,110,11,GOLD)
    star(378,106,8,GOLD)
    lines(22,246,364,"The two striped platforms restock prize boxes. Grab one with Y on the pad or G on the WASD keys. Where should the prize land?",13.1,15.2,3)
    label(22,304,"Throw it!")
    lines(22,322,205,"Press RB on the pad or F on WASD. Fire works too. The box bursts on impact and drops a weapon anyone can grab. Aim at a nearby wall for first dibs.",12.5,15,5)
    pose(277,355,.64,-21)
    face(PINK,"focus")
    c.restoreState()
    paw(313,341,.77,30)
    for k in range(3):
        shape(296+k*9,309+k*8,(316+k*7,294+k*8),edge=INK,wt=2)
    parcel(357,299)
    star(369,340,9,GOLD)
    box(22,401,364,42,INK)
    type_at(32,427,"TIP",21,"title",SKY)
    lines(68,418,305,"Catch a flying box with Grab to keep it sealed. Then throw it where the other cat can’t reach it.",12.1,14,2,PAPER)
    c.showPage()


def hazard():
    inside(7,"ARENA TOYS","Read the warning")
    for j,(key,title,body) in enumerate([
        ("train","Midnight Express","Chevrons flash before the low sign sweeps the roof. Slide under it, or press Down and Jump to drop onto the running board."),
        ("concert","Neon Concert","When the DJ raises both paws, step away from the floor vents. Ride the moving speaker to get above the flames."),
        ("dark-orbit","Dark Orbit","A flashing bridge is about to shatter. Run to a fixed platform before the asteroid hits. Watch the other bridge next!")
    ]):
        y=97+106*j
        shot(key,23,y,158)
        label(198,y+15,title)
        lines(198,y+34,185,body,12.4,14,5)
    type_at(22,430,"Still learning the route?",14,"italic",TEAL)
    type_at(22,446,"Choose Solo, then Map Lab. F8 resets the stage.",12.7)
    c.showPage()


def back():
    open_page(8,"Scorecard")
    box(0,0,W,105,INK)
    box(0,105,W,5,PINK)
    type_at(22,28,"FUSE CATS    /    MATCH RECORD",11,"bold",SKY)
    type_at(22,79,"Keep score!",52,"title",PAPER)
    pose(324,66,1.09,-7,True)
    face(PINK,"joy")
    c.restoreState()
    star(263,50,12)
    star(381,74,9)
    lines(22,139,364,"One column per match. Write each cat’s final score in the grid and circle the winner of each match. Who can win three in a row?",13,15.4,3)
    box(22,193,364,23,INK)
    type_at(32,209,"PLAYER",12,"bold",PAPER)
    box(22,216,364,124,WHITE,INK,1)
    for i in range(5):
        x=151+47*i
        type_at(x+23,209,str(i+1),12.5,"bold",PAPER,"center")
        shape(x,216,(x,340),wt=1)
    for i in range(4):
        y=216+31*i
        shape(22,y,(386,y),wt=1)
        type_at(31,y+20,"P"+str(i+1),12.7,"bold",TEAL)
    label(22,375,"Settle a dispute")
    lines(22,395,362,"On the podium, pick Replay. Hold Left, Right, LB or RB to switch clips. Release between steps. Rematch keeps your clips. Choose Lobby to leave and clear them.",13,15.6,3)
    box(0,454,408,38,INK)
    type_at(21,479,"FUSE CATS",19,"italic",PAPER)
    type_at(386,478,"FC  /  01     •     INSTRUCTION BOOKLET",11,"bold",SKY,"right")
    c.showPage()


if __name__ == "__main__":
    cover()
    join()
    controls()
    tricks()
    weapons()
    delivery()
    hazard()
    back()
    c.save()
    doc = PdfReader(str(PDF))
    assert len(doc.pages) == 8
    for page, term in zip(doc.pages, ("FUSE", "seat", "Move", "Perfect", "Boomerang", "Grab", "Orbit", "Replay")):
        assert term in page.extract_text()
    controls_text = " ".join(doc.pages[2].extract_text().split())
    delivery_text = " ".join(doc.pages[5].extract_text().split())
    assert "Fire X or RT H Apostrophe" in controls_text and "Throw RB F O" in controls_text
    assert "Y on the pad or G" in delivery_text and "RB on the pad or F" in delivery_text
    print("All eight pages have extractable text. Controls and prize box bindings checked.")

    # A proof strip for the repository, rendered directly from the final PDF.
    with pdfium.PdfDocument(PDF) as proof:
        strip = Image.new("RGB", ((W * 2 + 10) * 3 - 10, H * 2), INK)
        for i, index in enumerate((0, 4, 5)):
            page = proof[index]
            strip.paste(page.render(scale=2).to_pil(), (i * (W * 2 + 10), 0))
        strip.save(HERE / "preview.png", optimize=True)
