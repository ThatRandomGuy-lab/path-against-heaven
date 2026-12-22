// M1b.3 part E (DESIGN/20): the Xuesha Sect's people, five scenes each. See people_qingxu.ink for the rules.
// Rewritten for DESIGN/30 Part 0 and the secrets of DESIGN/32 §7. The body on the altar is the Sovereign's own: the hero knows it, nobody else does.
// Everybody here is an adult and the player may be fifteen: nothing in these scenes is romantic.

// ================================================================ Granny Mei 梅婆婆
=== granny_mei_1 ===
# id: granny_mei_1
# title: Soup
# trigger: person
# who: granny_mei
# scene: 1
# open: true
# cg: p_granny_mei
# kind: people
It is a cold evening, and red lanterns burn over the west yard of the Xuesha Sect. Nobody in this sect gives anything away. So when an old woman in a wheeled chair holds out a bowl of hot soup to you, you stop and look around for the trap. # mood: you=doubt, 0=warm
"Quiet, that's Granny Mei!" whispers a disciple behind you. "She's four hundred years old, and she's at Core Formation. She lost her legs here, and nobody dares to ask how." # mood: you=surprise
All around her, coats hang on long lines and wait to be mended. Most of them have a hole in the same place, in front and a little to the left. You understand that their owners will not come back for them. # mood: you=think, 0=calm
"It's bone broth with ginger, little one," says Granny Mei, and her small black eyes are warm. "You're thin, and you're shivering. Come and eat before it gets cold." # mood: 0=warm, you=surprise
+ [Drink it]
    The soup is good, and its warmth goes down into your cold feet. You cannot remember when somebody last cooked for you. Granny Mei watches you with a smile, but slowly the smile becomes sad. "You didn't even smell it first," she says. "Oh, little one. Who let you come through that gate?" # mood: you=moved, 0=sad
    ~ trait("honest", 4)
    ~ like("granny_mei", 8)
+ ["You drink first."]
    She is not offended. She takes a large mouthful herself and gives the bowl back to you. "Good," says Granny Mei, and she nods with satisfaction. "Do that every time, with everybody in this sect. One day you must do it with me too. Promise your Granny." # mood: you=resolve, 0=smile
    ~ trait("cunning", 5)
    ~ like("granny_mei", 7)
+ [Take down the nearest coat and hold it for her while she sews]
    You hold the torn cloth tight, and her needle flies through it so fast that it hums. Within ten breaths the hole is gone. Then she puts the bowl to your lips herself, and she does not take it away until it is empty. # mood: you=moved, 0=warm
    "That isn't payment for the coat," she says sternly, but her voice trembles a little. "I just can't bear to see anybody cold. Come back tomorrow, and I'll find you a scarf." # mood: you=surprise, 0=moved
    ~ trait("humble", 5)
    ~ like("granny_mei", 10)
+ ["What do you want for it?"]
    The warmth goes out of her eyes. "So they've taught you that already," sighs Granny Mei. "It always goes so fast." She sets the bowl down on the ground and turns her chair around, so that you can take the soup without losing face. When you bring back the empty bowl, neither of you says a word. # mood: you=shame, 0=sad
    ~ trait("proud", 4)
    ~ like("granny_mei", 2)
- As you leave, you notice one coat on the line that is not torn at all. It was made for a slender young woman, and a tiny plum blossom is sewn into the collar. The dust lies thick on its shoulders. Granny Mei sees where you are looking, and she quickly turns her face away. # mood: you=think, 0=sad
-> END

=== granny_mei_2 ===
# id: granny_mei_2
# title: The Thing She Sews
# trigger: person
# who: granny_mei
# scene: 2
# gap: 45
# layer: 3
# cg: p_granny_mei
# kind: people
It is long after midnight, and there is still light in Granny Mei's workshop. You find her bent over a wide wooden frame, and what lies on it is no coat. It is a robe of white silk that shines like moonlight, and it is worth more than everything else in the west yard together. # mood: you=surprise, 0=think
Then you see the hem, and your heart misses a beat. Nine mountains run along it in silver thread, each one higher than the last. You know this robe, for you wore it for nine hundred years. # mood: you=shock, 0=calm
Every winter the whole world burns a straw figure of the Mad Sovereign. Why does the Xuesha Sect sew the Sovereign's robe in secret? # mood: you=doubt
Granny Mei looks up, and the blood leaves her face. "You shouldn't have seen that, little one," she whispers. "The Sect Master has forbidden me to show it to anybody. I've been working on it for three hundred and sixty years." # mood: you=shock, 0=fear
+ ["Who is it for?"]
    She looks at the door before she answers. "For somebody who stopped breathing a very long time ago," says Granny Mei. "The Sect Master believes that the dead can stand up again, and on that day this robe has to be ready." # mood: you=think, 0=sad
    The needle trembles between her fingers. "Don't ask me any more tonight. And if he ever sends you something to eat, bring it to me first." # mood: you=doubt, 0=fear
    ~ trait("honest", 5)
    ~ like("granny_mei", 6)
    ~ setflag("mei_bag")
+ [Thread her next needle, and say nothing at all]
    Your hands are not steady, but the thread goes through. She takes the needle and finishes one long seam, and every stitch is perfect. Then she looks you straight in the eyes and pulls the whole seam out again, three hours of work, stitch by stitch. # mood: you=surprise, 0=calm
    "I'm old, and I make mistakes," says Granny Mei slowly. "That's what you saw tonight, isn't it, little one?" You nod, and relief floods her tired face. # mood: you=relief, 0=relief
    ~ trait("calm", 6)
    ~ like("granny_mei", 10)
    ~ setflag("mei_bag")
+ [Tear it from the frame, and throw it into the brazier]
    Anger rises to your head, and you do not stop to think. Green flames leap up with a hiss, and the left sleeve is gone before the old woman pulls the robe out of the fire with her bare hands. You wait for her to scream at you. # mood: you=rage, 0=shock
    But tears run down her wrinkled cheeks, and you see with surprise that they are tears of joy. "That sleeve took me eleven years," she whispers. "Now I have to begin it again from the first stitch. Oh, little one. What a terrible misfortune." # mood: you=surprise, 0=moved
    ~ trait("hot", 7)
    ~ like("granny_mei", 9)
    ~ setflag("mei_bag")
- At the door you look back once more. Granny Mei is already bent over the frame again, and her lips are moving without a sound. With every stitch she says the same short name. # mood: you=think, 0=sad
-> END

=== granny_mei_3 ===
# id: granny_mei_3
# title: Not in the West Hall
# trigger: person
# who: granny_mei
# scene: 3
# visit: true
# gap: 60
# layer: 5
# like: -10
# cg: p_granny_mei
# kind: people
Somebody knocks at your door at dusk, and outside sits Granny Mei. Forty steps lead up to this place. She has pulled her chair up every one of them with her own hands, and her palms are bleeding. # mood: you=shock, 0=pain
"They're moving your bed to the west hall tonight," she gasps. "Everybody will congratulate you, little one, because the walls are dry and the rice is good. Don't sleep there!" # mood: 0=fear, you=surprise
There is naked fear in her eyes. "At midnight a white smoke comes up through the floor, and whoever breathes it can't move until morning. Then the Sect Master comes himself, with a bone needle on a red thread. He holds it over your heart, and he waits to see if it moves." # mood: 0=terror, you=fear
She grips your sleeve. "He's looking for one single heart among thousands, little one. I don't know what he does when he finds it. I only know who never came back." # mood: 0=sad, you=think
Under your ribs the gem gives one slow beat. If the bed is empty tonight, he will know that somebody has warned you. # mood: you=think, 0=fear
+ [Stuff the bed with straw, and lie on the roof beam above it]
    At midnight the smoke rises from the floor. The door opens without a sound, and the air grows so heavy that you can hardly breathe. Sect Master Ku Rong, who stands at Nascent Soul, bends over your bed and looks at a heap of straw in your clothes. # mood: you=fear, 0=closed
    For ten breaths he holds the needle over it, and it does not move. At the door he stops, but he does not lift his head. "The beam is made of oak, and it will hold," he says softly to the empty room. Cold sweat runs down your back until the sun rises. # mood: you=terror
    ~ trait("cunning", 5)
    ~ like("granny_mei", 7)
    ~ like("ku_rong", 5)
    ~ setflag("kurong_beam")
