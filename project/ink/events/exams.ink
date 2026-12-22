// M1b.3 (DESIGN/19 §4): the sect entrance examinations 收徒大典. Stone → show or hide the root → the sect's own test →
// your rank is read aloud. Played from the "考" button at a sect's gate, in the yearly examination or with a recruiter's
// recommendation. exam_result(score): 0 lost, 1 passed, 2 passed strongly; it returns "" when the sect sends you home.

=== exam_qingxu ===
# id: exam_qingxu
# title: The Qingxu Entrance Examination
# trigger: mission
# location: qingxu_sect
# cg: ev_exam_qingxu
# kind: mission
Three hundred young hopefuls stand in the white-stone square below the Qingxu gate. An elder in grey walks down the lines with a Spirit-root Testing Stone and touches each palm in turn. A disciple behind him calls out every result, and three hundred people hear it.
"Four elements. Servant hall, if you can fight." "Three elements. Next." "No root. Go home, child."
He is five places away. You know what the stone will say. Nobody else here does.
~ temp two = hide_chance(2)
~ temp four = hide_chance(4)
~ temp plain = hide_chance(root_tier)
{veil: The Root-Veiling Talisman lies cold against your chest, waiting.}
+ [Hold out your hand and let it shine]
    ~ hid = show_root(root_tier)
    ~ shown = root_tier
    ~ seen_mut = mut
    -> exam_qingxu_read
+ {mut != ""} [Hide the mutation and show {root_tier == 1:one plain element|{root_tier} plain elements} (about {plain}%)]
    ~ hid = hide_mutation()
    ~ shown = root_tier
    ~ seen_mut = ""
    {hid == "caught": -> exam_qingxu_caught}
    -> exam_qingxu_read
+ {root_tier < 2} [Press your Qi down and show two elements (about {two}%)]
    ~ hid = show_root(2)
    ~ shown = 2
    ~ seen_mut = ""
    {hid == "caught": -> exam_qingxu_caught}
    -> exam_qingxu_read
+ {root_tier < 4} [Press your Qi down and show four muddy elements (about {four}%)]
    ~ hid = show_root(4)
    ~ shown = 4
    ~ seen_mut = ""
    {hid == "caught": -> exam_qingxu_caught}
    -> exam_qingxu_read
+ [Leave the line]
    You walk back down the mountain before he reaches you.
    -> END

