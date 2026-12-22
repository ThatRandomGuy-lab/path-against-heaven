// M1b.3 part E (DESIGN/20): the Xuesha Sect's people, five scenes each. See people_qingxu.ink for the rules.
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
In the Xuesha Sect, nobody gives anything away. So when an old woman in a wheeled chair holds out a bowl to you in the west yard, you stop and look for the trick.
"It's soup," says Granny Mei. There are four needles stuck through her collar. "Bone, ginger, and a root I'm not going to tell you about. It hasn't got anything in it. If I wanted to poison you I'd do it through your sleeves."
All round the yard, coats are hanging on lines to be mended. Most of them have a hole in the same place: in front, and a little to the left.
+ [Drink it]
    It's hot, and it's good, and it goes all the way down to your feet. She watches you with small black eyes. "Straight down," she says to herself. "Didn't even sniff it. Heaven help us, who let you in here?"
    ~ trait("honest", 4)
    ~ like("granny_mei", 8)
+ ["You drink first."]
    "Ha!" She takes a noisy mouthful and gives you back the bowl. "That's right. You'll do. You do that every time, with everybody, and one of these days you do it with me too."
    ~ trait("cunning", 5)
    ~ like("granny_mei", 7)
+ [Take down the nearest coat and hold it for her while she sews]
    "I didn't ask for that," says Granny Mei. She sews. The needle goes so fast that it hums. When the hole's gone, she tips the soup down your throat herself, as if you were a goose. "And that wasn't for the coat," she says. "I don't pay. I just hate to see a cold child."
    ~ trait("humble", 5)
    ~ like("granny_mei", 10)
+ ["What do you want for it?"]
    "There it is," sighs the old woman. "Eight days here, is it? They get you so quick." She sets the bowl down on the ground where you can reach it, and turns her chair around, so that you can take it without anyone seeing you take it.
    ~ trait("proud", 4)
    ~ like("granny_mei", 2)
- -> END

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
It isn't a coat. It's on a frame by her brazier, under a sheet, and it's about as big as a fist. She's lining it with silk, inch by inch, with stitches that you can't see.
"A bag," says Granny Mei before you can ask. "For somebody who keeps something in it." She works on. "I've made thirty-nine. They're always for him, and they're always the same, only a bit bigger or smaller, according to who. This one's to be your size."
She says it in the tone in which she says that it'll rain.
"I shouldn't have told you that," says the old woman, "should I? My tongue's going. It must be my age."
+ ["Who's it for? What does he keep in it?"]
    "It goes where a heart goes," says Granny Mei, "when somebody doesn't need theirs any more. It ticks. You'd never know, not from outside. He's a very fine workman. So am I." She bites off the thread. "That's what is wrong with me, dear. I'm so very good at it."
    ~ trait("honest", 5)
    ~ like("granny_mei", 6)
    ~ setflag("mei_bag")
+ [Thread her next needle, and say nothing at all]
    Your hands aren't steady, but the thread goes through. She takes it. Your fingers touch: hers are warm. "It takes me a year," says Granny Mei. "Could be two. I'm so slow, these days. I keep having to unpick." And with her eyes on yours she pulls out the last three hours' work, one stitch at a time.
    ~ trait("calm", 6)
    ~ like("granny_mei", 10)
    ~ setflag("mei_bag")
+ [Throw it in the brazier]
    It burns green. It smells like a temple. "Well," says Granny Mei after a while. "That's the first time anyone's done *that*." She takes a new square of silk out of her basket. Her hands are shaking, and it seems to be with laughter. "He'll make me start again, you know. From the very beginning. Oh dear. What a shame."
    ~ trait("hot", 7)
    ~ like("granny_mei", 9)
    ~ setflag("mei_bag")
- -> END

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
You hear the wheels first. She has got herself up forty steps in that chair, and you've no idea how. Her palms are bleeding.
"They've moved your bed to the west hall," says Granny Mei. "It's an honour. Dry walls. Don't sleep there."
"Why?"
"There's a vent under the third bed. He has a smoke that he uses; it doesn't hurt. You lie there with your eyes open, and he comes and measures." She wipes her hands on her skirt. "He'll want you to have slept there. So you'll have to have slept there. And you mustn't."
+ [Stuff the bed with straw, and lie on the roof beam above it]
    In the third hour, smoke comes up like milk. Then the door opens. Sect Master Ku Rong bends over your bed, cord in hand, and looks for a while at a very nicely dressed heap of straw. You don't breathe.
    "Hm," says Ku Rong. He measures the straw. He writes it down. On the way out he says, to nobody, "The beam is oak. It will hold."
    ~ trait("cunning", 5)
    ~ like("granny_mei", 7)
    ~ like("ku_rong", 5)
    ~ setflag("kurong_beam")