+ ["Then where should I sleep?"]
    "Under my big worktable, where the stove is," says Granny Mei at once. "If he asks, you had a fever, and I nursed you." # mood: you=surprise, 0=resolve
    So you sleep among scraps of silk, and nobody comes. In the morning a quilted blanket lies over you, and your name is sewn into one corner. Nobody can sew such a blanket in one night. She must have begun it weeks ago, and your throat grows tight when you understand that. # mood: you=moved, 0=warm
    ~ trait("humble", 5)
    ~ like("granny_mei", 12)
+ [Lie down in the bed, and hold your breath]
    When the smoke comes, you close your eyes and hold your breath. The door opens, and the air grows heavy. Something hangs above your chest, and a deadly cold comes from it. The gem makes itself small and still, like a hare when the hawk is in the sky. # mood: you=closed, 0=calm
    The needle trembles, swings once, and then hangs still again. A long fingernail taps twice on the place above your heart. "Not empty," whispers the Sect Master, and for the first time you hear something like hope in his voice. Then the thread slides back into his sleeve, and he goes. # mood: you=fear, 0=calm
    ~ trait("calm", 7)
    ~ like("granny_mei", 4)
    ~ like("ku_rong", 7)
    ~ setflag("kurong_seed")
- The next morning the Sect Master's clerk comes and asks for your full name. He writes it down on a list on which there are no other names. # mood: you=doubt, 0=fear
-> END

=== granny_mei_4 ===
# id: granny_mei_4
# title: Her Hands
# trigger: person
# who: granny_mei
# scene: 4
# gap: 60
# layer: 7
# like: 0
# cg: p_granny_mei
# kind: people
Tonight there is no needle in Granny Mei's hands. She is sitting alone in the dark yard with a jug of wine, and three sticks of incense are burning before her. The coat that nobody ever fetched lies in her lap. # mood: you=think, 0=sad
"I had a daughter," she says hoarsely. "Lian was my only child, and she wasn't afraid of anybody. Today is the day she died." # mood: 0=sad, you=surprise
Her voice begins to shake. "There's an altar under the great hall, and a dead body lies on it, with a mask of jade on its face. It hasn't decayed for three thousand years, because they give it blood. The old signs say that only a mother whose own child has gone to the altar may sew its robe." # mood: 0=moved, you=shock
She stares at her hands with horror. "I had the best hands in the whole marsh, little one. He didn't choose Lian because of Lian. He chose her because of these." # mood: 0=terror, you=think
You cannot breathe, for you wore that mask. The body on that altar is your own. A young woman had to die so that your dead flesh would not decay, and her mother has fed you with soup. # mood: you=shock, 0=sad
"At night I took her off the altar, and I ran, with her on my back," says Granny Mei. "He took my legs for that, and he left me my hands. So I sew for him. But every night I sew one seam wrong, little one. As long as the robe isn't finished, the dead one can't stand up." # mood: 0=bitter, you=sad
+ [Take her hands]
    They are hard with scars, and they tremble in yours. You want to tell her that you are sorry, and you cannot tell her why. "They're only hands, little one," says Granny Mei. # mood: you=sad, 0=fear
    But then she begins to weep without a sound, and she holds on to you until the incense has burned down. # mood: you=moved, 0=weep
    ~ trait("righteous", 6)
    ~ like("granny_mei", 13)
+ ["Where is she now?"]
    "Under the plum tree by the north wall," says Granny Mei, and she wipes her eyes with her sleeve. "Since then it has flowered every winter, in the deepest snow." She strokes the collar of the small coat. "When you walk past it, stop for a moment and greet her. Nobody else here knows that she was ever alive." # mood: you=sad, 0=moved
    ~ trait("honest", 4)
    ~ like("granny_mei", 10)
+ ["Then help me kill him."]
    She does not laugh at you. "Hundreds of disciples have sat where you're sitting," she says slowly. "They asked me how to hide, and they asked me how to run. In all those years nobody has ever said that to me." She picks up her needle, and her hands no longer tremble. # mood: you=rage, 0=surprise
    "He's at Nascent Soul, and you'd be dead before your sword was out. So eat well, grow strong, and don't say a word to anybody. I've waited for three hundred and sixty years, little one. I can wait for you." # mood: 0=resolve, you=bitter
    ~ trait("hot", 7)
    ~ like("granny_mei", 9)
    ~ setflag("mei_kill")
+ ["You have sewn for him for three hundred and sixty years. You could have stopped."]
    Granny Mei lowers her head and is silent for a long time. "Yes," she says. "I could have thrown the needle into the marsh. Then he would have looked for another mother with good hands, and her child would have gone to the altar. So I told myself that it was better if it was me." # mood: you=hurt, 0=shame
    Shame burns in her old face. "But I'm still sewing a robe for the thing that drank my daughter's blood. Say it to me again, when I forget it. Somebody has to." # mood: 0=shame, you=sad
    ~ trait("honest", 7)
    ~ like("granny_mei", 3)
- On the way back you walk past the great hall. Somewhere under these stones lies what is left of the Jiuchong Sovereign. In your chest the gem slowly turns towards it, and it takes all your strength to walk on. # mood: you=resolve, 0=sad
-> END

=== granny_mei_5 ===
# id: granny_mei_5
# title: What She Put in It
# trigger: person
# who: granny_mei
# scene: 5
# visit: true
# gap: 60
# layer: 9
# like: 10
# cg: p_granny_mei
# kind: people
An old servant wakes you in the middle of the night and puts a scrap of silk into your hand. A plum blossom is sewn on it. When you reach the workshop, Granny Mei lets you in, and for the first time she locks the door behind you. # mood: you=surprise, 0=think
The white robe lies across her knees. The nine silver mountains are complete, and only the collar is still open. "I can't be slow for much longer," she says, and her face is grey with fear. "He sends a disciple every evening now to count the stitches. So listen well, little one." # mood: you=think, 0=fear
Her finger follows one of the seams. "Every stitch in this robe is a sign of obedience. When the dead one gets a heart, the robe will wake up, and then the body and the heart both have to do whatever he says. He has looked at every stitch through a crystal, but he never looked at the thread." # mood: 0=think, you=shock
She turns the collar inside out. One single thread in the collar is grey and very fine. "It's my own hair," whispers Granny Mei. "I've tied a knot with it, and the knot is waiting for a word. If somebody lays a hand on this robe and says it, every seam will open, and all his commands will break." # mood: 0=resolve, you=awe
She takes your hand and lays it on the collar. "Choose the word, little one. Take one that he would never say." # mood: 0=smile, you=think
+ ["Soup."]
    She stares at you. Then she laughs until tears run down her cheeks, and you have never heard her laugh before. "Soup!" cries Granny Mei. "Nine hundred years old, and he has never once asked anybody for a bowl of soup!" # mood: you=smile, 0=laugh
    She bends down and whispers the word into the knot, and the grey thread pulls itself tight. # mood: 0=resolve, you=calm
    ~ trait("humble", 5)
    ~ like("granny_mei", 14)
+ ["Your daughter's name."]
    The needle falls out of her fingers. "Lian," says the old woman, and her voice breaks. "He has never said it. I don't think that he even knows it. In his book he only wrote: the first one." # mood: you=sad, 0=weep
    She holds the knot to her lips and breathes the name into it. "There," she whispers. "Now you'll be with this child when it happens, my Lian. And you were never afraid of anybody." # mood: you=moved, 0=moved
    ~ trait("loyal", 8)
    ~ like("granny_mei", 17)
+ ["No."]
    "No? What's wrong, little one?" Then she understands, and slowly a fierce smile spreads over her old face. "No," she repeats, and she straightens her back. "He never has to say it, because everybody obeys before he opens his mouth. And nobody has ever dared to say it to him." # mood: you=resolve, 0=proud
    She ties the word into the thread, and her hands are perfectly steady. # mood: 0=resolve, you=calm
    ~ trait("proud", 7)
    ~ like("granny_mei", 14)
- Then Granny Mei picks up her needle, and before your eyes she sews the last seam wrong. "I can still win you some time," she says. "A few years, perhaps more. Use it well, and wear something warm." # mood: you=warm, 0=smile
~ setflag("mei_thread")
~ setflag("ally_granny_mei")
~ log("Granny Mei tied a word of yours into the robe for the body on the altar. When it is spoken, every seam will open.")
-> END

