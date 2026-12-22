"""Build the Fuse Cats pocket booklet from the game's stills and comic illustrations."""
from pathlib import Path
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
def build(filename, title, pages, checks):
    global c
    path = HERE / filename
    c = Canvas(str(path), pagesize=(W, H), pageCompression=1, invariant=True)
    c.setTitle("Fuse Cats  /  " + title)
    c.setAuthor("Fuse Cats")
    for draw in pages:
        draw()
    c.save()
    doc = PdfReader(str(path))
    assert len(doc.pages) == len(checks)
    text = [" ".join(page.extract_text().split()) for page in doc.pages]
    for number, (page, term) in enumerate(zip(text, checks), 1):
        assert term in page, (filename, number, term)
    print(f"{filename} · {len(text)} pages verified")
    return text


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
        c.saveState()
        c.translate(x, y+h)
        c.scale(1, -1)
        c.drawImage(ImageReader(im), 0, 0, width=w, height=h)
        c.restoreState()
    return h


# Each plate is drawn once at full resolution and reused through PDF clipping.
# The inset keeps the narrow white gutter between panels outside the frame.
PANELS = {
    "moves": ("rival", "gamepad", "stomp", "return"),
    "arenas": ("prize", "pitch", "slide", "winner"),
}


def panel(name, x, y, size):
    sheet = next(key for key, names in PANELS.items() if name in names)
    row, col = divmod(PANELS[sheet].index(name), 2)
    cell = size / 0.98
    box(x+3, y+3, size+1, size+1, INK)
    c.saveState()
    frame = c.beginPath()
    frame.rect(x, y, size, size)
    c.clipPath(frame, stroke=0)
    c.translate(x - col*cell - cell*.01, y + (2-row)*cell - cell*.01)
    c.scale(1, -1)
    c.drawImage(str(HERE / "art" / (sheet + ".jpg")), 0, 0, 2*cell, 2*cell)
    c.restoreState()
    box(x, y, size, size, None, INK, 1.6)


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
    open_page(1, "Fuse Cats", INK)
    type_at(18, 19, "FUSE CATS    /    FC 01", 11, "bold", SKY)
    type_at(390, 19, "1 - 4 PLAYERS", 11, "bold", PAPER, "right")
    c.saveState()
    c.translate(0, 438)
    c.scale(1, -1)
    c.drawImage(str(HERE / "art" / "cover.jpg"), 0, 0, W, W)
    c.restoreState()
    box(0, 438, W, 3, SKY)
    box(0, 443, W, 2, PINK)
    type_at(204, 479, "INSTRUCTION BOOKLET", 32, "title", PAPER, "center")
    for x in [20, 343]:
        screen(x, 461, 47, 17, GOLD, 4, .94)
    c.showPage()


def join():
    inside(2,"GETTING STARTED","Pick your cat!")
    lines(22,99,356,"One life each. Grab a weapon and knock out your rivals. The last cat standing scores a point. First to five wins the match. You can change the goal in Rules.",14,17,3)
    shot("lobby",23,151,226)
    panel("rival", 276, 149, 91)
    type_at(321,260,"Need a rival?",15,"italic",TEAL,"center")
    type_at(321,275,"Press Y for Bots.",11,"bold",INK,"center")
    type_at(321,287,"Keyboard B adds a bot.",11,"regular",INK,"center")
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
    shot("controller-guide",23,92,245)
    panel("gamepad", 282, 92, 102)
    type_at(334, 214, "X OR RT TO FIRE", 11, "bold", RED, "center")
    type_at(334, 227, "RB TO THROW", 11, "bold", TEAL, "center")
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


def lab():
    inside(4,"TRAINING   /   EXPANDED RULES","Claw Lab")
    lines(22,97,364,"Choose Solo / Claw Lab. With friends or bots, join in Versus and have the host press T on the keyboard or X on the pad in Cat Select.",12.6,14,2)
    shot("claw-lab",23,124,174)
    label(211,138,"Take aim!",TEAL)
    lines(211,155,175,"Climb for all 18 weapons. On the spawn deck, stand still and press Down + Jump to reach the range. Red targets stay put. Pink ones move. Each hit counts!",12,13.4,6)
    box(22,233,364,1.4,INK)

    shot("late-catch-20",23,245,137)
    label(175,259,"Perfect catch")
    lines(175,275,211,"Set Partner to Pitch in Solo. Tap Grab just before impact. Gold sparks speed up your next throw!",12,13.6,3)

    panel("stomp",23,317,61)
    shot("head-stomp-28",97,318,101)
    label(212,330,"Head stomp")
    lines(212,347,173,"Hold Down as you land on a rival’s head. They see stars. You bounce clear!",12,13.8,3)

    shot("fake-out-18",23,388,137)
    label(175,401,"Play dead")
    lines(175,417,211,"Hold Down and Meow to duck a bullet. Release Meow to spring up. Watch out for low shots!",12,13.6,3)
    c.showPage()