+ ["Then where should I sleep?"]
    "Under my table, with the cats." So that's where you sleep, among scraps of red silk, with one cat on your feet and another on your face; and nobody comes. In the morning there's a blanket over you that wasn't there before. It has your name sewn in the corner. She must have started on it a long time ago.
    ~ trait("humble", 5)
    ~ like("granny_mei", 12)
+ [Lie down in the bed, and hold your breath]
    You've always wanted to know how long you can do it. It turns out to be long enough. A cold cord goes round your wrist, your neck, your chest. There it stops. A long nail taps you over the heart, twice, as you'd tap a melon.
    "Not empty," murmurs the Sect Master. You can feel him wondering. The cord goes back in his sleeve.
    ~ trait("calm", 7)
    ~ like("granny_mei", 4)
    ~ like("ku_rong", 7)
    ~ setflag("kurong_seed")
- -> END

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
"I had a girl," says Granny Mei. "She'd be three hundred and eighty."
She's drunk, a little. It's somebody's death day. "She was ill. He said that he could make her well. He was only an elder then; he was so *courteous*. And I had the best hands in the marsh. So I made him what he asked for. It was the first one, and I put everything I knew in it." She turns up her palms and looks at them. "And she got up. She walked, she ate, she called me Mama. For eleven days. Then I put my ear on her chest, to hear her sleeping."
The brazier ticks.
"I ran," the old woman says, "with her on my back. So he took the legs. He left me the hands. He's not a wasteful man."
+ [Take her hands]
    They're all needle-scars and knuckles. She lets you. "They're only hands, dear," she says; but it's a long while before she wants them back.
    ~ trait("righteous", 6)
    ~ like("granny_mei", 13)
+ ["What did you do with her?"]
    "I buried her under the plum tree by the north wall. It never flowered before that." Granny Mei sniffs. "He knows. He thinks it's interesting." So there's one tree in the whole Xuesha Sect that nobody has ever hanged anything on; and now you know why.
    ~ trait("honest", 4)
    ~ like("granny_mei", 10)
+ ["Then help me kill him."]
    She doesn't laugh. "Hark at you," says Granny Mei. "Do you know how many children have said that to me, sitting where you are?" She picks up her needle again. After a dozen stitches she says, in quite a different voice, "None. They only ever asked me how to hide."
    ~ trait("hot", 7)
    ~ like("granny_mei", 9)
    ~ setflag("mei_kill")
+ ["You've made thirty-nine since then. You could have stopped."]
    The needle stays where it is. "Yes," she says. "I could have stopped. He'd have got somebody with worse hands. I told myself that it hurt them less, the way I do it." She nods, over and over. "You go on saying that to me. Somebody ought to."
    ~ trait("honest", 7)
    ~ like("granny_mei", 3)
- -> END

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
"It's done," says Granny Mei. "I couldn't be slow any longer. He's started sending a boy to count the stitches."
It lies in her lap: a small bag of red silk, perfectly plain. You could hold it in one hand. It's just your size.
"Now listen. When he puts it in, he'll wake it with a word, and it'll do whatever he says, and so will you. That's how they work. I sewed it just as he likes it. He's been over it with a lens." She turns back the hem with her thumbnail. "He looked at the stitches. He never looked at the *thread*."
It's grey, and very fine. It is hair. It's hers.
"There's one knot that isn't his," the old woman says. "It'll sit there and wait for a word. A different word. When you say it, the whole thing comes undone, and all his nice obedience comes undone with it, all the way back up the string to him. But you've got to be the one who picks it. It must be a word he'd never say."
+ ["Soup."]
    She laughs so much that she has to be thumped on the back. "Soup," says Granny Mei, wiping her eyes with a doll's sleeve. "Nine hundred years old, and he's never once... Oh, he'll be so *cross*." She bends to the hem and whispers the word into the knot, and you see it pull tight.
    ~ trait("humble", 5)
    ~ like("granny_mei", 14)
+ ["Your daughter's name."]
    For a long time there's only the brazier. "Lian," she says, at last. "It was Lian. I haven't said it since the plum tree." She holds the knot against her lips to say it again. "There," says Granny Mei. "Now she'll be there with you. She was a terror. She'll bite him."
    ~ trait("loyal", 8)
    ~ like("granny_mei", 17)
+ ["No."]
    "No what, dear?" Then she sees. Slowly her whole face folds up into the best smile you've ever seen on it. "*No*," she repeats, savouring it. "Oh, that's right. Nobody has ever said that to him. He wouldn't know it if he heard it." And she ties it in.
    ~ trait("proud", 7)
    ~ like("granny_mei", 14)
