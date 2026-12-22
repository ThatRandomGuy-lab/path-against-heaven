// M1b.3 part E (DESIGN/20): the Xuanji Sect's people, five scenes each. See people_qingxu.ink for the rules.
// Everybody here is an adult and the player may be fifteen: nothing in these scenes is romantic.
// Secrets: DESIGN/32 §7. The Patriarch steals the bodies of gifted disciples. Wen Zhao was the seventh (eight years ago),
// then he chose Bai Ruxue (she froze her meridians), then Xiao Chengfeng, then you. All of them had the same room and the pears.

// ================================================================ Elder Shen Lan 沈岚
=== shen_lan_1 ===
# id: shen_lan_1
# title: The First Lesson
# trigger: person
# who: shen_lan
# scene: 1
# cg: p_shen_lan
# kind: people
At the first bell of the morning you kneel before the door of Elder Shen Lan, and your heart beats fast. She is sixty years old and looks forty, because her golden core was formed long ago. # mood: 0=calm, you=fear
Nobody in the Yunmu Mountains knows more about formations. For eight years she has refused every disciple that the sect offered her, and then the order came that she must take you. # mood: 0=cold, you=think
"Come in," says a stern voice. The study holds one chair, one lamp and a board on the floor, and on the board lie nineteen black stones. "This disciple greets Master," you say, and you touch your forehead to the floor. # mood: 0=cold, you=calm
"I did not ask for you," says Elder Shen Lan, and she looks straight into your eyes. "You will hear it from others, so it is better that you hear it from me. The Patriarch wishes me to teach you." When she speaks of the Patriarch, worry appears in her face, and she hides it quickly. # mood: 0=fear, you=surprise
Then she points at the board. "This is a killing formation, and forty cultivators have died in it. If you take away one stone, it becomes harmless. Which one?" You understand that this is a test. If she sends you away today, no other elder on this mountain will teach you. # mood: 0=cold, you=think
+ [Take your time, and say nothing until you are sure]
    The tea in her cup grows cold, and the sunlight wanders from one wall to the other. She does not hurry you. When the lamps are lit on the terrace, you stretch out your hand and take away the stone in the middle. # mood: 0=calm, you=think
    "Wrong," says Shen Lan. "But you looked at it for nine hours before you answered. Most disciples guess within ten breaths, because they are ashamed that they do not know." The sternness in her face grows a little softer. "I can teach you formations. I could not have taught you patience. Come back tomorrow at the first bell." # mood: 0=smile, you=surprise
    ~ trait("calm", 6)
    ~ like("shen_lan", 8)
+ ["This disciple does not know, Master."]
    "Good. What exactly do you not know?" she asks at once. You try to explain it, and she asks again, and every question is sharper than the one before. At midnight your robe is wet with sweat, and you have learned more about formations than in your whole life until now. # mood: 0=think, you=tired
    She writes a line into a small book. "I do not write down what you got right," she says. "I write down where your knowledge ended. That is the place where we will begin tomorrow." # mood: 0=calm, you=think
    ~ trait("honest", 6)
    ~ like("shen_lan", 8)
+ [Sweep all nineteen stones off the board]
    The stones fly into every corner of the room. "Now it is harmless, Master," you say, and you can hear your own heart. # mood: 0=surprise, you=resolve
    Shen Lan looks at the empty board without a word. Then, for a short moment, she smiles. # mood: 0=smile, you=surprise
    "When I was young, I gave my own master the same answer, and he beat me for it," she says. "I will not beat you. Pick them up, and put every stone back in its place from memory. You may sleep when you have finished." It is almost dawn when you lay down the last one. # mood: 0=calm, you=tired
    ~ trait("hot", 6)
    ~ like("shen_lan", 5)
+ ["I would take the stone that my wise master would take."]
    The warmth goes out of her eyes. "Did I ask you for flattery?" she says quietly. # mood: 0=cold, you=surprise
    She pours you a cup of tea with both hands, as one does for a guest, and your face grows hot with shame, because no master serves a disciple like that. "Drink it, and go home. Tomorrow I will ask you again, and then you will answer me honestly." # mood: 0=calm, you=shame
    ~ trait("cunning", 5)
    ~ like("shen_lan", -5)
- You are already at the door when she calls you back. "One more thing," says Elder Shen Lan. "If the Patriarch asks you how your lessons are going, tell him that they are going slowly." # mood: 0=fear, you=surprise
-> END

=== shen_lan_2 ===
# id: shen_lan_2
# title: A Good Answer, Forgotten
# trigger: person
# who: shen_lan
# scene: 2
# visit: true
# gap: 45
# layer: 3
# cg: p_shen_lan
# kind: people
It is late in the evening, and you are still smiling. This morning you solved the Nine Gates, the hardest formation paper of the Xuanji Sect. In a hundred years only three disciples have opened all nine gates. You left the paper on your desk, because you wanted to surprise your master with it. # mood: 0=calm, you=smile
Then the door opens, and Elder Shen Lan is standing in your room with the paper in her hand. She is breathing fast, and she shuts the door behind her. "Who has seen this?" she asks. "Nobody, Master," you say. # mood: 0=fear, you=surprise
She holds the paper into the flame of your lamp, and you watch the best work of your life turn black. Tears of anger rise in your eyes. # mood: 0=resolve, you=angry
"Listen to me," she says, and for the first time you hear fear in her voice. # mood: 0=fear, you=shock
"Tomorrow they will set you this paper in the great hall, before three hundred disciples, and the Patriarch will be watching. You will open six gates, and at the seventh you will fail. Learn as much as you can, and become as strong as you can. But never shine where he can see it!" # mood: 0=resolve, you=think
+ ["Yes, Master."]
    You bow, and you do not ask her why. She has already opened the door when she stops. "A disciple should always ask why," she says. "Do not ask me today. But do not lose the habit." # mood: 0=sad, you=doubt
    The next day you lay down your brush at the sixth gate, and a murmur of disappointment goes through the hall. High up in the gallery somebody very old sighs, and his chair is carried away. Your master has closed her eyes, and you see her shoulders sink with relief. # mood: 0=relief, you=sad
    ~ trait("loyal", 6)
    ~ like("shen_lan", 7)
    ~ setflag("shen_hidden")
+ ["Master, what happens to those who shine?"]
    She is silent for so long that you think she will not answer. "They receive everything," she says at last. "They receive pills, silk robes and the best room on the terrace, and everybody envies them. Then, when they are strong enough, the Patriarch takes them into seclusion with him, and he says that he is guiding them." # mood: 0=sad, you=think
    Her hand closes around the edge of your table until the knuckles turn white. "Not one of them has ever come back to his master. Open six gates tomorrow. Please." # mood: 0=fear, you=calm
    An elder does not say please to a disciple. A chill runs down your back, and the next day you open six gates, and not one more. # mood: 0=sad, you=fear
    ~ trait("honest", 4)
    ~ like("shen_lan", 6)
    ~ setflag("shen_hidden")
    ~ setflag("shen_hint")
+ [Open all nine gates in front of everybody]
    "The seventh gate is open!" somebody shouts. "The eighth! Heavens, that is all nine!" Three hundred disciples jump to their feet, and the noise shakes the dust from the beams. # mood: 0=shock, you=proud
    In the first row Xiao Chengfeng breaks his brush in two. High up in the gallery an old man claps softly with the tips of his fingers. "What a wonderful child," says a gentle voice. # mood: 0=fear
    Your heart is full of pride. Then you look for your master. She is clapping too, because everybody must see her clap, and her face is as white as paper. # mood: 0=terror, you=proud
    ~ trait("proud", 8)
    ~ insight(0.08)
    ~ cp(15)
    ~ like("shen_lan", -4)
    ~ like("qin_wuya", 12)
    ~ like("xiao_chengfeng", -6)
    ~ setflag("qin_impressed")
- That evening there is a new iron bolt on the inside of your door. Your master has put it there with her own hands, and she does not tell you against whom. # mood: 0=resolve, you=think
-> END

=== shen_lan_3 ===
# id: shen_lan_3
# title: Three Cups
# trigger: person
# who: shen_lan
# scene: 3
# gap: 60
# layer: 5
# like: -10
# cg: p_shen_lan
# kind: people
On a quiet evening your master calls you to tea. Three cups are standing on the low table, but nobody else has come. She fills all three of them, and then she sits still and looks at the third. # mood: 0=calm, you=surprise
"Wen Zhao would be forty years old this week," says Elder Shen Lan. "He was my last disciple before you. He came to me when he was eleven, and he stayed for twenty-one years. He cheated when we played Go, and he did it so badly that I always caught him, because he liked to hear me scold him." # mood: 0=warm, you=calm
Her voice begins to shake. "He had the greatest gift that I have ever seen, and I was so proud of him that I told everybody. I told the elders, and I told the whole hall. I told the Patriarch." # mood: 0=sad, you=think
You have never seen your master weep. Now a tear runs down her cheek, and she does not wipe it away. # mood: 0=weep, you=shock
+ [Take the third cup, and drink it]
    She draws a sharp breath, and for a moment you are afraid that you have insulted the dead. Then she laughs through her tears. "He would have done exactly that," she says. "He could never see a full cup without reaching for it." # mood: 0=laugh, you=fear
    She fills it again and pushes it towards you. "Drink, child. That cup has been standing alone for eight years." # mood: 0=warm, you=calm
    ~ trait("hot", 5)
    ~ like("shen_lan", 9)
