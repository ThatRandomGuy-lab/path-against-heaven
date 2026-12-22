// M1b.2c 2.2: the three secret realms 秘境 (DESIGN/15 §6, names in DESIGN/16).
// Each is played from its location's Enter button (trigger "realm"; the director never picks these).
// realm_stage(id) = trials and guardians already passed. A guardian that beats you throws you out injured,
// and you continue from that guardian next time. realm_first(id) = the inheritance is still waiting;
// realm_clear(id) closes the realm for a year, after which it reopens with a smaller reward.
// Trials are stat- or talent-gated, and always have a harder way through.
// DESIGN/32: each realm shows traces of one disciple (Gu Yunshan, Luo Xuanyin, Han Lie). The hero only half
// recognises them; keep_sword, keep_mirror and keep_lamp in story.ink give the answers and the keepsakes.

// ================================================================ Ancient Shrine Secret Realm 古祠秘境
=== realm_shrine ===
# id: realm_shrine
# title: Ancient Shrine Secret Realm
# trigger: realm
# location: ancient_shrine
# cg: ev_realm_shrine
# kind: realm
{realm_first("ancient_shrine"): -> realm_shrine_go | -> realm_shrine_reopened}

=== realm_shrine_go ===
{realm_stage("ancient_shrine") > 0: You climb the mossy steps again, and the way that you opened is still open.}
{
- realm_stage("ancient_shrine") == 0: -> realm_shrine_court
- realm_stage("ancient_shrine") == 1: -> realm_shrine_door
- else: -> realm_shrine_keeper
}

=== realm_shrine_court ===
In the hills of Qinghe, mossy steps lead up to a shrine that belongs to no village and no god. A great inheritance is said to lie inside, and few who went to look for it came home. # mood: you=awe
In the middle of the courtyard two footprints have been worn deep into the stone, the left one deeper than the right. Somebody took the same step here, day after day, for many years. Your heart beats faster, and you do not know why. Then two iron-hide boars rise from the old offering pool and lower their heads. # mood: you=surprise
+ [§fate:two boars, and a door beyond them§Draw your weapon] -> realm_shrine_court_fight
+ {talent("ethereal")} [Send your soul ahead to scout the shrine (Ethereal Soul Body)]
    Your soul drifts over the courtyard and into the hall. Behind a fallen screen it finds a side door that the boars cannot see from their pool. You walk around them in the shadow of the wall. # mood: you=closed
    ~ realm_pass("ancient_shrine", 1)
    -> realm_shrine_door
+ [Leave them to their mud, for now] You walk backwards down the steps, and their small red eyes follow you all the way. -> END

=== realm_shrine_court_fight ===
The ground shakes, and the bigger boar is upon you before you have found your footing. # fight: realm_shrine_boars # mood: you=shock
{won:
    The second boar crashes into the offering pool and does not get up again. In the silence you hear a faint chime behind the doors of the hall, like a bell that is struck under water. # mood: you=surprise
    ~ realm_pass("ancient_shrine", 1)
    -> realm_shrine_door
- else:
    The boars drive you down the steps and out of the courtyard, and every breath hurts. You will have to come back when your ribs have healed. # mood: you=pain
    ~ injure(10)
    -> END
}

=== realm_shrine_door ===
The doors of the hall have no handle and no lock. A riddle has been cut into the wood with a knife. The strokes are deep and crooked, the writing of somebody who learned his letters late, and for one breath you are certain that you have seen this clumsy hand before. # mood: you=think
"I have no mouth, yet I answer every prayer. I have no feet, yet I walk into every house. Feed me and I live. Give me water and I die." # mood: you=doubt
+ {attr("comprehension") >= 22} [Answer the riddle (Comprehension 22)]
    "Incense fire," you say. One after another the characters begin to glow like embers, and the doors swing open without a sound. Whoever built this place asked nothing of his guests but a little incense, and the thought moves something in your own understanding. # mood: you=moved
    ~ insight(0.2)
    -> realm_shrine_door_open
+ {attr("comprehension") < 22} [§lock:Comprehension 22§Answer the riddle]
+ {talent("truth_eye")} [Look through the riddle with your Truth-Seeing Eye]
    Your Truth-Seeing Eye finds the answer burned deep into the grain of the wood. The doors are waiting for a single word. "Fire," you say, and they open. # mood: you=resolve
    ~ insight(0.1)
    -> realm_shrine_door_open
