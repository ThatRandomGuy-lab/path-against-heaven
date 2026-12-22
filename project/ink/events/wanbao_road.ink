// Wanbao City (万宝城), the roads between regions, and interrupted seclusions.

=== pickpocket ===
# id: pickpocket
# title: A Hand in Your Sleeve
# trigger: enter
# location: wanbao_city
# weight: 10
# cooldown: 240
# cg: ev_pickpocket
# kind: place
Wanbao's Ten-Thousand-Lantern Street is so crowded that the lanterns seem to be holding the people up. Somewhere between a stall of singing crickets and a stall of flying swords, a feather-light touch brushes your sleeve.
~ temp caught = talent("truth_eye") or attr("divine_sense") >= 24 or chance(0.4 + ladder * 0.04)
{caught:
    Your hand closes on a thin wrist. The thief is a youth of about twenty with a scholar's face and a beggar's clothes, and he is already smiling.
    "Ah. You're one of the awake ones." He doesn't struggle. "I could take you to someone who sells talismans for half what the Wanbao Pavilion charges. Or you could hand me to the watch, who will give you ten spirit stones and me a beating."
    + [Hand him to the city watch]
        The watch captain counts out ten spirit stones like each one hurts him personally.
        ~ money(10)
        -> END
    + [Let him lead you to his "friend"]
        His friend runs a stall behind a dye-works, and the talismans really are cheap. Probably stolen. Certainly real.
        + + {stones >= 12} [Buy a Sharp Edge Talisman for 12 spirit stones]
            ~ money(-12)
            ~ give("tal_edge", 1)
            -> END
        + + {stones < 12} [§lock:You need 12 spirit stones§Buy a Sharp Edge Talisman for 12 spirit stones] -> END
        + + [Buy nothing]
            -> END
    + [Let him go]
        You open your hand. He bows, deep and theatrical, and is gone into the crowd before his bow is finished.
        ~ dao(0.02)
        -> END
- else:
    By the time you notice, your pouch is lighter and the crowd has closed like water over a stone.
    ~ money(-8)
    -> END
}

=== tavern_gossip ===
# id: tavern_gossip
# title: Talk Over Wine
# trigger: tavern
# weight: 6
# cooldown: 30
# cg: ev_tavern_gossip
# kind: rumour
The tavern is full of travellers who have seen more than they should and say more than they mean to.
A drunk caravan guard is insisting that a ruined shrine north-west of Qinghe City glows at night. A woman in Xuesha red says, too loudly, that her sect will not stay in the marsh forever. Someone at the back is selling a map to a secret realm that almost certainly does not exist.
+ [Buy a jar and listen]
    ~ money(-3)
    You drink slowly and listen well.
    ~ rumour("A caravan guard swears the old shrine north-west of Qinghe City glows at night.")
    -> END
+ [Ask about the beasts]
    {tide: "The tide's on us," a hunter says. "Willow Ferry's begging for swords." | "Quiet for now," a hunter says. "That's what worries me."}
    -> END
+ {attr("charm") >= 20} [Buy the woman in Xuesha red a drink (Charm 20)]
    Two cups in, she leans close. "The elders are counting heads in the Qinghe villages," she says. "When the counting's done, the ropes come out. Don't be in a village when it's done."
    ~ rumour("A Xuesha disciple in her cups says the sect is counting heads in the Qinghe villages before the next raids.")
    -> END