+ ["Master, how did he die?"]
    "The Patriarch took him into his garden for one month, to guide him. When Wen Zhao came out again, he looked healthy, and he bowed to me in front of the whole hall. 'Elder Shen,' he said, 'how kind you have always been to me.'" # mood: 0=sad, you=think
    She has to put down the teapot, because her hand is trembling. "For twenty-one years he had called me Master. It was his face, and it was his voice. But I did not know the one who looked at me out of his eyes." # mood: 0=fear, you=sad
    "A week later they told me that his heart had stopped, and they did not let me see him. I carried the coffin to the graves myself. It was much too light." She has never said this aloud before, and cold sweat runs down your back. # mood: 0=sad, you=fear
    ~ trait("honest", 5)
    ~ like("shen_lan", 7)
    ~ setflag("shen_wen")
+ [Sit with her in silence until the tea is cold]
    You say nothing, and after a while she begins to speak by herself. She tells you how he was afraid of thunder, and how he once flooded the Star Hall with a wrong formation. With his first ten spirit stones he bought her a fur collar, because her study was cold in winter. # mood: 0=warm, you=calm
    When the moon stands above the roof, the pain in her face has become softer. "Everybody tells me that I should forget him," says Shen Lan. "Thank you for not saying it." # mood: 0=moved, you=sad
    ~ trait("calm", 6)
    ~ like("shen_lan", 10)
+ ["You are training me to take his place."]
    "No!" Her cry is so loud that the three cups ring on the table. She needs several breaths before she can speak again. "I trained him to be brilliant, and it killed him. You I am training to stay alive. Do you think that I could bear it a second time?" # mood: 0=rage, you=surprise
    ~ trait("proud", 4)
    ~ like("shen_lan", 1)
- When you leave, she is standing at the window. On the other side of the valley a single golden light is burning in the Patriarch's garden. The grief has gone from her eyes, and what has taken its place is hatred. # mood: 0=bitter, you=think
-> END

=== shen_lan_4 ===
# id: shen_lan_4
# title: The Scroll Case
# trigger: person
# who: shen_lan
# scene: 4
# visit: true
# gap: 60
# layer: 7
# like: -10
# cg: p_shen_lan
# kind: people
It is a night of heavy rain when your master knocks at your door. "I have brought you something to read!" she says loudly, so that the whole corridor can hear it. "It is about the drains of the lower terraces. Whoever wants to build formations must also understand water." # mood: 0=calm, you=surprise
She locks the door and presses a yellow talisman against the wood, and at once the sound of the rain disappears. # mood: 0=resolve, you=doubt
"Now nobody can hear us, for as long as an incense stick burns," says Elder Shen Lan quickly. "Open it." The first part of the scroll really is about drains. # mood: 0=resolve, you=calm
After that comes a map of the whole mountain, with every patrol and every ward. A thin red line runs from the back of the old kitchens down to Cloudmist Town. It is a way to escape, and she must have worked on it for years. # mood: 0=think, you=surprise
"Three years ago I broke into the inner hall of the Patriarch to look for Wen Zhao," she says. "I did not find him. But behind a curtain stands an old bronze mirror, and I heard a woman weeping inside it. There was nobody else in the room! 'Master,' she said, 'why do you not answer me?'" # mood: 0=sad, you=shock
The memory drives the blood from her face. "Do you understand, child? What he takes, he keeps." # mood: 0=fear, you=think
In your chest the gem beats once, so hard that it hurts, and you do not know why your eyes suddenly burn. # mood: 0=surprise, you=pain
+ [Learn the map by heart, and burn it before she leaves]
    You read the map three times, line by line, and then you hold it over the lamp. When the last corner has turned to ash, the talisman goes out. "I hope that you will find it useful!" says your master loudly, and she leaves. # mood: 0=calm, you=resolve
    Six weeks later she stops you in the open courtyard, in front of twenty disciples. "Where does the north drain end?" she asks sternly. You tell her everything, down to the loose grating behind the old kitchens. # mood: 0=cold, you=calm
    "Not bad," says Shen Lan. She praises so rarely that the others stare at you, and only you can see how relieved she is. # mood: 0=relief, you=relief
    ~ trait("calm", 5)
    ~ like("shen_lan", 8)
    ~ setflag("shen_map")
+ ["Then come with me, Master. We will both go."]
    She stops in the middle of a breath. In all these years she has planned that road again and again, and you can see that she never once planned it for two. # mood: 0=surprise, you=calm
    "Somebody has to stay here and lie to him, or he will catch you before you reach the town," says Shen Lan at last. She lays her hand on your head for a moment, and her eyes are wet. "But I will think about it. It has been eight years since anybody said 'we' to me." # mood: 0=moved, you=warm
    ~ trait("loyal", 8)
    ~ like("shen_lan", 11)
    ~ setflag("shen_map")
+ ["I will not run away from an old man."]
    "Then you are a fool!" says your master, and fear makes her voice sharp. "He has lived for eleven hundred years, and his Nascent Soul could crush you from the other side of the valley. You are only alive because he needs you alive. Wen Zhao was not a coward either, and where is he now?" # mood: 0=angry, you=resolve
    She presses the scroll into your hands. "Learn the map. If you are brave enough to stay, then be wise enough to know the way out." # mood: 0=fear, you=calm
    ~ trait("proud", 6)
    ~ like("shen_lan", 2)
    ~ setflag("shen_map")
- That night you dream of a woman behind cold bronze. She is calling somebody, again and again, and you wake up before you can hear the name. # mood: 0=calm, you=closed
-> END

=== shen_lan_5 ===
# id: shen_lan_5
# title: What a Master Owes
# trigger: person
# who: shen_lan
# scene: 5
# gap: 90
# layer: 9
# like: 10
# cg: p_shen_lan
# kind: people
It is the last night of the month, and all the lamps on the terrace are out. The board lies on the floor of the study again, with nineteen black stones on it, exactly as on the first day. # mood: 0=calm, you=calm
"On that day I lied to you," says Elder Shen Lan. "No single stone makes this formation harmless. I have been searching for eight years. The Patriarch built it himself, and it lies under this whole mountain, and under your bed. It was made to move a soul out of one body and into another." # mood: 0=sad, you=shock
Your blood turns cold. "He is dying, and he has died before," she goes on. # mood: 0=cold, you=cold
"Whenever his body grows too old, he steals the body of a gifted disciple and lives on in it. He did it to Wen Zhao, and now he is raising you. He will wait until your Nascent Soul is born, because then your body can carry him for hundreds of years." # mood: 0=angry, you=shock
On her open palm lies a white stone, worn smooth by many years. "I cannot take a stone away from his formation. But one can be added, from the inside, by the person whose body he wants. It will wound you both, and I do not know whether it will save you." # mood: 0=resolve, you=pain
Her hand begins to shake. "A master owes her disciple the truth. I wanted to warn Wen Zhao, and I waited for the right moment. I waited one day too long." # mood: 0=sad, you=think
+ [Take the white stone]
    It is heavier than it looks, and it is warm from her hand. You bow until your forehead touches the floor. "A master for a day is a parent for life," you say. # mood: 0=smile, you=moved
    Elder Shen Lan has never lowered her head before anybody in this sect. Now she lays it on the edge of the board and weeps without a sound. "I have told you," she whispers. "This time I have told it in time." You keep watch at the door until she is calm again. # mood: 0=weep, you=warm
    ~ trait("loyal", 6)
    ~ like("shen_lan", 12)
    ~ setflag("shen_stone")
+ ["Then let him believe that this body is ruined."]
    She lifts her head, and you explain it to her. First a cough, then a trembling hand. This year you open six gates, and next year only five. Who would risk his soul in a body that is falling apart? # mood: 0=surprise, you=proud
    For the first time in eight years there is hope in her eyes. The two of you plan your decline until dawn, in four stages, and she makes you repeat the cough until she believes it herself. "You are a terrible disciple," she says, and she is smiling. "Wen Zhao would have liked you very much." # mood: 0=joy, you=smile
    ~ trait("cunning", 8)
    ~ like("shen_lan", 12)
    ~ setflag("shen_ruin")