- ~ setflag("mei_thread")
~ setflag("ally_granny_mei")
~ log("Granny Mei sewed a word of yours into the thing that was made to own you.")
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
The man at the bridge bows to you. He has a pleasant face, neatly painted. "Good morning," he says, without moving his mouth.
"Don't answer him, he gets ideas," calls a voice. An elder in red is sitting on the rail with her fingers in the air; there's a thread on every one. "I'm Chi Yao. That's Old Gao. He owed me money. We came to an arrangement." The puppet offers you its hand. "Everybody who's new has to cross my bridge, and everybody pays a toll. It's only small. I collect *secrets*. One will do."
+ [Give her a true one, a small one]
    You tell her something you've never told anyone. It isn't much; it's about a dog. She listens with her chin on her fist, and Old Gao listens in just the same way. "Oh, I'll keep that," says Chi Yao. "That one was fresh." The puppet steps aside.
    ~ trait("honest", 5)
    ~ like("chi_yao", 5)
+ [Give her a false one, and tell it well]
    You're three sentences in when the puppet starts to applaud. "The limp was good," says Chi Yao. "The uncle was too much. Never have an uncle." She flicks a finger, and the way is clear. "That's a much better toll than the truth, by the way. Anyone can bring *that*."
    ~ trait("cunning", 7)
    ~ like("chi_yao", 9)
+ ["Here's one. Your puppet's left knee is about to give."]
    Old Gao looks down. The knee goes. He sits in the road with a clatter, and Chi Yao gazes at him, and then at you. "Four elders walked past that this morning," she says slowly. "Do come and see me. Bring your eyes."
    ~ trait("calm", 4)
    ~ like("chi_yao", 8)
+ [Walk through the shallows instead]
    It's cold, and up to your waist. Behind you a slow handclap begins, two hands and then a dozen. "Now *that* I've never seen," says the voice from the bridge. "Do you always do that? Get wet, I mean, rather than owe somebody?"
    ~ trait("free", 7)
    ~ like("chi_yao", 5)
- -> END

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
Her workshop is bright and tidy, and a dozen people are standing in it who aren't people. She's giving one of them a new ear.
"I'll go first," says Chi Yao. "I'm generous. Every spring the Sect Master picks out one disciple. He's so kind to them. Better rice. A better bed. And around the first snow there's one more attendant behind his chair." She pegs in the ear. "He has eleven. He told me once that he's always wanted a set of twelve."
She holds out her hand, palm up. "Your turn. What did he say to you, at the inspection?"
+ [Tell her exactly what he said]
    She makes you repeat the last sentence. "Joints," she says. "He said *joints*?" She doesn't smile, for once. "He said that about the ninth, and I liked the ninth. Thank you. That was worth more than mine; I'll owe you the change."
    ~ trait("honest", 6)
    ~ like("chi_yao", 7)
    ~ setflag("chi_owes")
+ ["He asked about you, actually."]
    All twelve puppets turn their heads. "Did he," says Chi Yao lightly. The awl has stopped. "What did he ask?" You say that you'd need to think. She starts to laugh, low down. "You little *weasel*. I can't tell! Do you know how long it is since I couldn't tell?"
    ~ trait("cunning", 8)
    ~ like("chi_yao", 8)
+ ["Why do you want to know?"]
    "Because I want to sit in his chair," says Chi Yao, and she looks honestly surprised that she's said it. She checks the door. "Well! There's a thing. You ask a person straight out, and it simply *falls* out of them." She points the awl at you. "If you repeat that, I'll have you stuffed."
    ~ trait("honest", 4)
    ~ like("chi_yao", 5)
    ~ setflag("chi_chair")
- -> END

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
Two hall guards have you by the arms. Somebody has been in the Sect Master's records, and somebody has said that it was you. As it happens, it wasn't.
"There you are," says Chi Yao crossly from the doorway. "I've been waiting for an hour. This one was with *me*, you great turnips, all night, holding a lamp, while I did Old Gao's knees. Badly, too." Old Gao, behind her, shows them his knees.
The guards look at one another. They let go.
When they've gone round the corner, she stops smiling. "It was me, of course," she says. "In the records. I've just spent a very good lie on you. I wonder why I did that? I wonder what you'll do about it?"
+ ["Thank you. I'll remember it."]
    "Oh, don't *thank* me, it's horrible. I feel as if I'd stepped in something." But she stays there, picking at a thread. "He's got a page on you," says Chi Yao. "It's got a drawing. You ought to see how nicely he's done the hands."
    ~ trait("loyal", 6)
    ~ like("chi_yao", 7)
    ~ setflag("chi_page")
+ ["You needed someone to have seen you, too. So we're even."]
    She stops. She goes back over it: two people with a witness, for the price of one lie. "I *hadn't* thought of that," Chi Yao says slowly; and then, with delight, "Yes, I had! I must have. How clever I am. How horrid that you noticed." She sends you a puppet's hand in a box the next day. It's a compliment, apparently.
    ~ trait("cunning", 7)
    ~ like("chi_yao", 11)
    ~ setflag("chi_page")
