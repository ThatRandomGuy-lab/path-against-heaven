class_name SoulsText
extends RefCounted
## DESIGN/34: what the cultivators of the world say, and how the world tells of them. Style: DESIGN/30 Part 0.

const RISE := [
	"%s has broken through to %s! For three days the clouds above the mountain glowed.",
	"%s has stepped into %s. Old friends have come from far away to bring presents.",
	"Thunder rolled out of a clear sky, and then a door opened: %s has reached %s.",
	"%s has succeeded where so many fail, and has reached %s.",
	"%s went into seclusion as one person and has come out as another: %s!",
	"The heavenly lightning fell three times, and three times %s stood up again. That is how one reaches %s.",
]
const FAIL := [
	"%s has failed at the gate of %s, and was carried out of the cave covered in blood.",
	"The tribulation of %s has ended badly. The way to %s is closed, for now.",
	"%s stood before %s and was thrown back. The healers have been in and out for days.",
	"People whisper that %s has failed to reach %s. Nobody dares to ask about it.",
]
const OLD_AGE := [
	"%s has died at the age of %d. The lamp of life simply went out.",
	"%s has died in seclusion, %d years old. The disciples found a peaceful face.",
	"After %s had waited in vain for the next breakthrough, death came at the age of %d.",
]
# DESIGN: every line takes the name first; OLD_AGE lines take the age second
const DEATH := [
	"%s is dead. The cause was %s.",
	"The soul lamp of %s has gone out. People speak of %s.",
	"%s will not come home. It was %s.",
]

## Greetings by the strongest side of a nature: [first meeting, later].
const HELLO := {
	"righteous": ["\"I greet you, fellow Daoist. If you walk the righteous path, we have nothing to fear from each other.\"", "\"Fellow Daoist! It is good to see an honest face.\""],
	"ruthless": ["Cold eyes measure you from head to foot. \"Say what you want. I have no time for the weak.\"", "\"You are still alive,\" comes the answer. It almost sounds like praise."],
	"calm": ["A slow, polite bow. \"Our meeting was written in Heaven's book. How may I help you, fellow Daoist?\"", "\"So we meet again,\" says a quiet voice. \"Please, sit down.\""],
	"hot": ["\"Ha! A cultivator! Which layer? Which sect? Come on, tell me!\"", "\"You! At last somebody with whom I can fight! Or drink. Both are fine with me!\""],
	"honest": ["\"I do not know you, so I will be careful. Please do not take it as an insult.\"", "\"I am glad that you are here. I say so because it is true.\""],
	"cunning": ["A smile, and a bow that is a little too deep. \"What a lucky day. I have heard so much about you.\"", "\"My dear friend! I was just thinking of you.\" The smile does not reach the eyes."],
	"proud": ["\"You may speak to me,\" you hear, after a long silence.", "\"Ah. You.\" A short nod, as one gives it to people who are not quite worthless."],
	"humble": ["A deep bow. \"This one is nobody. How can I be of use to you, fellow Daoist?\"", "\"You still remember me?\" Two hands do not know where to hide. \"What an honour!\""],
	"loyal": ["\"I greet you. My sword belongs to my own people, but I drink with every honest stranger.\"", "\"You kept your word and came back. I do not forget such things.\""],
	"free": ["\"No master, no worries!\" A gourd of wine is held out to you. \"Drink, before the wind blows us apart again.\"", "\"The road has brought us together again! It must like us.\""],
}
## Somebody a whole realm above you.
const HIGH := ["The pressure of a higher realm lies on your shoulders, and you find it hard to breathe. \"A junior,\" says the voice. \"Speak quickly.\"",
	"You bow deeply, for this person could kill you with one finger. \"You have manners,\" you hear. \"What is it?\""]
## Somebody a whole realm below you.
const LOW := ["\"This junior greets the Senior!\" The forehead nearly touches the ground, and the voice trembles.", "All colour leaves the face in front of you. \"Senior! How may this junior serve you?\""]

