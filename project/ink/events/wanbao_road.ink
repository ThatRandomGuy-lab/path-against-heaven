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
In the evening ten thousand lanterns burn over the main street of Wanbao City, and the crowd is so thick that you can hardly lift your arms. Then something touches your sleeve, as light as a moth. # mood: 0=calm, you=surprise
~ temp caught = talent("truth_eye") or attr("divine_sense") >= 24 or chance(0.4 + ladder * 0.04)
{caught:
    Your hand closes around a thin wrist. It belongs to a youth of about twenty with a scholar's gentle face and a beggar's clothes. He smiles, but you can feel his pulse racing with fear. # mood: 0=fear, you=cold
    "Fellow Daoist has sharp eyes!" he says quickly. "The city watch pays ten spirit stones for me, and then they break my fingers. But I have a friend who sells talismans at half the price of the Wanbao Pavilion. Is that not worth more to you?" # mood: 0=smile, you=doubt
    + [Hand him to the city watch]
        The captain of the watch counts ten spirit stones into your palm. The youth does not beg. He only looks down at his fingers, and then the guards drag him away. # mood: 0=sad, you=calm
        ~ money(10)
        -> END
    + [Let him lead you to his "friend"]
        Behind a dye-works sits a fat dealer with a ring on every finger. "Twelve spirit stones for a Sharp Edge Talisman!" he wails, and real tears stand in his eyes. "At this price my children will eat grass!" # mood: 0=weep, you=doubt
        + + {stones >= 12} [Buy a Sharp Edge Talisman for 12 spirit stones]
            He weeps while he counts your spirit stones twice. # mood: 0=weep, you=calm
            ~ money(-12)
            ~ give("tal_edge", 1)
            -> END
        + + {stones < 12} [§lock:You need 12 spirit stones§Buy a Sharp Edge Talisman for 12 spirit stones] -> END
        + + [Buy nothing]
            "Eleven!" he screams after you, and his voice breaks with pain. "Eleven, and you are a murderer!" # mood: 0=terror, you=cold
            -> END
    + [Let him go]
        You open your hand, and his smile disappears. "I owe you five fingers," he says quietly, and for the first time he looks honest. "I will not forget it." Then the crowd swallows him. # mood: 0=cold, you=surprise
        ~ dao(0.02)
        -> END
- else:
    You turn around, but you see only strange faces. Then you reach for your pouch, and a chill runs down your back. It is much lighter than before. # mood: 0=calm, you=fear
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
It is late in the evening, and the tavern is full of travellers. Wine makes people careless, and whoever listens can learn a great deal here. # mood: you=calm
"The old shrine glows at night!" shouts a drunken caravan guard, and he strikes his chest. "Did I run? Ten ghosts came, and I stared them down!" Near him a woman in the red robe of the Xuesha Sect is drinking, and nobody dares to sit at her table. In the darkest corner a pedlar is selling the map of a secret realm. # mood: you=doubt
+ [Buy a jar and listen]
    ~ money(-3)
    You put a jar of wine in front of the caravan guard. With every cup there are more ghosts. But one thing in his story never changes: the light in the shrine north-west of Qinghe City. When he speaks of it, his hand trembles. # mood: you=think
    ~ rumour("A caravan guard swears the old shrine north-west of Qinghe City glows at night.")
    -> END
+ [Ask about the beasts]
    {tide: "The tide has come," says a hunter with a bandaged arm. "Willow Ferry is begging for swords. If you want to help, go tonight." | "It's quiet in the forest," says a hunter with a worried face. "I've hunted there for twenty years, and it's never this quiet unless something is coming."}
    -> END
+ {attr("charm") >= 20} [Buy the woman in Xuesha red a drink (Charm 20)]
    She looks at the cup, and then at you, with bitter eyes. "You have courage, so I will give you a warning," she says. "Our elders are counting heads in the villages of Qinghe. When they have finished counting, they will come with ropes. Do not be in a village on that day." # mood: you=surprise
    ~ rumour("A drunken Xuesha disciple says that her sect is counting heads in the Qinghe villages before the next raids.")
    -> END
+ {attr("charm") < 20} [§lock:Charm 20§Buy the woman in Xuesha red a drink] -> END
+ {talent("truth_eye")} [Look at the map-seller's map (Truth-Seeing Eye)]
    Everybody else sees a clumsy forgery. But under the black ink your eye finds a second writing, as pale as smoke: a real shrine, and a note about a door with a riddle. You offer ten spirit stones with a calm face, and the pedlar grins, because he believes that he is cheating you. # mood: you=think
    ~ money(-10)
    ~ rumour("The old shrine north-west of Qinghe City is a secret realm. Its riddle door answers to learning, or to strength.")
    ~ insight(0.05)
    -> END
+ [Drink alone]
    You sit at the window and listen to the laughter. Nobody is hunting you tonight. For a cultivator, such evenings are rare. # mood: you=relief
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
Night has fallen over Wanbao City. In the middle of a black pond stands the House of Drifting Lanterns, three storeys high, with walls of paper and curtains of red silk. A single arched bridge leads to its door, and a thousand small lights float on the water around it. # mood: 0=calm, you=awe
A woman in violet silk is waiting for you on the bridge. She is twenty-seven years old, and her back is as straight as a sword, for she was once a cultivator herself. "I am Yue Lan," she says, and she bows. "The most famous guqin of the city," somebody whispers behind you. "Lords have waited for a month to hear her!" # mood: 0=smile, you=surprise
She looks at you, and her smile becomes warmer. "Few cultivators come here for the music," she says. "First we will drink tea. Everything else happens only if both of us wish it. That is the rule of this house, and nobody has ever broken it twice." # mood: 0=smile, you=calm
+ [Share tea and listen to her play the guqin]
    She plays for an hour, and the noise of the city disappears. You see snow falling on plum trees, and somebody who waits at a gate. When the last string falls silent, you notice that your cheeks are wet. Then she leans closer and lowers her voice. "The Xuesha disciples are buying medicine by the cartload," she says. "Nobody buys so much medicine unless he is preparing for war." # mood: 0=calm, you=think
    ~ money(-10)
    ~ rumour("Yue Lan of the Drifting Lanterns says the Xuesha Sect is buying medicine by the cartload.")
    -> END
+ [Ask whether she would spend the night with you (30 spirit stones)]
    -> pleasure_house_night
+ [Thank her and leave]
    She bows, and she is not offended. "The lanterns burn every night," she says gently. "Come back when your heart is lighter, honoured cultivator." # mood: 0=smile, you=tired
    -> END

=== pleasure_house_night ===
{adult_ok(age, 27):
    Yue Lan puts down her cup. For a long moment she looks into your eyes, and your heart begins to beat faster. # mood: 0=think, you=calm
    "I would like that," she says, and she means it. "My door is the one with the painted moth. If one of us no longer wishes it, we say so, and nobody will be angry." # mood: 0=warm, you=smile
    + {stones >= 30} [Follow her upstairs]
        ~ money(-30)
        Her room smells of sandalwood and rain. She draws the pins out of her hair, one after another, and it falls down her back like black water. Then she takes your hand and lays it on the knot of her sash. "Slowly," she whispers. "We have the whole night." # mood: 0=smile, you=shy
        The silk slides to the floor. Her skin is warm, and her breath is hot against your neck. When your hands tremble, she laughs softly and leads them, and soon neither of you is laughing any more. She draws you down to her, her fingers close in your hair, and the lantern beside the bed burns lower and lower, until it goes out... # mood: 0=laugh, you=warm
        ...
        You wake before dawn. Her head lies on your shoulder, and outside the last lights are floating on the water. For the first time in many months, your heart is completely calm. # mood: 0=closed, you=relief
        ~ dao(0.03)
        ~ wait(1)
        ~ log("Spent a night with Yue Lan in the House of Drifting Lanterns.")
        -> END
    + {stones < 30} [§lock:You need 30 spirit stones§Follow her upstairs] -> END
    + [Change your mind]
        "Then we will finish our tea," says Yue Lan, and she fills your cup with a smile. There is no reproach in her eyes. # mood: 0=smile, you=calm
        -> END
- else:
    Yue Lan smiles and shakes her head, and she fills your cup again. She plays until late in the evening, and you go home with a beautiful song in your ears. # mood: 0=warm, you=smile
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
Where the road narrows between two rocks, a man of about forty is sitting on a stone and eating a peach. He wears the faded robe of a disciple whose sect has thrown him out, and a sword lies across his knees. He stands at the twelfth layer of Qi Condensation, and he lets you feel it. # mood: 0=proud, you=doubt
"I greet you, Fellow Daoist!" he says, and he cups his fists correctly. "Today this road belongs to me, and the toll is twenty spirit stones. Please pay it. I do not like to kill people." # mood: 0=smile, you=calm
+ {stones >= 20} [Pay the twenty spirit stones]
    ~ money(-20)
    He takes the spirit stones with trembling hands, bows, and steps aside. "Many thanks," he says. "For your sake, I hope that we will not meet again." # mood: 0=fear, you=calm
    -> END
+ {stones < 20} [§lock:You need 20 spirit stones§Pay the twenty spirit stones] -> END
+ [§fate:words can fill a belly, sometimes§Talk him out of it]
    ~ temp talked = chance(0.3 + ladder * 0.03)
    {talked:
        You ask him about his old sect, and his answers become more and more quiet. "My master taught me never to rob the weak," he says at last, and his face turns red with shame. "Go, before I remember how hungry I am." # mood: 0=shame, you=think
        ~ dao(0.02)
        -> END
    - else:
        "My sect also gave me pretty words when it threw me out," he says, and his face turns hard. "I could not eat them." # fight: rogue_toll # mood: 0=bitter, you=calm
        -> ambush_toll_after
    }
+ [Run for it]
    ~ temp fled = chance(0.55)
    {fled:
        You are past him before his sword leaves its sheath, and his curses follow you for a long way. # mood: 0=rage, you=resolve
        -> END
    - else:
        You have taken only three steps when he lands in front of you like a hawk. "I am sorry," he says, and he means it. # fight: rogue_toll # mood: 0=sad, you=shock
        -> ambush_toll_after
    }
+ {talent("truth_eye")} [See what he is really guarding (Truth-Seeing Eye)]
    His sword is cracked under its wrapping, and he has eaten nothing but this peach for three days. You sit down beside him and give him half of your rations. He eats like a starving wolf, and tears run down his cheeks. # mood: 0=weep, you=warm
    "Go in peace, Fellow Daoist," he says without lifting his head. "Tomorrow I will look for honest work. I swear it." # mood: 0=resolve, you=smile
    ~ dao(0.04)
    -> END
+ {talent("tyrant")} [§fate:he is more afraid of you than he looks§Let the Tyrant Body's pressure roll off you (Tyrant Body)]
    ~ temp cowed = intimidate("tyrant")
    {cowed:
        You release the pressure of your body, and the road begins to crack. The peach falls out of his hand. "Spare me, Senior!" he cries, and he flees behind the rocks. # mood: 0=terror, you=cold
        -> END
    - else:
        The blood leaves his face, but hunger is stronger than fear, and he draws his sword. # fight: rogue_toll # mood: 0=fear, you=surprise
        -> ambush_toll_after
    }
+ {talent("fiend_eye")} [§fate:fear spreads, and so does your name§Turn the Fiend Eye on him (Fiend Eye)]
    ~ temp feared = intimidate("fiend")
    {feared:
        He looks into your red eye, and a scream sticks in his throat. He strikes his forehead against the road three times and crawls away backwards. By tomorrow every inn on this road will speak of you. # mood: 0=terror, you=threat
        -> END
    - else:
        He looks into your red eye and begins to shake. "A demon!" he screams. "You will not eat my soul!" # fight: rogue_toll # mood: 0=terror, you=threat
        -> ambush_toll_after
    }
+ [Draw your sword]
    "What a pity," he says sadly, and he puts the peach down on the stone. Then killing intent fills the narrow road. # fight: rogue_toll # mood: 0=threat, you=resolve
    -> ambush_toll_after

=== ambush_toll_after ===
{won:
    He falls beside his stone. "They threw me out for one stolen pill," he whispers, and then his eyes grow still. In his pouch there are fewer than twenty spirit stones. # mood: 0=closed, you=sad
    ~ log("Killed a rogue cultivator who tried to rob you on the road.")
- else:
    You wake at the side of the road, and the toll is gone from your pouch. On your chest lies half a peach. He has left you alive, and your face burns with shame. # mood: 0=calm, you=shame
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
Broken carts lie in the pass, and no bird is singing. Before you can turn back, a net of flowing water leaps out of the dust and closes over your head. Three masked cultivators rise from behind the rocks. # mood: 0=threat, 1=cold, you=surprise
"Fifty spirit stones, or your life!" roars the biggest one, a man with the shoulders of a bull. Beside him stands a cold-eyed woman, and the threads of the net run into her hands. The third one hides behind them both. "Big Brother," he whispers with chattering teeth, "are you sure? This one does not look afraid!" # mood: 0=rage, 1=cold, you=calm
+ {stones >= 50} [Pay fifty spirit stones]
    ~ money(-50)
    You throw the bag at their feet, and the net dissolves. You walk away, burning with anger, but you remember three pairs of eyes. A cultivator's revenge is not late after ten years. # mood: 0=joy, 1=sneer, you=angry
    -> END
+ {stones < 50} [§lock:You need 50 spirit stones§Pay fifty spirit stones] -> END
+ [Break through the net and run]
    ~ temp fled = chance(0.4)
    {fled:
        You burn half of your Qi in one breath. The net tears, and you throw yourself down the slope with burning meridians, while the voices behind you become smaller and smaller. # mood: 0=angry, 1=surprise, you=pain
        ~ injure(10)
        -> END
    - else:
        You throw yourself against the net, and it bends, but it does not break. "Nobody has ever torn it," says the woman coldly. # fight: bandits # mood: 0=sneer, 1=cold, you=resolve
        -> ambush_bandits_after
    }
+ {talent("truth_eye")} [See the flaw in the woman's net (Truth-Seeing Eye)]
    All the threads run back to her left hand, and that hand is hurt. Every ten breaths it trembles, and a hole opens in the net. You count to ten and walk through it. "Impossible!" cries the woman behind you. # mood: 0=shock, 1=shock, you=proud
    -> END
+ {talent("tyrant")} [§fate:they are more afraid of you than they look§Let the Tyrant Body's pressure roll off you (Tyrant Body)]
    ~ temp cowed = intimidate("tyrant")
    {cowed:
        The pressure of your body fills the pass like thunder, and the net bursts. The big man lowers his sword with a grey face. "We have made a mistake, Senior," he says hoarsely. "Please forget that you saw us." # mood: 0=fear, 1=fear, you=cold
        -> END
    - else:
        "It is only a trick!" roars the big man, although cold sweat runs down his face. "There are three of us!" # fight: bandits # mood: 0=rage, 1=doubt, you=calm
        -> ambush_bandits_after
    }
+ {talent("fiend_eye")} [§fate:fear spreads, and so does your name§Turn the Fiend Eye on them (Fiend Eye)]
    ~ temp feared = intimidate("fiend")
    {feared:
        The woman sees her own death in your eye, and her net falls to the ground as simple water. "Run!" she screams. All three of them run, and they will tell others about you. # mood: 0=terror, 1=terror, you=threat
        -> END
    - else:
        "Do not look at that eye!" shouts the woman, and she throws up her sleeve. "Attack, before it opens again!" # fight: bandits # mood: 0=fear, 1=angry, you=cold
        -> ambush_bandits_after
    }
+ [§fate:three of them, and their packs are full§Fight all three]
    You draw your weapon, and your killing intent makes the net tremble. "At last," says the woman with a cold smile. "Somebody who does not beg." # fight: bandits # mood: 0=angry, 1=cold, you=threat
    -> ambush_bandits_after

=== ambush_bandits_after ===
{won:
    The last of them falls. In their packs you find the rings and letters of other travellers, and your anger turns into grief. From today on, the carts will come through here safely. # mood: 0=pain, 1=pain, you=angry
    ~ log("Cut through three bandit cultivators at a mountain pass.")
- else:
    They empty your pouch and leave you on the rocks for the hawks. You lie there until the stars come out. Then you begin to crawl, and you swear that you will come back. # mood: 0=laugh, 1=sneer, you=resolve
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
It is getting dark, and the next town is still far away. Then you see a small fire beside the road, and a cultivator who is roasting a hare over it. {male: She is twenty-nine years old and wears a blue robe that is grey with dust. A long sword leans against her knee.|He is thirty-one years old and broad-shouldered, and he wears a blue robe that is grey with dust. A long sword leans against his knee.} # mood: 0=smile, you=surprise
"Do not be afraid, fellow Daoist!" {male: she|he} calls with a loud laugh. "I am {male:Lan Qiu|Shen Ye}. I have no sect, no master and no home, and tonight I have a hare that is much too big for me. Come and sit down before the wolves smell it!" # mood: 0=laugh, you=surprise
+ [Share the fire and the hare]
    The meat is hot, and the plum wine is strong. You tell each other of the roads you have walked, of elders who took bribes and of brothers who did not come back. It is long since anybody listened to you like this, and you do not notice how late it has become. # mood: 0=joy, you=smile
    -> road_cultivator_night
+ [Wave and keep walking]
    "Then go with Heaven, fellow Daoist!" {male: she|he} calls after you. For a long time you can still see the little fire behind you in the dark. # mood: 0=laugh, you=calm
    -> END

=== road_cultivator_night ===
The stars are shining, and the night has become bitterly cold. {male: Lan Qiu|Shen Ye} pulls a blanket around {male: her|his} shoulders and is silent for a while. In the light of the embers you see that {male: her|his} face has grown red, and it is not from the wine. # mood: 0=think, you=calm
"I am no good with fine words," {male: she|he} says at last. "The road is long, and tomorrow each of us may be dead. I like you. If you wish it too, come to me under this blanket. If you do not, I will sleep on my side of the fire, and we remain good friends." # mood: 0=shy, you=surprise
+ [Share the blanket]
    {adult_ok(age, 29):
        You walk around the fire. {male: She|He} lifts the blanket for you, and {male: her|his} hand is warm when it closes around yours. # mood: 0=warm, you=smile
        {male: Her|His} kiss tastes of smoke and plum wine. {male: Her|His} heart beats against your chest, fast and strong. The blanket slides from {male: her|his} shoulders and then the robe, and neither of you feels the cold any more. The fire burns down to a red glow, and nobody gets up to feed it...
        ...
        When you wake, there is frost on the blanket, and {male: her|his} arm lies across your chest. {male: She|He} is already awake and watches how the sky turns red. # mood: 0=calm, you=surprise
        At the crossroads {male: she|he} cups {male: her|his} fists, and {male: her|his} eyes are shining. "The green hills do not change, the rivers flow on," {male: she|he} says. "We will meet again!" # mood: 0=smile, you=warm
        ~ dao(0.02)
        ~ log("Shared a fire and a blanket with a rogue cultivator on the road.")
    - else:
        You sit back to back under the blanket and talk until you fall asleep. It keeps the cold away, and the loneliness too. # mood: 0=smile, you=relief
    }
    -> END
+ [Thank {male: her|him} and sleep on your own side]
    "Good. An honest word is worth more than wine," {male: she|he} says with a smile, and {male: she|he} turns over. When you wake in the morning, {male: she|he} is gone. Beside you lie the rest of the hare and a drawing of all the springs on the road. # mood: 0=smile, you=smile
    -> END

=== open_beast ===
# id: open_beast
# title: A Beast in the Night
# trigger: seclusion
# weight: 10
# cg: ev_open_beast
# kind: fight
{open_air: It is the darkest hour of the night. You are sitting under the open sky in deep seclusion when you feel hot breath on the back of your neck. | It is the darkest hour of the night. You are sitting in deep seclusion when claws scratch over the stone at the mouth of your cave.}
A spirit beast has smelled the Qi that you are gathering. For such a creature, a cultivator with closed eyes is easy prey. Cold sweat runs down your back. # mood: you=fear
+ [Rise and fight]
    You open your eyes, and two burning eyes look back at you. Then the beast leaps. # fight: curious_beast # mood: you=shock
    {won:
        You take the beast core, which is still warm, and you cultivate until sunrise. Nothing else dares to come near. # mood: you=relief
    - else:
        You drive it away at last, but your left arm hangs down, and your seclusion is broken. # mood: you=pain
        ~ injure(20)
    }
    -> END
+ {talent("dragon_bone")} [Let it smell the dragon in your bones (True Dragon Bone)]
    You do not move, and you let one breath of the dragon rise from your bones. The growl stops at once. When you open your eyes, the beast is gone, and a beast core lies in front of your knees like a tribute to a king. # mood: you=proud
    ~ money(20)
    -> END
+ [§fate:a coin's chance in the dark§Stay perfectly still]
    ~ temp left = chance(0.5)
    {left:
        You stop breathing. The beast walks around you twice, and then its steps go away into the dark. But your heart beats so wildly that you cannot cultivate again that night. # mood: you=fear
        -> END
    - else:
        You stop breathing. The beast walks around you once, and then it opens its jaws. # fight: curious_beast # mood: you=terror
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
Your fire has almost burned down, and in deep seclusion your senses lie over the ground like thin mist. Then somebody steps into that mist, light and careful, and a hand reaches for the storage pouch at your side. # mood: 0=calm, you=closed
If you break off now, you lose the insight of this night. If you do not, you lose your spirit stones. # mood: 0=calm, you=think
+ [Seize the hand]
    Your fingers close around his arm, and above the mask his eyes grow wide. "You should have stayed asleep," he hisses, and a blade flashes in his other hand. # fight: thief # mood: 0=threat, you=resolve
    {won:
        He lies beside the ashes of your fire. In his pouch you find the names of four other people, and you understand that none of them woke up in time. # mood: 0=closed, you=sad
    - else:
        He throws you into the ashes and tears the pouch from your belt. "Be glad that you are alive," he says. You will feel the cut in your side for a week. # mood: 0=sneer, you=hurt
        ~ money(-15)
        ~ injure(7)
    }
    -> END
+ {attr("divine_sense") >= 22} [Bind his hand with your senses without opening your eyes (Divine Sense 22)]
    Your divine sense closes around his wrist like an iron ring. "Spare me, Senior!" he gasps in terror. He drops your pouch, throws his own beside it, and flees into the night. # mood: 0=terror, you=cold
    ~ money(15)
    ~ insight(0.03)
    -> END
+ {attr("divine_sense") < 22} [§lock:Divine Sense 22§Bind his hand with your senses without opening your eyes] -> END
+ [Let him take it; do not break your cultivation]
    Anger rises in you, and you let it pass. Spirit stones can be earned again. When the sun rises, you have understood something that no thief can ever take from you. # mood: 0=calm, you=resolve
    ~ money(-15)
    ~ insight(0.05)
    -> END

=== sect_summons ===
# id: sect_summons
# title: A Paper Crane at the Cave Door
# trigger: seclusion
# cond: not open_air and sect != "" and rank != "servant"
# weight: 6
# cg: ev_sect_summons
# kind: story
You have been in seclusion for days when a paper crane slips through the crack of your cave door and unfolds in the candlelight. It smells of {sect == "Xuanji Sect": jade incense|{sect == "Xuesha Sect": old blood|pine resin and ink}}. # mood: you=surprise
"All disciples of the {sect} are called to the main hall," it says in the stern voice of an elder. "The names of those who are missing will be written down." To leave your seclusion now would cost you days of progress, but an elder with a list has a long memory. # mood: you=think
+ [Answer the summons]
    For three days you stand among hundreds of disciples, while the elders read out the rules of the ancestors. At the end everybody who came receives a pill. "Loyalty is remembered," says the elder on the platform, and he looks at you and nods. # mood: you=smile
    ~ give("qi_gathering", 1)
    ~ wait(3)
    -> END
+ [Ignore it and reseal the door]
    You hold the crane over the candle, and it burns without a sound. But it takes a long time until your heart is calm again. # mood: you=doubt
    ~ dao(-0.01)
    -> END