def weapons():
    inside(5,"EXPANDED RULES","What goes around...")
    panel("return",23,92,108)
    label(147,109,"Boomerang Blade")
    lines(147,126,237,"Tap Fire or Throw for a short toss. Hold for 0.7 seconds and release for twice the reach. Try it with the Teleport Ball too!",12.4,14,3)
    lines(147,174,237,"The blade returns to the spot you threw it from. Step aside or tap Grab to catch it. Yes, it can hit you too!",12.4,14,3)
    shot("blade-action-11",23,218,169)
    shot("blade-action-23",215,218,169)
    type_at(107,305,"1   GOLD ON THE WAY OUT",11,"bold",INK,"center")
    type_at(299,305,"2   PINK ON THE WAY BACK",11,"bold",RED,"center")
    box(22,316,364,50,INK)
    type_at(31,347,"AMMO",19,"title",SKY)
    lines(84,330,296,"Scatter fires twice. At zero, throw the gun! Fire lights and tosses your only Bomb. Bat, Katana and Grapple last forever unless One Shot is on.",12,14,3,PAPER)
    shot("bubble-action-26",23,377,177)
    label(217,389,"Bubble trouble")
    lines(217,406,169,"Tap Jump three times to pop the bubble. A shot can free you too. Dodge the next one!",12.3,14,4)
    c.showPage()


def delivery():
    inside(6,"LUCKY FREIGHT","Special delivery!")
    shot("freight",23,95,223)
    # Point to the sealed boxes on the two striped platforms.
    for y in (127,171):
        shape(116,y-2,(122,y-2),(122,y-5),(128,y),(122,y+5),
              (122,y+2),(116,y+2),fill=GOLD,edge=INK,wt=1.2)
    panel("prize", 260, 95, 124)
    lines(22,246,364,"The two striped platforms restock prize boxes. Grab one with Y on the pad or G on the WASD keys. Where should the prize land?",13.1,15.2,3)
    panel("pitch", 23, 283, 104)
    label(144,301,"Throw it!")
    lines(144,320,240,"Press RB on the pad or F on WASD. Fire works too. The box bursts on impact and drops a weapon anyone can grab. Aim at a nearby wall for first dibs.",12.5,15,5)
    box(22,401,364,42,INK)
    type_at(32,427,"TIP",21,"title",SKY)
    lines(68,418,305,"Catch a flying box with Grab to keep it sealed. Then throw it where the other cat can’t reach it.",12.1,14,2,PAPER)
    c.showPage()


def hazard():
    inside(7,"ARENA TOYS","Read the warning")
    panel("slide", 23, 93, 124)
    shot("train",162,93,222)
    label(22,245,"Midnight Express")
    lines(157,238,229,"When the chevrons flash, slide under the sign or press Down and Jump to drop onto the running board.",12,13,3)
    for x,key,title,body in [
        (23,"concert","Neon Concert","When the DJ raises both paws, get off the vents. Ride the moving speaker above the flames."),
        (211,"dark-orbit","Dark Orbit","A flashing bridge is about to shatter. Run to a fixed ledge before the asteroid hits.")
    ]:
        shot(key,x,274,172)
        label(x,391,title)
        lines(x,406,174,body,11.8,13,3)
    type_at(22,449,"Practise in Solo / Map Lab. F8 resets the stage.",12.3,"italic",TEAL)
    c.showPage()


def party_tip(title, text):
    box(22,398,364,49,INK)
    type_at(31,428,title,20,"title",SKY,limit=66)
    lines(105,417,272,text,12.2,14,2,PAPER)