// ================================================================ Chi Yao 赤瑶
=== chi_yao_1 ===
# id: chi_yao_1
# title: A Puppet Bows to You
# trigger: person
# who: chi_yao
# scene: 1
# cg: p_chi_yao
# kind: people
In the morning mist a narrow bridge leads over the red water of the marsh. A man in a clean blue robe is standing in the middle of it, and he bows to you. "Good morning," he says in a friendly voice. Then your skin begins to crawl, for his lips have not moved. # mood: 0=calm, you=fear
"He greeted you all by himself! I did not pull a single thread!" A woman in red comes running over the planks, and thin red threads hang from all ten of her fingers. # mood: 0=joy, you=surprise
The disciples behind you bow at once. This is Elder Chi Yao, the puppet mistress of the Xuesha Sect, a hundred and forty years old and at the middle stage of Core Formation. # mood: 0=proud, you=awe
"This is Old Gao!" she says, much too fast. "He had debts, and so he sold me his body for the time after his death! It was a fair contract! All my children have contracts." She claps the dead man proudly on the shoulder. # mood: 0=proud, you=doubt
"Everybody who is new pays a toll on my bridge, and I want a secret! When a person dies, where do his secrets go? Do they stay in the flesh? I have studied this for ninety years, and I need examples. Quick, tell me one!" # mood: 0=joy, you=shock
+ [Give her a true one, a small one]
    You tell her something that you have never told anybody, about a dog that you could not save when you were little. Your throat grows tight while you speak. Chi Yao writes down every word, and she does not laugh. # mood: you=sad, 0=think
    "This one is real," she says with shining eyes. "One can hear it, because the voice goes down at the end. Thank you! I will take good care of it." # mood: 0=joy, you=surprise
    ~ trait("honest", 5)
    ~ like("chi_yao", 5)
+ [Give her a false one, and tell it well]
    You tell her about a lame servant, a murdered uncle and a hidden will. In the middle of the third sentence Old Gao begins to clap. # mood: you=calm, 0=think
    "The lame servant was excellent!" cries Chi Yao. "The uncle was too much. But a lie is even better than a secret, because it shows me what a person wants to hide! Come to my workshop soon, and bring me more of them!" # mood: 0=laugh, you=surprise
    ~ trait("cunning", 7)
    ~ like("chi_yao", 9)
+ ["Here is one. Your puppet's left knee is about to break."]
    Chi Yao laughs at you. Then Old Gao takes one step, and his left knee breaks with a dry crack. The laughter dies on her lips, and she falls on her knees beside him in the dirt. # mood: 0=shock, you=surprise
    "Four elders have crossed this bridge since sunrise, and not one of them saw it!" When she looks up at you, there is real respect in her eyes. "You will visit my workshop! That is an order. No, it is a request!" # mood: 0=awe, you=surprise
    ~ trait("calm", 4)
    ~ like("chi_yao", 8)
+ [Walk through the shallows instead]
    You climb down the bank and wade through the marsh. The red water is ice cold, and it reaches up to your chest. Chi Yao runs along the railing beside you so that she will not miss anything. # mood: you=cold, 0=joy
    "You would rather freeze than owe me something?" she calls, and she is delighted. "In thirty years nobody has ever done that! What is your name? I must write it down!" # mood: 0=joy, you=resolve
    ~ trait("free", 7)
    ~ like("chi_yao", 5)
- When you look back from the other bank, Chi Yao has already turned away, and all her threads are hanging loose. But Old Gao has lifted his head, and his eyes are following you. # mood: you=doubt, 0=calm
-> END

=== chi_yao_2 ===
# id: chi_yao_2
# title: A Trade of Secrets
# trigger: person
# who: chi_yao
# scene: 2
# gap: 45
# layer: 3
# cg: p_chi_yao
# kind: people
Sunlight falls into Chi Yao's workshop. Twelve people are standing along the wall, and not one of them is alive. The puppet mistress is painting new eyebrows on a face, and she does not stop when you come in. # mood: 0=calm, you=fear
"A secret for a secret, and I will begin!" she says. "Every spring the Sect Master chooses one disciple. The best rice, the best bed, only kind words! When the first snow falls, this disciple goes down into the cellar. And in some years one more attendant stands behind the Sect Master's chair afterwards. By now there are eleven." # mood: 0=joy, you=shock
A chill runs through you. You have seen those eleven attendants, and they never blink. # mood: you=terror, 0=calm
"He is searching for something in them, and he never finds it," says Chi Yao, and she stamps her foot with anger. "I have built puppets for him for sixty years, and he will not tell me what it is! Me!" # mood: 0=rage, you=surprise
She holds out her hand. "Now you. What did he say to you at the inspection? Every single word, please. The exact words are important!" # mood: 0=think, you=doubt
+ [Tell her exactly what he said]
    She makes you repeat the last sentence twice. "He asked who made you?" says Chi Yao, and her smile is gone. "He asked the ninth one the same question, and I liked the ninth one." # mood: 0=shock, you=think
    She puts down her brush. "Your secret was worth more than mine. I owe you something, and I always pay." # mood: 0=resolve, you=calm
    ~ trait("honest", 6)
    ~ like("chi_yao", 7)
    ~ setflag("chi_owes")
+ ["He asked about you, Elder."]
    All twelve puppets turn their heads towards you at the same moment. "About me?" says Chi Yao, and the brush stops in the air. "What did he want to know?" You answer that you must think about it first. # mood: you=think, 0=surprise
    She stares at you, and her cheeks grow red with excitement. "I cannot tell if that is a lie! I can always tell!" She walks around you twice. "Do not say it, I want to find it out by myself!" # mood: you=calm, 0=joy
    ~ trait("cunning", 8)
    ~ like("chi_yao", 8)
+ ["Why do you want to know?"]
    "Because I want to sit in his chair," says Chi Yao. Then she hears her own words, and the blood leaves her face. She runs to the door, looks out, and locks it. # mood: you=surprise, 0=fear
    "You ask a plain question, and out comes the plain answer! What a dreadful method!" She points her brush at your heart, and suddenly there is killing intent in the bright room. "If you repeat that to anybody, you will stand against this wall as number thirteen." # mood: you=fear, 0=threat
    ~ trait("honest", 4)
    ~ like("chi_yao", 5)
    ~ setflag("chi_chair")
- You are already at the door when she calls you back. "If your rice becomes better one day, do not be glad about it," says Chi Yao, and all the joy has gone out of her voice. "Come to me, and come at once." # mood: you=think, 0=sad
-> END

=== chi_yao_3 ===
# id: chi_yao_3
# title: She Lies for You
# trigger: person
# who: chi_yao
# scene: 3
# visit: true
# gap: 60
# layer: 5
# cg: p_chi_yao
# kind: people
Before sunrise two guards seize you by the arms. Last night somebody opened the Sect Master's secret records, and a witness says that it was you. It is not true, but the punishment for this crime is death, and in the Xuesha Sect nobody asks twice. # mood: 0=calm, you=shock
"There you are at last!" Chi Yao comes running down the corridor with ink on her sleeves, and her face is red with anger. "This disciple held the lamp for me all night, while I repaired Old Gao's knees! Let go, you fools, or you will explain to the Sect Master why my work is standing still!" # mood: 0=rage, you=surprise
Behind her Old Gao lifts the hem of his robe and shows them two new knees. The guards turn pale. The word of an elder stands above the word of a witness. They let go of you, bow, and hurry away. # mood: 0=proud, you=relief
Chi Yao waits until their steps have died away. "It was me," she says quietly. "I read the records. By noon you would have been dead for it, and nobody would ever have suspected me." # mood: 0=sad, you=shock
She looks at you, and she seems almost frightened of herself. "I only had to keep my mouth shut. Why did I not do that? What will you do now?" # mood: 0=fear, you=think
+ ["Thank you. I will not forget it."]
    "Do not thank me! It gives me such a strange feeling, here, under the ribs." She pulls at a thread on her sleeve, and she does not leave. # mood: 0=shy, you=warm
    "He has a page about you," she says at last. "He has drawn a figure on it, and over its heart there is a circle of red ink. Only one word stands beside it. Perhaps." # mood: 0=think, you=shock
    ~ trait("loyal", 6)
    ~ like("chi_yao", 7)
    ~ setflag("chi_page")
+ ["You needed a witness for last night too. So we are even."]
    She opens her mouth and closes it again. One lie, and now both of you have a witness! "I did not even think of that," says Chi Yao slowly. Then her eyes begin to shine. "And you saw it faster than I did! For that I will give you something in return." # mood: you=calm, 0=joy
    She bends down to your ear. "He has a whole page about you. He has drawn a red circle on it, exactly over your heart. Take care of that heart. I mean it just as I say it." # mood: 0=sad, you=fear
    ~ trait("cunning", 7)
    ~ like("chi_yao", 11)
    ~ setflag("chi_page")
