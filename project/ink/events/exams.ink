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
Three hundred young people stand in rows in the white stone square below the old Qingxu gate. The elder in grey goes from palm to palm with the Spirit-root Testing Stone, and a disciple calls out every result. # mood: 0=calm, you=think
"Four elements, to the servants' hall, if you can fight!" "Three elements, step forward!" "This child has no root. Send him home." Behind you somebody begins to sob. # mood: you=sad
A root of one element is a gift of Heaven, and with four or five you will probably sweep floors until you die. But great talent is watched day and night, and beside your heart lies a gem that nobody may ever see. The elder is only five places away. # mood: 0=calm, you=fear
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
    "There goes another coward!" somebody shouts, and three hundred pairs of eyes follow you down the mountain. # mood: 0=calm, you=shame
    -> END

=== exam_qingxu_read ===
{hid == "hidden" and shown <= root_tier: There is one thread in your Qi that nobody else in this square has. You wind it up tightly behind your heart and let the stone find the rest. The elder's thumb rests on your palm one heartbeat too long, and cold sweat runs down your back. Then he nods.}
{hid == "hidden" and shown > root_tier: You breathe out slowly and fold your Qi inwards, layer under layer, until only a little is left for the stone to find. The elder's thumb rests on your palm one heartbeat too long, and cold sweat runs down your back. Then he nods.}
{seen_mut == "fusion": The stone flickers, and then it shines in a light that belongs to none of the five elements. "{mut_name}," says the elder slowly. "Two elements have grown into one. This is a mutated root!" The disciple with the list asks what he should write, and the elder says: "Write it one rank higher."}
{seen_mut == "heaven" or seen_mut == "chaos":
    The stone turns black. A crack runs across it, and out of the crack breaks {mut_name}. Three hundred people hold their breath. The old elder, who has bowed to nobody today, bows to you. # mood: 0=awe, you=surprise
    On the steps of the Law Hall Elder Fang Ji puts down his tea. "In a hundred and ninety years I have seen this once," he says calmly. "Write down the inner hall, please, and do send the child to me some time." He has the kindest smile on the mountain, but his eyes pass over you as if he were counting. # cast: fang_ji # mood: 0=surprise, you=doubt
    ~ like("fang_ji", 8)
}
{seen_mut == "" and shown <= 1: The stone blazes up like a small sun, and light of one single colour runs up the elder's sleeve. He takes a step back. "A Heavenly root," he says very quietly. "Heaven sends us one of these in ten years." The disciple with the list forgets to call it out, but the square is already shouting. "A single root! I stood beside {male:him|her} the whole morning, and I did not even ask for a name!"}
{seen_mut == "" and shown == 2: The stone shines in two clear colours. "Two elements!" calls the disciple, and many heads turn towards you. "This is good ground," says the elder. "Build on it, and do not grow lazy."}
{seen_mut == "" and shown == 3: The stone shines in three dull colours. "Three elements!" calls the disciple, and nobody turns his head. The elder makes a mark. "It is enough," he says, "if you work twice as hard as the others."}
{seen_mut == "" and shown >= 4: Dim colours chase each other through the stone. "{shown == 4:Four|Five} elements!" calls the disciple, and laughter runs through the rows. "That one can sweep my steps!" Shame burns in your face. But the elder does not laugh. "The root is where you start," he says. "It is not where you stop."}
Those who are marked go on to the sparring ground, where outer disciples wait with wooden swords. A strong fight can lift you by one rank, and a lost one can send you home. # mood: 0=calm, you=resolve
+ [Step onto the sparring ground]
    Your opponent is a year or two older than you. Since sunrise he has sent nineteen people home on their backs. He bows to you, and somebody calls: "Here comes number twenty!" The crowd laughs. # fight: exam_spar # mood: 0=calm, you=calm
    {won:
        {hp > 0.6:
            It is over before the laughter has died. The wooden sword lies three steps away from your opponent, and he stares at his empty hand. "Where have you been hiding?" he asks, full of admiration. Nobody is laughing now, and on the steps two elders begin to whisper. # mood: 0=surprise, you=calm
            ~ temp strong = exam_result(2)
            {strong}
        - else:
            He gets up, wipes the blood from his lip and bows much lower than before. "That was a hard fight," he says with respect. # mood: 0=smile, you=relief
            ~ temp passed = exam_result(1)
            {passed}
        }
    - else:
        You lie on your back and look up at the white peaks, and the crowd roars: "Twenty!" The outer disciple holds out his hand and pulls you to your feet. # mood: 0=calm, you=pain
        ~ injure(5)
        ~ temp lost = exam_result(0)
        {lost != "":
            "A root like this must not go home because of one bad morning," says the elder in grey. The other elders frown, but none of them speaks against him. # mood: 0=resolve, you=surprise
            {lost}
        - else:
            "Come back next year," says the elder in grey, and there is no contempt in his voice. # mood: 0=sad, you=sad
        }
    }
    -> END
+ [Thank him, and go home]
    You have learned what you wanted to know. You bow and walk down the mountain, and behind you the next result is already being called. # mood: 0=calm, you=think
    -> END

=== exam_qingxu_caught ===
The elder's thumb stops moving. The stone shows what you wanted it to show, but he is looking at your face. # mood: 0=doubt, you=fear
"You have a good hand," he says, so softly that the disciple with the list cannot hear it. "In two hundred years I have met three people who could press a root down like that. Two of them were spies." The pressure of Core Formation closes around your throat. "Which are you?" # mood: 0=threat, you=shock
+ {stones >= 40} ["A poor traveller who values silence, Elder." (40 spirit stones)]
    ~ money(-40)
    ~ exam_silence()
    The purse disappears into the grey sleeve. "The roof of the servants' hall has leaked for three winters," he says, and he sounds almost ashamed. "Silence is cheap today, but one day it may cost you more." Then he raises his voice and calls out exactly the root that you chose. # mood: 0=shame, you=relief
    -> exam_qingxu_read
+ {stones < 40} [§lock:40 spirit stones§"A poor traveller who values silence, Elder."]
+ ["Somebody who is afraid of what comes after the applause."]
    ~ shown = root_tier
    ~ seen_mut = mut
    ~ setflag("root_mark")
    Something in his old face softens. "That is the first wise word that I have heard today," he says. "But I have sworn an oath to this hall." He turns your palm up and lets the stone see the truth, and the disciple with the list draws a small mark beside your name. # mood: 0=moved, you=resolve
    -> exam_qingxu_read

=== exam_xuanji ===
# id: exam_xuanji
# title: The Xuanji Entrance Examination
# trigger: mission
# location: xuanji_sect
# cg: ev_exam_xuanji
# kind: mission
Behind the jade gate nobody shouts, and the Qi is so thick that one breath here is worth ten at home. In a silent courtyard stands a Spirit-root Testing Stone as tall as a man, polished like a mirror. Behind a screen of thin silk people are drinking tea and watching. # mood: 0=calm, you=awe
The youth before you has no root, and nobody tells him so. A servant only opens the side door, and he goes out weeping. # mood: 0=calm, you=sad
"Put your hand on the mirror," says the examiner, a proud inner disciple of twenty-seven with ink on her fingers. Then she glances at the silk, and her voice drops. "The Patriarch himself takes an interest in gifted disciples. They say that it is a great honour." There is fear in her eyes. # mood: 0=fear, you=surprise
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
{hid == "hidden" and shown <= root_tier: One colour in you has no name on any chart. You let it sink to the bottom like a stone, and only then do you touch the mirror. It clouds over, grows clear, and shows an ordinary root. The examiner writes it down, and you see relief in her eyes.}
{hid == "hidden" and shown > root_tier: You let your Qi sink like silt in still water. The mirror clouds over, grows clear, and shows a weaker root than the one you were born with. The examiner writes it down, and you see relief in her eyes.}
{seen_mut == "fusion": The mirror cannot decide. Two colours run together until neither of them is left. "{mut_name}," says the examiner, and for the first time today she writes a whole line. "This is a mutated root. It puts you one hall higher."}
{seen_mut == "heaven" or seen_mut == "chaos":
    Your own face disappears from the mirror, and there is only {mut_name}, deep and without end. Behind the silk a teacup breaks. "Open the screen," says a very old and very gentle voice. "This old man would like to see the child with his own eyes." # mood: 0=shock, you=fear
    Every examiner falls to the ground before Patriarch Qin Wuya, who has lived for eleven hundred years. He smiles like a grandfather and feels your pulse. "You are too thin, child. We will feed you well." His fingers are as cold as ice, and he does not let go for a long time. # cast: qin_wuya # mood: 0=fear, you=doubt
    ~ like("qin_wuya", 8)
}
{seen_mut == "" and shown <= 1: The whole mirror fills with one colour, so deep that the courtyard changes with it. Behind the silk all talk dies. "Ah, what a fine child," says a very old voice warmly. The examiner does not look up from her page, but the brush in her hand is trembling.}
{seen_mut == "" and shown == 2: Two colours turn slowly in the mirror. "Two elements, well balanced," says the examiner. Behind the silk somebody asks for your name.}
{seen_mut == "" and shown == 3: Three colours share the mirror, and none of them wins. "Three elements," says the examiner. "The formation hall has a use for those." Behind the silk nobody says anything.}
{seen_mut == "" and shown >= 4: The mirror shows a muddle of pale colours. Behind the silk somebody laughs softly and pours more tea. Your ears burn with shame.}
She leads you to a second courtyard. The same formation is carved into nine stone pillars, turned a little further every time. "One of them does not belong here," she says, and lights a stick of incense. "Find it before this burns down. Our sect needs people who can think." # mood: 0=calm, you=think
+ {attr("comprehension") >= 22} [Read the formation's logic (Comprehension 22)]
    The pattern opens in your mind like a scroll. Eight turnings follow the eight trigrams in order, and one of them turns back on itself. You lay your palm on the seventh pillar before the first ash has fallen. # mood: 0=calm, you=resolve
    -> exam_xuanji_strong
+ {attr("comprehension") < 22} [§lock:Comprehension 22§Read the formation's logic]
+ {attr("divine_sense") >= 22} [Feel which pillar's Qi runs backwards (Divine Sense 22)]
    You close your eyes and send out your divine sense. Eight pillars hum together like one great bell, and one of them answers a moment too late. You lay your palm on it before the first ash has fallen. # mood: 0=surprise, you=closed
    -> exam_xuanji_strong
+ {attr("divine_sense") < 22} [§lock:Divine Sense 22§Feel which pillar's Qi runs backwards]
+ [Ask to sit with the pillars as long as it takes]
    The examiner raises an eyebrow. She lights a second stick of incense for you, and a third, and then she stops counting. For ten days you sit there in sun and rain, and disciples in blue silk come by to laugh at you. # mood: 0=surprise, you=resolve
    ~ wait(10)
    {chance(0.6):
        On the tenth night the rain runs down through the carvings, and in one single channel it runs upwards! You leap to your feet and strike the pillar with your palm. # mood: 0=calm, you=joy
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
The examiner looks at the incense, and then at you. "The best result of the last ten years was half a stick," she says slowly. For the first time she smiles. Behind the silk nobody is drinking tea any more. # mood: 0=smile, you=calm
~ temp strong = exam_result(2)
{strong}
-> END

=== exam_xuanji_caught ===
The mirror shows the root that you wanted, but the examiner's brush has stopped. She turns her back to the silk screen, so that only you can see how pale she has become. # mood: 0=fear, you=doubt
"The edges are too smooth," she says, and she hardly moves her lips. "A real root is never so tidy. If I can see it, they can see it too, unless I write it down very quickly." # mood: 0=fear, you=shock
+ {stones >= 40} ["Then write quickly. Please." (40 spirit stones for her trouble)]
    ~ money(-40)
    ~ exam_silence()
    Her hand closes over the spirit stones. "They are not for me. The clerk behind the screen must be paid as well," she whispers. "And never show anybody on this mountain what you really are." Then she calls in a bored voice: "To the second courtyard, please." # mood: 0=resolve, you=surprise
    -> exam_xuanji_read
+ {stones < 40} [§lock:40 spirit stones§"Then write quickly. Please."]
+ [Take your hand away, and put it back honestly]
    ~ shown = root_tier
    ~ seen_mut = mut
    ~ setflag("root_mark")
    "As you wish," she says, and she looks at you with pity. Her brush draws a small mark in the margin. Then the mirror sees all of you. # mood: 0=sad, you=think
    -> exam_xuanji_read

=== exam_xuesha ===
# id: exam_xuesha
# title: The Xuesha Entrance Examination
# trigger: mission
# location: xuesha_sect
# cg: ev_exam_xuesha
# kind: mission
A deep pit has been dug into the red mud below the Xuesha gate, and forty young people are waiting at its edge. Beside it stands a row of puppets in disciples' robes. One of them still wears a red cord around its wrist. # mood: 0=cold, you=doubt
"By tonight four of you will be dead!" shouts an inner disciple with a knife in his hand. "I'm telling you now, so that nobody can call us liars. But whoever climbs out is our brother or sister, and we never leave our own blood behind. If you want a quiet life, go home!" Seven people turn around and run. # mood: 0=rage, you=resolve
He pricks every finger over a stone basin, and the water shows what kind of blood you have. The gifted ones get a red cord, and nobody tells them what it is for. # mood: 0=calm, you=doubt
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
{seen_mut == "fusion": The water shivers and takes on a colour that the clerk has to look up in his book. "{mut_name}," he reads aloud. "It's a mutated root!" The disciple ties a red cord around your wrist. He thinks for a moment, and then he ties a second one.}
{seen_mut == "heaven" or seen_mut == "chaos":
    The drop hangs in the water like an eye, and then the stone basin bursts from top to bottom. "{mut_name}," whispers the clerk, and the disciple with the knife takes a step back from you. # mood: 0=fear, you=surprise
    Suddenly everybody kneels in the mud. High on the wall above the gate stands Sect Master Ku Rong in his dark robes. "Beautiful," he says slowly, and his voice fills the whole valley. "This seat has waited long for something beautiful. Do not let it break." Then the wall is empty. # cast: ku_rong # mood: 0=awe, you=fear
    ~ like("ku_rong", 8)
}
{seen_mut == "" and shown <= 1: The water turns one pure colour, down to the bottom. The disciple stops smiling and ties the red cord around your wrist himself. "Sect Master Ku Rong will want to hear about you," he says hoarsely. The others move away from you, as if you were already dead.}
{seen_mut == "" and shown == 2: Two colours curl through the water. "That's good blood," says the disciple, and he gives you a red cord. The clerk underlines your name.}
{seen_mut == "" and shown == 3: Three thin colours swim in the water. "Usable," says the disciple. You get no cord, and you do not know whether you should be sorry.}
{seen_mut == "" and shown >= 4: The water turns brown. "Mud," says the disciple, and the clerk laughs. "You'll clean the beast pens, if the wolves leave anything of you." You get no cord.}
He takes every pill and every healing salve that you carry, and he throws them into a basket with your name on it. "We're no thieves. When you climb out, you get everything back." # mood: 0=calm, you=doubt
+ [Go down into the Blood Pit]
    The ladder is pulled up behind you. At the bottom of the pit three pairs of green eyes open in the dark, and something heavy begins to growl. # fight: exam_blood_pit # mood: 0=calm, you=fear
    {won:
        {hp > 0.6:
            When they let the ladder down, you are sitting on the largest carcass and waiting for them. For three breaths nobody on the rim says a word. Then the disciple with the knife beats his fist against his chest, and one after another all of them join in. # mood: 0=awe, you=proud
            ~ injure(3)
            ~ temp strong = exam_result(2)
            {strong}
        - else:
            You climb the last rungs with blood up to your elbows. The disciple pulls you over the edge with his own hand and gives you back your basket. "Welcome home, {male:brother|sister}," he says, and he means it. # mood: 0=joy, you=tired
            ~ injure(6)
            ~ temp passed = exam_result(1)
            {passed}
        }
        Before you sleep, an elder teaches you the first part of the Blood Devouring Sutra. "It makes you strong with the blood of others," he says. "Every disciple of ours knows it. What you do with it is your own affair." # mood: 0=calm, you=think
    - else:
        They pull you out with a hook through your belt, more dead than alive. # mood: 0=calm, you=pain
        ~ injure(20)
        ~ temp lost = exam_result(0)
        {lost != "":
            "Don't throw that one away," says a dry voice from the gate. "The blood is worth more than the fists." They carry you in through the gate, and not out to the road. # mood: 0=surprise, you=hurt
            {lost}
        - else:
            They lay you down beside the road, and nothing is missing from your basket. "You're alive," says the disciple. "Four others can't say that, so come back next year." # mood: 0=calm, you=sad
        }
    }
    -> END
+ [Look at the puppets once more, and walk away]
    Nobody stops you. When you look back from the edge of the marsh, the puppet with the red cord has turned its head, and it is watching you go. # mood: 0=calm, you=surprise
    -> END

=== exam_xuesha_caught ===
The point of the knife comes to rest under your chin. # mood: 0=threat, you=fear
"The blood says one thing," the disciple murmurs, "and the vein in your neck says another. You're hiding something good." Nobody else has noticed it, and greed begins to shine in his eyes. You can see that he is thinking of a price. # mood: 0=greedy, you=shock
+ {stones >= 40} [Let him name it (40 spirit stones)]
    ~ money(-40)
    ~ exam_silence()
    "Forty, and I saw nothing," he says, and the knife disappears. "But I never forget a face that owes me something." Then he shouts to the clerk exactly what you wanted to hear. # mood: 0=cold, you=relief
    -> exam_xuesha_read
+ {stones < 40} [§lock:40 spirit stones§Let him name it]
+ ["Test it again, then. I have nothing to hide."]
    ~ shown = root_tier
    ~ seen_mut = mut
    ~ setflag("root_mark")
    He presses a second drop out of your finger, and this time he watches your neck and not the water. "There it is!" he cries. "Never lie to a man who reads blood." The clerk scratches a mark beside your name. # mood: 0=joy, you=fear
    -> exam_xuesha_read
