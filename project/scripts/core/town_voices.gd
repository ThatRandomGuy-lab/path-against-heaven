class_name TownVoices
extends RefCounted
## DESIGN/41 §1 (L7): how the places beyond the Qinghe Kingdom speak. A place that is not listed here uses the lines in Town.
## HELLO and FIRST go by nature (Town.TRAITS), WORRY by what is happening, ROOM is what you see when you open a menu.

const HELLO := {
	"hunters_camp": {
		"kind": ["\"You're back, and you're in one piece! Heaven be thanked. There's soup in the pot, Immortal Master.\"", "\"Sit with your back to the fire, not with your face, or you'll be blind when you look into the forest. Somebody taught me that, and it saved my life.\""],
		"gruff": ["A nod, and no word. Then, after a while: \"Good that you're here. It'll be a long night.\"", "\"You make too much noise when you walk. I heard you from the stream.\" It is not meant as an insult. It is good advice."],
		"nosy": ["\"Well? What did you kill? Show me! Let me see the teeth!\"", "\"Did you see the tracks at the stream, Immortal Master? Three toes, and as long as my arm! What is it, what do you think?\""],
		"shy": ["A quick look at your hands and your sleeves, to see if there is blood on them. \"I'm glad that you've come back,\" says a very quiet voice.", "\"I've kept a place at the fire free. For you, I mean. If you want it, Immortal Master.\""],
		"merry": ["\"Ha! The forest has spat you out again! You must taste terrible!\"", "\"Drink with me, Immortal Master! Nobody has died today, and we have to celebrate that!\""],
		"proud": ["\"This week I brought down a boar with a single arrow. Ask anybody here! Everybody saw it.\"", "\"Others have to drink their courage in the lodge. I've never needed any wine for it.\" The chin goes up. Then there is a nod for you, as between equals."],
	},
}
const FIRST := {
	"hunters_camp": {
		"kind": "\"You've come through the forest all alone? Sit down at the fire and get warm, Immortal Master. Nobody here will ask you where you come from.\"",
		"gruff": "\"Shut the gate behind you.\" A scarred hand points at the forest. \"Whatever follows you in will eat all of us, not only you.\"",
		"nosy": "\"There's fresh blood on your boots! Is it yours, or a wolf's? Which way did you come? How many of them did you see?\"",
		"shy": "A hand goes to the knife, and then quickly away from it. \"Forgive me, Immortal Master! You came so quietly. Out here, whatever comes quietly has teeth.\"",
		"merry": "\"A guest with two arms and two legs! We don't see that every day out here! Come in, come in, the meat's still hot!\"",
		"proud": "\"I've seen many cultivators come through this gate, and the wolves weren't afraid of any of them. I bow to nobody. But I share my fire with everybody.\"",
	},
}
## cause -> lines. The first cause that is true today is spoken of (see `cause`).
const WORRY := {
	"hunters_camp": {
		"burned": ["\"The fire took the lodge and half of our furs, and in the same night the wolves came for the meat. But the fence held, Immortal Master. We're building everything up again.\""],
		"tide": ["\"The tide's here! Nobody goes out alone, and nobody takes off his boots at night. Do you hear that drumming? That isn't thunder. Those are hooves.\"", "\"They've been running past our fence for days, boars and wolves side by side, and they don't even look at each other. What can be so terrible that it drives them all out?\""],
		"tide_soon": ["\"The birds are gone, and so are the deer. I've seen that twice in my life. In a few weeks we'll have a beast tide.\"", "\"We're sharpening every stake in the fence. We don't do that for nothing, Immortal Master.\""],
		"raid": ["\"The red robes are hunting in the kingdom again. They don't come to us. We've got nothing that they want, and we shoot first.\"", "\"Yesterday a family came out of the forest, barefoot. They walked past the wolves for four days, because they're more afraid of the Xuesha Sect.\""],
		"day": ["\"This month nobody draws a bow. The White Stag is walking, and whoever sheds blood in these nights doesn't come home again.\"", "\"I've seen it once, between the birches, as white as the moon. It looked at me, and I heard the voice of my dead brother. I've never told anybody what he said.\""],
		"day_soon": ["\"Next month the White Stag walks. Unstring your bow in time, Immortal Master, or the whole camp will be angry with you.\""],
		"winter": ["\"In winter they come right up to the fence at night. Hunger makes them clever.\"", "\"Every winter we lose some people, and most of them aren't bitten. They freeze. Don't fall asleep outside, Immortal Master, not even for an hour!\""],
	},
}
const ROOM := {
	"qingxu_sect": TownSects.ROOM.qingxu_sect,
	"hunters_camp": {
		"tavern": "The lodge is built of whole tree trunks, and it smells of smoke, wet fur and roast boar. Men and women with scars look up from their cups. They look at your weapon first, then at your hands, and only then at your face.",
		"clinic": "It is warm in the tent, and the bundles of herbs hang so low that you have to bend your head. On the hides in the corner lies a hunter with a bandaged chest. His breath is quiet, and that is a good sign.",
		"gate": "The gate is made of whole trunks, and deep scratches run across the wood, higher than a man can reach. One path goes to the Forest Edge, two days away, and another one to the Spirit Spring. A narrow game trail begins right behind the fence.",
		"nobody": "Everybody is out today. An old dog lies across the doorstep, and it does not take its eyes off you.",
		"tower": "You climb forty rungs. Up here the wind smells of resin, and the forest goes on to the edge of the sky, dark green, without a road and without a light. The captain of the watch puts a hand on the bell and tells you what the watch has seen.",
		"shrine": "Two tusks, taller than a man, lean together like a gate. Between them stands the skull of a beast that nobody can name. The hunters lay a bone here for everything that they kill, and the pile is older than the camp.",
	},
}

static func room(loc: String, place: String, other := "") -> String:
	return (ROOM.get(loc, {}) as Dictionary).get(place, other)

## What everybody in the town thinks of today ("" = nothing special).
static func cause(l: Life) -> String:
	if World.burned(l, l.c.location):
		return "burned"
	if World.tide_active(l):
		return "tide"
	if World.raid_active(l):
		return "raid"
	if World.tide_rumoured(l):
		return "tide_soon"
	for id in GreatDays.LIST:   # its month, and the month before
		if String(GreatDays.LIST[id].region) == String(l.here().get("region", "")):
			var to := posmod(int(GreatDays.LIST[id].month) - GreatDays.month_of(l.c.day), 12)
			if to <= 1:
				return "day" if to == 0 else "day_soon"
	return "winter" if GreatDays.month_of(l.c.day) >= 9 else ""

static func worry(l: Life, h: int) -> String:
	var lines: Array = (WORRY.get(l.c.location, {}) as Dictionary).get(cause(l), [])
	return "" if lines.is_empty() else lines[h % lines.size()]