+ ["I did not ask you to lie for me."]
    It becomes very quiet in the corridor. "Nobody ever asks me," says Chi Yao. "They simply die." Her face closes, and she sounds hurt. "Honest people are so expensive. I have never managed to keep one alive." # mood: you=think, 0=hurt
    She walks away quickly, and Old Gao follows her. At the corner the puppet looks back at you, and slowly he shakes his head. # mood: you=sad, 0=sad
    ~ trait("proud", 6)
    ~ like("chi_yao", -4)
- -> END

=== chi_yao_4 ===
# id: chi_yao_4
# title: The Puppet That Remembers
# trigger: person
# who: chi_yao
# scene: 4
# gap: 60
# layer: 7
# cg: p_chi_yao
# kind: people
It is almost midnight, and Chi Yao has sent all her puppets out of the workshop. Only one is sitting on a stool under the lamp, a young man with a chipped nose. On the collar of his ancient robe there are nine mountains in faded silver thread. # mood: 0=think, you=surprise
Your knees grow weak. He was a disciple of Jiuchong. He was one of yours. # mood: you=shock, 0=calm
"My eldest child," says Chi Yao softly. "The Sect Master had him dug out of the ice under the broken mountains, because he wanted to know what happened on the last night. But this one answers no questions, and so he was thrown into the marsh. I went in up to my neck and brought him home." # mood: 0=warm, you=think
She holds up both hands, and there is not one thread on them. "Now! Watch him! I am not doing this!" # mood: 0=joy, you=surprise
The head rises. The painted eyes look past you, at steps that fell down three thousand years ago. "Somebody is coming up to the ninth terrace," says a young and frightened voice. "One. Two. Three." It falls silent. "Four," it says then. "Shall I ring the bell?" # mood: 0=awe, you=fear
The hair on your neck stands up. On that night three people came to you with drawn swords. Who was the fourth? # mood: you=terror, 0=fear
"The whole world prays to three saints, and every night he counts to four!" whispers Chi Yao, and tears stand in her eyes. "And he is afraid, so he is still in there! Perhaps they are all still in there, all my children. And every New Year I made them dance." # mood: 0=moved, you=think
+ [Kneel down in front of him: "No. Your watch is over. Go to sleep."]
    "The watch is over," the young voice repeats slowly. His shoulders sink, and he looks like a man who may put down a heavy load after a very long road. # mood: 0=surprise, you=relief
    Chi Yao has turned to the wall. "I always told him yes," she says in a choked voice. "Then he searched for his bell until the morning. I thought that I was being kind." # mood: 0=weep, you=sad
    ~ trait("righteous", 8)
    ~ like("chi_yao", 10)
    ~ setflag("chi_ninth")
+ ["Ask him who the fourth one was."]
    She asks and she writes until dawn, for he gives away only one or two words in an hour. "He walked without a sound. He smiled. He said, do not ring." Then the head turns towards the west yard. "The old woman sews it wrong," says the puppet. "Every night one seam. I have watched her." # mood: 0=think, you=shock
    Chi Yao's brush stops. Granny Mei mends his robe every spring, and then he sits beside her frame for days. "Three hundred and sixty years for a single robe!" breathes Chi Yao. "Granny! So that is what you are doing!" # mood: 0=shock, you=surprise
    ~ trait("cunning", 7)
    ~ like("chi_yao", 8)
    ~ setflag("chi_ninth")
    ~ setflag("chi_knows_mei")
+ ["Then never make them dance again."]
    You expect her to throw you out. But Chi Yao only looks at her empty hands. "They brought me here in a cage," she says, and for once she speaks slowly. "For nine years nobody talked to me. So I built somebody who did." # mood: 0=sad, you=think
    In the morning Old Gao is sitting on the bridge in the sun. All his threads have been cut, and he can go wherever he likes. Chi Yao waits at her window all day with a pale face. In the evening he comes home. # mood: 0=fear, you=warm
    ~ trait("honest", 6)
    ~ like("chi_yao", 6)
    ~ setflag("chi_ninth")
+ {persona("ruthless") >= 25} ["A houseful of witnesses. We can use that." (Ruthless)]
    Chi Yao's eyes grow narrow, and then they grow wide. Eleven attendants stand behind the Sect Master's chair, day and night, and they hear every word that he speaks. "They remember!" she whispers. "He never sends them out, because he believes that nobody is there! All his secrets are standing behind him in a row!" # mood: 0=shock, you=resolve
    A smile appears on her face, and there is nothing friendly in it. "One day you will be terrible," says Chi Yao. "I am glad that I did not let you die." # mood: 0=threat, you=surprise
    ~ trait("ruthless", 5)
    ~ like("chi_yao", 13)
    ~ setflag("chi_ninth")
    ~ setflag("chi_witness")
+ {persona("ruthless") < 25} [§lock:Ruthless 25§"A houseful of witnesses. We can use that."]
- On the way home you count your own steps on the stairs, and you cannot stop. One. Two. Three. And each time you listen for the fourth. # mood: you=fear, 0=calm
-> END

=== chi_yao_5 ===
# id: chi_yao_5
# title: The Price of an Ally
# trigger: person
# who: chi_yao
# scene: 5
# gap: 90
# layer: 9
# like: 5
# cg: p_chi_yao
# kind: people
Chi Yao lays a scroll on the table between you. It carries the seal of Sect Master Ku Rong, and her fingers do not want to let go of it. # mood: 0=bitter, you=doubt
"He has made me an offer for you," she says. "The north hall! Six workshops! And I would be allowed to work on the body that lies on the altar! It is the body of the Mad Sovereign, the strongest that ever lived! Do you know what that means to a scholar?" # mood: 0=greedy, you=shock
Her eyes shine with fever. "I only have to bring you to his supper when the first snow falls, and see to it that you drink the wine. Whoever drinks it says yes to everything." # mood: 0=greedy
You feel cold to the bone. She is talking about your corpse and about your death, and she tells you both to your face. # mood: you=cold, 0=joy
Then she lays a second paper beside the first one, and it is empty. "I have not slept for three nights," says Chi Yao, and suddenly she looks tired and ashamed. "I want it so much! But since I brought this scroll into the house, my eldest turns his face to the wall." # mood: 0=shame, you=surprise
She pushes the empty paper towards you. "So talk to me! Offer me something better, and I will sign this one. Please!" # mood: 0=fear, you=think
+ ["His chair. I will be the one who empties it."]
    "He is at Nascent Soul, and you are a disciple!" cries Chi Yao. "I would give up a hall that I can have for a chair that you may never win. That is a terrible trade!" # mood: 0=angry, you=calm
    Her eyes run from the seal to your face and back again. Then she dips her brush in the ink and signs the empty paper at the bottom. "Write whatever you like above it," she says breathlessly. "I have never done anything so stupid in my life. Feel how my hands are shaking!" # mood: 0=resolve, you=surprise
    ~ trait("proud", 6)
    ~ like("chi_yao", 10)
    ~ setflag("chi_pact")
+ ["Nothing. I thought that we were friends."]
    Chi Yao turns red, and then she turns white. Along the wall all her puppets lower their heads in shame, and she does not even notice that she is doing it. "Nobody has ever said that to me," she says in a small voice. # mood: 0=shame, you=cold
    She takes the scroll with the seal and throws it into the stove. "Six workshops," she whispers while it burns, and tears run down her cheeks. But she does not reach out her hand to save it. # mood: 0=weep, you=surprise
    ~ trait("honest", 7)
    ~ like("chi_yao", 15)
    ~ setflag("chi_pact")
+ ["Accept it. Sit at his right hand. And take me to that supper on a day that we choose."]
    It takes her three breaths to understand. "I would have the hall," says Chi Yao slowly. "I would have his trust. And I would be the one who pours the wine!" # mood: 0=shock, you=proud
    She walks all the way around the table and looks at you from every side, with the respect of one master for another. "The mantis stalks the cicada, and the oriole is behind it," she murmurs. "And I always believed that I was the clever one here." # mood: 0=awe, you=smile
    ~ trait("cunning", 8)
    ~ like("chi_yao", 14)
    ~ setflag("chi_pact")
    ~ setflag("chi_inside")
- At the door she holds you back by the sleeve, and her fingers are cold. "If he wins, promise me one thing," says Chi Yao. "Do not let him put me behind his chair. I know now that they hear everything." # mood: 0=fear, you=cold
~ setflag("ally_chi_yao")
-> END