## What they are doing, and why.
const GOAL := {
	"train": ["\"I train from morning to night. In this world the weak are not asked for their opinion.\"", "\"Every day I take one step. Others fly, and I walk. But I do not stop.\"", "\"My meridians burn, so I am on the right road. One more month, perhaps two.\""],
	"break": ["\"I stand before the wall. Tomorrow I will strike it with everything I have.\"", "\"My bar is full. If you hear thunder, pray for me.\""],
	"earn": ["\"I need spirit stones, and many of them. Without the pill I will die at the same wall as my master.\"", "\"I guard caravans, I hunt, I carry letters. Pride does not buy a Foundation Pill.\"", "\"Do you know what such a pill costs? I have been saving for eleven years.\""],
	"travel": ["\"I am on the road. Fortune does not knock at a closed door.\"", "\"Somewhere out there lies the encounter that Heaven has prepared for me. I only have to find it before somebody else does.\"", "\"In my cave I learned nothing for three years. On this road I learned something in three days.\""],
	"heal": ["\"Do not ask how it happened.\" A hand is pressed to a bandaged side. \"I will live. That is enough for now.\"", "\"The wound is deep, and healing pills are dear. So I sit in the sun and I am patient.\""],
	"flee": ["\"My home is no longer safe. I am strong enough to run, and not strong enough to stay.\"", "\"They came at night. I took my sword and my mother's comb, and I ran.\""],
	"live": ["\"I can count my years on my fingers now. If I do not break through soon, I will be a grave with a pretty stone.\"", "\"When I was young, I wasted ten years on wine. What would I give for them today!\""],
	"task": ["\"I am on a task. If I stand here for long, I will have to run later.\"", "\"The order was clear. The road was not. But I will bring it to an end.\""],
	"revenge": ["\"There is somebody to whom I owe a visit. A cultivator's revenge is not late after ten years.\"", "\"I sharpen my sword every evening, and with every stroke I say a name.\""],
	"befriend": ["\"I have been alone in my cave for too long. Today I only want to hear human voices.\"", "\"Power is good. But who will burn incense for you if you have no friends?\""],
}
## For those who gave up after three failures.
const STUCK := ["\"Three times I have stood before that wall, and three times it threw me back. I no longer hear it calling.\"", "\"I will not go further than this. It took me many years to say so without weeping.\""]

## Before a fight in the ring.
const CHALLENGE := {
	"proud": "\"You?\" The chin goes up. \"I had hoped for a real opponent. Do not lie down too quickly, the people have paid for their seats.\"",
	"humble": "A deep bow. \"This one is not worthy to fight you. Please teach me something today.\"",
	"hot": "\"At last!\" Two fists crash together, and the crowd howls. \"Do not hold back, or I will be angry!\"",
	"calm": "\"May the better one win,\" says a quiet voice. The breath is slow and deep. This one has already begun to fight.",
	"cunning": "\"I heard that your left side is still weak from your last fight.\" A friendly smile. \"Or did I hear wrongly?\"",
	"ruthless": "No word, no bow. Only two eyes that are already looking for the place where it will hurt most.",
}

static func challenge(p: Dictionary, _l: Life) -> String:
	return CHALLENGE.get(Souls.leaning(p), "\"I greet you,\" says %s, and cups both fists. \"Let us give the elders something to remember!\"" % p.name)

static func pick(list: Array, p: Dictionary, day: float) -> String:
	return list[absi(hash("%s|%.1f" % [p.id, day])) % list.size()]

## What you are to each other, as far as it changes a greeting: "love", "child", "parent", "kin", "enemy", "friend" or "".
static func tie(l: Life, p: Dictionary) -> String:
	if Love.bond(p) != "":
		return "love"
	var w := Kin.word(l, p.id, "me")
	if w != "":
		return "child" if w in ["son", "daughter", "stepson", "stepdaughter"] else "parent" if w in ["father", "mother", "stepfather", "stepmother"] else "kin"
	if Bonds.grudge(p, "me", l.c.day) >= 2:
		return "enemy"
	return "friend" if Bonds.opinion(l, p) >= 40.0 else "known" if Bonds.opinion(l, p) >= 18.0 else ""