+ ["I didn't ask you to lie for me."]
    "No," says Chi Yao. "People don't, generally. They just hang." She pats Old Gao's cheek. "Honest people are so expensive. I can never afford to keep one."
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
She has sent the others away. Only one puppet is left, on a stool: a boy with a chipped nose, in a robe a hundred years out of fashion.
"This is the ninth," says Chi Yao. "The Master threw him out. He'd got something wrong with him. I fished him up out of the marsh." She doesn't have any threads on her fingers. She holds up her bare hands, to show you. "Watch. I'm not doing this."
The puppet's head comes up a very little at a time. Its painted eyes don't move. Its mouth does.
"*Is it morning?*" it says.
"He asks me that every night," says Chi Yao. "He's still in there. I think they're all still in there. I've got a whole *houseful* of them, and I used to make them dance."
+ [Kneel down in front of him: "Not yet. Go back to sleep."]
    The head sinks down. You could swear that the shoulders ease. Chi Yao has turned to the wall, and she's very busy with a drawer. "I always tell him yes," she says into it. "I never thought of telling him that."
    ~ trait("righteous", 8)
    ~ like("chi_yao", 10)
    ~ setflag("chi_ninth")
+ ["Ask him what the Master did wrong with him."]
    "You're as bad as I am," says Chi Yao with respect. She asks. It takes until dawn, a word here and a word there. *Too warm. Would not go quiet. Somebody sewed him kindly.* You both know of only one person who sews. Chi Yao looks out of the window toward the west yard. "Well, well," she breathes. "Granny."
    ~ trait("cunning", 7)
    ~ like("chi_yao", 8)
    ~ setflag("chi_ninth")
    ~ setflag("chi_knows_mei")
+ ["Then stop making them dance."]
    You think that she'll throw you out. She looks at her bare hands, front and back. "I was so *lonely*, you see," says Chi Yao, quite simply. It's the only thing you've ever heard her say that had no hook in it. In the morning Old Gao is sitting in the sun, on the bridge, with his strings cut and a hat on.
    ~ trait("honest", 6)
    ~ like("chi_yao", 6)
    ~ setflag("chi_ninth")
+ {persona("ruthless") >= 25} ["A houseful of witnesses. We can use that." (Ruthless)]
    Her eyes narrow, and widen. Eleven behind his chair; and every one of them was in the room, every time that he's ever spoken. "They *remember*," says Chi Yao. She has begun to smile, and there isn't any joke in it at all. "Oh, you're going to be terrible. I'm so glad that I met you early."
    ~ trait("ruthless", 5)
    ~ like("chi_yao", 13)
    ~ setflag("chi_ninth")
    ~ setflag("chi_witness")
+ {persona("ruthless") < 25} [§lock:Ruthless 25§"A houseful of witnesses. We can use that."]
- -> END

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
"I've had an offer for you," says Chi Yao. She lays a scroll on the table. It has Ku Rong's seal on it. "The north hall. Six workshops. A seat at his right hand. And all I've got to do is bring you to supper at the first snow, and see that you don't get wet on the way."
Then she puts down a second paper. It's blank.
"I'm showing you both because I can't decide," she says. "I'm really very wicked. I want that hall *dreadfully*. So come along. Buy me. What have you got?"
+ ["His chair. I'll be the one who empties it."]
    "And I'd only have to wait for you to grow up, and hope that you don't die, or go soft." She taps the seal, and then the blank page. "That's a rotten bargain. I'd be betting a hall that I can have on a chair that I can't." She dips her brush. "I do *love* to gamble," says Chi Yao, and she signs the empty paper at the bottom, and leaves you to fill in the rest.
    ~ trait("proud", 6)
    ~ like("chi_yao", 10)
    ~ setflag("chi_pact")
+ ["Nothing. I thought we were friends."]
    There's a terrible pause. All down the room puppets are covering their eyes. "That's not *fair*," says Chi Yao. She has gone quite pink. "You can't just *say* that to people." She takes up the scroll with the Sect Master's seal and puts it into the stove, and stands looking into the fire with an expression of horror. "Six *workshops*," she says.
    ~ trait("honest", 7)
    ~ like("chi_yao", 15)
    ~ setflag("chi_pact")
+ ["Take the offer. Sit at his right hand. And bring me to supper on *our* day."]
    Bit by bit, her mouth falls open. "I'd have the hall," she says. "I'd have his trust. I'd be *carrying the soup*." She gets up, and walks right round the table to look at you from the back. "Who raised you? I want to send them something."
    ~ trait("cunning", 8)
    ~ like("chi_yao", 14)
    ~ setflag("chi_pact")
    ~ setflag("chi_inside")
