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
Three hundred young people stand in rows below the old Qingxu gate. The elder in grey goes from palm to palm with the Spirit-root Testing Stone. # mood: 0=calm, you=think
"Four elements! To the servants' hall, if you can fight!" # mood: you=sad
"Three elements! Step forward!"
"No root! Send him home!" Behind you somebody begins to sob.
«One element is a gift of Heaven. Four or five, and I sweep floors until I die.» # mood: 0=calm, you=fear
«But great talent is watched day and night. And beside my heart lies a gem that nobody may ever see!»
The elder is only five places away.
~ temp two = hide_chance(2)
~ temp four = hide_chance(4)
~ temp plain = hide_chance(root_tier)
{veil: The Root-Veiling Talisman lies cold against your chest.}
+ [Hold out your hand and let the stone shine]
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
+ [Leave the row and walk home]
    "There goes another coward!" Three hundred pairs of eyes follow you down the mountain. # mood: 0=calm, you=shame
    -> END

=== exam_qingxu_read ===
{hid == "hidden" and shown <= root_tier: There is one thread in your Qi that nobody else in this square has. You wind it up tightly behind your heart. The elder's thumb rests on your palm one heartbeat too long. Cold sweat runs down your back! Then he nods.}
{hid == "hidden" and shown > root_tier: You fold your Qi inwards, layer under layer, until only a little is left for the stone to find. The elder's thumb rests on your palm one heartbeat too long. Cold sweat runs down your back! Then he nods.}
{seen_mut == "fusion": The stone flickers. Then it shines in a light that belongs to none of the five elements! "{mut_name}," says the elder slowly. "Two elements have grown into one. A mutated root!" The disciple with the list stares. "W-what shall I write?" "Write it one rank higher."}
{seen_mut == "heaven" or seen_mut == "chaos":
    The stone turns black. Crack! Out of the crack breaks {mut_name}! # mood: 0=awe, you=surprise
    Three hundred people hold their breath. The old elder has bowed to nobody today. He bows to you.
    On the steps of the Law Hall Elder Fang Ji puts down his tea. "In a hundred and ninety years I have seen this once," he says calmly. "Write down the inner hall, please. And do send the child to me some time." # cast: fang_ji # mood: 0=surprise, you=doubt
    He has the kindest smile on the mountain. But his eyes pass over you as if he were counting.
    ~ like("fang_ji", 8)
}
{seen_mut == "" and shown <= 1: The stone blazes up like a small sun! Light of one single colour runs up the elder's sleeve, and he takes a step back. "A Heavenly root," he says very quietly. The square explodes. "A single root! In ten years there is only one!" "I stood beside {male:him|her} the whole morning, and I did not even ask for a name!"}
{seen_mut == "" and shown == 2: The stone shines in two clear colours. "Two elements!" Many heads turn towards you, and more than one face is green with envy. "This is good ground," says the elder. "Build on it, and do not grow lazy."}
{seen_mut == "" and shown == 3: The stone shines in three dull colours. "Three elements!" Nobody turns his head. The elder makes a mark. "It is enough," he says, "if you work twice as hard as the others."}
{seen_mut == "" and shown >= 4: Dim colours chase each other through the stone. "{shown == 4:Four|Five} elements!" Laughter runs through the rows. "Trash! That one can sweep my steps!" Your face burns. But the elder does not laugh. "The root is where you start," he says. "It is not where you stop."}
Those who are marked go on to the sparring ground. A strong fight can lift you by one rank. A lost one can send you home. # mood: 0=calm, you=resolve
+ [Step onto the sparring ground]
    Your opponent is a disciple at {foe("exam_spar")}. Since sunrise he has sent nineteen people home on their backs. # mood: 0=calm, you=calm
    "Here comes number twenty!" somebody shouts, and the crowd roars with laughter. # fight: exam_spar # mood: 0=calm, you=resolve
    {won:
        {hp > 0.6:
            It is over before the laughter has died. # mood: 0=surprise, you=calm
            His wooden sword lies three steps away, and he stares at his empty hand. "Where have you been hiding?" Nobody is laughing now. On the steps two elders begin to whisper.
            ~ temp strong = exam_result(2)
            {strong}
        - else:
            He gets up, wipes the blood from his lip and bows much lower than before. "That was a hard fight," he says with respect. # mood: 0=smile, you=relief
            ~ temp passed = exam_result(1)
            {passed}
        }
    - else:
        You lie on your back and look up at the white peaks. "Twenty!" roars the crowd. # mood: 0=calm, you=pain
        The disciple holds out his hand and pulls you to your feet.
        ~ injure(5)
        ~ temp lost = exam_result(0)
        {lost != "":
            "A root like this must not go home because of one bad morning," says the elder in grey. The other elders frown, but none of them speaks against him. # mood: 0=resolve, you=surprise
            {lost}
        - else:
            "Come back next year," says the elder in grey. There is no contempt in his voice. # mood: 0=sad, you=sad
        }
    }
    -> END
+ [Thank him, and go home]
    «Now I know what I wanted to know.» # mood: 0=calm, you=think
    You bow and walk down the mountain. Behind you the next result is already being called.
    -> END

=== exam_qingxu_caught ===
The elder's thumb stops moving. The stone shows what you wanted it to show. But he is looking at your face! # mood: 0=doubt, you=fear
"You have a good hand," he says, so softly that nobody else can hear it. "In two hundred years I have met three people who could press a root down like that. Two of them were spies." # mood: 0=threat, you=shock
The pressure of Core Formation closes around your throat. "Which are you?"
+ {stones >= 40} ["A poor traveller who values silence, Elder." (40 spirit stones)]
    ~ money(-40)
    ~ exam_silence()
    The purse disappears into the grey sleeve. "The roof of the servants' hall has leaked for three winters," he says, almost ashamed. "Silence is cheap today. One day it may cost you more." # mood: 0=shame, you=relief
    Then he raises his voice and calls out exactly the root that you chose.
    -> exam_qingxu_read
+ {stones < 40} [§lock:40 spirit stones§"A poor traveller who values silence, Elder."]
+ ["Somebody who is afraid of what comes after the applause."]
    ~ shown = root_tier
    ~ seen_mut = mut
    ~ setflag("root_mark")
    Something in his old face softens. "That is the first wise word that I have heard today," he says. "But I have sworn an oath to this hall." # mood: 0=moved, you=resolve
    He turns your palm up and lets the stone see the truth. The disciple with the list draws a small mark beside your name.
    -> exam_qingxu_read

=== exam_xuanji ===
# id: exam_xuanji
# title: The Xuanji Entrance Examination
# trigger: mission
# location: xuanji_sect
# cg: ev_exam_xuanji
# kind: mission
Behind the jade gate the Qi is so thick that one breath here is worth ten at home. # mood: 0=calm, you=awe
«So this is what a rich sect breathes every day!»
In a silent courtyard stands a Spirit-root Testing Stone as tall as a man, polished like a mirror. Behind a screen of thin silk people drink tea and watch.
The youth before you has no root. Nobody tells him so. A servant only opens the side door, and he goes out weeping. # mood: 0=calm, you=sad
"Put your hand on the mirror," says the examiner, a proud inner disciple of twenty-seven with ink on her fingers. # mood: 0=fear, you=surprise
Then she glances at the silk, and her voice drops. "The Patriarch himself takes an interest in gifted disciples. They say that it is a great honour."
There is fear in her eyes!
~ temp two = hide_chance(2)
~ temp four = hide_chance(4)
~ temp plain = hide_chance(root_tier)
{veil: The Root-Veiling Talisman lies cold against your chest.}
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
    You bow to the silk screen and go. The examiner looks after you, and to your surprise you see relief in her face. # mood: 0=relief, you=surprise
    -> END

=== exam_xuanji_read ===
{hid == "hidden" and shown <= root_tier: One colour in you has no name on any chart. You let it sink to the bottom like a stone, and only then do you touch the mirror. It clouds over, grows clear, and shows an ordinary root. The examiner writes it down quickly. She looks relieved!}
{hid == "hidden" and shown > root_tier: You let your Qi sink like silt in still water. The mirror clouds over, grows clear, and shows a weaker root than your own. The examiner writes it down quickly. She looks relieved!}
{seen_mut == "fusion": The mirror cannot decide. Two colours run together until neither of them is left. "{mut_name}," says the examiner, and for the first time today she writes a whole line. "A mutated root! It puts you one hall higher."}
{seen_mut == "heaven" or seen_mut == "chaos":
    Your own face disappears from the mirror. There is only {mut_name}, deep and without end! Behind the silk a teacup breaks. # mood: 0=shock, you=fear
    "Open the screen," says a very old and very gentle voice. "This old man would like to see the child with his own eyes."
    Every examiner falls to the ground. Patriarch Qin Wuya, eleven hundred years old! He smiles like a grandfather and feels your pulse. # cast: qin_wuya # mood: 0=fear, you=doubt
    "You are too thin, child. We will feed you well." His fingers are as cold as ice, and he does not let go for a long time.
    ~ like("qin_wuya", 8)
}
{seen_mut == "" and shown <= 1: The whole mirror fills with one colour, so deep that the courtyard changes with it! Behind the silk all talk dies. "Ah, what a fine child," says a very old voice warmly. The examiner does not look up. The brush in her hand is trembling.}
{seen_mut == "" and shown == 2: Two colours turn slowly in the mirror. "Two elements, well balanced," says the examiner. Behind the silk somebody asks for your name.}
{seen_mut == "" and shown == 3: Three colours share the mirror, and none of them wins. "Three elements. The formation hall has a use for those." Behind the silk nobody says anything.}
{seen_mut == "" and shown >= 4: The mirror shows a muddle of pale colours. Behind the silk somebody laughs softly and pours more tea. Your ears burn with shame.}
In a second courtyard stand nine stone pillars, all carved with the same formation. "One of them does not belong here," says the examiner, and she lights a stick of incense. # mood: 0=calm, you=think
"Find it before this burns down. Our sect needs people who can think."
+ {attr("comprehension") >= 22} [Read the formation's logic (Comprehension 22)]
    Eight turnings follow the eight trigrams. One of them turns back on itself! # mood: 0=calm, you=resolve
    You lay your palm on the seventh pillar before the first ash has fallen.
    -> exam_xuanji_strong
+ {attr("comprehension") < 22} [§lock:Comprehension 22§Read the formation's logic]
+ {attr("divine_sense") >= 22} [Feel which pillar's Qi runs backwards (Divine Sense 22)]
    You close your eyes and send out your divine sense. Eight pillars hum together like one great bell. One answers a moment too late! # mood: 0=surprise, you=closed
    You lay your palm on it before the first ash has fallen.
    -> exam_xuanji_strong
+ {attr("divine_sense") < 22} [§lock:Divine Sense 22§Feel which pillar's Qi runs backwards]
+ [Ask to sit with the pillars as long as it takes]
    The examiner raises an eyebrow. She lights a second stick for you, and a third. Then she stops counting. # mood: 0=surprise, you=resolve
    For ten days you sit there in sun and rain. "Look, the tenth pillar!" laugh the disciples in blue silk.
    ~ wait(10)
    {chance(0.6):
        On the tenth night the rain runs down through the carvings. In one single channel it runs upwards! You leap to your feet and strike the pillar with your palm. # mood: 0=calm, you=joy
        "Good," says a voice behind you. The examiner is standing there in the rain, and she writes down your name. "Our sect has many clever people, but very few patient ones." # mood: 0=smile, you=relief
        ~ temp passed = exam_result(1)
        {passed}
        -> END
    - else:
        On the tenth morning she puts out the incense. # mood: 0=cold, you=tired
        ~ temp lost = exam_result(0)
        {lost != "":
            "You did not find it," she says. "But a root like yours is not sent away. Somebody has already spoken for you." She looks at the silk screen, and there is pity in her voice. # mood: 0=sad, you=surprise
            {lost}
        - else:
            "It is a virtue to go on," she says coldly, "and it is a virtue to know when to stop. You may come back next year." # mood: 0=cold, you=hurt
        }
        -> END
    }

=== exam_xuanji_strong ===
The examiner looks at the incense, and then at you. "The best result of the last ten years was half a stick," she says slowly. For the first time she smiles. # mood: 0=smile, you=calm
Behind the silk nobody is drinking tea any more.
~ temp strong = exam_result(2)
{strong}
-> END

=== exam_xuanji_caught ===
The mirror shows the root that you wanted. But the examiner's brush has stopped! # mood: 0=fear, you=doubt
She turns her back to the silk screen, so that only you can see how pale she has become.
"The edges are too smooth," she says, and she hardly moves her lips. "A real root is never so tidy. If I can see it, they can see it too! Unless I write it down very quickly." # mood: 0=fear, you=shock
+ {stones >= 40} ["Then write quickly. Please." (40 spirit stones for her trouble)]
    ~ money(-40)
    ~ exam_silence()
    Her hand closes over the spirit stones. "Not for me. The clerk behind the screen must be paid as well," she whispers. "And never show anybody on this mountain what you really are!" # mood: 0=resolve, you=surprise
    Then she calls in a bored voice: "To the second courtyard, please."
    -> exam_xuanji_read
+ {stones < 40} [§lock:40 spirit stones§"Then write quickly. Please."]
+ [Take your hand away, and put it back honestly]
    ~ shown = root_tier
    ~ seen_mut = mut
    ~ setflag("root_mark")
    "As you wish," she says, and she looks at you with pity. Her brush draws a small mark in the margin. # mood: 0=sad, you=think
    Then the mirror sees all of you.
    -> exam_xuanji_read

=== exam_xuesha ===
# id: exam_xuesha
# title: The Xuesha Entrance Examination
# trigger: mission
# location: xuesha_sect
# cg: ev_exam_xuesha
# kind: mission
A deep pit gapes in the red mud below the Xuesha gate, and forty young people wait at its edge. Beside it stands a row of puppets in disciples' robes. # mood: 0=cold, you=doubt
One of them still wears a red cord around its wrist.
"By tonight four of you will be dead!" shouts an inner disciple with a knife in his hand. "I'm telling you now, so that nobody can call us liars!" # mood: 0=rage, you=resolve
"But whoever climbs out is our brother or sister, and we never leave our own blood behind! If you want a quiet life, go home!"
Seven people turn around and run.
He pricks every finger over a stone basin, and the water shows what kind of blood you have. The gifted ones get a red cord. Nobody tells them what it is for. # mood: 0=calm, you=doubt
~ temp two = hide_chance(2)
~ temp four = hide_chance(4)
~ temp plain = hide_chance(root_tier)
{veil: The Root-Veiling Talisman lies cold against your chest.}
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
+ [Refuse, and go home]
    "Then go," says the disciple, and he is not even angry. "There's no shame in wanting to live." # mood: 0=calm, you=calm
    -> END

=== exam_xuesha_read ===
{hid == "hidden" and shown <= root_tier: The drop falls. What is strange in your blood you hold back with clenched teeth, and the water tastes only the rest. The disciple stirs it once with his knife and shrugs.}
{hid == "hidden" and shown > root_tier: The drop falls. You hold your Qi back with clenched teeth, and the water tastes only the dregs of it. The disciple stirs it once with his knife and shrugs.}
{seen_mut == "fusion": The water shivers and takes on a colour that the clerk has to look up in his book. "{mut_name}," he reads aloud. "It's a mutated root!" The disciple ties a red cord around your wrist. He thinks for a moment. Then he ties a second one.}
{seen_mut == "heaven" or seen_mut == "chaos":
    The drop hangs in the water like an eye. Boom! The stone basin bursts from top to bottom. # mood: 0=fear, you=surprise
    "{mut_name}," whispers the clerk. The disciple with the knife takes a step back from you.
    Suddenly everybody kneels in the mud. High on the wall above the gate stands Sect Master Ku Rong in his dark robes. # cast: ku_rong # mood: 0=awe, you=fear
    "Beautiful," he says slowly, and his voice fills the whole valley. "This seat has waited long for something beautiful. Do not let it break."
    Then the wall is empty.
    ~ like("ku_rong", 8)
}
{seen_mut == "" and shown <= 1: The water turns one pure colour, down to the bottom! The disciple stops smiling and ties the red cord around your wrist himself. "Sect Master Ku Rong will want to hear about you," he says hoarsely. The others move away from you, as if you were already dead.}
{seen_mut == "" and shown == 2: Two colours curl through the water. "That's good blood," says the disciple, and he gives you a red cord. The clerk underlines your name.}
{seen_mut == "" and shown == 3: Three thin colours swim in the water. "Usable," says the disciple. You get no cord. Should you be sorry?}
{seen_mut == "" and shown >= 4: The water turns brown. "Mud!" says the disciple, and the clerk laughs. "You'll clean the beast pens, if the wolves leave anything of you." You get no cord.}
He takes every pill and every healing salve that you carry and throws them into a basket with your name on it. "We're no thieves. When you climb out, you get everything back." # mood: 0=calm, you=doubt
+ [Go down into the Blood Pit]
    The ladder is pulled up behind you. It is dark, and it smells of old blood. # mood: 0=calm, you=fear
    Three pairs of green eyes open. Something heavy begins to growl. # fight: exam_blood_pit # mood: 0=calm, you=resolve
    {won:
        {hp > 0.6:
            When they let the ladder down, you are sitting on the largest carcass and waiting for them. # mood: 0=awe, you=proud
            For three breaths nobody on the rim says a word. Then the disciple with the knife beats his fist against his chest. Thud! Thud! One after another all of them join in.
            ~ injure(3)
            ~ temp strong = exam_result(2)
            {strong}
        - else:
            You climb the last rungs with blood up to your elbows. The disciple pulls you over the edge with his own hand. # mood: 0=joy, you=tired
            "Welcome home, {male:brother|sister}," he says, and he means it.
            ~ injure(6)
            ~ temp passed = exam_result(1)
            {passed}
        }
        Before you sleep, an elder teaches you the first part of the Blood Devouring Sutra. "It makes you strong with the blood of others," he says. "What you do with it is your own affair." # mood: 0=calm, you=think
    - else:
        They pull you out with a hook through your belt, more dead than alive. # mood: 0=calm, you=pain
        ~ injure(20)
        ~ temp lost = exam_result(0)
        {lost != "":
            "Don't throw that one away," says a dry voice from the gate. "The blood is worth more than the fists." They carry you in through the gate, and not out to the road. # mood: 0=surprise, you=hurt
            {lost}
        - else:
            They lay you down beside the road, and nothing is missing from your basket. "You're alive," says the disciple. "Four others can't say that. Come back next year!" # mood: 0=calm, you=sad
        }
    }
    -> END
+ [Look at the puppets once more, and walk away]
    Nobody stops you. At the edge of the marsh you look back. # mood: 0=calm, you=surprise
    The puppet with the red cord has turned its head. It is watching you go!
    -> END

=== exam_xuesha_caught ===
The point of the knife comes to rest under your chin. # mood: 0=threat, you=fear
"The blood says one thing," the disciple murmurs, "and the vein in your neck says another. You're hiding something good!" # mood: 0=greedy, you=shock
Nobody else has noticed it. Greed shines in his eyes. «He is thinking of a price!»
+ {stones >= 40} [Let him name it (40 spirit stones)]
    ~ money(-40)
    ~ exam_silence()
    "Forty, and I saw nothing," he says, and the knife disappears. "But I never forget a face that owes me something." # mood: 0=cold, you=relief
    Then he shouts to the clerk exactly what you wanted to hear.
    -> exam_xuesha_read
+ {stones < 40} [§lock:40 spirit stones§Let him name it]
+ ["Test it again, then. I have nothing to hide."]
    ~ shown = root_tier
    ~ seen_mut = mut
    ~ setflag("root_mark")
    He presses a second drop out of your finger, and this time he watches your neck and not the water. # mood: 0=joy, you=fear
    "There it is! Never lie to a man who reads blood!" The clerk scratches a mark beside your name.
    -> exam_xuesha_read
