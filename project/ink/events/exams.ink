// M1b.2c 2.6: the sect entrance examinations 收徒大典 (DESIGN/15 §6, names in DESIGN/16). Played from the "考"
// button at a sect's gate while its yearly examination is open; a Wanderer aged 20 or younger; one try a year.

=== exam_qingxu ===
# id: exam_qingxu
# title: The Qingxu Entrance Examination
# trigger: mission
# location: qingxu_sect
# cg: ev_exam_qingxu
# kind: mission
Three hundred young hopefuls stand in the white-stone square below the Qingxu gate, and an elder in grey walks down the lines with a Spirit-root Testing Stone, touching each palm in turn.
When the crystal touches yours it {root_tier <= 1: blazes so bright that the elder steps back and the whole square goes quiet|{root_tier <= 2: glows a clean, strong colour, and the elder nods|{root_tier <= 3: glows, a little muddy|flickers, five dim colours chasing each other}}}.
{root_tier <= 1: "A single root," the elder says softly. "Heaven sends us one of these in ten years." | {root_tier >= 4: Someone behind you laughs. The elder does not. "Roots are where you start," he says. "Not where you stop. Next."|"Next," the elder says, and makes a mark.}}
Those who are marked are sent to the sparring ground, where outer disciples wait with wooden swords.
+ [Step onto the sparring ground]
    Your opponent bows. He is a year or two older, and he has done this before. # fight: exam_spar
    {won:
        He picks himself up and bows lower than before. On the steps, the grey elder writes your name into a long scroll.
        ~ temp joined = exam_join()
        {joined}
        {root_tier <= 1:
            The elder presses a small gourd into your hands. "For a root like yours, a pill to start. Don't waste it."
            ~ give("foundation_pill", 1)
        }
    - else:
        You end on your back, looking up at the white peaks. "Next year," the outer disciple says, and helps you up.
        ~ injure(5)
    }
    -> END
+ [Leave the line]
    You walk back down the mountain. The examination will come again next year.
    -> END

=== exam_xuanji ===
# id: exam_xuanji
# title: The Xuanji Entrance Examination
# trigger: mission
# location: xuanji_sect
# cg: ev_exam_xuanji
# kind: mission
The Xuanji Sect does not care how hard you hit. Behind the jade gate is a courtyard of nine stone pillars, each carved with a different turning of the same formation, and a stick of incense burning in front of each.
"Find the one pillar that does not belong," says the examiner, a young woman with ink on her fingers. "Before the incense burns out."
+ {attr("comprehension") >= 22} [Read the formation's logic (Comprehension 22)]
    The pattern unfolds in your mind like a sutra: eight turnings follow the trigrams in order, and one turns back on itself. You touch the seventh pillar before the first finger of ash falls.
    -> exam_xuanji_pass
+ {attr("comprehension") < 22} [§lock:Comprehension 22§Read the formation's logic]
+ {attr("divine_sense") >= 22} [Feel which pillar's Qi runs backwards (Divine Sense 22)]
    You close your eyes. Eight pillars hum together. One hums a fraction late, like a drummer who missed the beat.
    -> exam_xuanji_pass
+ {attr("divine_sense") < 22} [§lock:Divine Sense 22§Feel which pillar's Qi runs backwards]
+ [Ask to sit with the pillars as long as it takes]
    The examiner raises an eyebrow, then lights a second stick of incense for you, and a third, and stops counting. You sit in the courtyard for ten days.
    ~ wait(10)
    {chance(0.5):
        On the tenth night, rain runs down the pillars and you see it: one channel carries water uphill.
        -> exam_xuanji_pass
    - else:
        On the tenth morning she puts the incense out. "Persistence is a virtue," she says. "So is knowing when to stop. Next year."
        -> END
    }
+ [Leave]
    -> END

=== exam_xuanji_pass ===
"Good," the examiner says, and writes your name with her inky fingers. "The Xuanji Sect needs people who look."
~ temp joined = exam_join()
{joined}
-> END

=== exam_xuesha ===
# id: exam_xuesha
# title: The Xuesha Entrance Examination
# trigger: mission
# location: xuesha_sect
# cg: ev_exam_xuesha
# kind: mission
The Xuesha Sect's examination has no lines and no crystals. There is a pit in the red mud below the gate, and a ladder, and an inner disciple who takes every pill and healing salve you carry and drops them in a basket.
"You get them back if you climb out," he says. "Go down."
+ [Go down into the Blood Pit]
    The ladder is pulled up behind you. Something in the dark at the bottom of the pit starts to growl. # fight: exam_blood_pit
    {won:
        You climb the last rungs red to the elbow. The disciple hands back your basket and looks you over like a horse he might buy. "You'll do."
        ~ injure(6)
        ~ temp joined = exam_join()
        {joined}
        Before you sleep, an elder teaches you the first turning of the Blood Devouring Sutra. "Every disciple of ours knows this. What you do with it is yours."
    - else:
        They pull you out with a hook through your belt, half-dead, and drop you outside the gate with your basket. "Next year," someone says, laughing.
        ~ injure(20)
    }
    -> END
+ [Refuse]
    "Then go home," the disciple says, and turns his back.
    -> END