def potato():
    inside(2,"PARTY NIGHT    /    2-4 CATS","Hot Potato")
    lines(22,99,364,"Find the bomb. If it’s yours, tag a cat before it bursts! Pick Party Night on the home screen. Start or Space adds a bot if you’re alone.",13.1,15,3)
    shot("hot-ready",23,144,174)
    shot("hot-pass",211,144,174)
    type_at(110,260,"1    FIND THE TAG CARD",11,"bold",TEAL,"center")
    type_at(298,260,"2    WATCH THE PASS",11,"bold",RED,"center")
    label(22,290,"Seven seconds")
    lines(22,307,364,"The opening carrier changes each round. When you see GO, run or dash into a rival. The bomb changes paws but the fuse keeps burning. Pink means two seconds left.",12.8,14,3)
    label(22,361,"Last cat standing",TEAL)
    lines(22,377,364,"Only the carrier bursts. If two or more cats remain, the next survivor in seat order gets a fresh fuse. The last cat scores.",12.2,13,2)
    party_tip("ESCAPE","After a pass, separate. The same two cats have to wait at least 0.4 seconds to tag each other again.")
    c.showPage()


def pick():
    inside(3,"PARTY NIGHT    /    2-4 CATS","Loser’s Pick")
    lines(22,99,364,"Start with a Classic round. The first cat out has five seconds to pick a twist for the next round. A bot makes its own choice.",13.1,15,2)
    shot("pick-opening",60,128,288)
    type_at(204,310,"LEFT OR RIGHT TO CHOOSE    /    JUMP TO LOCK IN",12,"bold",TEAL,"center",362)
    label(22,338,"One round only")
    lines(22,355,364,"Float higher in Moon Cats, fire a single bullet in One Shot or race at 130% speed in Hyperdrive. Let time run out to keep Classic. The host can change the deck in Rules / Glitch pool.",12.8,14,3)
    party_tip("ONE SHOT","Out of ammo? Throw the pistol! If nobody can fire or throw and no shot is in flight, it’s a draw.")
    c.showPage()


def teams():
    inside(4,"PARTY NIGHT    /    2 AGAINST 2","Sun vs Moon")
    lines(22,99,364,"Look for the gold sun or turquoise moon beside your cat. In Teams, the host can press T or controller X to change the pairs. Play fills open seats with bots.",13.1,15,3)
    shot("teams-pairs",23,150,174)
    shot("teams-podium",211,150,174)
    type_at(110,266,"FIND YOUR PARTNER",11,"bold",TEAL,"center")
    type_at(298,266,"SHARE THE CROWNS",11,"bold",RED,"center")
    label(22,295,"Two cats, one point")
    lines(22,312,364,"Your side scores once if either of you survives. Both partners share the win, even if one went out early. A simultaneous wipe gives neither side a point.",12.8,14,3)
    label(22,365,"Run it back",TEAL)
    lines(22,382,364,"Rematch keeps the teams. If a seat leaves, regroup in Cat Select.",12,13,1)
    party_tip("RESCUE","Friendly fire starts off. Shoot your partner out of a bubble or catch a weapon they throw to you.")
    c.showPage()


def presets():
    inside(5,"PARTY NIGHT    /    HOST CONTROLS","Save a party")
    lines(22,99,364,"Set rules and arena order. In Cat Select press P or click the right stick. Pick a slot and choose Save here.",13.1,15,2)
    shot("presets-preview",60,128,288)
    type_at(204,310,"UP AND DOWN FOR SLOTS    /    LEFT AND RIGHT FOR ACTIONS",11,"bold",TEAL,"center",362)
    label(22,338,"Give it a name")
    lines(22,355,364,"Type a name and press Enter. On a pad, A types, X deletes and Start saves. To use a saved party, check the details with LB and RB or the bracket keys. Choose Apply, then Start or Space to play.",12.8,14,3)
    party_tip("NEW CREW","The host saves the setup, including team positions. Everyone keeps their own cat, outfit and controls.")
    c.showPage()


def challenges():
    inside(6,"SOLO    /    PERSONAL BESTS","Chase the gold")
    lines(22,99,364,"Choose Solo / Challenges. Start anywhere on the top row. Gold opens the next level in the same column.",13,15,2)
    shot("pilot-l3s1-locked",23,131,174)
    shot("pilot-skyline-result",211,131,174)
    type_at(110,248,"PICK ONE OF EIGHT STAGES",11,"bold",TEAL,"center")
    type_at(298,248,"COMPARE YOUR SPLITS",11,"bold",RED,"center")
    label(22,277,"Three levels per stage")
    lines(22,294,364,"Click a medal or use Up and Down to change stage. Switch rows with Tab or pad Y. Press Enter or A to play. The clock starts on your first move.",12.6,14,3)
    label(22,350,"Race yourself",TEAL)
    lines(22,367,364,"Toggle Ghost after a clear. On results, tap Left or Right for My times. Each level keeps five distinct scores. Guest lasts until quit.",12.3,14,2)
    party_tip("RESTART","Use R or pad Back for a fresh start. Esc or Start pauses. Choose Rooms to go back to the grid.")
    c.showPage()


