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
{realm_stage("ancient_shrine") > 0: You climb the mossy steps again. The way that you opened is still open.}
{
- realm_stage("ancient_shrine") == 0: -> realm_shrine_court
- realm_stage("ancient_shrine") == 1: -> realm_shrine_door
- else: -> realm_shrine_keeper
}

=== realm_shrine_court ===
Mossy steps lead up to a shrine that belongs to no village and no god. # mood: you=awe
A great inheritance is said to lie inside! Few who went to look for it came home.
In the middle of the courtyard two footprints are worn deep into the stone, the left one deeper than the right. Somebody took the same step here, day after day, for many years. # mood: you=surprise
Your heart beats faster. «Why do I know this step?»
Then two iron-hide boars rise from the old offering pool and lower their heads. The bigger one is as strong as {foe("realm_shrine_boars")}!
+ [§fate:two boars, and a door beyond them§Draw your weapon] -> realm_shrine_court_fight
+ {talent("ethereal")} [Send your soul ahead to scout the shrine (Ethereal Soul Body)]
    Your soul drifts over the courtyard and into the hall. Behind a fallen screen there is a side door! # mood: you=closed
    You walk around the boars in the shadow of the wall.
    ~ realm_pass("ancient_shrine", 1)
    -> realm_shrine_door
+ [Leave them to their mud, for now] You walk backwards down the steps, and their small red eyes follow you all the way. -> END

=== realm_shrine_court_fight ===
The ground shakes, and the bigger boar is upon you before you have found your footing! # fight: realm_shrine_boars # mood: you=shock
{won:
    The second boar crashes into the offering pool and does not get up again. # mood: you=surprise
    Silence. Then a faint chime behind the doors of the hall, like a bell that is struck under water.
    ~ realm_pass("ancient_shrine", 1)
    -> realm_shrine_door
- else:
    The boars drive you down the steps and out of the courtyard. Every breath hurts. # mood: you=pain
    «When my ribs have healed, I will come back!»
    ~ injure(10)
    -> END
}

=== realm_shrine_door ===
The doors of the hall have no handle and no lock. A riddle has been cut into the wood with a knife, in the deep, crooked strokes of somebody who learned his letters late. # mood: you=think
«This clumsy hand... I have seen it before!»
"I have no mouth, yet I answer every prayer. I have no feet, yet I walk into every house. Feed me and I live. Give me water and I die." # mood: you=doubt
+ {attr("comprehension") >= 22} [Answer the riddle (Comprehension 22)]
    "Incense fire," you say. # mood: you=moved
    One after another the characters begin to glow like embers, and the doors swing open without a sound.
    Whoever built this place asked nothing of his guests but a little incense. The thought moves something in your own understanding.
    ~ insight(0.2)
    -> realm_shrine_door_open
+ {attr("comprehension") < 22} [§lock:Comprehension 22§Answer the riddle]
+ {talent("truth_eye")} [Look through the riddle with your Truth-Seeing Eye]
    Your Truth-Seeing Eye finds the answer, burned deep into the grain of the wood. # mood: you=resolve
    "Fire," you say, and the doors open.
    ~ insight(0.1)
    -> realm_shrine_door_open
+ {attr("body") >= 22} [Force the doors (Body 22)]
    You set your shoulder against the wood and push. Crack! The old bar inside breaks. # mood: you=surprise
    A dry wind comes out of the dark. It smells of incense that burned down long ago.
    -> realm_shrine_door_open
+ {attr("body") < 22} [§lock:Body 22§Force the doors]
+ [Sit before the door until the answer comes (10 days)]
    For ten days you sit before the riddle. At night you light a little incense to keep yourself company. # mood: you=joy
    On the tenth night you look at its glowing tip. «...Fool that I am!»
    "Fire," you whisper, and the doors open.
    ~ wait(10)
    -> realm_shrine_door_open
+ [Leave and think on it] The riddle has waited here since ancient times. It will wait a little longer for you. -> END

=== realm_shrine_door_open ===
~ realm_pass("ancient_shrine", 2)
-> realm_shrine_keeper

=== realm_shrine_keeper ===
The hall is a small sealed world, far larger than the shrine outside. An old pine grows out of its floor. # mood: you=angry
Under it two rogue cultivators are eating from the offering plates! The stronger one stands at {foe("realm_shrine_keeper")}. The sight makes you angrier than you can explain.
"I am the keeper of this shrine," the older one declares, and he wipes his beard. "The fee for visitors is everything that they carry." # mood: you=cold
+ [Pay with your sword instead] -> realm_shrine_keeper_fight
+ [Back out quietly] "Look how fast that one can run!" Their laughter follows you down the steps. -> END