=== exam_qingxu_read ===
{hid == "hidden" and shown <= root_tier: There is one thread in your Qi that is like nobody else's. You wind it up tightly and hold it behind your heart, and let the stone find the rest. The elder's thumb rests on your palm one heartbeat longer than on the others. Then he moves on.}
{hid == "hidden" and shown > root_tier: You breathe out slowly and fold your Qi inwards, layer under layer, until only a little is left for the stone to find. The elder's thumb rests on your palm one heartbeat longer than on the others. Then he moves on.}
{seen_mut == "fusion": The stone flickers, as if it had lost its place. Then it shows a light that belongs to none of the five elements. "{mut_name}," the elder says slowly. "Two elements that grew into one. A mutated root." The disciple with the list asks what he should write. "Write it one rank higher," says the elder.}
{seen_mut == "heaven" or seen_mut == "chaos": The stone goes black. Then a crack runs across it, and out of the crack comes {mut_name}. Three hundred people stop talking. The elder in grey bows, not very deeply, but he bows. On the steps of the Law Hall, a kind-looking elder has put down his tea. "Inner hall," he calls across the square, smiling. "And do send the child to me some time." It is Elder Fang Ji.}
{seen_mut == "heaven" or seen_mut == "chaos":
    ~ like("fang_ji", 8)
}
{seen_mut == "" and shown <= 1: The stone blazes. Light runs up the elder's sleeve, and he takes a step back. The disciple with the list forgets to shout. "A single root," the elder says at last, very quietly. "Heaven sends us one of these in ten years."}
{seen_mut == "" and shown == 2: The stone glows in two clean colours. "Two elements," calls the disciple. The elder nods. "Good ground to build on."}
{seen_mut == "" and shown == 3: The stone glows, a little muddy. "Three elements!" The elder makes a mark. "Enough, if you work."}
{seen_mut == "" and shown >= 4: Dim colours chase each other through the stone. "{shown == 4: Four|Five} elements!" Someone behind you laughs. The elder does not. "Roots are where you start," he says. "Not where you stop."}
Those who are marked go to the sparring ground, where outer disciples wait with wooden swords.
+ [Step onto the sparring ground]
    Your opponent is a year or two older, and he has done this before. He bows. # fight: exam_spar
    {won:
        {hp > 0.6:
            It is over before the watching crowd has settled. Your opponent looks at the wooden sword lying three steps away from him, and then at you, and laughs out loud. "Where were you hiding?" On the steps, two elders lean towards each other.
            ~ temp strong = exam_result(2)
            {strong}
        - else:
            He picks himself up and bows lower than before. "Hard fight," he says, and means it.
            ~ temp passed = exam_result(1)
            {passed}
        }
    - else:
        You end on your back, looking up at the white peaks. The outer disciple helps you up.
        ~ injure(5)
        ~ temp lost = exam_result(0)
        {lost != "":
            "A root like that should not go home for one bad afternoon," the elder in grey says. The other elders do not look pleased, but none of them argues.
            {lost}
        - else:
            "Next year," he says. There is no scorn in it.
        }
    }
    -> END
+ [Thank him, and go home]
    You have heard what you came to hear. You walk back down the mountain.
    -> END

=== exam_qingxu_caught ===
The elder's thumb stops moving. The stone shows what you wanted it to show, but he is no longer looking at the stone.
"You have a good hand," he says, too softly for the disciple with the list. "I have only seen three people press a root down like that. Two were spies." He waits. "Which are you?"
+ {stones >= 40} ["A poor traveller who values quiet, Elder." (40 spirit stones)]
    ~ money(-40)
    ~ exam_silence()
    The pouch vanishes into the grey sleeve. "Quiet is cheap today," he says. "It may cost more later." He raises his voice for the list and calls out exactly the root you chose.
    -> exam_qingxu_read
+ {stones < 40} [§lock:40 spirit stones§"A poor traveller who values quiet, Elder."]
+ ["Somebody who is afraid of what comes after the applause."]
    ~ shown = root_tier
    ~ seen_mut = mut
    ~ setflag("root_mark")
    Something in his old face changes. "That is the first sensible thing I have heard today. But I have an oath to this hall." He turns your palm up and lets the stone see the truth. The disciple with the list writes a small mark beside your name.
    -> exam_qingxu_read

=== exam_xuanji ===
# id: exam_xuanji
# title: The Xuanji Entrance Examination
# trigger: mission
# location: xuanji_sect
# cg: ev_exam_xuanji
# kind: mission
Behind the jade gate there are no lines and no shouting. A Spirit-root Testing Stone as tall as a man stands in a silent courtyard, polished like a mirror. You go up to it one at a time. Behind a screen of thin silk, several people are drinking tea and watching.
"Put your hand on the mirror," says the examiner, a young woman with ink on her fingers. She glances at the silk screen, then back at you, and lowers her voice. "The Patriarch himself takes an interest in gifted disciples. They say it is a great honour."
She does not say it as if it were.
~ temp two = hide_chance(2)
~ temp four = hide_chance(4)
~ temp plain = hide_chance(root_tier)
{veil: The Root-Veiling Talisman lies cold against your chest, waiting.}
+ [Put your hand on the mirror and hide nothing]
    ~ hid = show_root(root_tier)
    ~ shown = root_tier
    ~ seen_mut = mut
    -> exam_xuanji_read
+ {mut != ""} [Hide the mutation and show {root_tier == 1:one plain element|{root_tier} plain elements} (about {plain}%)]
    ~ hid = hide_mutation()
    ~ shown = root_tier
    ~ seen_mut = ""
    {hid == "caught": -> exam_xuanji_caught}
    -> exam_xuanji_read
+ {root_tier < 2} [Press your Qi down and show two elements (about {two}%)]
    ~ hid = show_root(2)
    ~ shown = 2
    ~ seen_mut = ""
    {hid == "caught": -> exam_xuanji_caught}
    -> exam_xuanji_read
+ {root_tier < 4} [Press your Qi down and show four muddy elements (about {four}%)]
    ~ hid = show_root(4)
    ~ shown = 4
    ~ seen_mut = ""
    {hid == "caught": -> exam_xuanji_caught}
    -> exam_xuanji_read
+ [Bow, and leave]
    -> END

=== exam_xuanji_read ===
{hid == "hidden" and shown <= root_tier: One colour in you has no name on any chart. You let it sink to the bottom like a stone, and only then do you touch the mirror. It clouds, clears, and shows an ordinary root. The examiner writes it down. You cannot tell whether she is disappointed or relieved.}
{hid == "hidden" and shown > root_tier: You let your Qi sink like silt in still water. The mirror clouds, clears, and shows a lesser root than the one you were born with. The examiner writes it down. You cannot tell whether she is disappointed or relieved.}
{seen_mut == "fusion": The mirror cannot decide. Two colours run together, and what is left is neither of them. "{mut_name}," the examiner says, and for the first time she writes a whole line. "A mutated root. That puts you one hall higher."}
{seen_mut == "heaven" or seen_mut == "chaos": The mirror empties. For a moment you do not see yourself in it at all, only {mut_name}, going down and down. Behind the silk, a teacup breaks. "Open the screen," says an old man's voice, very gently. "I would like to see this one with my own eyes." He is white-haired and smiling, and every examiner in the courtyard is on their knees. It is Patriarch Qin Wuya.}
{seen_mut == "heaven" or seen_mut == "chaos":
    ~ like("qin_wuya", 8)
}
{seen_mut == "" and shown <= 1: The whole mirror fills with one colour, so deep that the courtyard changes with it. Behind the silk, a teacup is set down. An old man's voice says, warmly, "Ah. What a fine child." The examiner does not look up from her page.}
{seen_mut == "" and shown == 2: Two colours turn slowly in the mirror. "Two elements, well balanced," the examiner says.}
{seen_mut == "" and shown == 3: Three colours share the mirror and none of them wins. "Three elements," the examiner says. "Our formation hall likes those."}
{seen_mut == "" and shown >= 4: The mirror shows a muddle of faint colours. Behind the silk, someone goes back to pouring tea.}
She leads you to a second courtyard, where nine stone pillars stand, each carved with a different turning of the same formation. She lights a stick of incense. "Find the one pillar that does not belong."
+ {attr("comprehension") >= 22} [Read the formation's logic (Comprehension 22)]
    The pattern unfolds in your mind like a sutra. Eight turnings follow the trigrams in order, and one turns back on itself. You touch the seventh pillar before the first finger of ash falls.
    -> exam_xuanji_strong
+ {attr("comprehension") < 22} [§lock:Comprehension 22§Read the formation's logic]
+ {attr("divine_sense") >= 22} [Feel which pillar's Qi runs backwards (Divine Sense 22)]
    You close your eyes. Eight pillars hum together. One hums a fraction late, like a drummer who missed the beat.
    -> exam_xuanji_strong
+ {attr("divine_sense") < 22} [§lock:Divine Sense 22§Feel which pillar's Qi runs backwards]
+ [Ask to sit with the pillars as long as it takes]
    The examiner raises an eyebrow, then lights a second stick of incense for you, and a third, and stops counting. You sit in the courtyard for ten days.
    ~ wait(10)
    {chance(0.6):
        On the tenth night, rain runs down the pillars and you see it: one channel carries water uphill.
        "Good," the examiner says, and writes your name with her inky fingers. "The Xuanji Sect needs people who look."
        ~ temp passed = exam_result(1)
        {passed}
        -> END
    - else:
        On the tenth morning she puts the incense out.
        ~ temp lost = exam_result(0)
        {lost != "":
            "You did not find it," she says, "but a root like yours is not sent away. Somebody has already spoken for you." She looks at the silk screen when she says it.
            {lost}
        - else:
            "Persistence is a virtue," she says. "So is knowing when to stop. Next year."
        }
        -> END
    }

=== exam_xuanji_strong ===
The examiner looks at the incense, then at you. It is the first time she has smiled. "Most people start by counting the pillars," she says. "You started by listening to them."
~ temp strong = exam_result(2)
{strong}
-> END

=== exam_xuanji_caught ===
The mirror shows the root you wanted, but the examiner's brush has stopped. She turns her back to the silk screen, so that only you can see her face.
"The edges are too smooth," she says, barely moving her lips. "Real roots are never this tidy. If I can see it, so can they, unless I write it down very quickly."
+ {stones >= 40} ["Then write quickly. Please." (40 spirit stones for her trouble)]
    ~ money(-40)
    ~ exam_silence()
    She takes the stones as if you had handed her a brush. "It is not for me. The scribe behind the screen has to be paid too." Then, aloud and bored: "Next courtyard, please."
    -> exam_xuanji_read
+ {stones < 40} [§lock:40 spirit stones§"Then write quickly. Please."]
+ [Take your hand away, and put it back honestly]
    ~ shown = root_tier
    ~ seen_mut = mut
    ~ setflag("root_mark")
    "As you like," she says, and there is something like pity in it. Her brush makes a small mark in the margin. Then the mirror sees all of you.
    -> exam_xuanji_read

=== exam_xuesha ===
# id: exam_xuesha
# title: The Xuesha Entrance Examination
# trigger: mission
# location: xuesha_sect
# cg: ev_exam_xuesha
# kind: mission
There is a stone basin at the lip of a pit in the red mud below the Xuesha gate. An inner disciple with a knife pricks each finger over it, and the water tells him what kind of blood you have. The gifted are given red cords. Nobody explains what the cords are for.
Beside the basin stands a row of puppets in disciples' robes. One of them still has a red cord on its wrist.
~ temp two = hide_chance(2)
~ temp four = hide_chance(4)
~ temp plain = hide_chance(root_tier)
{veil: The Root-Veiling Talisman lies cold against your chest, waiting.}
+ [Hold out your finger]
    ~ hid = show_root(root_tier)
    ~ shown = root_tier
    ~ seen_mut = mut
    -> exam_xuesha_read
+ {mut != ""} [Hide the mutation and show {root_tier == 1:one plain element|{root_tier} plain elements} (about {plain}%)]
    ~ hid = hide_mutation()
    ~ shown = root_tier
    ~ seen_mut = ""
    {hid == "caught": -> exam_xuesha_caught}
    -> exam_xuesha_read
+ {root_tier < 2} [Press your Qi down and show two elements (about {two}%)]
    ~ hid = show_root(2)
    ~ shown = 2
    ~ seen_mut = ""
    {hid == "caught": -> exam_xuesha_caught}
    -> exam_xuesha_read
+ {root_tier < 4} [Press your Qi down and show four muddy elements (about {four}%)]
    ~ hid = show_root(4)
    ~ shown = 4
    ~ seen_mut = ""
    {hid == "caught": -> exam_xuesha_caught}
    -> exam_xuesha_read
+ [Refuse]
    "Then go home," the disciple says, and turns his back.
    -> END

=== exam_xuesha_read ===
{hid == "hidden" and shown <= root_tier: The drop falls. What is strange in your blood you keep behind your teeth, and the water tastes only the rest. The disciple stirs it once with the knife and shrugs.}
{hid == "hidden" and shown > root_tier: The drop falls. You hold your Qi back behind your teeth and let the water taste only the dregs. The disciple stirs it once with the knife and shrugs.}
{seen_mut == "fusion": The water shivers and turns a colour that the clerk has to look up. "{mut_name}," he reads out. "Mutated." The disciple ties a red cord round your wrist, and then, after some thought, a second one.}
{seen_mut == "heaven" or seen_mut == "chaos": The drop does not spread. It hangs in the water like an eye, and the basin splits from rim to foot. "{mut_name}," the clerk whispers. The disciple with the knife takes one step back from you. High on the wall above the gate stands a thin figure in black that was not there before. Sect Master Ku Rong looks down at you for as long as it takes to breathe in. Then the wall is empty.}
{seen_mut == "heaven" or seen_mut == "chaos":
    ~ like("ku_rong", 8)
}
{seen_mut == "" and shown <= 1: The water turns one pure colour, right to the bottom. The disciple stops smiling and ties the red cord round your wrist himself. "Sect Master Ku Rong will want to hear about you," he says.}
{seen_mut == "" and shown == 2: Two colours curl through the water. "Good blood," the disciple says, and gives you a red cord.}
{seen_mut == "" and shown == 3: Three colours, thin ones. "Usable." No cord.}
{seen_mut == "" and shown >= 4: The water turns the brown of old tea. "Pen-sweeper," the disciple says to the clerk. No cord.}
He takes every pill and healing salve you carry and drops them in a basket. "You get them back if you climb out. Go down."
+ [Go down into the Blood Pit]
    The ladder is pulled up behind you. Something in the dark at the bottom of the pit starts to growl. # fight: exam_blood_pit
    {won:
        {hp > 0.6:
            When the ladder comes down, you are sitting on the largest carcass, waiting for it. Nobody on the rim says anything for a while.
            ~ injure(3)
            ~ temp strong = exam_result(2)
            {strong}
        - else:
            You climb the last rungs red to the elbow. The disciple hands back your basket and looks you over like a horse he might buy. "You'll do."
            ~ injure(6)
            ~ temp passed = exam_result(1)
            {passed}
        }
        Before you sleep, an elder teaches you the first turning of the Blood Devouring Sutra. "Every disciple of ours knows this. What you do with it is yours."
    - else:
        They pull you out with a hook through your belt, half-dead.
        ~ injure(20)
        ~ temp lost = exam_result(0)
        {lost != "":
            "Don't throw that one out," says a dry voice from the gate. "The blood is worth more than the fighting." They carry you in through the gate instead of out.
            {lost}
        - else:
            They drop you on the road with your basket. "Next year," someone says, laughing.
        }
    }
    -> END
+ [Look at the puppets once more, and walk away]
    Nobody stops you. The puppet with the red cord turns its head to watch you go.
    -> END

=== exam_xuesha_caught ===
The knife comes to rest under your chin, quite gently.
"The blood says one thing," the disciple murmurs, "and the vein in your neck says another. You are hiding something good." He looks round. Nobody else has noticed. He seems to be working out a price.
+ {stones >= 40} [Let him name it (40 spirit stones)]
    ~ money(-40)
    ~ exam_silence()
    "Sold." The knife goes away. "I never forget a face that owes me." He calls out to the clerk exactly what you wanted him to say.
    -> exam_xuesha_read
+ {stones < 40} [§lock:40 spirit stones§Let him name it]
+ ["Test it again, then. I have nothing to hide."]
    ~ shown = root_tier
    ~ seen_mut = mut
    ~ setflag("root_mark")
    He squeezes a second drop out of your finger, and this time he watches your neck instead of the water. "There it is," he says, pleased. The clerk scratches a mark beside your name.
    -> exam_xuesha_read