def solo_page(page,title,shots,rows,tip,section="CHALLENGES"):
    inside(page,"SOLO    /    " + section,title)
    for i, (frame, caption) in enumerate(shots):
        x = 23 + i * 188
        shot(frame, x, 94, 174)
        type_at(x + 87,210,caption,11,"bold",TEAL if not i else RED,"center",172)
    for i, (name, description) in enumerate(rows):
        y = 238 + i * (54 if len(rows) == 3 else 82)
        label(22,y,name,TEAL if i == 1 else RED)
        lines(22,y + 16,364,description,12.2,13,2 if len(rows) == 3 else 4)
    party_tip(*tip)
    c.showPage()


def courses():
    solo_page(7,"Run the rooftops",
        [("pilot-skyline-060","FOLLOW THE GOLD GATE"),("pilot-crater-105","RIDE THE LIFTS")],
        [("Sunset Sprint","Pass each numbered gate in order. The lit gate points to the next one. Reach the bell after the last gate."),
         ("Floor Is Lava","Flip the switches in order. The exit opens after the last one. Leave a sinking lift before your paws touch the lava."),
         ("Delivery Cat","Grab the box by touching it. Scan it at each marked stop and reach the chute before the nine-second fuse runs out.")],
        ("DROP","Stand on a platform and press Down and Jump together to drop through it."))
    solo_page(8,"Hit the beat",
        [("pilot-seven-060","ONE ARROW"),("pilot-coda-105","BULLET BALLET")],
        [("One Arrow","Send one arrow through every moving ring. Watch for mint rims. Jump for an earlier shot or wait on the perch."),
         ("Bullet Ballet","Move into each gap and jump low sweeps. Longer runs win. The last routine lasts 28 seconds."),
         ("Return to Sender","Face the shooter. Tap Fire just before impact to bat the shot back. Change height and swing again after a shield breaks.")],
        ("TIMING","Release Fire after each return. Holding the button will not swing the bat again."))
    solo_page(9,"Outplay the rivals",
        [("pilot-locks-060","WATCH FOR THE KEYS"),("pilot-volley-042","WATCH THE FIRING LANES")],
        [("Cat Burglar","Move close to each guard and tap Grab to steal. A loose weapon earns no key. Everyone must stay alive. In the last market, open safe A, then safe B, then leave by the paw door."),
         ("Nine Seconds","Use your blaster to defeat three rivals before time runs out. Aim as their shields drop to fire. On the final level a second squad arrives. Both waves share your nine rounds and the same nine seconds.")],
        ("SURVIVE","Only your shots count. If the last rival takes you out on the same tick, try again."))


def back():
    open_page(8,"Scorecard")
    box(0,0,W,105,INK)
    box(0,105,W,5,PINK)
    type_at(22,28,"FUSE CATS    /    MATCH RECORD",11,"bold",SKY)
    type_at(22,79,"Keep score!",52,"title",PAPER)
    panel("winner", 273, 10, 112)
    lines(22,147,364,"One column per match. Write each cat’s final score in the grid and circle the winner of each match. Who can win three in a row?",13,15.4,2)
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


def companion_cover():
    open_page(1, "Party Night & Solo", INK)
    type_at(18,19,"FUSE CATS    /    FC 02",11,"bold",GOLD)
    type_at(390,19,"MODE GUIDE",11,"bold",PAPER,"right")
    box(0,30,W,96,SKY)
    screen(8,38,392,80,TEAL,5,.65)
    box(18,48,372,62,INK)
    type_at(204,97,"Party Night & Solo",52,"title",PAPER,"center",362)
    box(0,126,W,4,PINK)
    panel("pitch",20,147,178)
    panel("rival",210,147,178)
    type_at(20,356,"PICK YOUR GAME",20,"italic",PAPER)
    for i, (n, name, page, color) in enumerate([
        ("02","Party Night","PASS THE FUSE",GOLD),
        ("06","Challenges","CHASE A MEDAL",SKY),
        ("10","Arcade","DELIVER THE SUNRISE",GOLD),
        ("12","Play online","INVITE A FRIEND",SKY)
    ]):
        y = 382 + 28*i
        box(20,y-16,32,21,color)
        type_at(36,y,n,14,"bold",INK,"center")
        type_at(62,y,name,18,"title",PAPER)
        type_at(386,y-1,page,11,"bold",color,"right")
    c.showPage()