+ ["Why did you not go to the other elders?"]
    "I went to four of them," she says. "Three were horrified, and they begged me never to speak of it again. The fourth thanked me politely, and the next morning the Patriarch sent me a basket of pears." # mood: 0=bitter, you=think
    Old anger burns in her face. "He has ruled here for a thousand years, and he taught the teachers of everybody who guards a door. Who would draw a sword against him for one dead disciple?" # mood: 0=angry, you=sad
    She lays the white stone in your hand and closes your fingers over it. "But I did ask," says Shen Lan. "I want you to know that somebody asked." # mood: 0=resolve, you=moved
    ~ trait("righteous", 6)
    ~ like("shen_lan", 9)
    ~ setflag("shen_stone")
- ~ setflag("ally_shen_lan")
~ log("Elder Shen Lan told you the truth: the Patriarch steals the bodies of gifted disciples, and yours is the next one.")
"I have carried an empty coffin up this mountain once," says your master when you stand up to leave. "I will not do it again. If he reaches for you, he will have to kill me first." # mood: 0=resolve, you=surprise
-> END

// ================================================================ Bai Ruxue 白如雪
=== bai_ruxue_1 ===
# id: bai_ruxue_1
# title: Ice on the Training Ground
# trigger: person
# who: bai_ruxue
# scene: 1
# cg: p_bai_ruxue
# kind: people
It is a mild morning, but the training ground is white with frost. In the middle of it a woman in white strikes the same cut again and again, and nobody dares to go closer than thirty steps. # mood: 0=calm, you=surprise
"That is Senior Sister Bai Ruxue," whispers a disciple at the wall. "The last one who disturbed her lost two toes!" "Come back, you fool!" hisses another. "You are standing on her frost!" He means you. # mood: 0=angry, you=doubt
She is not yet thirty, she has reached Foundation Establishment, and there is no better sword among the disciples of the Xuanji Sect. Now her blade stops. Her pale eyes turn to you, and the cold presses against your chest until you can hardly breathe. # mood: 0=cold, you=cold
"This hour is mine," says Bai Ruxue. "It has been mine for nine years." Then she looks at the sword in your hand. "You hold that badly." # mood: 0=cold, you=calm
+ ["Then show me how to hold it, Senior Sister."]
    She lifts her sword without a word. You draw yours, and the cold rushes at you like a wall of ice. # fight: scene_ice # mood: 0=cold, you=resolve
    {won:
        When the white mist clears, a strip of green grass runs through her circle of frost, as wide as a hand. The disciples at the wall hold their breath, because nobody has ever pushed back her ice before. Bai Ruxue looks at the grass, and astonishment appears in her cold eyes. # mood: 0=surprise, you=calm
        "Come at this hour," she says. "Stand there. Do not talk." # mood: 0=calm
        ~ trait("proud", 4)
        ~ like("bai_ruxue", 9)
    - else:
        You are lying on your back, your eyelashes are frozen together, and the disciples at the wall are laughing. "Silence," says Bai Ruxue, and nobody laughs any more. She looks down at you. "You saw that you would lose, and you did not step back. That is rare. Come tomorrow, and dress warmly." # mood: 0=cold, you=pain
        ~ trait("hot", 4)
        ~ like("bai_ruxue", 8)
    }
+ [Step back off the frost, bow, and watch from the wall]
    You watch four hundred cuts. Your feet grow numb, and one after another the disciples go to breakfast, until you are the only one left. At the end she wipes her blade. "What did you see?" she asks. # mood: 0=calm, you=tired
    "The last hundred were quieter," you answer. She is silent for a while, and something like respect appears in her face. "Nobody has ever stayed for the last hundred," says Bai Ruxue. "Tomorrow you may stand closer." # mood: 0=smile, you=calm
    ~ trait("calm", 6)
    ~ like("bai_ruxue", 8)
+ ["Nine years, and still only one cut?"]
    Behind you somebody drops his sword in fright. But Bai Ruxue is not angry. She thinks about your question as seriously as if an elder had asked it. "Yes," she says. "It is not good enough yet." # mood: 0=think, you=surprise
    Then she turns her back on you and lifts her sword again. Your ears grow hot with shame, because you wanted to mock her, and she has simply told you the truth. # mood: 0=calm, you=shame
    ~ trait("proud", 5)
    ~ like("bai_ruxue", 2)
- When her hour is over, she puts the sword away and leaves. With every step her foot leaves a print of white ice on the grass, although her hands are empty. You look at those footprints for a long time, and you feel that something about them is wrong. # mood: 0=cold, you=doubt
-> END

=== bai_ruxue_2 ===
# id: bai_ruxue_2
# title: The Sword She Will Not Lend
# trigger: person
# who: bai_ruxue
# scene: 2
# gap: 45
# layer: 3
# cg: p_bai_ruxue
# kind: people
This morning your sword broke in the middle, and in three days you must fight before the elders. So you go to Bai Ruxue, bow at her door, and ask her to lend you a blade. # mood: 0=calm, you=calm
Her room is bare and cold, and two swords hang on the wall. One of them is hers. The other has a sheath of white jade with a pattern of stars, and a faded blue cord hangs from its hilt. # mood: 0=cold, you=think
You take one step over the threshold, and that sword begins to hum. It is a low, clear note, and you feel it in your bones. # mood: 0=surprise, you=surprise
Bai Ruxue rises from her seat. You have never seen her astonished before. "Step back," she orders. You step back, and the sword is silent. "Come in again." It hums, louder than before. "For three thousand years it has not made a sound," she says slowly, and her eyes do not leave your face. # mood: 0=shock, you=doubt
Then she steps between you and the wall. "Not that one," says Bai Ruxue. "It is not mine to lend. Its owner has not come back for it." # mood: 0=cold, you=calm
+ ["Then I will wait until its owner comes back."]
    She looks at you sharply, because she thinks that you are mocking her, and she sees that you are not. "She will not come. She is dead," says Bai Ruxue. Her voice is quieter than usual. "Every morning I tell the sword so, and it goes on waiting." # mood: 0=sad, you=calm
    Then she takes her own sword from the wall and holds it out to you with both hands. A cultivator of the sword would sooner lend you an arm. "Three days," she says. "Bring it back dry." # mood: 0=calm, you=moved
    ~ trait("loyal", 5)
    ~ like("bai_ruxue", 10)
+ ["Whose sword is it, Senior Sister?"]
    "Luo Xuanyin's," she says. The Saint before whose statue the whole sect kneels! Your mouth goes dry, because you know that name better than anybody alive. # mood: 0=calm, you=shock
    "The Patriarch gave it to me when I was twenty," says Bai Ruxue. "Everybody envied me." There is bitterness in her voice, and you do not understand it yet. "It cannot be drawn. A hundred elders have tried, and I have tried. It is waiting for somebody. I only keep it dry." # mood: 0=bitter, you=sad
    ~ trait("honest", 5)
    ~ like("bai_ruxue", 7)
+ [Say nothing, and tie the loose end of the blue cord]
    The old cord has come undone, and your fingers close it before you have thought about it. Twice around, once through, and a small star at the end. The humming becomes softer and softer, and then the sword sleeps. # mood: 0=surprise, you=think
    "That knot is carved on the statue of the Saint," says Bai Ruxue very slowly. "Nobody alive knows how to tie it." She looks at your hands, and you hide them in your sleeves with a pounding heart. She does not ask. The next morning a good sword is lying before your door, wrapped in oiled cloth. # mood: 0=doubt, you=fear
    ~ trait("calm", 6)
    ~ like("bai_ruxue", 10)
+ ["The dead do not need swords, Senior Sister."]
    The humming breaks off. Frost shoots across the floor to the tips of your shoes, and your breath turns white. "Get out," says Bai Ruxue. She does not raise her voice, and you obey her at once, because you can feel her killing intent on your skin. # mood: 0=threat, you=shock
    Behind the closed door you hear the sword again. This time it sounds like somebody weeping. # mood: 0=cold, you=sad
    ~ trait("ruthless", 6)
    ~ like("bai_ruxue", -9)
- From this day on Bai Ruxue watches you. In the hall, on the stairs and on the training ground you feel her eyes on your back, and there is a question in them that she does not ask. # mood: 0=doubt, you=think
-> END

=== bai_ruxue_3 ===
# id: bai_ruxue_3
# title: The Patriarch's Door
# trigger: person
# who: bai_ruxue
# scene: 3
# visit: true
# gap: 60
# layer: 5
# like: -20
# cg: p_bai_ruxue
# kind: people
In the middle of the night you wake up because it is cold in your room. You open the window. Somebody is sitting on the roof opposite, and the tiles around her are white with frost. # mood: 0=calm, you=cold
You climb up to her. "I am not watching you," says Bai Ruxue, and she moves her scabbard aside so that there is room. From here you can see your own door, and far away, on the other side of the dark valley, a single golden light. It is the garden of the Patriarch. # mood: 0=calm, you=surprise
"I am watching what comes from there to here," she says. "This is the eighth night." # mood: 0=cold, you=think
"And what comes?" you ask. "Twice a servant, with a gift," she says. "Once nobody. The gravel on the path moved, and there was nobody on it." A chill runs over your skin. When a cultivator reaches Nascent Soul, his soul can leave his body and walk through the night. On this mountain there is only one such man. # mood: 0=calm, you=fear
+ [Watch with her until morning]
    You sit on the cold tiles, and neither of you speaks. In the fourth hour of the night the gravel moves, and her hand closes around your wrist like iron. Steps without feet come up the path. They stop before your door and stay there for a hundred breaths, and then they go away again. # mood: 0=fear, you=cold
    "Now you have seen it too," says Bai Ruxue. She lets go of your wrist, and there is relief in her voice. "I thought that I was losing my mind." You understand how long she has been alone with this. # mood: 0=relief, you=sad
    ~ trait("calm", 5)
    ~ like("bai_ruxue", 10)
    ~ setflag("bai_watch")