+ {attr("body") >= 22} [Force the doors (Body 22)]
    You set your shoulder against the wood and push until the old bar inside breaks with a loud crack. A dry wind comes out of the dark, and it smells of incense that burned down long ago. # mood: you=surprise
    -> realm_shrine_door_open
+ {attr("body") < 22} [§lock:Body 22§Force the doors]
+ [Sit before the door until the answer comes (10 days)]
    For ten days you sit before the riddle, and at night you light a little incense to keep yourself company. On the tenth night you look at its glowing tip, and suddenly you understand. "Fire," you whisper, and the doors open. # mood: you=joy
    ~ wait(10)
    -> realm_shrine_door_open
+ [Leave and think on it] The riddle has waited here since ancient times, and it will wait a little longer for you. -> END

=== realm_shrine_door_open ===
~ realm_pass("ancient_shrine", 2)
-> realm_shrine_keeper

=== realm_shrine_keeper ===
The hall is a small sealed world, far larger than the shrine outside, and an old pine grows out of its floor. Under the pine two rogue cultivators are eating from the offering plates. The sight makes you angrier than you can explain. # mood: you=angry
"I am the keeper of this shrine," the older one declares, and he wipes his beard. "The fee for visitors is everything that they carry." # mood: you=cold
+ [Pay with your sword instead] -> realm_shrine_keeper_fight
+ [Back out quietly] "Look how fast that one can run!" they shout, and their laughter follows you down the steps. -> END

=== realm_shrine_keeper_fight ===
"You are courting death!" roars the false keeper, and he and his sworn brother come at you from both sides. # fight: realm_shrine_keeper # mood: you=rage
{won:
    -> realm_shrine_inheritance
- else:
    The false keeper throws you through the doors and down the steps. "Come back when you have grown some teeth!" he shouts after you. You lie in the moss, and shame burns hotter than your wounds. # mood: you=shame
    ~ injure(18)
    -> END
}

=== realm_shrine_inheritance ===
In the pine hangs a single red fruit, as warm as a glowing coal. It is a Sun-Flame Fruit, full of pure yang fire, and somebody whose meridians are cursed with yin would give a whole sect for it. On the altar stand a jade box and a pouch of spirit stones, left for the one who comes after. # mood: you=smile
Above them hangs a memorial tablet, and there is no name on it. Somebody has set his knife to the wood for the first stroke, and then he has not dared to go on. In your chest the gem beats once, slowly and heavily. # mood: you=think
~ give("sun_flame_fruit", 1)
~ give("foundation_pill", 1)
~ money(150)
~ log("Cleared the Ancient Shrine Secret Realm and took the Sun-Flame Fruit from its pine. The tablet above the altar has no name.")
~ realm_clear("ancient_shrine")
When you step back into the courtyard, the doors of the hall close behind you. They will not open again for a year. # mood: you=calm
-> END

=== realm_shrine_reopened ===
A year has passed, and the doors of the shrine stand open again. The pine has borne another fruit, smaller and paler, and new boars have taken the offering pool. The tablet above the altar is still empty. # mood: you=surprise
+ [Clear the courtyard] -> realm_shrine_reopened_fight
+ [Not today] -> END

=== realm_shrine_reopened_fight ===
The boars lower their heads and charge across the flagstones. # fight: realm_shrine_boars # mood: you=resolve
{won:
    The pale fruit is no Sun-Flame Fruit, but the fire in it warms your meridians. Some pilgrim has laid fresh spirit stones on the altar, although he cannot have known to whom he was praying. You take them, and you leave a stick of burning incense in their place. # mood: you=warm
    ~ money(80)
    ~ insight(0.08)
    ~ give("tempering_herbs", 2)
    ~ realm_clear("ancient_shrine")
- else:
    ~ injure(10)
    This year the boars keep their pool, and you limp home through the hills. # mood: you=tired
}
-> END

// ================================================================ Fallen Immortal's Cave Abode 陨仙洞府
=== realm_abode ===
# id: realm_abode
# title: Fallen Immortal's Cave Abode
# trigger: realm
# location: fallen_abode
# cg: ev_realm_abode
# kind: realm
{realm_first("fallen_abode"): -> realm_abode_go | -> realm_abode_reopened}

=== realm_abode_go ===
{realm_stage("fallen_abode") > 0: The rubble lies as you left it, and you climb in again.}
{
- realm_stage("fallen_abode") == 0: -> realm_abode_rubble
- realm_stage("fallen_abode") == 1: -> realm_abode_corridor
- realm_stage("fallen_abode") == 2: -> realm_abode_door
- else: -> realm_abode_puppet
}