def arcade():
    solo_page(10,"The Last Delivery",
        [("delivery-freight","PICK A ROUTE"),("delivery-dawn","FREE THE SUNRISE")],
        [("Eight stops",
          "Start at Solo / Arcade. Win a fight, then pick a route. The prize on the card is your starting weapon for the next showdown."),
         ("Beat Zip twice",
          "On Midnight Express, drop through the roof to dodge the sign. Losing one exchange costs no retry. Win two to take the duel."),
         ("Keep your ticket",
          "At a break, choose Save + quit. Press Down at a fork to reach it. Resume uses that save. Save again before leaving.")],
        ("NIGHT","Finish Day to unlock Night Shift. You get one retry and Zip gets the kit you passed up."),"ARCADE")
    solo_page(11,"Break the blockade",
        [("delivery-crane-open0","CLAMP    /    EXPOSED LATCH"),("delivery-roof-sweep2","POSTMASTER    /    SWEEP")],
        [("Clamp",
          "Clear the striped landing zone. Jump onto an arm or fire up at the mint latch. On Night Shift, wait for the second slam."),
         ("The Postmaster",
          "Dodge the striped column and jump onto the sign to clear the scanner. Fire at the parcel when the hatch opens. Move inward when a wing flashes. Both refills stay on the middle deck.")],
        ("PRACTISE","Try Crane lab or Roof lab. Both leave your saved delivery intact."),"ARCADE")


def friends():
    open_page(12,"Play online")
    box(0,0,W,108,INK)
    box(0,108,W,4,SKY)
    type_at(22,28,"FUSE CATS    /    UP TO FOUR PLAYERS",11,"bold",SKY)
    type_at(22,80,"Call the crew",46,"title",PAPER)
    panel("gamepad",274,10,112)
    for i,(tag,body) in enumerate([
        ("Get the same build","Pick the same release and edition on every computer. For invites, launch Steam and the Steam edition of Fuse Cats first. Steam may show Spacewar."),
        ("Host a game","Choose Versus or a Party Night game. Join a seat, open Network and choose Host on Steam, then Invite friend. Leave room for guests before adding bots."),
        ("Join a friend","Accept from Home or Cat Select. Check the host’s name and pick an input. Once every cat is seated, the host presses Start or Space."),
        ("On the same network","Choose Host LAN instead. Friends choose Join LAN and enter the host’s local address. Portable works without Steam.")
    ]):
        y = 150+i*76
        label(22,y,tag,RED if i%2==0 else TEAL)
        lines(22,y+17,364,body,12.9,14.4,3)
    box(0,451,W,41,INK)
    type_at(22,477,"TAB  /  SELECT",17,"title",SKY)
    type_at(386,476,"CHECK PING DURING PLAY",12,"bold",PAPER,"right")
    c.showPage()


if __name__ == "__main__":
    core = build("Fuse-Cats.pdf", "Instruction Booklet",
                 [cover, join, controls, lab, weapons, delivery, hazard, back],
                 ["FUSE", "seat", "Move", "Perfect", "Boomerang", "Grab", "Orbit", "Replay"])
    assert "Fire X or RT H Apostrophe" in core[2] and "Throw RB F O" in core[2]
    assert all(term in core[3] for term in ("Claw Lab", "Down + Jump", "Partner to Pitch", "Head stomp", "Play dead"))
    assert "Y on the pad or G" in core[5] and "RB on the pad or F" in core[5]
    build("Fuse-Cats-Modes.pdf", "Party Night & Solo",
          [companion_cover, potato, pick, teams, presets, challenges, courses, arcade, friends],
          ["MODE GUIDE", "Hot Potato", "Pick", "Sun vs Moon", "Save a party", "Chase the gold",
           "Sunset Sprint", "One Arrow", "Nine Seconds", "Zip", "Postmaster", "Host on Steam"])
    strip = Image.new("RGB", (W*3+12, H), INK)
    for i,(file, index) in enumerate([("Fuse-Cats.pdf",0),("Fuse-Cats-Modes.pdf",0),("Fuse-Cats-Modes.pdf",10)]):
        with pdfium.PdfDocument(HERE / file) as proof:
            strip.paste(proof[index].render(scale=1).to_pil(), (i*(W+6),0))
    strip.save(HERE / "preview.png", optimize=True)