// ================================================================ Xue Lang 血狼
=== xue_lang_1 ===
# id: xue_lang_1
# title: The Bone Dice
# trigger: person
# who: xue_lang
# scene: 1
# cg: p_xue_lang
# kind: people
It is suppertime, and two hundred disciples crowd together along the walls of the great hall. In the middle a young man with wild red hair sits alone at a long table, and nobody dares to come near him. You are looking for a free place when he kicks a stool towards you. "Sit, brat." # mood: 0=cold, you=surprise
The hall falls silent. "Xue Lang isn't even thirty, and he's already at Foundation Establishment!" somebody whispers. "Forty disciples came out of the Blood Pit with him, and he's the only one left." "He murdered his best friend, and they say that he carved those dice out of his bones!" # mood: 0=cold, you=fear
Xue Lang hears every word, and he does not deny it. He throws two yellow bone dice on the table, and beside them he rams a knife into the wood. "High number asks a question," he says. "Low number tells the truth, or bleeds." # mood: 0=threat, you=calm
He throws an eleven, and you throw a four. He bends forward, and his eyes are as yellow as a wolf's. "What are you most afraid of?" # mood: 0=threat, you=think
+ [Tell him the truth]
    You tell him, and your voice is not quite steady. He does not laugh. For a while he turns the dice over with one finger. "With me it's a knock at the door," says Xue Lang suddenly. "At night." # mood: 0=think, you=fear
    He did not have to answer, for he had won. He gets up and leaves half of his meat on the table, on your side. # mood: 0=calm, you=surprise
    ~ trait("honest", 6)
    ~ like("xue_lang", 8)
+ [Take the knife and cut your own palm]
    You do not say a word. You pull the knife out of the wood and draw it across your palm, and your blood drips onto the table. All along the walls people stop chewing. Xue Lang looks at the cut and then at your face, and joy flashes in his eyes. # mood: 0=joy, you=resolve
    "Most of them just prick a finger," he says. He tears a strip off his own sleeve and throws it to you. "Tie it up, brat. Don't waste blood in this place." # mood: 0=surprise, you=pain
    ~ trait("proud", 7)
    ~ injure(3)
    ~ like("xue_lang", 9)
+ ["These dice are loaded. Take the other pair, the one in your sleeve."]
    His hand closes around the knife, and his killing intent strikes you in the face. You do not look away. At last he shakes his sleeve, and two more dice fall out. They are old and worn smooth. "For nine years they've all answered or bled," says Xue Lang. "You're the first one who looked." # mood: 0=threat, you=resolve
    Very carefully, with two fingers, he pushes the old pair across the table to you. "These are fair. Drop them, and I'll kill you." # mood: 0=threat, you=surprise
    ~ trait("cunning", 5)
    ~ like("xue_lang", 9)
+ [Flip the table over]
    Bowls, dice and soup fly through the air, and somebody screams. The fight is short and very loud. Afterwards the two of you are sitting on the floor with your backs against the same wall, and blood runs from both your noses. # mood: 0=rage, you=rage
    "That's not how the game goes," says Xue Lang, out of breath. Then he grins, and the whole hall stares, because nobody here has ever seen him do it. "It's better. We'll play again tomorrow, brat." # mood: 0=laugh, you=surprise
    ~ trait("hot", 8)
    ~ injure(4)
    ~ like("xue_lang", 10)
- When you leave the hall, a pale disciple catches your arm. "Are you tired of living?" he whispers. "The last one who sat down at his table is dead." # mood: 0=calm, you=surprise
-> END

=== xue_lang_2 ===
# id: xue_lang_2
# title: He Counts Your Breaths
# trigger: person
# who: xue_lang
# scene: 2
# gap: 45
# layer: 3
# cg: p_xue_lang
# kind: people
You wake in the middle of the night, and you know at once that you are not alone. Xue Lang is squatting on the floor with his back against your door. A naked knife lies across his knees. # mood: 0=cold, you=shock
"Eleven," he says quietly. "A sleeper breathes fourteen times, or fifteen if he's scared. You go down to eleven, and then you stop. And then something else goes on breathing for you." # mood: 0=think, you=doubt
He tilts his head and listens. "I've listened to a lot of people sleep, brat. In my dormitory I always knew who'd still be there in the morning. With you I can't tell." # mood: 0=doubt, you=think
Cold sweat breaks out on your forehead. He can hear the gem. If the Sect Master learns of it, you will not live to see another sunrise, and one word from this man is enough. # mood: 0=doubt, you=fear
+ ["There is something in my chest. It keeps me alive."]
    He nods slowly, and he does not seem surprised. "Is it hungry?" You think of the grey grass on the hill, and you say yes. # mood: 0=calm, you=think
    "Everything's hungry," says Xue Lang, and he puts the knife away. "He won't hear about it from me. I swear it by my blood. If he finds out, he'll cut you open, and then I'll never get to fight you." # mood: 0=resolve, you=surprise
    ~ trait("honest", 7)
    ~ like("xue_lang", 9)
    ~ setflag("xue_seed")
+ ["Fourteen. Listen. Shall I go on, or will you leave?"]
    You sit up, and your breath goes calm and even. He listens until he is sure, and then he shows all his teeth. "Now you sound like a person," says Xue Lang with satisfaction. "Breathe like that when the Sect Master stands outside." # mood: 0=joy, you=relief
    From that night on, somebody spreads a thin line of ash on your windowsill every evening. After a week you understand why. If a stranger climbs in, you will see it. # mood: 0=calm, you=doubt
    ~ trait("calm", 7)
    ~ like("xue_lang", 7)
+ [Hit him]
    Your fist strikes his chin, and his head hits the door. In the blink of an eye he is on his feet, and he is laughing. "Fast! You weren't asleep at all!" Behind the thin walls your neighbours lie stiff with fear and pretend to snore. # mood: 0=laugh, you=angry
    After that, nobody ever disturbs your sleep again. Later you hear that Xue Lang went from bed to bed the next morning and spoke with every single one of them. # mood: 0=proud, you=relief
    ~ trait("hot", 6)
    ~ like("xue_lang", 8)
- When he has gone, you look at the place where he was sitting. He came in through the window, and he could have sat anywhere. But the whole time his back was pressed against the door, as if somebody outside wanted to come in. # mood: 0=calm, you=think
-> END

=== xue_lang_3 ===
# id: xue_lang_3
# title: Two Knives, One Bridge
# trigger: person
# who: xue_lang
# scene: 3
# visit: true
# gap: 60
# layer: 5
# cg: p_xue_lang
# kind: people
"Somebody's bought your death, brat," says Xue Lang through your closed door. You hear him sit down in the corridor and lean his back against the wood. "Two knives, at dusk, on the marsh bridge, for sixty spirit stones. They offered it to me first." # mood: 0=cold, you=shock
Your mouth goes dry, and you ask him why he refused. For a while he says nothing. "Don't know," he growls, and he sounds angry with himself. "I've been chewing on it all day." Then his voice becomes rough. "Don't think that I'm coming with you. Whoever walks beside me dies, and everybody knows it." # mood: 0=angry, you=fear
But he does not go away either. When you open the door at dusk he is still sitting there, and he has sharpened both of his knives. # mood: 0=calm, you=surprise
+ [Walk out onto the bridge]
    Two masked men come from both ends of the bridge at the same time, and they do not waste a word. # fight: scene_bridge # mood: 0=threat, you=resolve
    {won:
        When the second man falls, you turn around. Xue Lang is sitting on the railing, and at his feet lies a third man whom you never saw. "That one had a poisoned needle for your back," he says, and he looks at the sky. "The other two you did alone. Not bad, brat." # mood: 0=sneer, you=surprise
        He wipes his knife clean, and you see that his hands are shaking. He was afraid, and it was not for himself. # mood: 0=fear, you=think
        ~ trait("proud", 4)
        ~ like("xue_lang", 9)
    - else:
        You wake with your head on a folded cloak. Xue Lang is sitting beside you, and blood runs from three wounds that he does not seem to notice. "They thought that you were alone," he says. "I told them that they were wrong." # mood: 0=calm, you=pain
        His hand is clenched around your sleeve, and his face is white. "You stopped breathing. Don't you ever do that again, brat. By my blood, don't you ever do that again." # mood: 0=fear, you=surprise
        ~ trait("humble", 4)
        ~ like("xue_lang", 11)
    }
