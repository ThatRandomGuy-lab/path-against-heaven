#!/usr/bin/env python3
"""DESIGN/33 §3: which face everybody makes at every paragraph of an event.
  python3 tools/inkc/moods.py list <file.ink>              every paragraph with its line number, the people in the picture and a first guess
  python3 tools/inkc/moods.py apply <file.ink> <moods.txt> writes the tags; moods.txt has lines like:  123 you=fear 0=cold
A tag looks like this:  Text of the paragraph. # mood: you=fear, 0=cold      (0 = the first person in the picture)
Whoever is not named keeps their face. The moods are the keys of project/scripts/core/mood.gd."""
import json, os, re, sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
# feeling -> words; the first list that is found nearest to somebody wins; stronger feelings stand first
WORDS = [
    ("rage", r"roar(s|ed|ing)?\b|bellow|fury|furious|\brage\b|screams at|shouts? (?:with|in) (?:rage|anger)|eyes (?:turn|are) red with|beside (?:him|her|them)self with"),
    ("weep", r"\bsob(s|bing|bed)?\b|weep(s|ing)?\b|\bwept\b|bursts? into tears|tears (?:run|stream|flow|pour|fall|drop)|cries like|crying\b|tears are running"),
    ("terror", r"terror|terrified|horror|scream(s|ed)?\b|shriek|scared to death|knees (?:give|knock)|begs? for (?:his|her|their|your) li"),
    ("fear", r"\bfear\b|afraid|fright|trembl|shiver|cold sweat|turns? (?:deathly )?pale|face (?:is|has become|becomes|goes|grows) (?:\w+ )?(?:white|pale|grey)|blood leaves|white as|chatter|shak(?:es|ing) (?:with|all over)|swallows? hard|chill|goosebumps|panic|nervous|worr(?:y|ied)|anxious|uneasy"),
    ("shock", r"shock|stunned|thunderstruck|cannot believe|mouth (?:falls|is|hangs) open|draws? a (?:cold|sharp) breath|gasp|freezes|frozen|eyes (?:grow|become|are|go) (?:wide|big|round)|stares? (?:at (?:you|it|him|her) )?(?:with|in) (?:an )?open|heart (?:stops|skips|misses)|\bno\b!|impossible!|jumps? (?:up|back)"),
    ("pain", r"\bpain\b|groan|blood runs|coughs? (?:up )?blood|spits? (?:out )?blood|agony|wound|clutch(?:es|ing) (?:his|her|your|their) (?:chest|side|arm)|grits? (?:his|her|your|their) teeth|bones? creak|staggers?|\bhurts\b|collapse"),
    ("angry", r"\banger\b|angry|angrily|glare|scowl|grinds? (?:his|her|your|their) teeth|clench|snaps\b|hiss|shouts?\b|yells?\b|how dare|insult|outrag|courting death|slams?|eyes flash|hatred|hates?\b|resent"),
    ("threat", r"killing intent|murderous|crush you|kill you|i will (?:kill|break|tear)|die here|threat|draws? (?:his|her|their|its|a) (?:sword|blade|knife|sab)|like a (?:tiger|wolf|snake)|licks? (?:his|her|their) lips"),
    ("cold", r"cold(?:ly)?\b(?! (?:sweat|water|night|wind|evening|morning|breath|and wet|stone|air|rain|tea|soup))|icy|\bice\b|snort|without (?:any )?(?:expression|feeling|pity)|flicks? (?:his|her|their) sleeve|indifferen|expressionless|narrows?|eyes (?:grow|become|are) hard|contempt|disdain"),
    ("sneer", r"sneer|smirk|mock|laughs? at you|scoff|jeer|ridicul|looks? down on|trash|worthless|pathetic|courting"),
    ("shame", r"shame|ashamed|blush|embarrass|lowers? (?:his|her|your|their) (?:head|eyes|gaze)|ears? (?:burn|turn|are|grow|become)s? (?:\w+ )?red|face (?:grows|is|turns|burns?) (?:hot|red)|cannot look|looks? away|avoids? your eyes|guilt"),
    ("sad", r"\bsad(?:ly|ness)?\b|grief|sorrow|sigh|tears?\b|mourn|lonely|loneliness|bitter(?:ly|ness)?|despair|hopeless|disappoint|voice (?:breaks|cracks|trembles)|hoarse|heart (?:aches|hurts|grows heavy|sinks)|miss(?:es)? (?:him|her|them)|never came back|dead\b|\bdied\b|buried|grave\b"),
    ("moved", r"moved\b|gratitude|grateful|thank(?:s| you)|benefactor|eyes (?:are|grow|become|fill|shine) (?:with tears|wet|moist)|kowtow|cannot speak|lump in"),
    ("laugh", r"laugh(?:s|ing|ed|ter)?\b(?! at)|chuckle|giggle|roars? with laughter|slaps? (?:his|her|their) (?:knee|thigh|belly)|cheer"),
    ("joy", r"\bjoy(?:ful|fully)?\b|delight|happ(?:y|ily|iness)|beam(?:s|ing)\b|overjoyed|wonderful|excited|excitement|eyes (?:light up|shine|sparkle|gleam)"),
    ("awe", r"\bawe\b|admir|in wonder|reverence|respectfully|honou?red|marvel|amazed|heavens!|legend"),
    ("surprise", r"surpris|raises? (?:an|his|her|their|one|both) (?:eye)?brow|blinks?\b|looks? up (?:quickly|suddenly)|suddenly (?:stops|turns|looks)|\bwhat\?|unexpected"),
    ("proud", r"\bproud(?:ly)?\b|\bpride\b|lifts? (?:his|her|your|their) (?:chin|head)|haught|arrogan|boast|puffs? (?:out|up)|do you know who"),
    ("greedy", r"greed|rubs? (?:his|her|their) hands|a bargain|counts? the (?:coins|stones|spirit)|spirit stones!|profit"),
    ("smile", r"smil(?:e|es|ing|ed)\b|friendly|kindly|gently?\b|cheerful|winks?|warm(?:ly|th)?\b(?! (?:light|lamp|glow|stone|jade))|softly|nods? with|satisf"),
    ("think", r"think(?:s|ing)?\b|wonder(?:s|ing)?\b|consider|ponder|strokes? (?:his|her|their) (?:beard|chin)|remember|for a (?:long )?(?:while|moment) (?:he|she|they|you) (?:say|says) nothing|puzzled|riddle|test"),
    ("doubt", r"suspic|doubt|distrust|looks? you up and down|squint|examin|studies you|frown|who are you|what do you want|strange"),
    ("resolve", r"resol(?:ve|ute)|determin|swear|vow|oath|will not (?:bend|give|run|let)|fist|stands? (?:straight|firm|up straight)|draw your sword|step forward|never again|promise"),
    ("relief", r"relie(?:f|ved)|breath(?:es)? (?:out|again)|shoulders sink|at last|peace(?:ful|fully)?\b|closes? (?:his|her|your|their) eyes"),
    ("tired", r"tired|weary|exhaust|yawn|sleepy|wears? (?:him|her|you)"),
]
WORDS = [(m, re.compile(w, re.I)) for m, w in WORDS]
STRONG = {"rage", "weep", "terror", "fear", "shock", "pain", "angry", "threat"}
YOU = re.compile(r"\b(you|your|yourself)\b", re.I)
SHE, HE = re.compile(r"\b(she|her|herself|woman|girl|lady|sister|granny|mother)\b", re.I), re.compile(r"\b(he|his|him|himself|man|boy|lord|brother|old man)\b", re.I)