=== realm_shrine_keeper_fight ===
"You are courting death!" roars the false keeper, and he and his sworn brother come at you from both sides. # fight: realm_shrine_keeper # mood: you=rage
{won:
    -> realm_shrine_inheritance
- else:
    The false keeper throws you through the doors and down the steps. "Come back when you have grown some teeth!" # mood: you=shame
    You lie in the moss, and shame burns hotter than your wounds.
    ~ injure(18)
    -> END
}

=== realm_shrine_inheritance ===
In the pine hangs a single red fruit, as warm as a glowing coal. # mood: you=smile
A Sun-Flame Fruit! Pure yang fire. Somebody whose meridians are cursed with yin would give a whole sect for it!
On the altar stand a jade box and a pouch of spirit stones, left for the one who comes after.
Above them hangs a memorial tablet. There is no name on it. # mood: you=think
Somebody has set his knife to the wood for the first stroke, and then he has not dared to go on. In your chest the gem beats once, slowly and heavily.
~ give("sun_flame_fruit", 1)
~ give("foundation_pill", 1)
~ money(150)
~ log("Cleared the Ancient Shrine Secret Realm and took the Sun-Flame Fruit from its pine. The tablet above the altar has no name.")
~ realm_clear("ancient_shrine")
When you step back into the courtyard, the doors of the hall close behind you. They will not open again for a year. # mood: you=calm
-> END

=== realm_shrine_reopened ===
A year has passed, and the doors of the shrine stand open again. The pine has borne another fruit, smaller and paler. New boars have taken the offering pool. # mood: you=surprise
The tablet above the altar is still empty.
+ [Clear the courtyard] -> realm_shrine_reopened_fight
+ [Not today] -> END