+ ["Why are you doing this for me, Senior Sister?"]
    "Not for you," she says. "For Wen Zhao. He slept in that room before you, and we trained together. The gravel moved then too. I saw it, and I told nobody." Guilt lies on her face, and she does not hide it. # mood: 0=shame, you=surprise
    She thinks for a moment, because she never leaves a thing half true. "It began for him," says Bai Ruxue. "You have not deserved it either." # mood: 0=think, you=calm
    ~ trait("honest", 5)
    ~ like("bai_ruxue", 7)
+ [Jump down, and stand in the middle of the path]
    "{name}!" she hisses, but you have already jumped. You stand barefoot on the path, and your heart hammers. The gravel moves towards you, step by step, and stops an arm's length from your face. # mood: 0=shock, you=angry
    You smell bitter medicine and old silk. "This is my door," you say into the empty air. For ten breaths nothing happens. Then the pebbles crunch again, and the steps go away faster than they came. # mood: 0=fear, you=resolve
    "You are mad," says Bai Ruxue when you are back on the roof. But for the first time she looks at you as one sword looks at another. # mood: 0=surprise, you=calm
    ~ trait("hot", 8)
    ~ like("bai_ruxue", 9)
    ~ like("qin_wuya", -4)
    ~ setflag("bai_watch")
- In the morning a basket of fresh pears is standing before your door, and it bears the red sun of the Patriarch. Nobody has seen who brought it. # mood: 0=cold, you=surprise
-> END

=== bai_ruxue_4 ===
# id: bai_ruxue_4
# title: The Frozen Meridians
# trigger: person
# who: bai_ruxue
# scene: 4
# gap: 60
# layer: 7
# like: 0
# cg: p_bai_ruxue
# kind: people
Bai Ruxue has asked you to come to the training ground after dark. She is kneeling on the frozen grass with a straight back. Her sword lies between you, and the hilt points at you. "When I have finished, you may strike me," she says. "I will not defend myself." # mood: 0=resolve, you=shock
"Eight years ago Wen Zhao went into the Patriarch's garden, and he did not come back. After him, the Patriarch chose me." She speaks slowly, because she has never told this to anybody. # mood: 0=calm, you=think
"I got your room. I got pears at every new moon, and the sword of the Saint. He felt my pulse, and he smiled. Then I understood what I was. A vessel. He would pour his soul into me and throw mine away." # mood: 0=bitter, you=shock
"So I froze my own meridians. I drank water from the thousand-year ice, one cup every night, for forty nights." The pain must have been terrible, but she does not complain. # mood: 0=resolve, you=pain
"Everybody admires my ice. It is not an art. It is a wound, and it will never heal. Nascent Soul is closed to me for ever. When he felt my pulse again, he let go of my hand. I was useless to him, and I was free." # mood: 0=sad, you=sad
Then she lowers her head, and her voice trembles with shame. # mood: 0=shame
"He needed somebody else. I knew it. {start == "xuanji": They brought you up this mountain as his new hope, and I stood at the gate.|You came up this mountain on your own feet, and I stood at the gate.} One word would have been enough to warn you. I said nothing. I was glad that it was not me." # mood: 0=shame, you=surprise
+ [Pick up the sword, and give it back to her]
    She does not take it. You have to lay it in her hands and close her cold fingers around it. "That is wrong," says Bai Ruxue, and her voice breaks. "You must be angry with me." # mood: 0=shock, you=warm
    "I am angry, but not with you," you say. "Stand up, Senior Sister. He did this to both of us." She stays on her knees a little longer. Two tears run down her face, and they turn to ice before they reach her chin. # mood: 0=moved, you=resolve
    ~ trait("righteous", 8)
    ~ like("bai_ruxue", 15)
    ~ setflag("bai_told")
+ ["You were afraid. So am I."]
    "I am never afraid," she says at once. Then she closes her eyes, because Bai Ruxue does not lie. # mood: 0=cold, you=think
    "I have been afraid every day for eight years," she says. "I am afraid now." She breathes out, and her breath hangs between you like a white cloud. "I did not know that one can say it aloud, and go on living." # mood: 0=relief, you=warm
    ~ trait("honest", 7)
    ~ like("bai_ruxue", 13)
    ~ setflag("bai_told")
+ [Strike her]
    She does not turn her face away. The blow hurts your own hand, and her lip begins to bleed, and the blood freezes before it can fall. # mood: 0=hurt, you=shock
    "Again," says Bai Ruxue. But your anger is already gone, and there is only sadness under it. You sit down beside her on the frozen ground, and for a long time neither of you speaks. # mood: 0=sad, you=sad
    ~ trait("hot", 8)
    ~ like("bai_ruxue", 7)
    ~ setflag("bai_told")
+ ["Then you owe me a life. One day I will ask for it."]
    "Yes," she says at once, and you see how relieved she is. For eight years she has carried this debt, and nobody has ever told her the price. She draws the blade across her palm, and one drop of blood falls onto the ice. "My sword and my life, once, whenever you call. I will wait." # mood: 0=relief, you=cold
    ~ trait("ruthless", 6)
    ~ like("bai_ruxue", 6)
    ~ setflag("bai_told")
    ~ setflag("bai_debt")
- Suddenly both of you lift your heads. High up in the dark house, behind her closed window, the sword of the Saint is humming, so loudly that you can hear it down here. "It has never done that for me," says Bai Ruxue, and she looks at you. "Who are you?" # mood: 0=shock, you=surprise
-> END

=== bai_ruxue_5 ===
# id: bai_ruxue_5
# title: Whose Side
# trigger: person
# who: bai_ruxue
# scene: 5
# visit: true
# gap: 60
# layer: 9
# like: 10
# cg: p_bai_ruxue
# kind: people
An hour before dawn Bai Ruxue comes in without knocking. She wears a white robe, and there is a red sun on the breast. You know that robe. It belongs to the Patriarch's own guard, and your hand flies to your sword. # mood: 0=cold, you=shock
"He offered it to me. I accepted," she says. "One hour ago." There is no expression in her face, but her hands are clenched. "I will stand at his door. I will know the day on which he sends for you, and I will know which wards are open." # mood: 0=cold, you=angry
"And what is the price?" you ask. "I must be his dog, before everybody, and before you too," says Bai Ruxue. "If he doubts me for one breath, I die." # mood: 0=resolve, you=fear
She looks at the floor, and now you see what she is afraid of. "I have never told a lie. On the way here I practised. I told a tree that I hate you. It was very hard." # mood: 0=shame, you=fear
+ ["Then I will hate you too, Senior Sister, and loudly. It will help."]
    At noon you meet in the great courtyard, before two hundred disciples. "You sold yourself to him for a robe!" you shout. "You are a jar with a crack in it," she answers icily, "and he will throw you away." # mood: 0=cold, you=angry
    Frost nails your shoes to the stones. "Did you see her eyes?" people whisper. "She will kill {male:him|her}!" Even the elders come out to watch. # mood: 0=cold, you=cold
    When she walks past you, her sleeve touches yours, and something small falls into your hand. It is a little wooden rabbit from the hilt of a child's sword, worn smooth over many years. She has nothing else from the time before this mountain. # mood: 0=calm, you=surprise
    ~ trait("cunning", 7)
    ~ like("bai_ruxue", 13)
    ~ setflag("bai_spy")
+ ["Do not do it. If he finds out, he will kill you too."]
    "He has killed seven," says Bai Ruxue. "I do not want to count any further. That is all." But she does not go. She stands in the doorway, and the ice on the frame begins to melt. # mood: 0=sad, you=warm
    "When I was chosen, everybody told me what an honour it was," she says at last. "Nobody told me not to go. You are the first." She bows to you, much deeper than a senior sister ever has to bow. Then she goes all the same. # mood: 0=moved, you=sad
    ~ trait("righteous", 5)
    ~ trait("loyal", 4)
    ~ like("bai_ruxue", 14)
    ~ setflag("bai_spy")
+ ["How do I know that you do not really belong to him?"]
    She draws, faster than you can take a breath. But the blade is not meant for you. A faded blue cord falls onto your table, cut from the hilt of the Saint's sword. "Keep it," says Bai Ruxue. "If I betray you, burn it. Then the sword will never forgive me, and neither will I." # mood: 0=resolve, you=shock
    She walks across the dark courtyard in her white robe, to the side of the enemy, and she does not turn around once. # mood: 0=calm, you=sad
    ~ trait("honest", 4)
    ~ like("bai_ruxue", 8)
    ~ setflag("bai_spy")