def whole(s):
    return re.sub(r"\{[^{}]*:([^{}|]*)(\|[^{}]*)?\}", r"\1", s)


def feelings(text, cast):
    """{who: mood}: sentence by sentence; the person nearest before the word owns the feeling"""
    out, power = {}, {}
    last = 0
    for sent in re.split(r'(?<=[.!?…"])\s+', text):
        speech = "".join(re.findall(r'"[^"]*"?', sent))
        tell = re.sub(r'"[^"]*"?', " ", sent)
        who = []
        for m in YOU.finditer(tell):
            who.append((m.start(), "you"))
        for i, c in enumerate(cast):
            names = [n for n in re.split(r"[ _]", c["name"]) if len(n) > 2]
            pat = SHE if c["g"] == "f" else HE
            for m in pat.finditer(tell):
                if len([1 for d in cast if d["g"] == c["g"]]) == 1 or i == last:
                    who.append((m.start(), str(i)))
            for n in names:
                for m in re.finditer(r"\b%s\b" % re.escape(n), tell, re.I):
                    who.append((m.start() - 0.5, str(i)))
        who.sort()
        for mood, rx in WORDS:
            for m in rx.finditer(tell):
                before = [w for p, w in who if p <= m.start() + 1]
                after = [w for p, w in who if p > m.start() + 1]
                near = before[-1] if before else after[0] if after else (str(last) if cast else "you")
                if near == "you" and re.search(r"(?:at|to|on|with|for|before|from|towards|behind|beside) (?:you|your \w+)\W*$", tell[:m.start()], re.I) and len(before) > 1:
                    near = next((w for w in reversed(before[:-1]) if w != "you"), "you")
                p = 2 if mood in STRONG else 1
                if near not in out or p > power[near]:
                    out[near], power[near] = mood, p
        for p, w in who:
            if w != "you":
                last = int(w)
        if speech and cast:
            sp = str(last)
            for mood, rx in WORDS:
                if sp not in out and rx.search(speech) and mood in ("rage", "angry", "threat", "sad", "moved", "greedy", "proud", "fear", "sneer", "joy"):
                    out[sp], power[sp] = mood, 0
                    break
            if sp not in out and speech.count("!") >= 2:
                out[sp], power[sp] = "angry" if re.search(r"\b(you|dare|out|get)\b", speech, re.I) else "surprise", 0
    return out