- ~ setflag("ally_chi_yao")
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
"Sit," says Xue Lang. He has a table to himself. The rest of the mess hall is eating against the walls.
He rolls two dice in front of you. They're bone, and hand-carved, and rather fine. "I made them out of the first man who tried to kill me in my sleep. Here's the game. High number asks a question. Low number answers it, or bleeds." A knife is standing upright in the table. "It's how I make friends," he says. He thinks about it. "It hasn't worked yet."
You throw a four. He throws an eleven.
"What are you most afraid of?"
+ [Answer him truthfully]
    You tell him. He doesn't laugh. He turns the dice over a few times with one finger. "Mine's the sound of a door that somebody is trying to open quietly," says Xue Lang. You hadn't won that throw. He gets up, leaving half of his meat on the table, on your side.
    ~ trait("honest", 6)
    ~ like("xue_lang", 8)
+ [Take the knife and cut your own palm]
    You don't even look at it. A ring of blood spreads over the wood. All along the walls people have stopped chewing. "Huh," says Xue Lang. He tears a strip off his own sleeve, and throws it to you. "Most of them do the finger."
    ~ trait("proud", 7)
    ~ injure(3)
    ~ like("xue_lang", 9)
+ ["Those dice are weighted. Roll the other pair, the one up your sleeve."]
    He's very still. Then he shakes his cuff, and two more dice fall out. "Nine years," he says. "Nine years, and everyone either answered or bled. You're the first who *looked*." He seems to be trying to decide if he should stab you. He pushes the fair dice over to you instead.
    ~ trait("cunning", 5)
    ~ like("xue_lang", 9)
+ [Flip the table over]
    It's a memorable supper. Afterward the two of you are sitting with your backs to the same wall, with one good eye each. "That's not the game," says Xue Lang, spitting out a tooth. He sounds almost happy. "That's a *better* game."
    ~ trait("hot", 8)
    ~ injure(4)
    ~ like("xue_lang", 10)
- -> END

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
You open your eyes. It's the middle of the night, and Xue Lang is squatting on the end of your bed, with his chin on his knees.
"Eleven," he says. "People breathe fourteen times when they're asleep. Fifteen, if they're scared. You go down to eleven, and then you stop, and something *else* does it for you for a bit." He leans closer and sniffs. "I'm good at this. I've listened to a lot of people sleep. I could always tell which ones would still be there in the morning. I can't tell with you."
His knife is out, though he doesn't seem to be aware of it.
+ ["There's something in my chest. I don't know what it is."]
    He nods, as if you'd told him the time. "Does it want anything?" You say that it's hungry. "So's everything," says Xue Lang. He puts the knife away. "I won't tell. If he hears about it, he'll open you up to look, and then I won't get to fight you."
    ~ trait("honest", 7)
    ~ like("xue_lang", 9)
    ~ setflag("xue_seed")
+ ["Fourteen now. Shall I go on, or are you leaving?"]
    You're wide awake, and your breathing is as smooth as oil. He grins with all his teeth. "There. *That's* a person." He goes out by the window. For the next week, wherever you sleep, there's a thin line of ash across the sill; so that you'll know, you slowly realise, if anyone else comes in.
    ~ trait("calm", 7)
    ~ like("xue_lang", 7)
+ [Hit him]
    He goes off the bed backward and comes up laughing. "Fast! You were awake at eleven!" The whole dormitory is sitting up in the dark, pretending to be asleep. Nobody else ever wakes you at night again; it's possible that he's had a word with them.
    ~ trait("hot", 6)
    ~ like("xue_lang", 8)
- -> END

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
"Somebody's paid for you," says Xue Lang through your door. "Two knives, on the marsh bridge, at dusk. They offered it to me first. It was good money." There's a scrape as he sits down with his back to the wood. "I said no. I don't know why I said no. It's been bothering me all day."
"Are you coming with me?"
"I didn't say *that*," says Xue Lang. But when you go, there's a second set of steps behind you, all the way to the marsh.
+ [Walk out onto the bridge]
    They come from both ends at once, and they're good. # fight: scene_bridge
    {won:
        When you turn round, Xue Lang is sitting on the rail with his knife across his knees. It's clean. "You didn't need me," he says, a bit put out. There are three men lying on the bridge. You'd only counted two. "The other one came late," says Xue Lang, looking at the sky.
        ~ trait("proud", 4)
        ~ like("xue_lang", 9)
    - else:
        You wake up with your head on something hard. It's his boot. "They thought that you were alone," says Xue Lang. He's bleeding in several places and he's whittling something. "I told them they were wrong. It took me a while." It's a die. "You want this one?" he asks. "I got two out of him."
        ~ trait("humble", 4)
        ~ like("xue_lang", 11)
    }