+ {attr("charm") < 20} [§lock:Charm 20§Buy the woman in Xuesha red a drink] -> END
+ {talent("truth_eye")} [Look at the map-seller's map (Truth-Seeing Eye)]
    Everyone else sees a forgery. You see the faint second ink beneath the first: a real map, of a real shrine, with a note about its riddle door. The seller sees your face and halves his price.
    ~ money(-10)
    ~ rumour("The old shrine north of Qinghe City is a secret realm; its riddle door answers to learning, or to strength.")
    ~ insight(0.05)
    -> END
+ [Drink alone]
    The wine is sour, and the company better than you expected. Nothing happens, and that, too, is a kind of luck.
    -> END

=== pleasure_house ===
# id: pleasure_house
# title: The House of Drifting Lanterns
# trigger: service
# location: wanbao_city
# adult
# weight: 10
# cg: ev_pleasure_house
# kind: adult
The House of Drifting Lanterns floats on a black pond in the middle of Wanbao, three storeys of paper walls and red silk, joined to the street by a single arched bridge.
The woman who meets you at the top of the bridge introduces herself as Yue Lan. She is perhaps twenty-seven, in layered violet silk, with a cultivator's straight spine and a courtesan's patient eyes.
"A cultivator," she says, pleased. "We see so few of you who come for the music and not only for the rest. Tea first. Everything else, only if we both wish it."
+ [Share tea and listen to her play the guqin]
    She plays "Plum Blossoms in Three Variations" and then something older that you do not know. Between songs, she tells you that the Xuesha disciples have been buying a great deal of medicine lately, which is interesting, and that the Wanbao Pavilion is afraid of something, which is more interesting.
    ~ money(-10)
    ~ rumour("Yue Lan of the Drifting Lanterns says the Xuesha Sect is buying medicine by the cartload.")
    -> END
+ [Ask whether she would spend the night with you (30 spirit stones)]
    -> pleasure_house_night
+ [Thank her and leave]
    She bows, unoffended. "The lanterns are lit every night," she says. "Come back when you are less tired, Immortal."
    -> END

=== pleasure_house_night ===
{adult_ok(age, 27):
    Yue Lan considers you over the rim of her cup for a long, unhurried moment.
    "I would like that," she says, and it sounds like the truth. "My door is the one with the moth painted on it. If either of us changes our mind on the way upstairs, we say so, and that is the end of it."
    + {stones >= 30} [Follow her upstairs]
        ~ money(-30)
        Her room smells of sandalwood and rain. She unpins her hair first, slowly, and lets you watch, and then she asks you to help with the knots of her sash, which are more complicated than any formation you have studied.
        Her skin is warm under the cool silk. She laughs softly against your neck when your hands are clumsy, and guides them, and is not clumsy at all herself. The lantern by the bed gutters, and neither of you gets up to trim it...
        ...
        You wake near dawn with her head on your shoulder and the pond outside full of floating light. For the first time in months, your mind is perfectly still.
        ~ dao(0.03)
        ~ wait(1)
        ~ log("Spent a night with Yue Lan at the House of Drifting Lanterns in Wanbao.")
        -> END
    + {stones < 30} [§lock:You need 30 spirit stones§Follow her upstairs] -> END
    + [Change your mind]
        "Then we finish the tea," she says easily, and pours. She means it.
        -> END
- else:
    Yue Lan smiles and refills your cup instead. The evening passes in music and conversation, and you leave with nothing heavier than a pleasant memory.
    -> END
}

=== ambush_toll ===
# id: ambush_toll
# title: A Toll on the Road
# trigger: travel
# weight: 9
# cooldown: 120
# cond: region != "wanbao"
# cg: ev_ambush_toll
# kind: ambush
Where the road narrows between two boulders, a man is sitting on a rock eating a peach. His robe is the faded grey of a disciple whose sect threw him out, and his sword lies across his knees.
"Ah, a fellow Daoist!" He wipes his chin. "This road belongs to me today. The toll is twenty spirit stones. Very reasonable. Cheaper than a funeral."
+ {stones >= 20} [Pay the twenty spirit stones]
    ~ money(-20)
    He bows with a scholar's courtesy and steps aside. "May your road be smooth, and your pouch fuller next time."
    -> END
+ {stones < 20} [§lock:You need 20 spirit stones§Pay the twenty spirit stones] -> END
+ [§fate:words can fill a belly, sometimes§Talk him out of it]
    ~ temp talked = chance(0.3 + ladder * 0.03)
    {talked:
        You talk about his old sect, and his old master, and the meals they used to serve on the first of the month. By the end he is staring at the peach stone in his hand.
        "Go," he says roughly. "Go on."
        ~ dao(0.02)
        -> END
    - else:
        "Pretty words," he says, standing. "Do you know what I can't eat? Pretty words." # fight: rogue_toll
        -> ambush_toll_after
    }
+ [Run for it]
    ~ temp fled = chance(0.55)
    {fled:
        You are past him and around the bend before he gets his sword out of its sheath. His curses follow you for a long way.
        -> END
    - else:
        He is faster than he looks. # fight: rogue_toll
        -> ambush_toll_after
    }
+ {talent("truth_eye")} [See what he is really guarding (Truth-Seeing Eye)]
    His sword is cracked through under the wrapping, and his belly is empty under the brave robe. You sit down on the next rock and share your rations with him. He eats like a wolf and then cannot look at you.
    "Go on," he says. "And thank you."
    ~ dao(0.04)
    -> END
+ {talent("tyrant")} [§fate:they are more afraid of you than they look§Let the Tyrant Body's pressure roll off you (Tyrant Body)]
    ~ temp cowed = intimidate("tyrant")
    {cowed:
        You let him feel the blood in you. The peach falls out of his hand. He is on the far side of the boulders before it stops rolling.
        -> END
    - else:
        He goes pale, then red, and draws his sword with both hands. # fight: rogue_toll
        -> ambush_toll_after
    }
+ {talent("fiend_eye")} [§fate:fear spreads, and so does your name§Turn the Fiend Eye on them (Fiend Eye)]
    ~ temp feared = intimidate("fiend")
    {feared:
        Your eye opens on him, red and bottomless. He goes white, bows to the ground, and leaves his peach as tribute.
        -> END
    - else:
        He goes pale, then red, and draws his sword with both hands. # fight: rogue_toll
        -> ambush_toll_after
    }
+ [Draw your sword]
    "Ah," he says sadly, and puts the peach down. # fight: rogue_toll
    -> ambush_toll_after

=== ambush_toll_after ===
{won:
    The road is yours again. His pouch holds less than twenty spirit stones, which explains a good deal about him.
    ~ log("Killed a rogue cultivator who tried to rob you on the road.")
- else:
    You wake at the roadside with your pouch gone and a peach stone placed neatly on your chest.
    ~ money(-20)
}
-> END

=== ambush_bandits ===
# id: ambush_bandits
# title: Bandits at the Pass
# trigger: travel
# weight: 8
# cooldown: 180
# cond: (region == "yunmu" or region == "xuezhao") and ladder >= 5
# cg: ev_ambush_bandits
# kind: ambush
The pass is too quiet. Then a rope-net of Qi snaps up out of the dust, and three figures rise from behind the rocks: two sword cultivators in mismatched armour and a woman whose hands are dripping with water that does not fall.
"Fifty spirit stones, or your bones," says the biggest. "We're not fussy about which."
+ {stones >= 50} [Pay fifty spirit stones]
    ~ money(-50)
    They let you pass and argue about the split before you are out of earshot.
    -> END
+ {stones < 50} [§lock:You need 50 spirit stones§Pay fifty spirit stones] -> END
+ [Break through the net and run]
    ~ temp fled = chance(0.4)
    {fled:
        You tear the net with a burst of Qi that leaves your meridians burning, and you are gone down the slope before they can follow.
        ~ injure(10)
        -> END
    - else:
        The net holds just long enough. # fight: bandits
        -> ambush_bandits_after
    }
+ {talent("truth_eye")} [See the flaw in the water-woman's net (Truth-Seeing Eye)]
    The net's threads all run back to her left hand, and her left hand is shaking. You step through the one gap in it and are down the slope before she understands what you saw.
    -> END
+ {talent("tyrant")} [§fate:they are more afraid of you than they look§Let the Tyrant Body's pressure roll off you (Tyrant Body)]
    ~ temp cowed = intimidate("tyrant")
    {cowed:
        The pressure rolls off you like heat off a forge. The biggest one lowers his sword first. "Wrong traveller," he says, and they melt back behind the rocks.
        -> END
    - else:
        "A trick!" the biggest one roars, and all three come at you at once. # fight: bandits
        -> ambush_bandits_after
    }
+ {talent("fiend_eye")} [§fate:fear spreads, and so does your name§Turn the Fiend Eye on them (Fiend Eye)]
    ~ temp feared = intimidate("fiend")
    {feared:
        You look at the water-woman with the Fiend Eye, and the water in her hands falls at last. All three of them run.
        -> END
    - else:
        "A trick!" the biggest one roars, and all three come at you at once. # fight: bandits
        -> ambush_bandits_after
    }
+ [§fate:three of them, and their packs are full§Fight all three]
    You draw. The water cultivator smiles. # fight: bandits
    -> ambush_bandits_after

=== ambush_bandits_after ===
{won:
    The pass is quiet again, the right kind of quiet this time. Whatever they took from other travellers is in their packs, and now it is yours.
    ~ log("Cut through three bandit cultivators at a mountain pass.")
- else:
    They take everything they can find and leave you on the rocks for the hawks. The hawks are not interested.
    ~ money(-40)
}
-> END

=== road_cultivator ===
# id: road_cultivator
# title: A Fire on the Road
# trigger: travel
# adult
# weight: 4
# cooldown: 720
# cg: ev_road_cultivator
# kind: adult
At dusk you see a small fire off the road, and beside it a lone cultivator roasting a hare. {male: She is about twenty-nine, in a travel-stained blue robe, with a sword in a sharkskin sheath and a laugh that carries.|He is about thirty-one, broad-shouldered in a travel-stained blue robe, with a sword in a sharkskin sheath and a laugh that carries.}
"{male: Lan Qiu|Shen Ye}, rogue cultivator, no sect, no fixed abode, no manners." {male: She|He} waves the spit. "There's enough hare for two. Sit, before I change my mind."
+ [Share the fire and the hare]
    You trade stories until the fire burns low: sects you have both learned to dislike, roads you have both walked, a teahouse in Cloudmist that you will both swear by.
    -> road_cultivator_night
+ [Wave and keep walking]
    "Your loss!" {male: she|he} calls cheerfully, and goes back to the hare.
    -> END

=== road_cultivator_night ===
The stars come out sharp and cold. {male: Lan Qiu|Shen Ye} pulls a blanket around {male: her|his} shoulders and looks at you sideways across the embers.
"I'm going to say something forward," {male: she|he} says. "The road is long, the night is cold, and I like you. If you'd like to share the blanket, I would too. If not, I'll sleep on my side of the fire and think no less of you."
+ [Share the blanket]
    {adult_ok(age, 29):
        You move around the fire. {male: She|He} lifts the edge of the blanket for you, and {male: her|his} hand is warm when it finds yours.
        {male: Her|His} kiss tastes of smoke and wild hare and plum wine. The blanket slides from {male: her|his} shoulders, and neither of you reaches to pull it back. The fire burns down to a red glow, and then to nothing at all...
        ...
        You wake at dawn with frost on the blanket and {male: her|his} arm across your chest. {male: She|He} is already awake, watching the sky turn pale.
        "Good road to you," {male: she|he} says when you part at the crossroads, "and good company the next time it's cold."
        ~ dao(0.02)
        ~ log("Shared a fire and a blanket with a rogue cultivator on the road.")
    - else:
        You share the blanket and talk until you both fall asleep, back to back against the cold.
    }
    -> END
+ [Thank {male: her|him} and sleep on your own side]
    "Fair enough." {male: She|He} smiles and rolls over. In the morning, {male: she|he} leaves you the last of the hare and a scrawled map of the best springs between here and the next town.
    -> END

=== open_beast ===
# id: open_beast
# title: A Beast in the Night
# trigger: seclusion
# weight: 10
# cg: ev_open_beast
# kind: fight
{open_air: You are sitting in the open with your eyes closed and your Qi turning slowly when you feel it: breath on the back of your neck. | Your seclusion breaks at the sound of claws on the stone at your cave mouth.}
A spirit beast has smelled the Qi you are gathering, and it is hungry for it.
+ [Rise and fight]
    You open your eyes. The beast is already moving. # fight: curious_beast
    {won:
        You finish your seclusion with its beast core in your hand.
    - else:
        You drive it off at last, but the seclusion is broken, and so is something in your left arm.
        ~ injure(20)
    }
    -> END
+ {talent("dragon_bone")} [Let it smell the dragon in your bones (True Dragon Bone)]
    The beast's breath stops. When you open your eyes it is crouched low with its ears flat, and then it is gone, and in the grass where it lay is a beast core, left like an apology.
    ~ money(20)
    -> END
+ [§fate:a coin's chance in the dark§Stay perfectly still]
    ~ temp left = chance(0.5)
    {left:
        It circles you twice, sniffing, then pads away into the dark. Your heart is racing too hard to cultivate for the rest of the night.
        -> END
    - else:
        It does not go away. # fight: curious_beast
        {not won:
            ~ injure(20)
        }
        -> END
    }

=== open_thief ===
# id: open_thief
# title: A Thief at the Edge of Your Senses
# trigger: seclusion
# cond: open_air
# weight: 8
# cg: ev_open_thief
# kind: fight
Deep in seclusion, your senses are wide and thin as mist. Something moves through that mist: a careful, practised step, and a hand reaching for the storage pouch at your side.
+ [Seize the hand]
    Your eyes open. The thief is a cultivator, and he is not happy to see them open. # fight: thief
    {won:
        He had robbed others before you. Now his pouch is yours.
    - else:
        He leaves with your pouch and a cut that you will feel for a week.
        ~ money(-15)
        ~ injure(7)
    }
    -> END
+ {attr("divine_sense") >= 22} [Bind his hand with your senses without opening your eyes (Divine Sense 22)]
    Your senses close on his wrist like a fist. He gasps, drops your pouch and his own, and flees into the dark. You never open your eyes.
    ~ money(15)
    ~ insight(0.03)
    -> END
+ {attr("divine_sense") < 22} [§lock:Divine Sense 22§Bind his hand with your senses] -> END
+ [Let him take it; do not break your cultivation]
    You let the pouch go. The Qi in your meridians never wavers, and when you finally open your eyes at dawn, you are lighter in pouch and in spirit.
    ~ money(-15)
    ~ insight(0.05)
    -> END

=== sect_summons ===
# id: sect_summons
# title: A Knock on the Cave Door
# trigger: seclusion
# cond: not open_air and sect != "" and rank != "servant"
# weight: 6
# cg: ev_sect_summons
# kind: story
A paper crane slips through the crack of your sealed cave door and unfolds itself on the floor, smelling of {sect == "Xuanji Sect": jade incense|{sect == "Xuesha Sect": old blood|pine resin and ink}}.
"{sect} summons its disciples to the main hall," it says in a dry voice. "Absence will be noted."
+ [Answer the summons]
    It is a long ceremony about nothing in particular. You are noticed being present, which is the point. A senior brother gives each disciple a pill for their patience.
    ~ give("qi_gathering", 1)
    ~ wait(3)
    -> END
+ [Ignore it and reseal the door]
    You burn the crane in your palm. Somebody will remember, but not today.
    ~ dao(-0.01)
    -> END
