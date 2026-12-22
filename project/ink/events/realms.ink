// M1b.2c 2.2: the three secret realms 秘境 (DESIGN/15 §6, names in DESIGN/16).
// Each is played from its location's Enter button (trigger "realm"; the director never picks these).
// realm_stage(id) = trials and guardians already passed. A guardian that beats you throws you out injured,
// and you continue from that guardian next time. realm_first(id) = the inheritance is still waiting;
// realm_clear(id) closes the realm for a year, after which it reopens with a smaller reward.
// Trials are stat- or talent-gated, and always have a harder way through.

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
{realm_stage("ancient_shrine") > 0: You climb the mossy steps again. The way you opened is still open.}
{
- realm_stage("ancient_shrine") == 0: -> realm_shrine_court
- realm_stage("ancient_shrine") == 1: -> realm_shrine_door
- else: -> realm_shrine_keeper
}

=== realm_shrine_court ===
The steps end in a courtyard of cracked flagstones. Incense burners lie on their sides, and a sweet rotten smell comes from the hall. Two iron-hide boars have made their wallow in the old offering pool. They lift their heads together.
+ [§fate:two boars, and a door beyond them§Draw your weapon] -> realm_shrine_court_fight
+ {talent("ethereal")} [Send your soul ahead to scout the shrine (Ethereal Soul Body)]
    Your soul drifts over the courtyard and into the hall. Behind the altar is a side door, half-hidden by a fallen screen, and the boars cannot see it from their pool. You walk around them in the shadow of the wall.
    ~ realm_pass("ancient_shrine", 1)
    -> realm_shrine_door
+ [Leave them to their mud, for now] You back down the steps. The boars watch you all the way. -> END

=== realm_shrine_court_fight ===
The bigger boar charges before you are set. # fight: realm_shrine_boars
{won:
    The second boar crashes into the offering pool and does not get up. In the quiet that follows you hear it: a faint chime from behind the hall doors, like a bell struck under water.
    ~ realm_pass("ancient_shrine", 1)
    -> realm_shrine_door
- else:
    The boars drive you back down the steps and out of the courtyard. You will have to come back when your ribs have knitted.
    ~ injure(10)
    -> END
}

=== realm_shrine_door ===
The hall doors have no handle and no lock, only a riddle cut into the wood in an old style of script:
"I have no mouth, yet I answer every prayer. I have no feet, yet I walk into every house. Feed me and I live; give me water and I die."
+ {attr("comprehension") >= 22} [Answer the riddle (Comprehension 22)]
    "Incense fire," you say. The characters glow ember-red, one by one, and the doors swing inward on silent hinges. Thinking it through has stirred something in your own understanding.
    ~ insight(0.2)
    -> realm_shrine_door_open
+ {attr("comprehension") < 22} [§lock:Comprehension 22§Answer the riddle]
+ {talent("truth_eye")} [Look through the riddle with your Truth-Seeing Eye]
    Your Truth-Seeing Eye sees the answer burned into the grain: the doors are only waiting for the word "fire". You say it, and they open.
    ~ insight(0.1)
    -> realm_shrine_door_open
+ {attr("body") >= 22} [Force the doors (Body 22)]
    You set your shoulder to the wood and push until the old bar inside snaps. The doors give, and a dry wind sighs out of the dark.
    -> realm_shrine_door_open
+ {attr("body") < 22} [§lock:Body 22§Force the doors]
+ [Sit before the door until the answer comes (10 days)]
    You sit with the riddle for ten days. On the tenth night, watching the incense burner you lit for company, you understand. "Fire." The doors open.
    ~ wait(10)
    -> realm_shrine_door_open
+ [Leave and think on it] You will come back with a clearer head. -> END

=== realm_shrine_door_open ===
~ realm_pass("ancient_shrine", 2)
-> realm_shrine_keeper