- ~ setflag("ally_bai_ruxue")
From that day on two guards in white stand before the Patriarch's door. He trusts them both, and one of them is waiting for the day on which you call her. # mood: 0=calm, you=think
-> END

// ================================================================ Xiao Chengfeng 萧乘风
=== xiao_chengfeng_1 ===
# id: xiao_chengfeng_1
# title: You Are in My Place
# trigger: person
# who: xiao_chengfeng
# scene: 1
# cg: p_xiao_chengfeng
# kind: people
Three hundred disciples are already sitting in the lecture hall when you come in, and only one cushion is free. It lies in the middle of the first row. You sit down on it, and the whole hall falls silent. # mood: 0=calm, you=surprise
"Does {male:he|she} not know whose seat that is?" somebody whispers. "That is Senior Brother Xiao's place!" "Be quiet, he is coming!" # mood: 0=calm, you=doubt
A young man in a robe with golden borders stops in front of you. He is not yet thirty, he has already reached Foundation Establishment, and for ten years he has been the first of all the core disciples. His back is as straight as a spear, but his face is pale with anger. # mood: 0=angry, you=calm
"I am Xiao Chengfeng," he says, so that everybody can hear it. "The hopes of the elders were mine, and now they are yours. The favour of the Patriarch was mine, and now it is yours. This seat is also mine." # mood: 0=angry, you=surprise
He bows to you, lower than he has to, and every word is full of bitterness. "Does Junior {male:Brother|Sister} {surname} wish to have it as well?" # mood: 0=bitter, you=think
+ ["I thank Senior Brother for keeping it warm."]
    The hall draws a cold breath. In the last row somebody bursts out laughing and falls silent at once. Xiao Chengfeng stares at you, and behind the anger in his eyes something wakes up. "For ten years nobody has dared to speak to me like that," he says slowly. "Good. I, Xiao Chengfeng, will remember it." # mood: 0=shock, you=angry
    He stands beside you through the whole lecture and does not move. The next morning a letter with his seal lies on the cushion. It is a formal challenge, and it is written with great respect. # mood: 0=resolve, you=calm
    ~ trait("proud", 6)
    ~ like("xiao_chengfeng", 8)
+ [Stand up, give him the seat, and sit on the floor]
    He sits down, and he has won. But the whole hall is looking at you and not at him, and his cheeks turn red with shame. He does not hear a word of the lecture. # mood: 0=shame, you=calm
    When it is over, he says between his teeth, "I, Xiao Chengfeng, do not live on pity. Do that again, and I will challenge you on the spot." # mood: 0=angry, you=surprise
    ~ trait("humble", 6)
    ~ like("xiao_chengfeng", 2)
+ [Move to one side, and offer him half of it]
    He hesitates, and then he sits down stiffly beside you. For two hours the elder explains the Eight Errors of the Outer Ring. At the fifth error Xiao Chengfeng says under his breath, "There are nine." "Ten," you answer, just as quietly. # mood: 0=think, you=calm
    He turns his head, and for the first time he looks at you without hatred. You can see how he counts. Then he takes up his brush and writes down the tenth. # mood: 0=surprise, you=smile
    ~ trait("calm", 4)
    ~ like("xiao_chengfeng", 7)
+ ["It is only a cushion. Are you a child, Senior Brother?"]
    "Only a cushion?" he repeats, and nobody in the hall is laughing any more. "My father sold his land so that I could come to this mountain. Since I was nineteen I have sat in this place, and I have earned it anew on every single day. If I lose it, everybody will know what I am worth." # mood: 0=bitter, you=surprise
    He turns on his heel. His back is still straight, but you have seen that his hands are trembling. # mood: 0=shame, you=think
    ~ trait("honest", 5)
    ~ like("xiao_chengfeng", 0)
- Until deep in the night you hear the sound of a sword from the training ground. He is practising alone, and you know whose face he sees in front of his blade. # mood: 0=bitter, you=sad
-> END

=== xiao_chengfeng_2 ===
# id: xiao_chengfeng_2
# title: The Lecture Duel
# trigger: person
# who: xiao_chengfeng
# scene: 2
# gap: 45
# layer: 3
# cg: p_xiao_chengfeng
# kind: people
On the first day of the month the elders hold a public lecture, and today the hall is full to the last row. "The Turning Wheel formation will be shown by our two best disciples," announces the elder. "Xiao Chengfeng and {name}!" # mood: 0=calm, you=calm
A roar goes through the crowd. "At last!" "Senior Brother Xiao will crush {male:him|her}!" "I bet ten spirit stones on the newcomer!" # mood: 0=angry, you=surprise
You step into one circle of white chalk, and Xiao Chengfeng steps into the other. Everybody knows the custom. There are nine agreed passes and then a draw, so that nobody loses face. # mood: 0=calm, you=think
He cups his fists, and his eyes are burning. "I, Xiao Chengfeng, ask you not to follow the custom," he says in a low voice. "They took everything from me and gave it to you. I want to know whether they were right. Fight me with all your strength!" # mood: 0=resolve, you=surprise
If you lose, three hundred people will say that you stole his place. If you win, you will break his heart in front of them all. # mood: 0=cold, you=think
+ ["Then find out, Senior Brother."]
    "Many thanks," he says, and he means it. He stamps his foot, and the chalk bursts into flame. # fight: scene_lecture # mood: 0=moved, you=resolve
    {won:
        He is on one knee in the smoke, and his sword lies ten steps away. He lifts his eyes to the gallery where the elders sit. Not one of them is looking at him. All of them are looking at you. # mood: 0=shock, you=calm
        "So they were right," says Xiao Chengfeng hoarsely, and the pain in his face is hard to bear. Then he stands up, cups his fists and bows to you correctly, because he would rather die than lose without honour. "In one year I will challenge you again." # mood: 0=pain, you=sad
        ~ trait("proud", 4)
        ~ like("xiao_chengfeng", 5)
    - else:
        The hall roars his name. He bends down, pulls you to your feet and holds up your arm. "I had to use the seventh form!" he calls, and the noise dies at once, because nobody has ever forced the seventh form out of him. "I, Xiao Chengfeng, declare that {name} is worthy of that seat!" # mood: 0=joy, you=surprise
        There is new fire in his eyes. "At last I have somebody to train for," he says to you alone. # mood: 0=resolve, you=smile
        ~ trait("humble", 3)
        ~ like("xiao_chengfeng", 8)
    }
+ ["No. Let us follow the custom, and let us do it perfectly."]
    He is disappointed, but he keeps to it. Nine times a blade stops a hair's breadth from a throat, and at the sixth pass you pretend that your leg is hurt. The hall screams, and the old elder has tears in his eyes. Not one of them sees that it is only a play. # mood: 0=sad, you=think
    Afterwards Xiao Chengfeng leans against the wall behind the hall and laughs until he has to hold his side. You have never heard him laugh before. "Three hundred people believed that limp!" he says. Then he becomes serious. "Nine times my throat was open, and you did not use it. I will not forget that." # mood: 0=laugh, you=smile
    ~ trait("cunning", 7)
    ~ like("xiao_chengfeng", 9)
+ ["Teach me the Wheel instead. Let them watch that."]
    He stares at you, for nobody has ever asked him for this. Then he slowly picks up the chalk, turns his back on the elders, and explains the Wheel to you line by line. His voice is stiff at first, and then it becomes quick and warm. # mood: 0=surprise, you=calm
    When the elder tries to interrupt him, two hundred disciples cry, "Let Senior Brother Xiao finish!" # mood: 0=joy, you=smile
    At the end even the elders rise from their seats. For the first time in months it is his name that they whisper, and he looks down at the chalk on his fingers and cannot hide his joy. # mood: 0=moved, you=warm
    ~ trait("humble", 5)
    ~ insight(0.06)
    ~ like("xiao_chengfeng", 10)
- Behind the silk curtain of the gallery an old man has watched everything. Not once has he looked at Xiao Chengfeng. His kind eyes have rested on you the whole time. # mood: 0=calm, you=fear
-> END

