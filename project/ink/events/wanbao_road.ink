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
Ten thousand lanterns light the main street of Wanbao City. You push through the crowd. # mood: 0=calm, you=surprise
Suddenly something touches your sleeve.
«A thief?»
~ temp caught = talent("truth_eye") or attr("divine_sense") >= 24 or chance(0.4 + ladder * 0.04)
{caught:
    Your hand shoots out and closes around a thin wrist! # mood: 0=fear, you=cold
    It belongs to a young man of about twenty, with a scholar's face and a beggar's clothes. His pulse is racing.
    "Fellow Daoist has sharp eyes!" he says with a stiff smile. "The city watch pays ten spirit stones for me. But then they break my fingers!" # mood: 0=smile, you=doubt
    "I know a dealer. Talismans at half the price of the Wanbao Pavilion! Is that not worth more?"
    + [Hand him to the city watch]
        Ten spirit stones land in your palm. # mood: 0=sad, you=calm
        The thief does not beg. He only looks at his fingers, and the guards drag him away.
        ~ money(10)
        -> END
    + [Let him lead you to his "friend"]
        In a dark yard sits a fat dealer with a ring on every finger. # mood: 0=weep, you=doubt
        "Twelve spirit stones for a Sharp Edge Talisman!" he wails. "At this price my children will eat grass!"
        «Half price. He is not even lying.»
        + + {stones >= 12} [Buy a Sharp Edge Talisman for 12 spirit stones]
            He counts your spirit stones twice and weeps the whole time. # mood: 0=weep, you=calm
            ~ money(-12)
            ~ give("tal_edge", 1)
            -> END
        + + {stones < 12} [§lock:You need 12 spirit stones§Buy a Sharp Edge Talisman for 12 spirit stones] -> END
        + + [Buy nothing]
            "Eleven!" he screams after you. "Eleven, and you are a murderer!" # mood: 0=terror, you=cold
            -> END
    + [Let him go]
        You open your hand. His smile disappears. # mood: 0=cold, you=surprise
        "I owe you five fingers," he says quietly. "This one never forgets a debt."
        A moment later the crowd has swallowed him.
        ~ dao(0.02)
        -> END
- else:
    You spin around, but there are only strange faces. # mood: 0=calm, you=fear
    You reach for your pouch, and your heart sinks. It is lighter!
    «Eight spirit stones, gone! If I ever catch that hand...»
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
It is late, and the tavern is full. Wine makes tongues loose, and a loose tongue can be worth more than a spirit stone. # mood: you=calm
"The old shrine glows at night!" roars a drunken caravan guard. "Ten ghosts came out! Did I run? I stared them down!" # mood: you=doubt
"You ran so fast that you lost a shoe!" somebody shouts, and the whole room laughs.
Beside the wall a woman in the red robe of the Xuesha Sect drinks alone. Nobody dares to sit near her. In the corner a pedlar whispers about the map of a secret realm.
+ [Buy a jar and listen]
    ~ money(-3)
    You put a jar in front of the guard. With every cup there are more ghosts. # mood: you=think
    But one thing never changes: a light in the shrine north-west of Qinghe City. When he speaks of it, his hand trembles.
    «He really saw something.»
    ~ rumour("A caravan guard swears the old shrine north-west of Qinghe City glows at night.")
    -> END
+ [Ask about the beasts]
    {tide: "The tide has come!" says a hunter with a bandaged arm. "Willow Ferry is begging for swords. If you want to help, go tonight!" | "It's quiet in the forest," says an old hunter, and his face is grey. "Twenty years I've hunted there. It's only this quiet when something is coming."}
    -> END
+ {attr("charm") >= 20} [Buy the woman in Xuesha red a drink (Charm 20)]
    She looks at the cup, then at you. A cold laugh. # mood: you=surprise
    "You have courage. So here is a warning. Our elders are counting heads in the villages of Qinghe."
    "When they have finished counting, they will come with ropes. Do not be in a village on that day."
    ~ rumour("A drunken Xuesha disciple says that her sect is counting heads in the Qinghe villages before the next raids.")
    -> END
+ {attr("charm") < 20} [§lock:Charm 20§Buy the woman in Xuesha red a drink] -> END
+ {talent("truth_eye")} [Look at the map-seller's map (Truth-Seeing Eye)]
    Everybody else sees a clumsy forgery. Your eye sees a second writing under the ink! # mood: you=think
    A real shrine. A door. A riddle.
    "Ten spirit stones," you say with a bored face. The pedlar grins from ear to ear. He believes that he is cheating you!
    ~ money(-10)
    ~ rumour("The old shrine north-west of Qinghe City is a secret realm. Its riddle door answers to learning, or to strength.")
    ~ insight(0.05)
    -> END
+ [Drink alone]
    You sit at the window with your cup. Nobody is hunting you tonight. # mood: you=relief
    «How many evenings like this does a cultivator get?»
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
In the middle of a black pond stands the House of Drifting Lanterns, three storeys of red silk and paper walls. A thousand small lights float around it. # mood: 0=calm, you=awe
A woman in violet silk waits on the bridge. She is twenty-seven, and her back is as straight as a sword. # mood: 0=smile, you=surprise
«A cultivator? No. But she was one once.»
"I am Yue Lan," she says, and she bows.
"Yue Lan herself!" somebody gasps behind you. "Lords have waited a month to hear her guqin!"
Her smile becomes warmer. "Few cultivators come here for the music," she says. "First we drink tea. Everything else happens only if both of us wish it. That is the rule of this house." # mood: 0=smile, you=calm
"Nobody has ever broken it twice."
+ [Share tea and listen to her play the guqin]
    The first string sounds, and the noise of the city is gone. # mood: 0=calm, you=think
    Snow falls on plum trees. Somebody waits at a gate. When the last string is silent, your cheeks are wet.
    She leans closer. "The Xuesha disciples are buying medicine by the cartload," she whispers. "Who needs so much medicine, if not for a war?"
    ~ money(-10)
    ~ rumour("Yue Lan of the Drifting Lanterns says the Xuesha Sect is buying medicine by the cartload.")
    -> END
+ [Ask whether she would spend the night with you (30 spirit stones)]
    -> pleasure_house_night
+ [Thank her and leave]
    "The lanterns burn every night," she says gently. "Come back when your heart is lighter, honoured cultivator." # mood: 0=smile, you=tired
    -> END

=== pleasure_house_night ===
{adult_ok(age, 27):
    Yue Lan puts down her cup and looks into your eyes for a long moment. Your heart begins to beat faster. # mood: 0=think, you=calm
    "I would like that," she says, and she means it. "My door is the one with the painted moth. If one of us no longer wishes it, we say so, and nobody will be angry." # mood: 0=warm, you=smile
    + {stones >= 30} [Follow her upstairs]
        ~ money(-30)
        Her room smells of sandalwood and rain. # mood: 0=smile, you=shy
        She draws the pins out of her hair, one after another, and it falls down her back like black water. Then she takes your hand and lays it on the knot of her sash.
        "Slowly," she whispers. "We have the whole night."
        The silk slides to the floor. Her skin is warm, and her breath is hot against your neck. # mood: 0=laugh, you=warm
        Your hands tremble. She laughs softly and leads them, and soon neither of you is laughing any more. She draws you down to her, her fingers close in your hair, and the lantern beside the bed burns lower and lower, until it goes out...
        ...
        You wake before dawn. Her head lies on your shoulder, and outside the last lights drift on the water. # mood: 0=closed, you=relief
        For the first time in many months, your heart is completely calm.
        ~ dao(0.03)
        ~ wait(1)
        ~ log("Spent a night with Yue Lan in the House of Drifting Lanterns.")
        -> END
    + {stones < 30} [§lock:You need 30 spirit stones§Follow her upstairs] -> END
    + [Change your mind]
        "Then we will finish our tea," says Yue Lan with a smile. There is no reproach in her eyes. # mood: 0=smile, you=calm
        -> END
- else:
    Yue Lan smiles, shakes her head and fills your cup again. She plays until late, and you go home with a beautiful song in your ears. # mood: 0=warm, you=smile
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
"Halt!" # mood: 0=proud, you=doubt
A man of about forty blocks the narrow road. His sect robe is torn, and the badge has been ripped off. A long sword lies across his knees.
He opens his eyes, and his spiritual pressure rolls over you. He stands at {foe("rogue_toll")}!
«A disciple thrown out by his sect. Such people have nothing left to lose.»
"This road belongs to me," he says coldly. "Twenty spirit stones, and you may pass. Refuse, and you can leave your life here." # mood: 0=threat, you=calm
«Twenty? That is more than a month of a disciple's allowance!»
+ {stones >= 20} [Pay the twenty spirit stones]
    ~ money(-20)
    He snatches the spirit stones, and you see that his hand is shaking. # mood: 0=fear, you=calm
    "A wise choice," he says. "Go. For your sake, I hope we never meet again."
    -> END
+ {stones < 20} [§lock:You need 20 spirit stones§Pay the twenty spirit stones] -> END
+ [§fate:words can fill a belly, sometimes§Talk him out of it]
    ~ temp talked = chance(0.3 + ladder * 0.03)
    {talked:
        "Is this what your master taught you?" you ask. "To rob your juniors on the road?" # mood: 0=shame, you=think
        His face turns red, then white. "My master..." His voice breaks. "My master would beat me to death for this."
        He steps aside. "Go! Before I remember how hungry I am!"
        ~ dao(0.02)
        -> END
    - else:
        "Pretty words!" he snorts. "My sect also gave me pretty words when it threw me out. Can I eat them?" # mood: 0=bitter, you=calm
        His sword leaves its sheath with a cold hiss. # fight: rogue_toll # mood: 0=threat, you=resolve
        -> ambush_toll_after
    }
+ [Run for it]
    ~ temp fled = chance(0.55)
    {fled:
        You kick up a cloud of dust and shoot past him! # mood: 0=rage, you=resolve
        "Little bastard!" he roars behind you. "Do not let me see you again!"
        -> END
    - else:
        Three steps. Then a shadow falls over you, and he lands in front of you like a hawk. # mood: 0=sneer, you=shock
        "Run? From me?" # fight: rogue_toll # mood: 0=threat, you=resolve
        -> ambush_toll_after
    }
+ {talent("truth_eye")} [See what he is really guarding (Truth-Seeing Eye)]
    One look, and you see everything. The sword is cracked. His meridians are nearly dry. He has not eaten for three days! # mood: 0=weep, you=warm
    Without a word you sit down and push half of your rations over to him.
    He stares at the food. Then he eats like a starving wolf, and tears run down his cheeks.
    "Fellow Daoist, I was blind," he says hoarsely, and he bows until his forehead touches the road. "Tomorrow I look for honest work. I swear it by my Dao heart!" # mood: 0=resolve, you=smile
    ~ dao(0.04)
    -> END
+ {talent("tyrant")} [§fate:he is more afraid of you than he looks§Let the Tyrant Body's pressure roll off you (Tyrant Body)]
    ~ temp cowed = intimidate("tyrant")
    {cowed:
        Boom! The pressure of your body falls on the road like a mountain, and the stones crack. # mood: 0=terror, you=cold
        "S-spare me, Senior!" He throws away his sword and runs.
        -> END
    - else:
        The blood leaves his face. But hunger is stronger than fear. # mood: 0=fear, you=surprise
        "Die!" he screams, and he draws his sword. # fight: rogue_toll # mood: 0=rage, you=resolve
        -> ambush_toll_after
    }
+ {talent("fiend_eye")} [§fate:fear spreads, and so does your name§Turn the Fiend Eye on him (Fiend Eye)]
    ~ temp feared = intimidate("fiend")
    {feared:
        Your eye turns red. He looks into it, and a scream sticks in his throat. # mood: 0=terror, you=threat
        Thud! Thud! Thud! Three times his forehead strikes the road. Then he crawls away backwards.
        By tomorrow every inn on this road will whisper about you.
        -> END
    - else:
        "A demon!" he screams. "You will not eat my soul!" # fight: rogue_toll # mood: 0=terror, you=threat
        -> ambush_toll_after
    }
+ [Draw your sword]
    "Twenty spirit stones?" You laugh coldly. "Come and take them!" # mood: 0=angry, you=resolve
    "You are courting death!" Killing intent fills the narrow road. # fight: rogue_toll # mood: 0=threat, you=resolve
    -> ambush_toll_after

=== ambush_toll_after ===
{won:
    He falls beside his stone. # mood: 0=closed, you=sad
    "They threw me out... for one stolen pill," he whispers. Then his eyes grow still.
    You open his pouch. Not even twenty spirit stones.
    «On this road, that could be me one day.»
    ~ log("Killed a rogue cultivator who tried to rob you on the road.")
- else:
    You wake at the side of the road. Your pouch is lighter by twenty spirit stones. # mood: 0=calm, you=shame
    He could have killed you, and he did not. Your face burns with shame.
    «Stronger. I must become stronger!»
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
Broken carts lie in the pass. No bird is singing. # mood: 0=threat, 1=cold, you=surprise
«An ambush!»
Too late! A net of flowing water closes over your head, and three masked cultivators rise from behind the rocks. The strongest stands at {foe("bandits")}.
"Fifty spirit stones, or your life!" roars a man with the shoulders of a bull. # mood: 0=rage, 1=cold, you=calm
Beside him a cold-eyed woman holds the threads of the net. The third one hides behind them both. "Big Brother," he whispers, and his teeth chatter, "are you sure? This one does not look afraid!"
+ {stones >= 50} [Pay fifty spirit stones]
    ~ money(-50)
    You throw the bag at their feet, and the net dissolves. # mood: 0=joy, 1=sneer, you=angry
    "Ha! Another coward!"
    You walk away without a word, but you remember three pairs of eyes. A cultivator's revenge is not late after ten years.
    -> END
+ {stones < 50} [§lock:You need 50 spirit stones§Pay fifty spirit stones] -> END
+ [Break through the net and run]
    ~ temp fled = chance(0.4)
    {fled:
        You burn half of your Qi in one breath. The net tears! # mood: 0=angry, 1=surprise, you=pain
        You throw yourself down the slope with burning meridians, and their shouts fade behind you.
        ~ injure(10)
        -> END
    - else:
        You throw yourself against the net. It bends, but it holds. # mood: 0=sneer, 1=cold, you=shock
        "Nobody has ever torn it," says the woman coldly. "Kill." # fight: bandits # mood: 0=sneer, 1=cold, you=resolve
        -> ambush_bandits_after
    }
+ {talent("truth_eye")} [See the flaw in the woman's net (Truth-Seeing Eye)]
    All threads run to her left hand, and that hand is hurt. Every ten breaths it trembles! # mood: 0=shock, 1=shock, you=proud
    «Eight. Nine. Ten!»
    You simply walk through the hole in the net.
    "Impossible!" cries the woman behind you.
    -> END
+ {talent("tyrant")} [§fate:they are more afraid of you than they look§Let the Tyrant Body's pressure roll off you (Tyrant Body)]
    ~ temp cowed = intimidate("tyrant")
    {cowed:
        Your pressure fills the pass like thunder, and the net bursts! # mood: 0=fear, 1=fear, you=cold
        The big man's face turns grey. "We had eyes and did not see Mount Tai," he says hoarsely. "Senior, please forget that you saw us!"
        -> END
    - else:
        "A trick! It is only a trick!" roars the big man, and cold sweat runs down his face. "There are three of us!" # fight: bandits # mood: 0=rage, 1=doubt, you=calm
        -> ambush_bandits_after
    }
+ {talent("fiend_eye")} [§fate:fear spreads, and so does your name§Turn the Fiend Eye on them (Fiend Eye)]
    ~ temp feared = intimidate("fiend")
    {feared:
        The woman looks into your eye and sees her own death. Her net falls to the ground as plain water. # mood: 0=terror, 1=terror, you=threat
        "Run!" she screams. All three of them run, and they will tell others about you.
        -> END
    - else:
        "Do not look at that eye!" shouts the woman. "Attack, before it opens again!" # fight: bandits # mood: 0=fear, 1=angry, you=cold
        -> ambush_bandits_after
    }
+ [§fate:three of them, and their packs are full§Fight all three]
    "Three against one?" You draw your weapon. "Not enough." # mood: 0=angry, 1=cold, you=threat
    "Arrogant!" The woman smiles coldly. "At last, somebody who does not beg." # fight: bandits # mood: 0=angry, 1=cold, you=threat
    -> ambush_bandits_after

=== ambush_bandits_after ===
{won:
    The last of them falls. In their packs you find rings and letters. None of them belonged to these three. # mood: 0=pain, 1=pain, you=angry
    «How many travellers died here?»
    From today on, carts will come through this pass alive.
    ~ log("Cut through three bandit cultivators at a mountain pass.")
- else:
    They empty your pouch and leave you on the rocks for the hawks. # mood: 0=laugh, 1=sneer, you=resolve
    When the stars come out, you begin to crawl.
    «Three faces. I will not forget one of them!»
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
It is getting dark, and the next town is far away. Then you see a fire beside the road. # mood: 0=smile, you=surprise
A cultivator is roasting a hare over it. {male: She is twenty-nine, in a blue robe that is grey with dust, and a long sword leans against her knee.|He is thirty-one and broad-shouldered, in a blue robe that is grey with dust, and a long sword leans against his knee.}
"Do not be afraid, fellow Daoist!" {male: she|he} calls with a loud laugh. "I am {male:Lan Qiu|Shen Ye}. No sect, no master, no home! But tonight I have a hare that is much too big for me. Sit down, before the wolves smell it!" # mood: 0=laugh, you=surprise
+ [Share the fire and the hare]
    The meat is hot, and the plum wine is strong. # mood: 0=joy, you=smile
    You tell each other of the roads you have walked, of greedy elders and of brothers who did not come back. When did anybody last listen to you like this?
    -> road_cultivator_night
+ [Wave and keep walking]
    "Then go with Heaven, fellow Daoist!" {male: she|he} calls after you. For a long time you still see the little fire behind you. # mood: 0=laugh, you=calm
    -> END

=== road_cultivator_night ===
The stars are out, and the night is bitterly cold. {male: Lan Qiu|Shen Ye} pulls a blanket around {male: her|his} shoulders and is silent for a while. {male: Her|His} face is red, and it is not from the wine. # mood: 0=think, you=calm
"I am no good with fine words," {male: she|he} says at last. "The road is long, and tomorrow each of us may be dead. I like you." # mood: 0=shy, you=surprise
"If you wish it too, come to me under this blanket. If not, I sleep on my side of the fire, and we remain good friends."
+ [Share the blanket]
    {adult_ok(age, 29):
        You walk around the fire. {male: She|He} lifts the blanket for you, and {male: her|his} hand is warm when it closes around yours. # mood: 0=warm, you=smile
        {male: Her|His} kiss tastes of smoke and plum wine. {male: Her|His} heart beats against your chest, fast and strong.
        The blanket slides from {male: her|his} shoulders and then the robe, and neither of you feels the cold any more. The fire burns down to a red glow, and nobody gets up to feed it...
        ...
        When you wake, there is frost on the blanket, and {male: her|his} arm lies across your chest. {male: She|He} is already awake and watches the sky turn red. # mood: 0=calm, you=surprise
        At the crossroads {male: she|he} cups {male: her|his} fists, and {male: her|his} eyes are shining. "The green hills do not change, the rivers flow on," {male: she|he} says. "We will meet again!" # mood: 0=smile, you=warm
        ~ dao(0.02)
        ~ log("Shared a fire and a blanket with a rogue cultivator on the road.")
    - else:
        You sit back to back under the blanket and talk until you fall asleep. It keeps the cold away, and the loneliness too. # mood: 0=smile, you=relief
    }
    -> END
+ [Thank {male: her|him} and sleep on your own side]
    "Good! An honest word is worth more than wine," {male: she|he} says with a smile. # mood: 0=smile, you=smile
    In the morning {male: she|he} is gone. Beside you lie the rest of the hare and a drawing of every spring on the road.
    -> END

=== open_beast ===
# id: open_beast
# title: A Beast in the Night
# trigger: seclusion
# weight: 10
# cg: ev_open_beast
# kind: fight
{open_air: It is the darkest hour of the night. You sit in deep seclusion under the open sky. Suddenly you feel hot breath on the back of your neck! | It is the darkest hour of the night. You sit in deep seclusion. Suddenly claws scratch over the stone at the mouth of your cave!}
A spirit beast! It has smelled the Qi that you are gathering. # mood: you=fear
«A cultivator with closed eyes. For it, I am a free meal!»
+ [Rise and fight]
    You open your eyes. Two burning eyes look back at you. # mood: you=shock
    Then the beast leaps. # fight: curious_beast # mood: you=resolve
    {won:
        You take the beast core, still warm, and cultivate until sunrise. Nothing else dares to come near. # mood: you=relief
    - else:
        You drive it away at last, but your left arm hangs down, and your seclusion is broken. # mood: you=pain
        ~ injure(20)
    }
    -> END
+ {talent("dragon_bone")} [Let it smell the dragon in your bones (True Dragon Bone)]
    You do not move. You let one breath of the dragon rise from your bones. # mood: you=proud
    The growl stops at once.
    When you open your eyes, the beast is gone. In front of your knees lies a beast core, like a tribute to a king.
    ~ money(20)
    -> END
+ [§fate:a coin's chance in the dark§Stay perfectly still]
    ~ temp left = chance(0.5)
    {left:
        You stop breathing. The beast walks around you once. Twice. # mood: you=fear
        Then its steps go away into the dark. But your heart beats so wildly that you cannot cultivate again that night.
        -> END
    - else:
        You stop breathing. The beast walks around you once. # mood: you=fear
        Then it opens its jaws. # fight: curious_beast # mood: you=terror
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
Your fire has almost burned down. In deep seclusion, your senses lie over the ground like thin mist. # mood: 0=calm, you=closed
Somebody steps into that mist!
A hand reaches for the storage pouch at your side.
«If I break off now, I lose the insight of this night. If I do not, I lose my spirit stones!» # mood: 0=calm, you=think
+ [Seize the hand]
    Your fingers close around his arm. Above the mask his eyes grow wide. # mood: 0=shock, you=resolve
    "You should have stayed asleep!" he hisses, and a blade flashes in his other hand. # fight: thief # mood: 0=threat, you=resolve
    {won:
        He lies beside the ashes of your fire. In his pouch you find the name plates of four other people. # mood: 0=closed, you=sad
        None of them woke up in time.
    - else:
        He kicks you into the ashes and tears the pouch from your belt. # mood: 0=sneer, you=hurt
        "Be glad that you are alive, trash!"
        ~ money(-15)
        ~ injure(7)
    }
    -> END
+ {attr("divine_sense") >= 22} [Bind his hand with your senses without opening your eyes (Divine Sense 22)]
    Your divine sense closes around his wrist like an iron ring. You do not even open your eyes. # mood: 0=terror, you=cold
    "S-spare me, Senior!"
    He drops your pouch, throws his own beside it and flees into the night.
    ~ money(15)
    ~ insight(0.03)
    -> END
+ {attr("divine_sense") < 22} [§lock:Divine Sense 22§Bind his hand with your senses without opening your eyes] -> END
+ [Let him take it; do not break your cultivation]
    Anger rises in you, and you let it pass. # mood: 0=calm, you=resolve
    «Spirit stones can be earned again.»
    When the sun rises, you have understood something that no thief can ever steal.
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
A paper crane slips through the crack of your cave door and unfolds in the air. It smells of {sect == "Xuanji Sect": jade incense|{sect == "Xuesha Sect": old blood|pine resin and ink}}. # mood: you=surprise
"All disciples of the {sect} to the main hall!" says an elder's stern voice. "The names of those who are missing will be written down." # mood: you=think
«If I go, I lose days of progress. If I stay, an elder has my name on a list...»
+ [Answer the summons]
    For three days you stand among hundreds of disciples and listen to the rules of the ancestors. # mood: you=smile
    At the end, everybody who came receives a pill. "Loyalty is remembered," says the elder. He looks at you and nods.
    ~ give("qi_gathering", 1)
    ~ wait(3)
    -> END
+ [Ignore it and reseal the door]
    You hold the crane over the candle. It burns without a sound. # mood: you=doubt
    But it takes a long time until your heart is calm again.
    ~ dao(-0.01)
    -> END