=== realm_shrine_keeper ===
Inside, the hall is far larger than the shrine outside: a sealed little world of grey light, with a pine growing out of the floor. Under the pine sit two men eating from the altar plates.
"This shrine has a keeper," the older one says, wiping his mouth. "Me. The entry fee is everything you carry."
+ [Pay with your sword instead] -> realm_shrine_keeper_fight
+ [Back out quietly] They laugh at your back as you go. -> END

=== realm_shrine_keeper_fight ===
They come at you from both sides, the self-styled keeper and his sworn brother. # fight: realm_shrine_keeper
{won:
    -> realm_shrine_inheritance
- else:
    The keeper throws you out through the doors and down the steps. "Come back when you have weaned!" Your ribs agree with him.
    ~ injure(18)
    -> END
}

=== realm_shrine_inheritance ===
With the squatters gone, the pine stands alone. A single red fruit hangs where its branches meet the light, warm as a coal. Below it, on the old altar, someone long ago left a jade box and a pouch of spirit stones.
The Sun-Flame Fruit is pure yang fire. A cultivator with yin-cursed meridians would trade a sect for it.
~ give("sun_flame_fruit", 1)
~ give("foundation_pill", 1)
~ money(150)
~ log("Cleared the Ancient Shrine Secret Realm and took the Sun-Flame Fruit from its pine.")
~ realm_clear("ancient_shrine")
When you step back into the courtyard, the hall doors close behind you. They will not open again for a year.
-> END

=== realm_shrine_reopened ===
A year has turned and the shrine doors stand open again. The pine has grown another fruit, smaller and paler, and new boars have found the offering pool.
+ [Clear the courtyard] -> realm_shrine_reopened_fight
+ [Not today] -> END