=== xiao_chengfeng_3 ===
# id: xiao_chengfeng_3
# title: Drunk on the Roof
# trigger: person
# who: xiao_chengfeng
# scene: 3
# visit: true
# gap: 60
# layer: 5
# cg: p_xiao_chengfeng
# kind: people
It is long past midnight when something heavy crashes onto your roof. You run outside with your sword in your hand. # mood: 0=calm, you=surprise
Xiao Chengfeng is lying on the tiles with an empty wine jar on his chest, and he is reciting an old war poem to the moon. The first of the core disciples, whom nobody has ever seen with one hair out of place, is completely drunk. # mood: 0=tired, you=shock
"That is my window," he says, and he points down at it. "I, Xiao Chengfeng, lived in this room for seven years. Did they tell you that? At every new moon the Patriarch came to me himself. He brought me pears, and he held my wrist, and he said, 'What a splendid pulse, my child!'" # mood: 0=sad, you=surprise
He copies the soft old voice so well that the hair on your neck stands up. # mood: 0=sneer, you=fear
"Then you came. At the next new moon he held my wrist once more, and he let it go, and he said nothing. After that there were no more pears. I trained until my hands bled, because I thought that I had done something wrong." # mood: 0=bitter, you=think
Shame makes his voice crack, and he turns his wet eyes to you. "Tell me the truth. What do you have that I do not have?" # mood: 0=shame, you=sad
+ ["I do not know. But I think that you were lucky, Senior Brother."]
    He laughs bitterly. Then the laughter dies in his throat, and he sits up. "Lucky," he repeats. You can watch how he thinks, and with every thought he becomes more sober. # mood: 0=think, you=calm
    "Wen Zhao was given pears," he says slowly. "Bai Ruxue was given pears, until she fell ill. And before them..." He does not finish. His face has turned as white as the moon, and he climbs down from your roof without another word. # mood: 0=terror, you=fear
    ~ trait("honest", 7)
    ~ like("xiao_chengfeng", 10)
    ~ setflag("xiao_pears")
+ [Take the jar away, and cover him with your blanket]
    "I, Xiao Chengfeng, do not need your pity," he says with great dignity, and then he falls asleep in the middle of a verse. You sit on the edge of the roof until dawn, so that he cannot roll off it. # mood: 0=proud, you=smile
    When you come back with a bowl of water, he is gone. He has mended the broken tiles, and the blanket lies folded on your doorstep. On it lies a slip of paper. "I owe you one night's watch. Xiao Chengfeng." # mood: 0=calm, you=surprise
    ~ trait("righteous", 5)
    ~ like("xiao_chengfeng", 9)
+ ["A better root, a better master, and half of your pride."]
    He takes it like a blow in the face, and for ten breaths there is silence. "My pride is all that they have left me," says Xiao Chengfeng. He jumps from the roof, lands on both feet as if he had never touched wine, and walks away into the dark without looking back. # mood: 0=proud, you=cold
    ~ trait("proud", 7)
    ~ like("xiao_chengfeng", -2)
- In the morning you examine the window that he pointed at. Under the sill somebody has carved small lines into the wood, one for every new moon. There are three rows, in three different hands, and each of them suddenly breaks off. Below them is room for a fourth. # mood: you=shock
-> END

=== xiao_chengfeng_4 ===
# id: xiao_chengfeng_4
# title: The Line That Was Crossed Out
# trigger: person
# who: xiao_chengfeng
# scene: 4
# gap: 60
# layer: 7
# cg: p_xiao_chengfeng
# kind: people
Xiao Chengfeng is standing before you with a bundle of old papers under his arm. There is dust on his golden borders, and he has not slept. "Last night I broke into the Patriarch's archive," he says. "I, Xiao Chengfeng, have become a thief, because I had to know why I was thrown away." # mood: 0=tired, you=surprise
He spreads the papers on your floor. At the top are his marks from seventeen years, and all of them are splendid. Under them lies a second bundle, written in a soft, old-fashioned hand. # mood: 0=bitter, you=think
It does not say what he has learned. It says how wide his meridians are, how deeply he breathes, and how many years his bones will last. A rich man would write like that about a horse that he wants to buy. # mood: 0=cold, you=doubt
On the last page stands one sentence. "The eighth vessel is ready. I will move on the first day of spring." It has been crossed out, and below it the same hand has written: "A better one has come to the mountain. Release him." The date is the day on which you entered the sect. # mood: 0=sad, you=shock
"I hated you, because you took my place," says Xiao Chengfeng, and his lips are white. "My place was a grave. If you had not come, I would not have lived to see that summer." Horror and shame fight in his face. Under his file lies another one, twice as thick, and it bears your name. # mood: 0=terror, you=fear
+ [Open it, together with him]
    Your bones and your meridians have been drawn on ninety pages, as exactly as a formation. On the last page there is no sentence at all. There are only dates on which you will be measured again, one below the other, in the same patient hand, for the next fifty years. # mood: 0=shock, you=cold
    Xiao Chengfeng reads it to the end. Then he tears out one page, grinds some ink, and writes a new one in the old man's hand, without a single mistake. "The left shoulder is closing. Doubtful." # mood: 0=resolve, you=surprise
    He lays down the brush. "Let him doubt," he says hoarsely. "I owe you a life, and I cannot bear it. This is my first payment." # mood: 0=shame, you=moved
    ~ trait("loyal", 5)
    ~ like("xiao_chengfeng", 14)
    ~ setflag("xiao_file")
+ ["Burn them. Burn both of them."]
    "He will only measure us again," he says, but he is already holding the lamp. You watch both files turn to ash. The last page to burn shows a child of twelve who has just passed the entrance test. # mood: 0=doubt, you=resolve
    "I was so proud on that day," says Xiao Chengfeng, and there are tears of anger in his eyes. "My father wept for joy. We thanked the Patriarch on our knees." # mood: 0=angry, you=sad
    ~ trait("hot", 6)
    ~ like("xiao_chengfeng", 9)
    ~ setflag("xiao_file")
+ ["Put them back exactly as they were. He must not know that we know."]
    His hand is already on his sword, and it costs him all his strength to take it away again. "You are right," he says at last. "I thought only of my honour." # mood: 0=relief, you=calm
    Before sunrise both files are lying in their old place, and the string is tied with the same knot. "The mantis stalks the cicada," says Xiao Chengfeng, and his smile is cold, "and he does not know that the oriole is behind him." # mood: 0=cold, you=think
    ~ trait("cunning", 7)
    ~ like("xiao_chengfeng", 8)
    ~ setflag("xiao_file")
+ ["So even for that you were not good enough."]
    The last blood leaves his face. In his whole life nobody has said anything so cruel to him. "No," says Xiao Chengfeng very quietly. "I was not good enough. You are. I congratulate you." He gathers up all the papers with trembling hands, yours as well, and he bows to you correctly before he goes. # mood: 0=hurt, you=cold
    ~ trait("ruthless", 7)
    ~ like("xiao_chengfeng", -20)
- That night you lie awake and feel your own pulse under your fingers. Somebody on this mountain has counted every beat of it, and he is still counting. # mood: 0=calm, you=fear
-> END

=== xiao_chengfeng_5 ===
# id: xiao_chengfeng_5
# title: A Truce With No Witnesses
# trigger: person
# who: xiao_chengfeng
# scene: 5
# gap: 90
# layer: 9
# like: -15
# cg: p_xiao_chengfeng
# kind: people
The letter was formal, and it said: "Come alone." You expected a duel. Now you are standing behind the great waterfall, where the roar of the water swallows every word. Xiao Chengfeng is wet to the bone, his hair hangs into his face, and he is holding a small parcel high above his head to keep it dry. # mood: 0=resolve, you=surprise
"I, Xiao Chengfeng, owe you my life!" he shouts. "You took my place on the altar, and you did not even know it, and I cannot bear it! Twice I went to his garden with a drawn sword to end this. Twice my knees gave way before the gate!" # mood: 0=angry, you=shock
Shame burns in his face, but he does not lower his eyes. "I was the pride of this sect, and I was afraid of an old man with a bowl of fish food!" # mood: 0=shame, you=surprise
"I am not your friend!" he goes on. "I want to defeat you one day, and I want to defeat you, and not an old thief who is wearing your face! So I swear it by my Dao heart. As long as I live, he shall not have you!" # mood: 0=resolve, you=calm
His voice breaks. He holds out the parcel to you, and there is a pear in it. # mood: 0=sad, you=think
+ [Eat half of the pear, and give him the other half]
    You cut it in two under the roaring water. "I bought it at the market in Cloudmist Town," he says. "It is only a pear." His hand trembles, because he has not touched one since he read that file. # mood: 0=fear, you=surprise
    Then he bites into it, and he eats all of it. Others seal an oath with wine. The two of you have sealed yours with a pear, and it binds you just as strongly. # mood: 0=resolve, you=smile
    ~ trait("loyal", 6)
    ~ like("xiao_chengfeng", 15)
+ ["When the day comes, I will need somebody whom he does not watch."]
    "Nobody watches me!" he shouts bitterly. "I have been released! I can walk through any hall on this mountain, and they go on talking as if I were air!" Then he hears what he has just said, and he falls silent. # mood: 0=bitter, you=calm
    Slowly he straightens his back. The old pride returns to his eyes, and now it has a target. "They go on talking," he repeats. "Give me one month. I, Xiao Chengfeng, will find out when he sleeps, who brings his medicine, and what he hides behind his curtains." # mood: 0=proud, you=smile
    ~ trait("cunning", 6)
    ~ like("xiao_chengfeng", 12)
    ~ setflag("xiao_ghost")