+ [Find out who paid, and send him the knives back]
    It costs you half a night and fifteen spirit stones. Then you have the name of an inner disciple who cannot bear how fast you are rising. When he wakes in the morning, two knives are stuck in his pillow, one on each side of his head. From then on he turns pale whenever he sees you. # mood: 0=calm, you=cold
    Xue Lang watched it from the window, and his shoulders were shaking. It took you a moment to understand that he was laughing. "I knew somebody who would've liked that," he says. Then he hears what he has said, and he is gone before you can ask. # mood: 0=laugh, you=smile
    ~ trait("cunning", 7)
    ~ money(-15)
    ~ like("xue_lang", 10)
+ ["Then let us not go."]
    "Not go?" Xue Lang stares at you. That has clearly never occurred to him. So you sit on the roof of the kitchen and eat stolen dumplings, while two masked men wait in the rain on a distant bridge and slowly freeze. # mood: 0=surprise, you=smile
    "I used to sit up here," he says suddenly. "There were two of us. He always took the burned ones, and he swore that he liked them better." He throws the last dumpling far out into the dark. "Forget that I told you that, brat." # mood: 0=sad, you=think
    ~ trait("calm", 6)
    ~ like("xue_lang", 9)
- -> END

=== xue_lang_4 ===
# id: xue_lang_4
# title: The Bleeding Cellar
# trigger: person
# who: xue_lang
# scene: 4
# gap: 60
# layer: 7
# cg: p_xue_lang
# kind: people
Behind the kitchen there is a stair that nobody ever speaks about. Xue Lang leads you down. The deeper you go, the colder it becomes, and red water runs down the walls. He has not said a word since the first step, and his face is white. # mood: 0=fear, you=doubt
"Seven years ago it was my turn," he says at last. "Good rice, good bed, and then the altar. I bit through the strap." He pushes up his left sleeve and shows you a white scar. "I was too loud for the Sect Master, so he sent me back up. The next night they took my friend instead." # mood: 0=bitter, you=shock
At the bottom there is an iron door. Behind it somebody is walking up and down with dragging steps, up and down, without a pause. # mood: 0=fear, you=fear
"They all say that I murdered him, and I let them say it," says Xue Lang. "Then nobody sits down beside me, and nobody else gets taken because of me." # mood: 0=sad, you=think
He lays his hand on the iron, and it shakes. "The altar took what it wanted out of him, and this is what it left. He's been walking for seven years, brat. I come down here every month, and I've never had the guts to go in." # mood: 0=fear, you=sad
+ [Go in with him]
    He draws his knife, and together you push the door open. The one who turns around was once a disciple like you, and there is no light left in his eyes. # fight: scene_cellar # mood: 0=threat, you=resolve
    {won:
        At last he lies still. Xue Lang kneels down in the red water and closes his friend's eyes, so gently that you hardly recognise his hands. "His name was Bo," he says. "He slept in the bed by the door, because I was scared of it." # mood: 0=sad, you=sad
        Then the wolf of the Xuesha Sect lays his forehead on the dead man's shoulder and weeps aloud. You stand guard at the stairs until he has finished. # mood: 0=weep, you=sad
        ~ trait("righteous", 5)
        ~ like("xue_lang", 14)
        ~ setflag("xue_bo")
    - else:
        He is too strong for you. Xue Lang drags you out by the collar, throws the door shut, and presses his back against it until the bolt falls. Then you both slide down to the floor. "He went for you, but he went around me," he gasps. "Did you see that? He went around me!" # mood: 0=shock, you=shock
        Behind the iron the steps begin again. Xue Lang hides his face in his arms. "Bo still knows me," he says, and his whole body shakes. # mood: 0=sad, you=think
        ~ trait("hot", 4)
        ~ like("xue_lang", 10)
    }
+ ["What was his name?"]
    He is silent for so long that you think he has not heard you. "Bo," says Xue Lang. Behind the door the steps stop. "Bo?" he says again, louder, and his voice cracks. Something scratches at the iron, low down, where a hand would be if somebody sat on the floor. # mood: 0=moved, you=surprise
    Slowly Xue Lang sits down on his own side and lays his palm against the same place. When you climb the stairs, he is still talking. He talks about old bets and stolen dumplings, and seven years of silence break out of him all at once. # mood: 0=weep, you=moved
    ~ trait("righteous", 7)
    ~ like("xue_lang", 15)
    ~ setflag("xue_bo")
+ ["Why are you showing me this?"]
    "Because you've had the good rice since last week," says Xue Lang. "Haven't you?" You have. You believed that the kitchen had made a mistake, and now your stomach turns to ice. # mood: 0=cold, you=shock
    He grips your shoulder so hard that it hurts. "The strap on the left is the old one, brat. Don't pull at it. Bite it, right where it's sewn together, and keep biting when it hurts. And scream as loud as you can. That's the only thing he can't stand." # mood: 0=resolve, you=pain
    ~ trait("calm", 4)
    ~ like("xue_lang", 8)
    ~ setflag("xue_strap")
+ ["He is gone. Nobody can help him now. Let us go."]
    Slowly Xue Lang takes his hand from the iron. "Gone," he repeats. "That's what the Sect Master said too." # mood: 0=hurt, you=sad
    He climbs the stairs ahead of you, and he does not turn around once. When you come out into the light, he spits on the ground in front of your feet. "I'll remember it, brat," he says coldly. "For the day when it's you in there." # mood: 0=cold, you=hurt
    ~ trait("ruthless", 7)
    ~ like("xue_lang", -8)
- -> END

=== xue_lang_5 ===
# id: xue_lang_5
# title: What He Would Trade
# trigger: person
# who: xue_lang
# scene: 5
# gap: 90
# layer: 9
# like: -10
# cg: p_xue_lang
# kind: people
Snow lies on the old plum tree by the north wall, and yet it is in full flower. Xue Lang is waiting under it. He has washed and combed his wild hair, and you have never seen him so frightened. # mood: 0=fear, you=surprise
"His name was Bo, and I didn't tell you all of it," he says. "Nobody knows the rest." He looks at the ground, and the words come out of him one by one. "That night he got away from them. He ran back to the dormitory, and he knocked, and he called my name." # mood: 0=shame, you=think
He has to stop and breathe. "I was awake, brat. I stood behind the door and held it shut with both hands, until they'd dragged him off again. So when they say that I killed him, I let them. It's true enough." # mood: 0=bitter, you=shock
He takes the two old dice out of his sleeve and lays them on a root of the tree. "He carved these for me out of an ox bone. Now you know what I'm worth." # mood: 0=sad, you=sad
Then he forces himself to look you in the eyes. "One day the Sect Master will come for you too. When you run, and you get as far as my door... will you knock?" # mood: 0=fear, you=calm
+ ["Yes. I will knock."]
    The breath goes out of him, as if he had been holding it for seven years. "Then I'll open," says Xue Lang. "I swear it by my blood, and by his. If ten elders stand behind you, I'll open." # mood: 0=relief, you=smile
    He rubs his sleeve across his eyes and glares at you. "But knock loud, brat. I'll be scared to death, and I want to be sure that it's you." # mood: 0=angry, you=warm
    ~ trait("honest", 6)
    ~ trait("humble", 3)
    ~ like("xue_lang", 16)
+ ["No. I will be on your side of the door, and we will hold it together."]
    He frowns, and you can see how he tries to imagine it, a door with his two hands on it, and beside them two more. "There was never anybody beside me," he says slowly. His eyes grow wet, and he turns his head away at once. # mood: 0=doubt, you=resolve
    "Then you take the left side," says Xue Lang roughly. "My left arm's been weak since the strap." # mood: 0=shy, you=smile
    ~ trait("loyal", 8)
    ~ like("xue_lang", 17)
+ ["When he comes for me, I will need somebody loud."]
    Xue Lang stares at you. Then he throws back his head, and a howl breaks out of his chest, long and wild, with seven years of pain in it. Snow falls from the branches, and every dog in the marsh howls with him. In the great hall lamps are lit, and somebody slams a window shut. # mood: 0=weep, you=surprise
    "Like that?" he asks hoarsely. His cheeks are wet, and he is laughing. # mood: 0=laugh, you=warm
    ~ trait("hot", 7)
    ~ like("xue_lang", 15)
    ~ setflag("xue_loud")
- He takes one of the two dice and closes your fingers around it. "One for you, one for me," says Xue Lang. "If you're ever in trouble, send me yours, and I'll come. I don't care who's standing in the way, brat." # mood: 0=smile, you=moved
~ setflag("ally_xue_lang")
-> END