=== realm_shrine_reopened_fight ===
The boars lower their heads and come at you across the flagstones. # fight: realm_shrine_boars
{won:
    The courtyard is yours. The pale fruit is no Sun-Flame Fruit, but it is still fire-essence, and the altar holds a fresh offering of stones from some pilgrim who never came back for them.
    ~ money(80)
    ~ insight(0.08)
    ~ give("tempering_herbs", 2)
    ~ realm_clear("ancient_shrine")
- else:
    ~ injure(10)
    The boars keep their pool this year.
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
{realm_stage("fallen_abode") > 0: The rubble is as you left it. You climb back in.}
{
- realm_stage("fallen_abode") == 0: -> realm_abode_rubble
- realm_stage("fallen_abode") == 1: -> realm_abode_corridor
- realm_stage("fallen_abode") == 2: -> realm_abode_door
- else: -> realm_abode_puppet
}

=== realm_abode_rubble ===
A rockslide has buried half of the cave mouth. Stone-arm spirit apes have dug themselves a den in the gap, and the biggest one is already standing, a boulder in each hand.
+ [Fight your way in] -> realm_abode_rubble_fight
+ [Come back another day] -> END

=== realm_abode_rubble_fight ===
The first boulder is already in the air. # fight: realm_abode_apes
{won:
    The apes scatter up the ravine. Behind their den, the true door of the cave abode is carved with clouds, and its seal still glows faintly: whoever lived here is long dead, but his formations are not.
    ~ realm_pass("fallen_abode", 1)
    -> realm_abode_corridor
- else:
    A boulder takes you in the chest and the slope does the rest. You wake at the bottom of the ravine.
    ~ injure(12)
    -> END
}

=== realm_abode_corridor ===
Past the door, a long corridor runs into the mountain. The floor tiles are carved with clouds too, and some of them are not quite flush.
+ {attr("divine_sense") >= 22} [Sweep the corridor with your Divine Sense (Divine Sense 22)]
    Your Divine Sense finds the pressure formation under every third tile. You walk the safe ones like a dance step, and nothing stirs.
    -> realm_abode_corridor_done
+ {attr("divine_sense") < 22} [§lock:Divine Sense 22§Sweep the corridor with your divine sense]
+ {talent("truth_eye") or talent("heaven_eye") or talent("ethereal")} [{talent("ethereal"): Send your soul down the corridor first|Read the formation with your eyes}]
    Your eyes show the formation's lines plainly, glowing under the tiles. You step between them.
    -> realm_abode_corridor_done
+ [Walk it and trust your reflexes]
    The third tile sinks. Stone needles hiss out of the walls; most of them miss. Most.
    ~ injure(15)
    -> realm_abode_corridor_done
+ [Turn back] -> END

=== realm_abode_corridor_done ===
~ realm_pass("fallen_abode", 2)
-> realm_abode_door

=== realm_abode_door ===
The corridor ends at a round stone door as wide as a cart. Beside it, a narrow crawlway leads off into the dark.
+ {attr("body") >= 25} [Roll the stone door aside (Body 25)]
    It takes all your strength and then a little more. The door grinds open on a side chamber: the master's herb storeroom, mostly dust, but one jade case has kept its seal.
    ~ give("soul_jade", 1)
    -> realm_abode_door_done
+ {attr("body") < 25} [§lock:Body 25§Roll the stone door aside]
+ [Take the crawlway around it (5 days)]
    The crawlway winds for days through the mountain before it lets you out past the door. Whatever lies behind the door stays there.
    ~ wait(5)
    -> realm_abode_door_done
+ [Turn back] -> END

=== realm_abode_door_done ===
~ realm_pass("fallen_abode", 3)
-> realm_abode_puppet

=== realm_abode_puppet ===
The last chamber is the master's seclusion room. He is still in it: a seated skeleton in rotten robes, facing the wall. Between you and him stands a bronze puppet as tall as a door, and its eyes light up as you enter.
+ [Face the guardian] -> realm_abode_puppet_fight
+ [Retreat] The puppet does not follow. It only watches. -> END

=== realm_abode_puppet_fight ===
Bronze grinds on bronze as the puppet takes its first step. # fight: realm_abode_puppet
{won:
    -> realm_abode_inheritance
- else:
    The puppet carries you out to the corridor, sets you down, and goes back to its post. It has done this before.
    ~ injure(18)
    -> END
}

=== realm_abode_inheritance ===
The bronze puppet folds down onto its knees. As it stops, a thin voice fills the chamber, coming from nowhere: the master's remnant soul, worn to a thread.
"Three hundred years I waited for someone who could pass my door. Little friend, take what I leave. My art, my cave. Do not let it go to waste the way I did."
A jade slip floats from the skeleton's lap into your hand. When you look back, the bones have gone to dust.
~ temp art_name = manual("spirit")
~ gain_cave("fallen_abode", 1.3)
~ money(120)
~ log("Received the inheritance of the Fallen Immortal's Cave Abode; it is now your cave.")
~ realm_clear("fallen_abode")
The jade slip holds {art_name}. The cave abode is yours now, its spirit-gathering formation still turning: Qi 1.3, the best seclusion you know of.
-> END

=== realm_abode_reopened ===
A year on, apes have moved back into the rubble at the mouth of your cave abode, and they have been digging at the formation stones.
+ [Clear them out] -> realm_abode_reopened_fight
+ [Leave them for now] -> END

=== realm_abode_reopened_fight ===
The apes beat their chests and pick up stones. # fight: realm_abode_apes
{won:
    The apes are gone. Their den holds hides and a few stones they had dug out of the walls.
    ~ money(70)
    ~ mat("Spirit Ape Hide", 2)
    ~ realm_clear("fallen_abode")
- else:
    ~ injure(10)
    They keep the mouth of the cave this year; you go in and out by the crawlway.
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
{realm < 2 and realm_stage("blood_altar") == 0: The red mist presses on your skin like a warning. Everything here is of Foundation Establishment. At Qi Condensation, most who walk in are carried out.}
{
- realm_stage("blood_altar") == 0: -> realm_altar_gate
- realm_stage("blood_altar") == 1: -> realm_altar_spirit
- else: -> realm_altar_keeper
}

=== realm_altar_gate ===
Three figures in red robes squat at the edge of the mist, sharpening knives on a stone that used to be someone's grave. "A lamb," one says, "walking to the altar on its own."
+ [§fate:red knives in the mist§Go in anyway] -> realm_altar_gate_fight
+ {talent("ethereal")} [Send your soul through the mist to find a way around them (Ethereal Soul Body)]
    The mist is thick with old souls, and they are glad to see one of their own kind. They show you a path along the dyke where the knife-sharpeners never look.
    ~ realm_pass("blood_altar", 1)
    -> realm_altar_spirit
+ [Turn back while you can] You turn back. Their laughter follows you a long way into the marsh. -> END

=== realm_altar_gate_fight ===
The three of them rise together, knives out. # fight: realm_altar_cultists
{won:
    The cultists lie still in the mud. Past them, a stair of red stone goes down into the mist.
    ~ realm_pass("blood_altar", 1)
    -> realm_altar_spirit
- else:
    They drag you to the marsh edge and leave you for the leeches. Somehow you crawl out.
    ~ injure(25)
    -> END
}

=== realm_altar_spirit ===
At the bottom of the stair, something made of blood mist and old grudges rises from a cracked basin. It has a face, mostly.
"Hungry," it says. "So hungry. What will you give?"
+ {attr("charm") >= 22} [Talk to it as a guest, not a meal (Charm 22)]
    You bow as if to an elder and ask its name. Nobody has asked it anything in a long time. It tells you its name, then about the niche behind the basin where its master kept his pills, then lets you pass.
    ~ give("marrow_pill", 1)
    ~ give("soul_lamp", 1)
    -> realm_altar_spirit_done
+ {attr("charm") < 22} [§lock:Charm 22§Talk to it as a guest, not a meal]
+ {talent("fiend_eye") or talent("fiend_body")} [Let it see what you are]
    It looks into you and finds something hungrier than itself. It shrinks back into the basin without another word.
    -> realm_altar_spirit_done
+ [Feed it your blood]
    You open your palm over the basin. It drinks a long time. When it lets you go, the stair beyond is clear, and you are very pale.
    ~ injure(20)
    -> realm_altar_spirit_done
+ [Back away] -> END

=== realm_altar_spirit_done ===
~ realm_pass("blood_altar", 2)
-> realm_altar_keeper

=== realm_altar_keeper ===
The altar itself is a great slab ringed with gutters. A man with a long knife and a younger adept tend it, as if waiting for a delivery. The keeper looks you over. "You are the delivery."
+ [Fight for the altar] -> realm_altar_keeper_fight
+ [Retreat up the stair] -> END

=== realm_altar_keeper_fight ===
The keeper wipes his long knife on his sleeve and steps down from the altar. # fight: realm_altar_keeper
{won:
    -> realm_altar_inheritance
- else:
    The keeper laughs, and does not bother to chase you. "Come back. The altar is patient."
    ~ injure(25)
    -> END
}

=== realm_altar_inheritance ===
Under the altar slab, wrapped in skin that is not leather, lies a scroll: the Heaven-Stealing Graft Canon, an art for cutting a root, a physique or a bone from one body and setting it in another. Beside it is a Soul Lamp, and the keeper's pouch.
The altar is yours now. Anyone who knows the Blood Devouring Sutra can offer captives here.
~ give("graft_canon", 1)
~ give("soul_lamp", 1)
~ money(200)
~ log("Took the Heaven-Stealing Graft Canon from the Blood Altar Secret Realm.")
~ realm_clear("blood_altar")
-> END

=== realm_altar_reopened ===
New cultists have found the altar, as they do every year.
+ [Drive them off] -> realm_altar_reopened_fight
+ [Leave them to it] -> END

=== realm_altar_reopened_fight ===
They reach for their knives. # fight: realm_altar_cultists
{won:
    Their pouches and pills are yours.
    ~ money(120)
    ~ give("marrow_pill", 1)
    ~ realm_clear("blood_altar")
- else:
    ~ injure(20)
    They keep the altar this year.
}
-> END