def cast_of(places, twelve, owner, tags):
    cast = []
    for d in places["cast"].get(owner, []):
        nm = d.get("as") or d.get("town") or d.get("wish") or ("bidder" if d.get("bidder") else "")
        cast.append({"name": nm, "g": d.get("g") or "m"})
    who = tags.get("who") or (tags.get("cg", "")[2:] if tags.get("cg", "").startswith("p_") else "")
    if not cast and who in twelve:
        cast = [{"name": twelve[who][0], "g": twelve[who][1]}]
    return cast


def paragraphs(path):
    """[(line number, knot, cast, text)] of every paragraph that can carry a mood tag"""
    places = json.load(open(os.path.join(ROOT, "project", "data", "places.json")))
    ppl = open(os.path.join(ROOT, "project", "scripts", "core", "people.gd"), encoding="utf8").read()
    twelve = {m.group(1): (m.group(2), "f" if '"female"' in m.group(0) else "m") for m in re.finditer(r'"(\w+)": \{"name": "([^"]+)"[^\n]*', ppl)}
    out, knot, base, tags = [], None, None, {}
    for no, ln in enumerate(open(path, encoding="utf8").read().split("\n"), 1):
        m = re.match(r"^===+\s*(\w+)", ln)
        if m:
            knot, keep = m.group(1), tags
            tags = {}
            if base and knot.startswith(base + "_"):
                tags = {k: v for k, v in keep.items() if k == "who"}
            continue
        s = ln.strip()
        t = re.match(r"^#\s*(\w+):\s*(.*)$", s)
        if t:
            tags[t.group(1)] = t.group(2)
            if t.group(1) == "id":
                base = knot
            continue
        if knot is None or not s or s[0] in "~#={}/" or s.startswith(("->", "VAR", "EXTERNAL")) or re.match(r"^[+*]", s):
            continue
        s = re.sub(r"\s#\s*\w+:.*$", "", s)
        body = re.sub(r"^-\s*(\(\w+\))?\s*((?:[^\"':]*[=<>\w)]\s*:)(?=\s|$))?", "", s).strip() if s.startswith("-") else s
        if len(body.split()) < 3 or body.startswith("~") or body.startswith("->"):
            continue
        owner = base if base and (knot == base or knot.startswith(base + "_")) else knot
        out.append((no, knot, cast_of(places, twelve, owner, tags), body))
    return out


MOOD_TAG = re.compile(r"\s*# mood:[^#\n]*")


def main():
    if len(sys.argv) < 3 or sys.argv[1] not in ("list", "apply"):
        print(__doc__); return
    path = sys.argv[2]
    if sys.argv[1] == "list":
        last = None
        for no, knot, cast, body in paragraphs(path):
            if knot != last:
                print("\n== %s   people: %s" % (knot, ", ".join("%d %s (%s)" % (i, c["name"], c["g"]) for i, c in enumerate(cast)) or "nobody but you"))
                last = knot
            fe = feelings(whole(body), cast)
            print("%d [%s] %s" % (no, " ".join("%s=%s" % kv for kv in sorted(fe.items())), body))
        return
    # apply: lines "<line number> you=fear 0=cold"; a line without moods clears the tag
    keys = set(re.findall(r'^\t"(\w+)": \{', open(os.path.join(ROOT, "project", "scripts", "core", "mood.gd"), encoding="utf8").read(), re.M))
    lines = open(path, encoding="utf8").read().split("\n")
    ok = {no: len(cast) for no, _, cast, _ in paragraphs(path)}
    n, bad = 0, []
    for ln in open(sys.argv[3], encoding="utf8"):
        w = ln.split("#")[0].split()
        if not w:
            continue
        no = int(w[0])
        pairs = [x.split("=") for x in w[1:]]
        if no not in ok or any(len(p) != 2 or p[1] not in keys or not (p[0] == "you" or p[0].isdigit() and int(p[0]) < max(ok[no], 1)) for p in pairs):
            bad.append(ln.strip()); continue
        lines[no - 1] = MOOD_TAG.sub("", lines[no - 1]).rstrip()
        if pairs:
            lines[no - 1] += " # mood: " + ", ".join("%s=%s" % tuple(p) for p in pairs)
            n += 1
    open(path, "w", encoding="utf8").write("\n".join(lines))
    print("%d of %d paragraphs have a mood; refused: %d" % (n, len(ok), len(bad)))
    for b in bad[:20]:
        print("  ?", b)


main()
