class_name TownSects
extends RefCounted
## DESIGN/41 §1 (L7): the three sects as places you click. What stands where, what a building opens (`covers`: the seal of the
## old page's button -> the building behind which it lies now) and how the halls look from inside. The menus: SectMenus.

const COVERS := {"宗": "s_store", "任": "s_tasks", "丹": "s_craft", "武": "s_ring", "榜": "s_ring", "门": "s_hall", "人": "s_hall", "修": "s_hall", "考": "s_gate", "客": "s_gate", "血": "s_rite"}

const QINGXU := {
	"art": "res://art/towns/qingxu_sect.jpg", "folk": [], "shut": [], "covers": COVERS,
	"spots": [["s_hall", "xu_hall", 1040, 500, 0.4], ["s_library", "xu_library", 1530, 494, 0.5],
		["s_craft", "xu_craft", 300, 716, 0.44], ["s_rite", "xu_bell", 680, 712, 0.42], ["s_tasks", "xu_tasks", 1350, 718, 0.42], ["s_store", "xu_store", 1730, 716, 0.44],
		["s_cave", "xu_cave", 200, 968, 0.6], ["s_gate", "xu_gate", 1040, 976, 0.66], ["s_ring", "xu_ring", 1560, 962, 0.62]],
	"front": [{"p": "fx_mist", "at": [500, 640], "s": [1.6, 0.5], "a": 0.35, "move": "drift"}, {"p": "fx_mist", "at": [1500, 560], "s": [1.5, 0.4], "a": 0.3, "move": "drift"}, {"p": "fx_leaves", "at": [960, 1080], "s": [2.4, 1.2], "a": 0.5, "move": "fall"}],
	"names": {"s_hall": "Qingxu Hall", "s_library": "Sutra library", "s_craft": "Pill Hall and forge", "s_rite": "The old bell", "s_tasks": "Mission Hall", "s_store": "Treasure Pavilion",
		"s_cave": "Cave abodes", "s_ring": "Fighting ground", "s_gate": "Mountain gate"},
}

## What you see when you enter a hall. "shut" = what an outsider hears.
const ROOM := {
	"qingxu_sect": {
		"s_hall": "Rain has come through the roof of Qingxu Hall, and five wooden bowls stand on the floor to catch it. The statue of the founder is black with old incense. Disciples in washed-out robes bow before it, and they speak in low voices.",
		"s_tasks": "A steward sits behind a long table with a broken leg. On the wall behind him hang the notices.",
		"s_store": "The shelves of the Treasure Pavilion are long, and most of them are empty. A single guard sits beside the door with a sword across his knees.",
		"s_craft": "Two furnaces stand in the Pill Hall, and only one of them is burning. In the yard behind it somebody is beating on an anvil that has a crack from one end to the other. Bundles of herbs from the terraces hang over your head.",
		"s_library": "Three thousand books are left of the hundred thousand that the Qingxu Sect once owned. The librarian knows every one of them, and he follows your hands with his eyes. Through a hole in the roof a beam of sunlight falls on the reading table.",
		"s_ring": "The stones of the fighting ground are cracked, but no weed grows between them. A dozen disciples stand around the ring in the morning sun, and two of them are crossing swords. When one of them falls, the others help him up.",
		"s_cave": "The cave abodes of the disciples lie side by side in the rock, and moss grows on their doors. It is quiet here. Only the water drips.",
		"s_gate": "The gate has stood here for two thousand years, and the green tiles fall from it one by one. A stone stair of nine hundred steps leads down into the valley.",
		"s_rite": "The bell is older than the hall, and its rim is green. Nobody can read the signs on it any more. The old people say that it was cast in the year in which the Three Saints parted.",
		"shut": "A disciple steps into your way and cups his fists. \"Forgive me, Fellow Daoist. This place is only for the people of the Qingxu Sect.\"",
	},
}
## Ten days with the books: two memories for each mountain.
const READ := {
	"qingxu_sect": ["For ten days you read about the breath of plants. It seems to be a book for gardeners. On the eighth day you suddenly understand that it has been speaking of your own meridians the whole time, and your heart begins to pound.",
		"Most of the pages are eaten by worms, and you have to guess every second line. You are close to giving up. Then you notice that you remember every word that you had to find by yourself."],
}
## The custom of the mountain: [how it goes, how it goes when you are hurt, the words on the button]
const RITE := {
	"qingxu_sect": ["You pull back the heavy beam and let it go. The voice of the bell rolls over the terraces, and in the gardens everybody puts down his tools and is silent. You listen until the last sound has died away. Your heart has not been so quiet for a long time.", "",
		"Strike the evening bell, and listen until it is silent — a day (Dao Heart)"],
}