=== realm_abode_rubble ===
High above Rockfall Ravine lies the cave abode of somebody whom the people call the Fallen Immortal. Nobody remembers the true name. A landslide has buried half of the entrance, and in the gap two stone-arm spirit apes have dug their den. # mood: you=think
The bigger one rises to its full height, with a boulder in each hand, and its roar shakes the dust from the rocks. # mood: you=shock
+ [Fight your way in] -> realm_abode_rubble_fight
+ [Come back another day] -> END

=== realm_abode_rubble_fight ===
The first boulder is already flying towards your head. # fight: realm_abode_apes # mood: you=fear
{won:
    The apes flee up the ravine. Behind their den stands a tall door carved with clouds and stars, and its seal still glows with blue light. You draw a cold breath. The master of this place has been gone for ages, but the formations are still awake. # mood: you=awe
    ~ realm_pass("fallen_abode", 1)
    -> realm_abode_corridor
- else:
    A boulder strikes you in the chest, and the slope does the rest. When you wake up at the bottom of the ravine, it is already dark. # mood: you=pain
    ~ injure(12)
    -> END
}

=== realm_abode_corridor ===
Behind the door a long corridor leads into the mountain. Here and there a tile in the floor stands a little higher than the others, and next to one of them lie the bones of a treasure hunter. # mood: you=doubt
+ {attr("divine_sense") >= 22} [Sweep the corridor with your Divine Sense (Divine Sense 22)]
    Your divine sense finds a pressure formation under every third tile. You walk from one safe stone to the next, and nothing moves. # mood: you=calm
    -> realm_abode_corridor_done
+ {attr("divine_sense") < 22} [§lock:Divine Sense 22§Sweep the corridor with your divine sense]
+ {talent("truth_eye") or talent("heaven_eye") or talent("ethereal")} [{talent("ethereal"): Send your soul down the corridor first|Read the formation with your eyes}]
    The lines of the formation glow under the tiles, as clear to you as ink on paper. You step between them, and nothing moves. # mood: you=smile
    -> realm_abode_corridor_done
+ [Walk it and trust your reflexes]
    The third tile sinks under your foot, and stone needles shoot out of the walls! Most of them miss you, and the rest burn like fire in your arm and your side. # mood: you=pain
    ~ injure(15)
    -> realm_abode_corridor_done
+ [Turn back] -> END

=== realm_abode_corridor_done ===
~ realm_pass("fallen_abode", 2)
-> realm_abode_door

=== realm_abode_door ===
At the end of the corridor you pass a small room without a door. Treasure hunters have emptied this whole abode, but they left this room alone, because there is nothing in it but numbers. Star charts cover all four walls in a small and impatient hand. Near the floor the ink ends, and the last lines have been scratched into the bare stone. # mood: you=think
A shiver runs down your back. You have the strange feeling that somebody with this handwriting once told you that you were wrong. # mood: you=fear
Ahead of you a round stone door, as wide as a cart, closes the way. Beside it a low crawlway leads into the dark. # mood: you=think
+ {attr("body") >= 25} [Roll the stone door aside (Body 25)]
    You push until black spots dance before your eyes, and the door grinds open. Behind it lies a storeroom where almost everything has turned to dust. But one jade case is still sealed, and in it lies a piece of Soul-Nourishing Jade, worth about three hundred spirit stones. # mood: you=joy
    ~ give("soul_jade", 1)
    -> realm_abode_door_done
+ {attr("body") < 25} [§lock:Body 25§Roll the stone door aside]
+ [Take the crawlway around it (5 days)]
    For five days you crawl on your stomach through the inside of the mountain, before the crawlway lets you out on the other side. You will never know what was behind the door. # mood: you=tired
    ~ wait(5)
    -> realm_abode_door_done
+ [Turn back] -> END

=== realm_abode_door_done ===
~ realm_pass("fallen_abode", 3)
-> realm_abode_puppet

=== realm_abode_puppet ===
In the last chamber a skeleton in a rotten robe sits with its face to the wall. The dead man copied the numbers from the small room, again and again, until there was no space left on the stone. # mood: you=sad
Between you and him stands a bronze puppet as tall as the door. Its eyes light up, and its pressure makes your knees bend. # mood: you=shock
+ [Face the guardian] -> realm_abode_puppet_fight
+ [Retreat] The puppet does not follow you, but its burning eyes do. -> END