+ ["Then fight me now, and be free of your debt."]
    "Now?" he cries, and he is truly outraged. "While fear sits in your bones, and in mine? What would such a victory be worth?" # mood: 0=rage, you=surprise
    He points at you with his dripping sleeve. "I want you at your best! Form your golden core, and keep your own soul in your own body. Then I will challenge you before the whole sect. If you dare to die before that day, I will never forgive you!" # mood: 0=proud, you=resolve
    ~ trait("proud", 6)
    ~ like("xiao_chengfeng", 13)
- ~ setflag("ally_xiao_chengfeng")
He cups his fists, and for the first time he bows to you without bitterness. Then he steps out through the falling water, and outside he is once again the proud Senior Brother Xiao, who hates you in front of everybody. # mood: 0=moved, you=warm
-> END

// ================================================================ Patriarch Qin Wuya 秦无涯
=== qin_wuya_1 ===
# id: qin_wuya_1
# title: An Old Man Feeds His Fish
# trigger: person
# who: qin_wuya
# scene: 1
# cg: p_qin_wuya
# kind: people
You have lost your way on the upper terraces, and suddenly you are standing in the most beautiful garden that you have ever seen. Cranes sleep under old pines, and the air is heavy with Qi. # mood: 0=calm, you=awe
At the edge of a pond sits an old man with a white beard and a plain robe, and he is throwing crumbs to the fish. # mood: 0=calm, you=surprise
"Ah, the new child," he says, and he smiles so warmly that you forget to be afraid. "Come, sit down with me. This old man is only the gardener." # mood: 0=warm, you=calm
Then you see the red sun on his cushion, and the guards in white who stand at every gate with lowered heads. Your heart misses a beat. Only one person may sit on that sign. This is Qin Wuya, the Patriarch of the Xuanji Sect. He is eleven hundred years old, and with one thought of his Nascent Soul he could bury this whole terrace. # mood: 0=smile, you=shock
"Do you see the big golden one?" he asks in his gentle voice. "I have had him for two hundred years. It is not the same fish, of course. When he grows old and slow, I choose a strong young one, and I give it the old name." He laughs softly. "For a fish, that is a great honour." # mood: 0=laugh, you=doubt
+ [Bow to the ground. "This disciple greets the Patriarch."]
    "Oh, now you have spoiled my little game," he says, without any anger, and he helps you up himself. His hands are thin and dry, and they are so strong that you could not free yourself if you wanted to. "Good eyes, good manners, good bones," says the old man happily. "What a joy you are going to be." # mood: 0=joy, you=fear
    ~ trait("humble", 5)
    ~ like("qin_wuya", 5)
+ ["Does the fish know about it?"]
    The crumbs stop falling. Slowly he turns to you, and for the length of one breath there is no grandfather in those eyes. They are clear and cold, and they miss nothing. # mood: 0=cold, you=fear
    "In eleven hundred years nobody has asked me that," says Patriarch Qin Wuya. Then the wrinkles become kind again. "No, my child. I take great care that it does not." # mood: 0=smile, you=surprise
    ~ trait("honest", 5)
    ~ like("qin_wuya", 6)
    ~ setflag("qin_fish")
+ [Play along, and ask the gardener about his roses]
    He is delighted, and he explains to you how one keeps an old rose alive. You cut a young stem while it is full of strength, and you bind the old branch to it. After two years nobody can see any more where the one ends and the other begins. # mood: 0=joy, you=calm
    "People always pity the young stem," says the gardener. "But look at this rose, child! It has been blooming for three hundred years." You thank him for the lesson, and cold sweat runs down your back. # mood: 0=hollow, you=terror
    ~ trait("cunning", 5)
    ~ like("qin_wuya", 6)
+ [Say that you are expected elsewhere, and leave]
    "Of course, of course! The young are always in a hurry," he says. "Run along. This old man has time." At the gate you look back. He is still smiling at you, and his hand is still moving, but the crumbs are falling onto the dry path. All the fish have fled to the other side of the pond. # mood: 0=smile, you=fear
    ~ trait("free", 5)
    ~ like("qin_wuya", 0)
- In the evening a servant brings a basket of ripe pears to your room, "from the gardener". You did not tell him your name, and you did not tell him where you live. # mood: 0=calm, you=shock
-> END

=== qin_wuya_2 ===
# id: qin_wuya_2
# title: He Takes Your Pulse
# trigger: person
# who: qin_wuya
# scene: 2
# visit: true
# gap: 45
# layer: 3
# cg: p_qin_wuya
# kind: people
At every new moon the Patriarch visits the houses of the disciples, and people far beyond this mountain praise him for it. He carries the basket of pears himself, he asks the sick about their pain, and he knows the name of everybody's mother. Old servants weep with gratitude when he passes. # mood: 0=warm, you=calm
He comes to your room last of all. "Give this old man your hand, child," he says kindly. "I only want to see whether you are healthy." Three cool fingers settle on your wrist, and he closes his eyes. # mood: 0=smile, you=calm
His Qi flows into you, and a chill runs down your back. A healer looks for what is sick, but he is not looking for that. He goes from your wrist to your elbow and on to your shoulder, slowly and carefully, like a man who walks through a house that he wants to buy. # mood: 0=closed, you=fear
Now he turns towards the middle of your chest, where the gem lies. If he finds it, you may not live to see the morning. # mood: 0=closed, you=terror
+ {attr("qi_control") >= 20} [Disturb your own Qi, so that he finds a flaw (Qi Control 20)]
    You let one meridian tremble, and you let another one drag, as if it had been torn and had healed badly. The fingers stop at your shoulder. # mood: 0=surprise, you=resolve
    "Oh, what a pity," says the Patriarch, and there is real disappointment in his voice. "There is a narrow place here. You train too hard, child. You must take better care of yourself." He lets go of your wrist and lays two pears on your table, and you hide your shaking hands in your sleeves. # mood: 0=sad, you=relief
    ~ trait("cunning", 5)
    ~ like("qin_wuya", 2)
    ~ setflag("qin_fooled")
+ {attr("qi_control") < 20} [§lock:Qi Control 20§Disturb your own Qi, so that he finds a flaw]
+ [Hold still, and trust the gem]
    You do nothing. He reaches the middle of your chest, and there the gem opens like an eye. It seizes his Qi, and it drinks. # mood: 0=shock, you=shock
    The Patriarch tears his hand away. The tips of his three fingers are as grey as ash, and for a moment you see how old he is, and that he is afraid. Then the fear in his eyes slowly turns into joy, and that frightens you far more. # mood: 0=fear, you=surprise
    "So she did not lie to me," he whispers. "Who, Patriarch?" you ask. "Nobody, child," he says tenderly. "This old man is talking to himself." # mood: 0=joy, you=doubt
    ~ trait("calm", 5)
    ~ like("qin_wuya", 12)
    ~ setflag("qin_mark")
+ [Pull your hand away]
    "It tickles, Patriarch!" you say, and your heart hammers in your chest. # mood: 0=surprise, you=fear
    "My last disciple said the very same thing!" He laughs until he has to cough, and he wipes his eyes. But when you look down, there are three small white marks on your wrist. They do not hurt. Later you wash them with soap, with sand and with Qi, and they do not come off. # mood: 0=laugh, you=shock
    ~ trait("hot", 5)
    ~ like("qin_wuya", -2)
    ~ setflag("qin_mark")
- "Grow strong, child," he says from the doorway, and he smiles at you. "This old man is looking forward to it so much." You listen to his slow steps until they are gone, and only then do you dare to breathe. # mood: 0=smile, you=fear
-> END

=== qin_wuya_3 ===
# id: qin_wuya_3
# title: The Portraits in the Hall
# trigger: person
# who: qin_wuya
# scene: 3
# gap: 60
# layer: 5
# cg: p_qin_wuya
# kind: people
The Patriarch has invited you into his own hall, and there are elders who have waited ten years for that honour. He walks ahead of you with a lamp in his hand. "These are my children," he says softly, and he lifts the light. # mood: 0=warm, you=calm
Seven portraits hang on the long wall, each in a golden frame. They show seven disciples from seven hundred years, men and women, and each of them was the greatest talent of a whole generation. # mood: 0=proud, you=surprise
"All of them came to this old man for guidance, and all of them left me so early," he says with a sigh. "I painted them myself, each one on the day when our seclusion ended." The seventh is a man of about thirty with a mouth that was made for laughing. "Wen Zhao", says the plate under his picture. # mood: 0=sad, you=think
You walk from frame to frame. The noses are different, and the chins are different. Then you look at the eyes, and the hair on your neck stands up. # mood: 0=hollow, you=doubt
They are the same eyes! Seven strangers look down at you with one pair of eyes, clear and cold and patient. You turn around, and you see them for the eighth time, above the lamp, in the kind face of the Patriarch. # mood: 0=hollow, you=shock
Beside Wen Zhao hangs one more golden frame. It is empty. # mood: 0=smile, you=fear
+ ["Patriarch, all of them have your eyes."]
    It becomes so quiet that you can hear the oil burning in the lamp. "How clever you are," says the Patriarch at last. "In seven hundred years only one other child has noticed it." He looks up at the seventh portrait, and his smile is gone. "He also said it aloud." # mood: 0=cold, you=resolve
    ~ trait("honest", 6)
    ~ like("qin_wuya", -3)
    ~ setflag("qin_portraits")