+ [Find out who paid, and send them the knives back]
    It takes you till midnight, and most of a purse. An inner disciple, third bed from the door, opens his eyes to find both of his own hired blades stuck in the pillow, one on either side of his nose. Xue Lang, at the window, is shaking all over. It's laughter. You didn't know that he could do it quietly.
    ~ trait("cunning", 7)
    ~ money(-15)
    ~ like("xue_lang", 10)
+ ["Then let's not go."]
    "Not go?" says Xue Lang. It has plainly never crossed his mind. The two of you spend the evening on the kitchen roof, eating stolen dumplings, and watching two men on a far-off bridge get rained on. "They look so *sad*," he says, amazed.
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
"I was picked, once," says Xue Lang. He's leading you down a stair that you never knew was there. The walls are wet. It's not water. "Seven years ago. Better rice. A better bed. I bit through the strap." He holds up his left arm, and you see the scar go all the way round it, like a bracelet. "He wasn't even angry. He said, *Too much noise in it.* I've been making noise ever since."
At the bottom there's an iron door. Something on the other side of it is walking up and down.
"That's the one he tried after me," says Xue Lang. "He never finished it. He keeps it. I come down here sometimes. I've never gone in."
+ [Go in with him]
    The thing turns round. It has half a face, and it used to be somebody. # fight: scene_cellar
    {won:
        It lies quiet at last. Xue Lang gets down on his knees in the wet and shuts the one eye with his thumb. "Bo," he says. "His name was Bo. He slept by the door." You've never seen Xue Lang's hands be careful before.
        ~ trait("righteous", 5)
        ~ like("xue_lang", 14)
        ~ setflag("xue_bo")
    - else:
        He drags you out by the collar and gets the door shut with his back. You both slide down it. On the other side the steps begin again, up and down, up and down. "He remembered me," says Xue Lang. "Did you see? He went for you, and went *round* me." He puts his forehead on his knees.
        ~ trait("hot", 4)
        ~ like("xue_lang", 10)
    }
+ ["What was his name?"]
    He doesn't answer for so long that you think he has forgotten how. "Bo," says Xue Lang. The steps behind the door stop. He looks at the door. "Bo?" he says again, louder. Something scratches on the iron, low down, where a hand would be if you were sitting on the floor. He sits down there on his side. When you leave he's still talking, in a rusty sort of voice, about dumplings.
    ~ trait("righteous", 7)
    ~ like("xue_lang", 15)
    ~ setflag("xue_bo")
+ ["Why are you showing me this?"]
    "Because you've got the good rice," says Xue Lang. "Haven't you? Since last week." You have. You'd thought that it was a kitchen mistake. "Bite the strap," he says. "It's leather. Go for the stitching."
    ~ trait("calm", 4)
    ~ like("xue_lang", 8)
    ~ setflag("xue_strap")
+ ["It's broken. Leave it. Let's go."]
    "Yeah," he says after a moment. "That's what he said about me." He goes up the stairs ahead of you, making a good deal of noise.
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
He wants to see you at the plum tree by the north wall. He's washed. It's alarming.
"I thought it through," says Xue Lang. "I'm not good at it, so it took me a month. There were forty of us. I'm what's left. I always reckoned that was because I was the strongest." He kicks at the snow. "But it was because I never opened the door. When they knocked. I used to hear them, and I'd hold it shut."
He takes out the dice, the fair pair, and puts them down on the root of the tree.
"So. When he comes for you, are you going to knock?"
+ ["Yes."]
    He nods. He's breathing as if he'd been running. "All right," says Xue Lang. "Then I'll open it." He thinks it over, looking for the catch. "I'll *hate* it," he adds.
    ~ trait("honest", 6)
    ~ trait("humble", 3)
    ~ like("xue_lang", 16)
+ ["No. I'll be on your side of the door, holding it with you."]
    He turns that round and round. You can see him try to picture it: a door, a hand on it, and, next to that hand, another. "That's not..." he says. "Nobody did it like that." And then, roughly, "You'd have to sleep further from the door. You're no good in the mornings."
    ~ trait("loyal", 8)
    ~ like("xue_lang", 17)
+ ["When he comes for me, I'm going to need somebody loud."]
    It starts in his chest, and it takes some time to get out: a howl, a real one, head back, that brings down the snow from the plum tree and sets every dog in the marsh going. Lamps come on in the great hall. "Like *that*?" says Xue Lang, hoarse, and shining with joy.
    ~ trait("hot", 7)
    ~ like("xue_lang", 15)
    ~ setflag("xue_loud")