const NEAR := {
	"love": ["\"There you are.\" Two words, and the whole face lights up. A hand reaches out and straightens your collar, although nothing is wrong with it.", "\"I dreamed that you would come today,\" you hear. \"No, that is a lie. I dream it every night.\"", "\"You are late.\" It is meant to sound stern. It does not last as long as one breath.",
		"\"Have you eaten?\" And before you can answer, there is a bowl in your hands."],
	"child": ["\"You did not write that you were coming!\" Then two strong arms are around you, and for a moment nobody is a cultivator.", "\"Look what I can do now!\" Even at this age it still comes out before the greeting.", "\"You look tired. Do you sleep enough?\" You wonder when the two of you changed places."],
	"parent": ["\"You have grown thin.\" You have not. It has been said at every meeting since you could walk.", "\"Come in, come in! Shoes off.\" The tea is already on the table, as if somebody had known.", "Two eyes look you over from head to foot, and count your fingers. \"Good,\" you hear at last. \"All of them.\""],
	"kin": ["\"Family!\" The word is spoken with half a sigh and half a laugh.", "\"At the last New Year you still owed me a jar of wine,\" is the first thing you hear. It is a good beginning."],
	"friend": ["\"Finally somebody with whom one can talk!\" A bench is pushed towards you with one foot.", "\"You! I was thinking of you only yesterday.\" A slap on your shoulder, hard enough to knock over an ox.", "\"Sit down. No, not there, that one wobbles. Here.\" You have known each other long enough to leave out the bows."],
	"known": ["\"I remember you,\" you hear, and both fists are cupped. \"I have not forgotten what you did.\"", "A nod, and then a real smile. \"Fellow Daoist. It is good to see a face I know.\""],
	"enemy": ["The talk stops when you come nearer. \"You have courage,\" somebody says coldly. \"Or no memory.\"", "Two eyes rest on you without a blink, and a hand rests on a weapon. \"Say what you want, and go.\""],
}

static func talk(l: Life, p: Dictionary, first: bool) -> Array:
	var out := []
	var gap := int(p.realm) - l.c.realm
	var h := absi(hash("%s|%d" % [p.id, floori(l.c.day / 3.0)]))
	var t := tie(l, p)
	if t != "":
		out.append(NEAR[t][h % (NEAR[t] as Array).size()])
		first = first and t == ""
	elif gap >= 1:
		out.append(HIGH[h % 2])
	elif gap <= -1:
		out.append(LOW[h % 2])
	else:
		out.append(HELLO[Souls.leaning(p)][0 if first else 1])
	if first:
		out.append("You learn the name: %s, %s, %s." % [p.name, Souls.title(p).to_lower() if p.sect == "" else Souls.title(p), Souls.shown(p)])
	if t == "enemy":
		return out
	if p.goal.id == "with":
		out.append(["\"Where are we going today?\"", "\"My feet hurt,\" you hear, \"but I would not want to be anywhere else.\"", "\"If we meet beasts, the left one is mine.\""][h % 3])
	elif int(p.fails) >= 3 and String(p.goal.id) in ["train", "travel", "befriend"]:
		out.append(STUCK[(h / 2) % STUCK.size()])
	else:
		var g: Array = GOAL[p.goal.id]
		out.append(g[(h / 2) % g.size()])
	return out

## The face that goes with it.
static func face(l: Life, p: Dictionary) -> String:
	var gap := int(p.realm) - l.c.realm
	match tie(l, p):
		"love": return "hurt" if float(p.inj) > 60.0 else "love" if Love.heart(p) >= 60.0 else "warm"
		"child", "parent": return "warm"
		"kin", "friend", "known": return "tired" if float(p.inj) > 60.0 else "smile"
		"enemy": return "angry" if int(p.nat[1]) < 0 else "cold"
	if gap <= -1:
		return "fear"
	if float(p.inj) > 0.0:
		return "hurt" if float(p.inj) > 60.0 else "tired"
	if String(p.goal.id) == "live" or int(p.fails) >= 3:
		return "sad"
	return {"righteous": "calm", "ruthless": "cold", "calm": "calm", "hot": "smile", "honest": "calm", "cunning": "sneer", "proud": "proud", "humble": "shy", "loyal": "smile", "free": "joy"}[Souls.leaning(p)]

const GOAL_TEXT := {"train": "Trains every day.", "break": "Prepares for a breakthrough.", "earn": "Earns spirit stones.", "travel": "Travels.", "heal": "Recovers from wounds.",
	"flee": "Has fled from home.", "live": "Fights against the end of life.", "befriend": "Looks for company.", "revenge": "Seeks revenge.", "with": "Travels with you.", "task": "Is on a task for the sect."}

## The biography: a few lines.
static func life(p: Dictionary, day: float) -> Array:
	var out := []
	for b in p.bio:
		out.append("At %d: %s." % [floori((float(b[0]) - float(p.born)) / Cultivation.DAYS_PER_YEAR), b[1]])
	return out