+ ["For whom is the empty frame?"]
    "Ah, that would spoil the surprise!" He laughs and lifts one finger, like any grandfather who is hiding a present. "The carver worked on it the whole winter. The first one was too small, so I had him make a new one." # mood: 0=laugh, you=fear
    He raises the lamp and looks from the frame to you, and then back to the frame. "Yes," says the old man contentedly. "Now it will fit." # mood: 0=joy, you=terror
    ~ trait("calm", 4)
    ~ like("qin_wuya", 6)
    ~ setflag("qin_portraits")
+ [Praise the golden frames, and count the steps to the door]
    It is twenty-two steps to the door, and two guards stand in front of it. But the third window has a broken latch. # mood: 0=smile, you=think
    You praise the gold with a calm voice, and he is pleased. "You breathe so evenly, child, even now," he says. "This old man once had very weak lungs. I had to rest on every staircase, and it was a great sorrow to me. And then, one day, I had better ones." # mood: 0=hollow, you=cold
    ~ trait("cunning", 6)
    ~ like("qin_wuya", 5)
    ~ setflag("qin_portraits")
- You are halfway down the stairs when you understand it, and you have to hold on to the wall. A face belongs to the body, but the eyes show the soul. He painted each of them on the day when the seclusion ended, and he did not need anybody to sit for him. He only needed a mirror. # mood: 0=hollow, you=terror
-> END

=== qin_wuya_4 ===
# id: qin_wuya_4
# title: A Gift That Watches
# trigger: person
# who: qin_wuya
# scene: 4
# visit: true
# gap: 60
# layer: 7
# cg: p_qin_wuya
# kind: people
Two servants carry a bronze mirror into your room. It is as tall as you are, it stands on carved clouds, and it is worth more than the house you live in. "A present from the Patriarch," they say, and they do not dare to look at the metal. # mood: 0=smile, you=surprise
The card is written in a soft, old-fashioned hand. "This is the little sister of my own mirror. Look into it every day, child, so that this old man knows that you are well." # mood: 0=warm, you=doubt
You raise your hand, and the one in the mirror raises a hand as well. Everything is as it should be. But when you turn away, you see from the corner of your eye that your reflection turns a little later than you. # mood: 0=calm, you=surprise
In the middle of the night you wake up, and your skin is cold with fear. You are lying in your bed. But the one in the mirror is sitting upright, with open eyes, and looks at you. # mood: 0=hollow, you=terror
+ [Hang a cloth over it]
    You throw a blanket over the mirror and tie it down with three knots, and until morning nothing moves. When you wake up, the blanket is lying on the floor, folded edge to edge, and the rope lies neatly on top. There is a new line on the card. "What clever hands you have, child." # mood: 0=smile, you=fear
    ~ trait("calm", 4)
    ~ like("qin_wuya", 0)
    ~ setflag("qin_mirror")
+ [Break it]
    You lift the heavy bench and strike with all your strength. The mirror bursts into a hundred pieces, and in every piece, for the length of one breath, an old man raises his eyebrows. Before noon the servants bring a new one. "Such strong arms!" says the card. "How happy that makes me." # mood: 0=surprise, you=rage
    ~ trait("hot", 7)
    ~ like("qin_wuya", -5)
+ [Teach the mirror a lie]
    From now on you play a part in this room, by day and by night. You cough, you walk with a bent back, and your left hand trembles when you pour your tea. The mirror sees all of it. # mood: 0=think, you=pain
    At the next new moon the Patriarch does not bring you pears. He brings you medicine, and his old face is full of deep and honest worry. He is not worried about you. He is worried about something that already belongs to him. # mood: 0=sad, you=bitter
    ~ trait("cunning", 8)
    ~ like("qin_wuya", -2)
    ~ give("healing_pill", 1)
    ~ setflag("qin_fooled")
+ {persona("proud") >= 25} [Look it in the eyes, and say: "This body is mine." (Proud)]
    You say it, and for the first time its lips move at exactly the same moment as yours. You do not look away. Ten breaths pass, and then twenty, and cold sweat runs down your back. Then the thing in the mirror lowers its eyes before you. # mood: 0=fear, you=resolve
    On the other side of the valley, in the silent garden, a bowl falls from an old man's hand and breaks. # mood: 0=shock, you=cold
    ~ trait("proud", 5)
    ~ insight(0.06)
    ~ like("qin_wuya", 4)
    ~ setflag("qin_defied")
+ {persona("proud") < 25} [§lock:Proud 25§Look it in the eyes, and say: "This body is mine."]
- A present from the Patriarch cannot be sent back. The mirror stays in your room, and from this night on you know that somebody is always awake behind it. # mood: 0=smile, you=think
-> END

=== qin_wuya_5 ===
# id: qin_wuya_5
# title: "Eat Well, Child"
# trigger: person
# who: qin_wuya
# scene: 5
# gap: 90
# layer: 9
# cg: p_qin_wuya
# kind: people
Lamps float on the dark pond, and in the Patriarch's garden a table is laid for two. All the dishes that you love are on it. You have never told anybody which ones they are. # mood: 0=smile, you=surprise
"This old man is dying," says Qin Wuya kindly, and he lays the best piece of fish into your bowl. "Not tonight, do not be afraid. I still have a few decades. This body was a fine one, but it withered so quickly, much faster than the six before it." # mood: 0=warm, you=shock
He looks at you, and he nods. "You know it already. How straight you sit! Good. Then we do not have to lie to each other any more. It is so long since I could speak openly with anybody." # mood: 0=joy, you=cold
You want to stand up, and you cannot. His Nascent Soul lies on your shoulders like a mountain, and yet his voice stays soft. # mood: 0=calm, you=fear
"Until your own Nascent Soul is born, you shall have the best of everything," says the Patriarch. "Then I will send your soul away, and I will live on in your place. It does not hurt for long." # mood: 0=smile, you=terror
There are tears in his eyes, and they are real. "I have mourned for every one of them, you know. Eat well, child. You must grow strong." # mood: 0=moved, you=shock
+ [Eat everything, and look him in the eye]
    You eat. You ask for a second bowl of rice, and you do not lower your eyes once. The old man watches you, and slowly his smile becomes uncertain. "On this evening the others could not swallow a single bite," he says at last. # mood: 0=surprise, you=resolve
    "I will need my strength," you answer. "You said so yourself, Patriarch." After that it is quiet beside the pond for a long time. # mood: 0=doubt, you=calm
    ~ trait("calm", 7)
    ~ like("qin_wuya", 5)
+ ["I am sorry for you, Patriarch. But my answer is no."]
    He is silent, and a fish turns over in the dark water. "People have feared me, and flattered me, and cursed me," he says in wonder. "In nine hundred years nobody has been sorry for me." # mood: 0=awe, you=sad
    For one moment he is only a tired old man who does not want to die. Then the moment is over, and the cold comes back into his eyes. "I will keep this evening," he says gently, "when your memories are mine." # mood: 0=cold, you=cold
    ~ trait("righteous", 7)
    ~ like("qin_wuya", 7)
+ ["Seven portraits. Tell me their names."]
    "Gladly!" he says. "Wen Zhao, and how he could laugh! Before him came the daughter of the Lu family, who sang so badly. And before her..." He stops. His lips move without a sound, and something appears in his face that nobody has seen there for hundreds of years. It is fear. # mood: 0=fear, you=surprise
    "Before her," says the Patriarch slowly, "there was..." He looks at his own hands, and he does not seem to know them. "Somebody was the first. There was me. I am almost certain that there was me." # mood: 0=terror, you=think
    ~ trait("honest", 6)
    ~ like("qin_wuya", -6)
    ~ setflag("qin_forgets")
+ [Throw the table into the pond]
    You gather all your Qi, tear yourself free, and throw the table over. Bowls and lamps fly into the water, and at every gate swords leave their sheaths. # mood: 0=shock, you=rage
    The Patriarch lifts one finger, and the guards stand still. Then he begins to laugh, and he laughs until the tears run into his beard. "Such fire!" he says. "This old man had forgotten what anger feels like. Oh, child, I can hardly wait!" # mood: 0=laugh, you=shock
    ~ trait("hot", 8)
    ~ like("qin_wuya", 3)
- ~ setflag("qin_open")
~ log("Over supper, Patriarch Qin Wuya told you that he will take your body when your Nascent Soul is born.")
When you are finally allowed to go, his gentle voice follows you across the water. "Dress warmly, child! The nights are cold, and you must not fall ill." He truly means it, and you have never heard anything more terrible. # mood: 0=warm, you=fear
-> END