=== realm_abode_puppet_fight ===
The whole chamber trembles when the puppet takes its first step. # fight: realm_abode_puppet # mood: you=fear
{won:
    -> realm_abode_inheritance
- else:
    A bronze hand closes around your collar. The puppet carries you out into the corridor, sets you down and walks back to its post. It could have killed you, and it was told not to. # mood: you=surprise
    ~ injure(18)
    -> END
}

=== realm_abode_inheritance ===
The bronze puppet folds down onto its knees, and the light in its eyes goes out. Then a thin voice fills the chamber. It is the remnant soul of the dead man, worn down to its last thread. # mood: you=sad
"Three hundred years I have waited for somebody who could pass my door," he says. "The world calls me an immortal, little friend, but I was only a thief who found an empty cave. Then I saw the numbers on the walls, and I never left. In a whole lifetime I understood only one thing. Whoever wrote them was terribly afraid." # mood: you=moved
A jade slip floats out of his lap and into your hand. "Take my art and this cave. And if you ever understand the numbers, burn a little paper for me, and tell me." Then the bones fall to dust. # mood: you=resolve
~ temp art_name = manual("spirit")
~ gain_cave("fallen_abode", 1.3)
~ money(120)
~ log("Received the inheritance of the Fallen Immortal's Cave Abode, and now the cave is yours. Nobody knows who wrote the numbers on its walls.")
~ realm_clear("fallen_abode")
The jade slip holds {art_name}. The spirit-gathering formation of the cave abode is still turning, and from today it turns for you: Qi 1.3, a place for seclusion that many elders would envy. # mood: you=joy
-> END

=== realm_abode_reopened ===
After a year the apes have moved back into the rubble at the mouth of your cave abode. They are digging the formation stones out of the walls. # mood: you=surprise
+ [Clear them out] -> realm_abode_reopened_fight
+ [Leave them for now] -> END

=== realm_abode_reopened_fight ===
The apes beat their chests in rage and pick up stones. # fight: realm_abode_apes # mood: you=resolve
{won:
    The apes flee with loud cries. In their den you find old hides, and the spirit stones that they dug out of your walls. # mood: you=smile
    ~ money(70)
    ~ mat("Spirit Ape Hide", 2)
    ~ realm_clear("fallen_abode")
- else:
    ~ injure(10)
    This year the apes keep the entrance, and you must crawl in and out of your own home through the crawlway. # mood: you=tired
}
-> END

// ================================================================ Blood Altar Secret Realm 血坛秘境
=== realm_altar ===
# id: realm_altar
# title: Blood Altar Secret Realm
# trigger: realm
# location: blood_altar
# cg: ev_realm_altar
# kind: realm
{realm_first("blood_altar"): -> realm_altar_go | -> realm_altar_reopened}

=== realm_altar_go ===
{realm < 2 and realm_stage("blood_altar") == 0: The red mist lies on your skin like a cold hand. The guardians of this place have reached Foundation Establishment. Of those who walk in at Qi Condensation, most are carried out.}
{
- realm_stage("blood_altar") == 0: -> realm_altar_gate
- realm_stage("blood_altar") == 1: -> realm_altar_spirit
- else: -> realm_altar_keeper
}

=== realm_altar_gate ===
Deep in the Xuezhao Marsh an altar lies sunken under red mist. Every child of the marsh knows what it is for. At the edge of the mist three figures in red robes are sharpening their knives on an old gravestone. # mood: you=cold
"Look, brothers," says one of them, and there is no pity in his bloodshot eyes. "A lamb has come to the altar on its own feet." # mood: you=angry
+ [§fate:red knives in the mist§Go in anyway] -> realm_altar_gate_fight
+ {talent("ethereal")} [Send your soul through the mist to find a way around them (Ethereal Soul Body)]
    The mist is full of old souls, and they make way for you as for one of their own. Silently they point to a narrow dyke, where the three men never look. # mood: you=calm
    ~ realm_pass("blood_altar", 1)
    -> realm_altar_spirit
+ [Turn back while you can] You turn back, and their laughter follows you for a long time through the reeds. -> END

=== realm_altar_gate_fight ===
"The altar is hungry!" shouts the eldest, and three knives flash in the mist. # fight: realm_altar_cultists # mood: you=resolve
{won:
    The three of them lie still in the mud. Behind them a stair of red stone leads down into the mist. Its steps are worn like the steps of an old temple. # mood: you=calm
    ~ realm_pass("blood_altar", 1)
    -> realm_altar_spirit
- else:
    They drag you to the edge of the marsh and leave you to the leeches. It takes you until morning to crawl out of there. # mood: you=hurt
    ~ injure(25)
    -> END
}