- ~ setflag("ally_xue_lang")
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
Forty new disciples stand in a row on the black stone, and the Sect Master walks along it. He doesn't speak. Now and then he stops and lifts somebody's hand, or turns a chin to the light, and behind him a clerk makes a mark.
Eleven attendants follow him, in step. Not one of them blinks.
He stops in front of you. He looks for longer than he's looked at anyone.
"Bend your arm," says Ku Rong. His voice is quite soft. "Slowly. Now the wrist. Yes." He is close enough that you can smell him: cedar, and cold iron, and nothing else, nothing at all that's alive. "Who made you?"
+ ["My parents, Sect Master."]
    "No," he says after a moment. He isn't contradicting you. It's more as though he'd tasted something. "Not only they." The clerk's brush has been still for some time. Ku Rong nods to him, and he makes three marks.
    ~ trait("honest", 4)
    ~ like("ku_rong", 5)
+ [Bend the arm badly, as if it had been broken once]
    "An old injury," says the Sect Master. He takes your elbow between his finger and thumb. "Which you acquired," he goes on, "just now." The corner of the clerk's mouth twitches, and the clerk goes grey with fright at it. "Do not spoil the line of it again," says Ku Rong. "It's a good arm."
    ~ trait("cunning", 5)
    ~ like("ku_rong", 4)
+ [Look past him, at the attendants, and count the ones whose chests move]
    None. He follows your eyes. "You are the first one in this row to look at them," says Ku Rong. "The others are looking at me, because they're afraid of me. How many breathe?"
    "None, Sect Master."
    "Look again tomorrow," he says, and passes on.
    ~ trait("calm", 6)
    ~ like("ku_rong", 7)
+ ["Nobody made me. I'm not a chair."]
    The entire row stops breathing. "No," agrees Ku Rong. He considers the word. "A chair can be replaced." It might, just possibly, have been a joke. No one will ever be sure.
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
You turn round, and he's there. There was no step and no door. He's looking at your blanket.
"Sit down," says the Sect Master. "I ask everybody one question in their first year. I find it saves time later." He stays on his feet. "What do you fear?"
You think about what a man like him might do with the answer.
+ ["Being used up."]
    "Yes," he says. "It's the correct fear. Most of them say *pain*." He turns your cup until the handle's straight. "I'll tell you a thing in return. Nothing here is used up. I waste nothing. I've thirty-nine of them, and I remember where each one goes."
    ~ trait("honest", 6)
    ~ like("ku_rong", 6)
+ ["You, Sect Master."]
    "No, you don't," says Ku Rong. "You're afraid of what I will do. It isn't the same. The one who fears me runs. The one who fears what I will do *watches*." You have been watching his hands. He puts them slowly back into his sleeves. "Good," he says.
    ~ trait("humble", 3)
    ~ like("ku_rong", 5)
+ {persona("cunning") >= 25} ["Dogs." (Cunning)]
    For the next three weeks dogs are everywhere: outside your door, along the path to the hall, asleep on your doorstep. You're terrified of them. You put on a wonderful show. Every one of those dogs learns to love you, and not one of them, in all the time that it matters, will ever bark.
    ~ trait("cunning", 5)
    ~ like("ku_rong", 4)
    ~ setflag("kurong_dogs")
+ {persona("cunning") < 25} [§lock:Cunning 25§"Dogs."]
+ ["What do *you* fear?"]
    There isn't a sound anywhere. Then the Sect Master does something unexpected, and sits down. He gives it real thought. "Noise," says Ku Rong. He seems interested to hear it. When you look up, the place where he was sitting is empty, and it isn't even warm.
    ~ trait("proud", 5)
    ~ like("ku_rong", 7)
    ~ setflag("kurong_noise")
- -> END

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
"You may ask questions," says Ku Rong, "if they're good."
It's a long, cool, quiet room. They sit, or stand, or lean on the sills in the grey light: a girl reading, two men at a weiqi board, an old woman with a cat. None of them moves. The cat doesn't either.
"The world is loud, and it rots," the Sect Master says. "I had a brother who sang. In four days he was black. I was seven. I thought: this is badly made." He moves one stone on the board. Presumably it's been that side's turn for a century. "These don't rot. They don't quarrel. They're never lonely. I've never understood why people weep in here."
+ ["Do they know that they're here?"]
    It takes him some time to answer. "I had not found that a useful question," says Ku Rong. He's looking at the girl with the book. "She turned a page, once," he says. "In the ninth winter. I assumed a draught."
    There are no windows on that side.
    ~ trait("righteous", 5)
    ~ like("ku_rong", 4)
    ~ setflag("kurong_page")
+ ["Your brother. What did he sing?"]
    The Sect Master opens his mouth. Nothing comes out. He stands like that, with his lips a little apart, a tall man in black among his quiet people, for so long that you wonder if you should call someone.
    "I don't recall," he says at last. He doesn't show you any more of the gallery.
    ~ trait("honest", 4)
    ~ like("ku_rong", 2)
    ~ setflag("kurong_brother")