=== realm_shrine_reopened_fight ===
The boars lower their heads and charge across the flagstones! # fight: realm_shrine_boars # mood: you=resolve
{won:
    The pale fruit is no Sun-Flame Fruit, but its fire warms your meridians. # mood: you=warm
    Some pilgrim has laid fresh spirit stones on the altar. You take them, and you leave a stick of burning incense in their place.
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
High above Rockfall Ravine lies the cave abode of the Fallen Immortal. Nobody remembers the true name. # mood: you=think
«An immortal's cave! Even his kitchen scraps would make me rich!»
A landslide has buried half of the entrance, and in the gap two stone-arm spirit apes have dug their den. The bigger one is as strong as {foe("realm_abode_apes")}. # mood: you=shock
It rises to its full height with a boulder in each hand, and its roar shakes the dust from the rocks!
+ [Fight your way in] -> realm_abode_rubble_fight
+ [Come back another day] -> END

=== realm_abode_rubble_fight ===
The first boulder is already flying towards your head! # fight: realm_abode_apes # mood: you=fear
{won:
    The apes flee up the ravine. Behind their den stands a tall door carved with clouds and stars. Its seal still glows with blue light! # mood: you=awe
    You draw a cold breath. The master of this place has been gone for ages, but the formations are still awake.
    ~ realm_pass("fallen_abode", 1)
    -> realm_abode_corridor
- else:
    A boulder strikes you in the chest, and the slope does the rest. # mood: you=pain
    When you wake up at the bottom of the ravine, it is already dark.
    ~ injure(12)
    -> END
}

=== realm_abode_corridor ===
Behind the door a long corridor leads into the mountain. Here and there a tile stands a little higher than the others. # mood: you=doubt
Next to one of them lie the bones of a treasure hunter.
+ {attr("divine_sense") >= 22} [Sweep the corridor with your Divine Sense (Divine Sense 22)]
    A pressure formation under every third tile! You walk from one safe stone to the next, and nothing moves. # mood: you=calm
    -> realm_abode_corridor_done
+ {attr("divine_sense") < 22} [§lock:Divine Sense 22§Sweep the corridor with your divine sense]
+ {talent("truth_eye") or talent("heaven_eye") or talent("ethereal")} [{talent("ethereal"): Send your soul down the corridor first|Read the formation with your eyes}]
    The lines of the formation glow under the tiles, as clear to you as ink on paper. You step between them, and nothing moves. # mood: you=smile
    -> realm_abode_corridor_done
+ [Walk it and trust your reflexes]
    Click. The third tile sinks under your foot. # mood: you=pain
    Stone needles shoot out of the walls! Most of them miss you. The rest burn like fire in your arm and your side.
    ~ injure(15)
    -> realm_abode_corridor_done
+ [Turn back] -> END

=== realm_abode_corridor_done ===
~ realm_pass("fallen_abode", 2)
-> realm_abode_door

=== realm_abode_door ===
You pass a small room without a door. Treasure hunters have emptied this whole abode, but this room they left alone. There is nothing in it but numbers. # mood: you=think
Star charts cover all four walls in a small and impatient hand. Near the floor the ink ends, and the last lines have been scratched into the bare stone.
A shiver runs down your back. «Somebody with this handwriting once told me that I was wrong. Who?» # mood: you=fear
Ahead of you a round stone door, as wide as a cart, closes the way. Beside it a low crawlway leads into the dark. # mood: you=think
+ {attr("body") >= 25} [Roll the stone door aside (Body 25)]
    You push until black spots dance before your eyes, and the door grinds open. # mood: you=joy
    A storeroom! Almost everything has turned to dust. But one jade case is still sealed, and in it lies a Soul-Nourishing Jade. Three hundred spirit stones, at least!
    ~ give("soul_jade", 1)
    -> realm_abode_door_done
+ {attr("body") < 25} [§lock:Body 25§Roll the stone door aside]
+ [Take the crawlway around it (5 days)]
    For five days you crawl on your stomach through the inside of the mountain. # mood: you=tired
    You will never know what was behind the door.
    ~ wait(5)
    -> realm_abode_door_done
+ [Turn back] -> END

=== realm_abode_door_done ===
~ realm_pass("fallen_abode", 3)
-> realm_abode_puppet

=== realm_abode_puppet ===
In the last chamber a skeleton in a rotten robe sits with its face to the wall. The dead man copied the numbers again and again, until there was no space left on the stone. # mood: you=sad
Between you and him stands a bronze puppet as tall as the door. Its eyes light up, and its pressure is that of {foe("realm_abode_puppet")}! # mood: you=shock
+ [Face the guardian] -> realm_abode_puppet_fight
+ [Retreat] The puppet does not follow you, but its burning eyes do. -> END

=== realm_abode_puppet_fight ===
Boom! The whole chamber trembles when the puppet takes its first step. # fight: realm_abode_puppet # mood: you=fear
{won:
    -> realm_abode_inheritance
- else:
    A bronze hand closes around your collar. The puppet carries you out into the corridor, sets you down and walks back to its post. # mood: you=surprise
    «It could have killed me. Somebody told it not to!»
    ~ injure(18)
    -> END
}

=== realm_abode_inheritance ===
The bronze puppet folds down onto its knees, and the light in its eyes goes out. A thin voice fills the chamber. # mood: you=sad
A remnant soul! It is worn down to its last thread.
"Three hundred years I have waited for somebody who could pass my door," he says. "The world calls me an immortal, little friend. I was only a thief who found an empty cave." # mood: you=moved
"Then I saw the numbers on the walls, and I never left. In a whole lifetime I understood only one thing. Whoever wrote them was terribly afraid."
A jade slip floats out of his lap and into your hand. "Take my art and this cave. And if you ever understand the numbers, burn a little paper for me, and tell me." # mood: you=resolve
Then the bones fall to dust.
~ temp art_name = manual("spirit")
~ gain_cave("fallen_abode", 1.3)
~ money(120)
~ log("Received the inheritance of the Fallen Immortal's Cave Abode, and now the cave is yours. Nobody knows who wrote the numbers on its walls.")
~ realm_clear("fallen_abode")
The jade slip holds {art_name}. And the spirit-gathering formation of the cave is still turning. From today it turns for you! # mood: you=joy
Qi 1.3. Many elders would envy you this place.
-> END

=== realm_abode_reopened ===
After a year the apes have moved back into the rubble at the mouth of your cave abode. They are digging the formation stones out of the walls! # mood: you=surprise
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
    This year the apes keep the entrance. You must crawl in and out of your own home through the crawlway! # mood: you=tired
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
Deep in the Xuezhao Marsh an altar lies sunken under red mist. Every child of the marsh knows what it is for. # mood: you=cold
At the edge of the mist three figures in red robes sharpen their knives on an old gravestone.
"Look, brothers," says one of them, and there is no pity in his bloodshot eyes. "A lamb has come to the altar on its own feet!" # mood: you=angry
+ [§fate:red knives in the mist§Go in anyway] -> realm_altar_gate_fight
+ {talent("ethereal")} [Send your soul through the mist to find a way around them (Ethereal Soul Body)]
    The mist is full of old souls. They make way for you as for one of their own, and silently they point to a narrow dyke where the three men never look. # mood: you=calm
    ~ realm_pass("blood_altar", 1)
    -> realm_altar_spirit
+ [Turn back while you can] You turn back, and their laughter follows you for a long time through the reeds. -> END

=== realm_altar_gate_fight ===
"The altar is hungry!" shouts the eldest, and three knives flash in the mist. # fight: realm_altar_cultists # mood: you=resolve
{won:
    The three of them lie still in the mud. Behind them a stair of red stone leads down into the mist, worn like the steps of an old temple. # mood: you=calm
    ~ realm_pass("blood_altar", 1)
    -> realm_altar_spirit
- else:
    They drag you to the edge of the marsh and leave you to the leeches. It takes you until morning to crawl out of there. # mood: you=hurt
    ~ injure(25)
    -> END
}

=== realm_altar_spirit ===
At the foot of the stair stands a cracked stone basin. Red mist rises out of it and slowly takes on a face, twisted with hunger. # mood: you=surprise
A blood spirit, as old as the altar itself!
"Hungry," it moans. "So hungry. What will you give?" Cold sweat runs down your back. # mood: you=fear
+ {attr("charm") >= 22} [Talk to it as a guest, not a meal (Charm 22)]
    You bow as if to an elder, and you ask for its name. The hunger leaves its face. # mood: you=moved
    "Nobody has asked me that since my first master," it says. "He never brought me strangers. He gave me only his own blood, night after night. And each time he asked me whether somebody had come back."
    It looks at you for a long time. "Nobody had. Not then."
    It shows you a niche where a later master hid a pill and a Soul Lamp of black iron, and it lets you pass. # mood: you=surprise
    ~ give("marrow_pill", 1)
    ~ give("soul_lamp", 1)
    -> realm_altar_spirit_done
+ {attr("charm") < 22} [§lock:Charm 22§Talk to it as a guest, not a meal]
+ {talent("fiend_eye") or talent("fiend_body")} [Let it see what you are]
    It looks into you. Then it screams! # mood: you=terror
    It has found something that is even hungrier than itself. The mist shrinks back into the basin, and nothing moves in there any more.
    -> realm_altar_spirit_done
+ [Feed it your blood]
    You open your palm over the basin. It drinks for a long time, and your lips become cold. # mood: you=pain
    "Enough," it whispers at last, almost with shame. The way is free, but the ground is swaying under your feet.
    ~ injure(20)
    -> realm_altar_spirit_done
+ [Back away] -> END

=== realm_altar_spirit_done ===
~ realm_pass("blood_altar", 2)
-> realm_altar_keeper

=== realm_altar_keeper ===
The altar is a huge slab of black stone. The blood of three thousand years has dried on it. # mood: you=cold
Beside it stand a man with a long knife and a younger adept. The keeper is at {foe("realm_altar_keeper")}. He looks at you calmly from head to foot.
"You are the offering," he says. "And you are late."
+ [Fight for the altar] -> realm_altar_keeper_fight
+ [Retreat up the stair] -> END

=== realm_altar_keeper_fight ===
The keeper wipes his long knife on his sleeve and steps down. His pressure falls on your shoulders like a mountain! # fight: realm_altar_keeper # mood: you=resolve
{won:
    -> realm_altar_inheritance
- else:
    You drag yourself up the stair on your hands and knees. # mood: you=hurt
    "Come back when you have healed," the keeper calls after you. "The altar is patient."
    ~ injure(25)
    -> END
}

=== realm_altar_inheritance ===
Under the slab, wrapped in pale skin, lies a scroll: the Heaven-Stealing Graft Canon. # mood: you=shock
It teaches how to cut a spiritual root, a physique or a bone out of one body and set it into another! Next to it lie a Soul Lamp of black iron and the pouch of the keeper.
The altar is yours now. Whoever knows the Blood Devouring Sutra can offer captives here. «It would be so easy to grow strong in this place...» # mood: you=sad
Then you see the floor. In front of the slab somebody's knees have worn two hollows into the stone.
A butcher does not kneel. Grief rises in your throat, and you do not know whose it is.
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
    This year they keep the altar. You try not to think of those who will be brought here. # mood: you=bitter
}
-> END