// ================================================================ Sect Master Ku Rong 枯荣
=== ku_rong_1 ===
# id: ku_rong_1
# title: The Inspection
# trigger: person
# who: ku_rong
# scene: 1
# cg: p_ku_rong
# kind: people
At sunrise forty new disciples stand in one line on the black stone of the courtyard, and nobody dares to cough. Then the air grows heavy. It presses down on your shoulders until your knees want to bend, and you have not even seen him yet. # mood: 0=proud, you=fear
Sect Master Ku Rong walks slowly along the line, a tall man in a black robe with a pale and flawless face. He is nine hundred years old, and he stands at the middle stage of Nascent Soul. Behind him eleven attendants in red silk walk in perfect step. Not one of them blinks. # mood: 0=proud, you=surprise
Here he lifts a hand, and there he turns a face to the light, and a clerk makes a mark for each of you. In front of you he stops, and he looks at you for longer than at anybody else. # mood: 0=think, you=doubt
"Bend your arm," says Ku Rong, and his voice is deep and soft. "This seat has looked at ten thousand arms. Flesh is a flower, and it is beautiful for one morning." # mood: 0=awe, you=cold
His ice-cold fingers rest on your pulse, and under your ribs the gem beats more quietly, as if it wanted to hide. "And yet there is something here that does not wither. Who made you?" # mood: 0=doubt, you=fear
+ ["My parents, Sect Master."]
    "They made the vessel," he says thoughtfully. "This seat asks about what is in it." The clerk's brush hangs in the air, for nobody else in this line has been asked a question. Then Ku Rong nods to him, and the clerk puts three marks behind your name. Behind all the others there is only one. # mood: 0=think, you=surprise
    ~ trait("honest", 4)
    ~ like("ku_rong", 5)
+ [Bend the arm badly, as if it had been broken once]
    The Sect Master takes your elbow between two fingers, and a stream of cold Qi runs through your bones. "This is a very young injury," he says. "It is as old as our conversation." # mood: 0=sneer, you=pain
    The clerk turns white, for he has seen people die for smaller lies. But Ku Rong only lets go of your arm. "Do not spoil such a line again," he says gently. "This seat will not forgive it twice." # mood: 0=smile, you=relief
    ~ trait("cunning", 5)
    ~ like("ku_rong", 4)
+ [Look past him, at the attendants, and count those who breathe]
    You look at eleven chests, one after the other, and none of them moves. Fear crawls up your back. "The others look at this seat, because they are afraid," says Ku Rong, who has followed your eyes. "You look behind this seat. How many of them breathe?" # mood: 0=proud, you=fear
    "None, Sect Master," you answer. "They do not grow old, and they never weep," he says, and there is real tenderness in his voice. "Remember that on the day when you are tired of breathing." # mood: 0=warm, you=think
    ~ trait("calm", 6)
    ~ like("ku_rong", 7)
+ ["Nobody made me. I am not a puppet."]
    A gasp of horror runs along the line. "That one is finished!" somebody whispers. Ku Rong lowers his head a little, and there is surprise in his dark eyes. "Not yet," he agrees, and he walks on. The clerk has to ask you for your name twice, because his hand is shaking so much that he cannot write. # mood: 0=surprise, you=resolve
    ~ trait("proud", 7)
    ~ like("ku_rong", 6)
- -> END

=== ku_rong_2 ===
# id: ku_rong_2
# title: What Do You Fear?
# trigger: person
# who: ku_rong
# scene: 2
# visit: true
# gap: 45
# layer: 3
# cg: p_ku_rong
# kind: people
At night you bolt your door, and when you turn around, he is standing in your room. You heard no step, and you felt no breath of wind. Sect Master Ku Rong is looking at your thin blanket and your crooked clay cup, and his presence fills the room until the lamp burns low. # mood: 0=calm, you=shock
You fall to your knees. "Sit," he says. "This seat puts one question to every disciple in the first year. The answer shows what a person is made of." # mood: you=fear
He remains standing by the window. The moonlight falls on a face in which nine hundred years have not left a single line. "What do you fear?" asks Ku Rong. # mood: 0=think
Your heart is pounding. Such a man does not ask out of kindness. He will keep your answer, and one day he will use it. # mood: you=think
+ ["To be used up and thrown away."]
    "That is the right fear," says Ku Rong, and he looks at you as if he saw you for the first time. "The others say pain, but pain is over so quickly." # mood: 0=surprise, you=calm
    With one finger he moves your cup until it stands in the middle of the table. "Be calm, for this seat has never thrown anybody away. Whoever has served this seat stands in the gallery, and this seat knows every one of their names." # mood: 0=calm, you=doubt
    ~ trait("honest", 6)
    ~ like("ku_rong", 6)
+ ["You, Sect Master."]
    "Many say so, and they are mistaken," he answers. "Whoever fears this seat looks at the floor. You are looking at this seat's hands." # mood: 0=proud, you=surprise
    You notice that he is right. "You fear what these hands will do. That is wiser, and it will keep you alive for some time." Slowly he draws his white hands back into his sleeves, and he does not say for how long. # mood: 0=smile, you=think
    ~ trait("humble", 3)
    ~ like("ku_rong", 5)
+ {persona("cunning") >= 25} ["Dogs." (Cunning)]
    You let your voice tremble, and you tell him about a bite that never happened. Ku Rong nods. From the next day on there are dogs everywhere, on the path, at your bench and in front of your door. You turn pale whenever you see one, and at night you feed them in secret. # mood: 0=calm, you=fear
    After three weeks every watchdog in the sect loves you. If you ever have to run away in the dark, not one of them will bark. # mood: 0=calm, you=relief
    ~ trait("cunning", 5)
    ~ like("ku_rong", 4)
    ~ setflag("kurong_dogs")
+ {persona("cunning") < 25} [§lock:Cunning 25§"Dogs."]
+ ["And what does the Sect Master fear?"]
    The flame of the lamp stands still. Nobody has dared to ask him that for hundreds of years. "Noise," says Ku Rong at last, and he seems surprised by his own answer. "While a song lasts, it is alive. Then it ends, and nobody in the world can hold it." # mood: 0=surprise, you=surprise
    For a moment you see an old and helpless grief in his face. You blink, and the place by the window is empty. # mood: 0=sad, you=sad
    ~ trait("proud", 5)
    ~ like("ku_rong", 7)
    ~ setflag("kurong_noise")
- When he has gone, you run to the door and look at the bolt. It is still closed, and it was never opened. # mood: 0=calm, you=shock
-> END

=== ku_rong_3 ===
# id: ku_rong_3
# title: The Gallery
# trigger: person
# who: ku_rong
# scene: 3
# gap: 60
# layer: 5
# cg: p_ku_rong
# kind: people
Today Ku Rong himself opens a door for you that even the elders may not pass. Behind it lies a hall so long that you cannot see its end, and in the cool grey light stand hundreds of people in silk robes. # mood: 0=proud, you=awe
A woman is reading a book, and two men are sitting over a game of Go. None of them moves. They are all dead, and they all look as if they would turn their heads at any moment. Horror closes your throat. The Sect Master walks among them slowly, as a king walks through his garden. # mood: 0=warm, you=terror
"The world is loud, and it rots," he says. "When this seat was seven years old, he had a brother who sang. A fever took him in the middle of summer, and after four days nobody could bear to look at him any more. These here do not rot, and they are never alone." # mood: 0=sad, you=think
His voice is calm, and only his hand is not quite still. "You may ask one question," says Ku Rong. # mood: 0=calm, you=doubt
At the far end of the hall there is an empty stand under a canopy of white silk, broader than all the others. His eyes rest on it with longing, and he does not explain it. # mood: 0=moved, you=think
+ ["Do they know that they are here?"]
    He is silent for a long time. "This seat has never asked that," says Ku Rong, and he looks at the woman with the book. "In the ninth winter she turned a page. This seat believed that it was the wind." # mood: 0=think, you=surprise
    There is not one window in the whole hall. The Sect Master sees it too, and doubt appears in his flawless face. When he leads you out, he walks faster than before. # mood: 0=doubt, you=think
    ~ trait("righteous", 5)
    ~ like("ku_rong", 4)
    ~ setflag("kurong_page")
+ ["What did your brother sing?"]
    The Sect Master opens his mouth, and nothing comes out. He can name every puppet in this hall, and now he stands among them with parted lips and looks lost. "This seat does not remember," he says at last, and his voice is hoarse. # mood: 0=hurt, you=surprise
    The doors open by themselves. The visit is over, and he does not look at you again. # mood: 0=cold, you=think
    ~ trait("honest", 4)
    ~ like("ku_rong", 2)
    ~ setflag("kurong_brother")