=== realm_altar_spirit ===
At the foot of the stair stands a cracked stone basin. Red mist rises out of it, and slowly it takes on a face, twisted with hunger. It is a blood spirit, as old as the altar itself. # mood: you=surprise
"Hungry," it moans. "So hungry. What will you give?" Cold sweat runs down your back. # mood: you=fear
+ {attr("charm") >= 22} [Talk to it as a guest, not a meal (Charm 22)]
    You bow as if to an elder, and you ask for its name. The hunger leaves its face. "Nobody has asked me that since my first master," it says. "He never brought me strangers. He gave me only his own blood, night after night, and each time he asked me whether somebody had come back. Nobody had." It looks at you for a long time. "Not then." # mood: you=moved
    It shows you a niche where a later master hid a pill and a Soul Lamp of black iron, and it lets you pass. # mood: you=surprise
    ~ give("marrow_pill", 1)
    ~ give("soul_lamp", 1)
    -> realm_altar_spirit_done
+ {attr("charm") < 22} [§lock:Charm 22§Talk to it as a guest, not a meal]
+ {talent("fiend_eye") or talent("fiend_body")} [Let it see what you are]
    It looks into you, and then it screams. It has found something that is even hungrier than itself. The mist shrinks back into the basin, and nothing moves in there any more. # mood: you=terror
    -> realm_altar_spirit_done
+ [Feed it your blood]
    You open your palm over the basin. It drinks for a long time, and your lips become cold. "Enough," it whispers at last, almost with shame. The way is free, but the ground is swaying under your feet. # mood: you=pain
    ~ injure(20)
    -> realm_altar_spirit_done
+ [Back away] -> END

=== realm_altar_spirit_done ===
~ realm_pass("blood_altar", 2)
-> realm_altar_keeper

=== realm_altar_keeper ===
The altar is a huge slab of black stone, and the blood of three thousand years has dried on it. A man with a long knife and a younger adept are standing beside it. The keeper looks at you calmly from head to foot. "You are the offering," he says, "and you are late." # mood: you=cold
+ [Fight for the altar] -> realm_altar_keeper_fight
+ [Retreat up the stair] -> END

=== realm_altar_keeper_fight ===
The keeper wipes his long knife on his sleeve and steps down from the altar, and his pressure falls on your shoulders like a mountain. # fight: realm_altar_keeper # mood: you=resolve
{won:
    -> realm_altar_inheritance
- else:
    You drag yourself up the stair on your hands and knees. "Come back when you have healed," the keeper calls after you. "The altar is patient." # mood: you=hurt
    ~ injure(25)
    -> END
}

=== realm_altar_inheritance ===
Under the slab, wrapped in pale skin, lies a scroll: the Heaven-Stealing Graft Canon. It teaches how to cut a spiritual root, a physique or a bone out of one body and set it into another. Next to it lie a Soul Lamp of black iron and the pouch of the keeper. # mood: you=shock
The altar is yours now, and whoever knows the Blood Devouring Sutra can offer captives here. It would be so easy to grow strong here. Then you see the floor. In front of the slab somebody's knees have worn two hollows into the stone. A butcher does not kneel. Grief rises in your throat, and you do not know whose it is. # mood: you=sad
~ give("graft_canon", 1)
~ give("soul_lamp", 1)
~ money(200)
~ log("Took the Heaven-Stealing Graft Canon from the Blood Altar Secret Realm. Somebody once knelt before that altar for years.")
~ realm_clear("blood_altar")
Behind the altar a narrow stair leads down into the innermost hall, and the gem pulls you towards it. # mood: you=resolve
-> END

=== realm_altar_reopened ===
New cultists have found the altar, as they do every year, and they are waiting for an offering. # mood: you=cold
+ [Drive them off] -> realm_altar_reopened_fight
+ [Leave them to it] -> END

=== realm_altar_reopened_fight ===
"Another lamb!" cries one of them, and they reach for their knives. # fight: realm_altar_cultists # mood: you=resolve
{won:
    Their pouches and their pills are yours, and for a while nobody will die in this place. # mood: you=relief
    ~ money(120)
    ~ give("marrow_pill", 1)
    ~ realm_clear("blood_altar")
- else:
    ~ injure(20)
    This year they keep the altar, and you try not to think of those who will be brought here. # mood: you=bitter
}
-> END