+ [Walk along the row and look at the joins]
    Wrists, neck, behind the knee: the seams are finer than a hair. On every one of them, the last stitch is a tiny plum blossom, on the inside, where he'd never see it unless he bent down. You straighten up. "Very fine work, Sect Master," you say.
    "Yes," says Ku Rong. "I'm fortunate in my seamstress."
    ~ trait("calm", 6)
    ~ like("ku_rong", 7)
    ~ setflag("kurong_blossom")
- -> END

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
They've moved your seat. It used to be at the end of the ninth bench. Now it's on the dais, on a small black stool, to the left of the Sect Master's chair. Three hundred disciples are looking at you with something that you take for envy. After a while you see that it's pity.
"Eat," says Ku Rong. The rice is excellent. In all the time you've been here you have never seen him eat. "You sleep well? You're not in any pain? You must tell me at once if you're in pain. It leaves marks in the grain."
On the other side of him are the eleven. Beside the eleventh there's a space, just wide enough.
+ [Eat it all, and ask for a second bowl]
    A rustle goes through the hall. "Appetite," notes the Sect Master with approval. At the very back Xue Lang has put down his chopsticks. When your eyes meet, he bares his teeth, and bites slowly on nothing. *The stitching.*
    ~ trait("calm", 5)
    ~ like("ku_rong", 6)
+ [Give the bowl to the nearest hungry disciple]
    She doesn't dare to take it. You put it in her hands. "Unnecessary," says Ku Rong.
    "I'm not hungry."
    "Then it was not a gift," he says, "but a disposal." He thinks about it. "But she'll remember it as a gift. How inefficient." The next day everybody on the ninth bench has the good rice. It's impossible to say what he means by it.
    ~ trait("righteous", 7)
    ~ like("ku_rong", 2)
+ [Get up, walk over, and stand in the empty space]
    You can hear the torches burn. You stand between the eleventh attendant and the wall. You look straight ahead, and you don't blink. You count to a hundred. Then you turn your head and look at him.
    "Is it like this?" you ask. "It's rather dull."
    Slowly, for the first time in the memory of the Xuesha Sect, Ku Rong smiles. It's the worst thing that you've ever seen. "It fits," he says.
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
In the workshop there's a wooden stand of the kind on which one puts armour. It's new. It has been made to measure. You know the measurements.
"I don't deceive people," says the Sect Master. He's wiping a small blade that doesn't need it. "It's noisy. So. At your Foundation you'll be hard enough to work. I'll take out the core that you've built, and put in one that is better made. You will not be in pain, or afraid, or old. You'll stand at my left hand, and you'll be perfect, and that will go on for ever."
He hangs the blade up in its place in the row.
"I've done it to thirty-nine. You're the first to whom I've wanted to explain it. I don't know why that is." He looks at you: he really is asking. "Have you anything to say?"
+ ["You're lonely."]
    The lamps don't lean, and the walls don't bleed. He just stands there, among his clean tools. "That's not one of the words I use," says Ku Rong.
    "I know."
    He turns the stand a little, so that it faces the wall. "You may go," says the Sect Master. "It isn't snowing yet."
    ~ trait("righteous", 6)
    ~ trait("honest", 3)
    ~ like("ku_rong", 3)
    ~ setflag("kurong_word")
+ ["Thank you for telling me. Now I'll tell you: I'm going to stop you."]
    "Yes," he says. "That is what I'd do." There's no anger in it. He inclines his head to you, by exactly the depth that one craftsman gives another. "I'll leave the strap a little loose," says Ku Rong. "It would be of interest to see it tried properly."
    ~ trait("honest", 7)
    ~ like("ku_rong", 7)
    ~ setflag("kurong_dared")
+ [Sing something. Anything. Loudly.]
    It's a stupid song, about a goat. You sing it straight at him. A muscle jumps under his eye. Somewhere behind you in the long quiet gallery, something falls on the floor; it sounds like a book.
    "Stop," says the Sect Master. You sing the second verse. "*Stop*," says Ku Rong, and his voice has a crack right down it, and through the crack, for just a moment, you can see a very small boy.
    ~ trait("hot", 8)
    ~ like("ku_rong", -10)
    ~ setflag("kurong_noise")
    ~ setflag("kurong_song")
+ [Say nothing. Take the measuring cord off its nail, and put it in your sleeve.]
    He watches you do it. You go to the door. He doesn't call the guards. "I have others," he remarks. But you hear him, as you go up the stairs, open one drawer, and then the next one, and then the next.
    ~ trait("cunning", 6)
    ~ trait("calm", 3)
    ~ like("ku_rong", 4)
- ~ setflag("kurong_stand")
~ log("Sect Master Ku Rong showed you the stand that was made for you.")
-> END