+ [Walk along the row and look at the seams]
    You bend down and look at the robes of the dead. On the inside of every collar, where nobody ever looks, there is a tiny plum blossom. You count forty of them, and then you cannot go on. Somebody has mourned for every single one of these people, in secret, with a needle. # mood: 0=calm, you=sad
    "Very fine work, Sect Master," you say, and you keep your voice calm. "This seat is fortunate in his seamstress," says Ku Rong. He has never noticed the blossoms. # mood: 0=proud, you=calm
    ~ trait("calm", 6)
    ~ like("ku_rong", 7)
    ~ setflag("kurong_blossom")
- That night you dream of the empty stand under the white silk. In your dream it is not empty any more, and the one who stands there wears a mask of jade. # mood: 0=closed, you=closed
-> END

=== ku_rong_4 ===
# id: ku_rong_4
# title: A Place of Honour
# trigger: person
# who: ku_rong
# scene: 4
# visit: true
# gap: 60
# layer: 7
# cg: p_ku_rong
# kind: people
Yesterday you ate at the end of the ninth bench. Tonight a small black stool is waiting for you on the dais, to the left of the Sect Master himself, and three hundred disciples look up at you. First you believe that it is envy in their eyes. Then you understand that it is pity. # mood: 0=smile, you=surprise
"So this is the one for this year," somebody whispers. "Don't look up there!" # mood: 0=calm, you=fear
"Eat," says Ku Rong. The rice is the best that you have ever tasted. He himself eats nothing, and nobody has ever seen him eat. "Do you sleep well? Does your heart beat evenly? You must tell this seat at once if it does not." # mood: 0=smile, you=doubt
He leans towards you, and his voice grows almost tender. "Under this hall lies a body more perfect than any that Heaven has made since. It lacks only a heart. Eleven times this seat believed that he had found it. Eleven times it was only the heart of a human being." # mood: 0=warm, you=fear
On his other side stand the eleven attendants. Beside the last one there is a free space, just wide enough for one more. # mood: 0=smile, you=terror
+ [Eat it all, and ask for a second bowl]
    You put the empty bowl down, and your hand does not shake. "More, please," you say loudly, and a murmur goes through the hall. "Good," says Ku Rong with approval. "A strong heart must be fed." # mood: 0=smile, you=resolve
    At the very back Xue Lang has jumped up from his table. That man is afraid of nobody. But now he looks at you with naked fear, and slowly he shakes his head. # mood: 0=calm, you=surprise
    ~ trait("calm", 5)
    ~ like("ku_rong", 6)
+ [Give the bowl to the nearest hungry disciple]
    You step down from the dais, walk to the ninth bench, and put the bowl into the hands of the thinnest disciple there. She trembles so much that she nearly drops it. # mood: 0=surprise, you=resolve
    "Why?" asks Ku Rong. He is not angry, only astonished. "Because she is hungry," you answer. "Tomorrow she will be hungry again," he says. "You have written a word on running water." # mood: 0=surprise, you=calm
    But his eyes stay on her while she eats and weeps. The next day everybody on the ninth bench gets the good rice. Nobody knows if this is mercy, or if he is now choosing among all of them. # mood: 0=think, you=warm
    ~ trait("righteous", 7)
    ~ like("ku_rong", 2)
+ [Get up, walk over, and stand in the empty space]
    The hall becomes so quiet that you can hear the torches burn. You stand beside the eleventh attendant, look straight ahead, and do not blink. You count to a hundred. Then you turn your head and look the Sect Master in the eyes. "Is it like this?" you ask. "I do not like it." # mood: 0=surprise, you=resolve
    At the back of the hall Xue Lang gives one wild laugh. And Ku Rong smiles, for the first time that anybody here can remember, and three hundred disciples lower their heads in terror. "It suits you," he says. # mood: 0=smile, you=calm
    ~ trait("proud", 8)
    ~ like("ku_rong", 9)
    ~ like("xue_lang", 5)
    ~ setflag("kurong_dared")
- -> END

=== ku_rong_5 ===
# id: ku_rong_5
# title: The Empty Stand
# trigger: person
# who: ku_rong
# scene: 5
# gap: 90
# layer: 9
# cg: p_ku_rong
# kind: people
In the middle of the night two attendants who do not breathe lead you to the Sect Master's workshop. The empty stand from the gallery is there, and above it hangs a mask of jade that somebody has taken from a dead face. # mood: 0=calm, you=fear
Your heart stands still. You know every scratch on that mask, for you wore it on the night when you died. # mood: 0=calm, you=shock
"This seat does not deceive anybody. Deceit is ugly," says Ku Rong, and he wipes the dust from the mask as gently as if there were a face under it. "This place belongs to the Jiuchong Sovereign. The body lies on the altar, and in three thousand years it has not decayed." # mood: 0=warm, you=shock
His hand comes to rest on the jade forehead. "But it is empty. A guest in a grey robe told this seat what it lacks. The Sovereign's heart was a stone, and today it beats in somebody who is alive." # mood: 0=calm, you=fear
He takes a bone needle on a red thread from its nail and holds it up. It swings towards your chest, trembles, and stops. # mood: 0=think, you=fear
"Perhaps it is only the wind. This seat has been wrong eleven times," he says, and he hangs the needle back on its nail. "But this heart breaks if one cuts it out, and so it must be given. This seat does not command. He asks." # mood: 0=calm, you=surprise
He looks you in the face. "Give it to this body, and you will never be old, or afraid, or alone. The greatest being of all time will rise, and you will be what beats in its breast. Is that not more beautiful than dying?" # mood: 0=warm, you=fear
There is a plea in the eyes of this terrible man, and he is really waiting for your answer. # mood: 0=moved, you=think
+ ["You are lonely."]
    Nobody strikes you down. He only stands there among his clean tools. "That is a word that this seat does not use," says Ku Rong. "I know," you answer. # mood: 0=hurt, you=cold
    He looks at the attendants who have obeyed him for hundreds of years, and none of them looks back. Slowly he turns the jade mask to the wall. "Go," he says, and for the first time his voice sounds old. "This seat will ask you again." # mood: 0=tired, you=resolve
    ~ trait("righteous", 6)
    ~ trait("honest", 3)
    ~ like("ku_rong", 3)
    ~ setflag("kurong_word")
+ ["Thank you for your honesty. I will be honest too. I am going to stop you."]
    The pressure of a Nascent Soul crashes down on you, and you taste blood. You stay on your feet. Then the weight is gone, and Ku Rong bows his head to you, as deep as one master bows to another. # mood: 0=resolve, you=pain
    "Hundreds have knelt here and begged this seat for their lives," he says. "Not one has ever declared war on him. When your day comes, this seat will leave the strap a little loose. He wishes to see you try." # mood: 0=smile, you=resolve
    ~ trait("honest", 7)
    ~ like("ku_rong", 7)
    ~ setflag("kurong_dared")
+ [Sing him a song, as loudly as you can]
    It is a silly song about a goat, and every village child knows it. You sing it straight into his face. A muscle twitches under his eye. Behind you, in the silent gallery, something falls to the floor, and it sounds like a book. # mood: 0=surprise, you=sneer
    "Stop," says the Sect Master. You sing the second verse. "Stop!" he cries, and his voice breaks. For one breath a boy of seven is standing before you, beside a bed in which nobody sings any more. Then he points to the door, and his hand is trembling. # mood: 0=terror, you=surprise
    ~ trait("hot", 8)
    ~ like("ku_rong", -10)
    ~ setflag("kurong_noise")
    ~ setflag("kurong_song")
+ [Say nothing. Take the bone needle from its nail, and put it into your sleeve]
    He watches you do it. Without this needle he cannot find the heart, not in you and not in anybody else. You walk to the door with a straight back, and with every step you wait for death. It does not come. # mood: 0=fear, you=resolve
    "This seat has others," says Ku Rong calmly. But when you are on the stairs, you hear him open a drawer, and then the next one, and then the next, faster and faster. # mood: 0=calm, you=surprise
    ~ trait("cunning", 6)
    ~ trait("calm", 3)
    ~ like("ku_rong", 4)
- Outside the sky is growing light. Deep under your feet lies the body that was once yours, and it is waiting. Ku Rong will not command you. He will ask you again and again, until you are tired, and he has all the time in the world. # mood: 0=smile, you=tired
~ setflag("kurong_stand")
~ log("Sect Master Ku Rong showed you the empty stand. It is meant for the dead body of the Jiuchong Sovereign, and he believes that you carry its heart.")
-> END
