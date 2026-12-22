// M1b.3 part E (DESIGN/20): the Xuanji Sect's people, five scenes each. See people_qingxu.ink for the rules.
// Everybody here is an adult and the player may be fifteen: nothing in these scenes is romantic.

// ================================================================ Elder Shen Lan 沈岚
=== shen_lan_1 ===
# id: shen_lan_1
# title: The First Lesson
# trigger: person
# who: shen_lan
# scene: 1
# cg: p_shen_lan
# kind: people
Elder Shen Lan's study has one chair, and she's sitting in it. There's a board on the floor with nineteen black stones on it.
"They've given you to me," she says. "I didn't ask for you. I say so because you'll hear it from somebody, and I'd like it to have been me." She looks at you over her tea. She has ink on her chin. "That's a killing formation. One stone makes it a harmless one. Which?"
Nobody has offered you a hint, or a cushion.
+ [Take your time. Say nothing until you're sure.]
    The tea goes cold, and then the light goes. She doesn't sigh. Around the lighting of the lamps you reach out and take away the stone in the middle.
    "No," says Shen Lan. "But you looked at it for three hours before being wrong. Do you know how rare that is?" She moves over on the floor, and pats the boards next to her.
    ~ trait("calm", 6)
    ~ like("shen_lan", 8)
+ ["I don't know."]
    "Good. What don't you know?"
    It turns out that there are a great many ways not to know a thing. By midnight you've reached the bottom of three of them. She writes that down in a little book: not what you got right, but where you ran out.
    ~ trait("honest", 6)
    ~ like("shen_lan", 8)
+ [Sweep all nineteen stones off the board]
    They rattle away into the corners. "Harmless," you say.
    Shen Lan looks at the empty board. The corner of her mouth moves, exactly once. "My master hit me for that answer," she says. "Pick them up. You'll put them back from memory, and then we'll start."
    ~ trait("hot", 6)
    ~ like("shen_lan", 5)
+ ["Whichever one my wise master would choose."]
    "Oh dear," says Shen Lan. She pours you a cup of tea, as one does for a visitor, and you understand that you've been moved, very gently, a long way off.
    ~ trait("cunning", 5)
    ~ like("shen_lan", -5)
- -> END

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
You solved the Nine Gates paper this morning. You didn't tell anyone; you left it on your desk. Now your master is standing in your room with it in her hand, and she has shut the door.
"Who's seen this?"
Nobody has. She holds the corner to your lamp. You watch the best thing you've ever done curl up and go black.
"Tomorrow they'll set you the paper in the great hall," says Shen Lan. "The Patriarch likes to watch. You'll get to the sixth gate. You'll be very disappointed about the seventh." She drops the ash in your washbasin. "Be good at things, by all means. But don't be good at them where he can see."
+ ["Yes, Master."]
    You don't ask. That's what makes her stop at the door. "You should always ask," she says. "Not today. But I'll be sorry if you get out of the habit."
    At the sixth gate you put your brush down. High in the gallery somebody old sighs, and his chair is carried away. Your master is looking at her hands.
    ~ trait("loyal", 6)
    ~ like("shen_lan", 7)
    ~ setflag("shen_hidden")
+ ["What happens to the ones who are good at things?"]
    She's quiet for so long that you think she won't answer. "They're given everything they want," she says. "It's lovely to see. And then they go into seclusion with him, for guidance, and they have such peaceful faces afterward." She wipes the soot off her thumb. "Six gates. Please."
    She has never said please before.
    ~ trait("honest", 4)
    ~ like("shen_lan", 6)
    ~ setflag("shen_hidden")
    ~ setflag("shen_hint")
+ [Solve all nine, in front of everyone]
    You can't help it. The seventh gate opens like a flower, and then the eighth, and the hall gets to its feet. High up in the gallery an old man is clapping, softly, with the tips of his fingers.
    Your master claps as well. You've never seen a face so carefully empty.
    ~ trait("proud", 8)
    ~ insight(0.08)
    ~ cp(15)
    ~ like("shen_lan", -4)
    ~ like("qin_wuya", 12)
    ~ like("xiao_chengfeng", -6)
    ~ setflag("qin_impressed")
- -> END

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
Today the tea is laid for three. Nobody else has come. She pours all three cups, and she sits looking at the third.
"Wen Zhao," says Shen Lan. "He'd be forty this week. He talked with his mouth full. He cheated at weiqi, very badly, so that you'd catch him." She turns the cup until its handle points at the empty place. "He was my disciple. He was the best that I ever had. I told everyone so. I was so *proud*, you see. I told everyone."
The steam goes straight up.
+ [Move the third cup in front of you, and drink it]
    You hear her breath go in. Then she makes a sound that you would never have expected: a laugh, a wet one. "That's what he'd have done," she says. "He couldn't stand to see a full cup." She fills it again.
    ~ trait("hot", 5)
    ~ like("shen_lan", 9)
+ ["How did he die?"]
    "He didn't. That is what's so well done about it." She lowers her voice until it's hardly more than the steam. "He went up to the Patriarch's garden for a month. And he came down, and he was well, and he bowed to me, and he said *Elder Shen, how kind you have been.*" She sets down the pot. "He'd never once called me that. A week later his heart stopped. They said that it was the strain."
    ~ trait("honest", 5)
    ~ like("shen_lan", 7)
    ~ setflag("shen_wen")
+ [Sit with her, and let the tea get cold]
    You sit there until the third cup has stopped steaming. She doesn't cry. She tells you, by and by, about the time he put a frog in the Star Hall. When you go, she says, "Thank you for not being clever just now."
    ~ trait("calm", 6)
    ~ like("shen_lan", 10)
+ ["You're training me to replace him."]
    "No!" It comes out so sharply that the cups ring. She puts her fingertips on the rims to quiet them. "No. I'm training you to be *worse* than him. Can't you tell?"
    ~ trait("proud", 4)
    ~ like("shen_lan", 1)
- -> END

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
"I've brought you some very dull reading," says your master loudly, to the passage; and she hands you a scroll case. It is labelled *Drains and Gutters of the Lower Terraces*. She taps it twice. Then she sits on your floor and starts to talk about drains.
While she talks you unroll it. It is about drains for the first two feet. After that it's a map: the mountain, all its patrols and wards, and one thin red line from the back of the cold kitchens down to Cloudmist Town. The line has been rubbed out and redrawn so often that the paper has gone soft.
At the bottom she has written: *Learn it.* *Then it was about drains.*
+ [Learn it by heart, and burn it while she talks]
    She goes on about gutters for a quarter of an hour without a stumble. When the last corner's gone, she finishes her sentence, gets up, and says that she hopes you've found it useful.
    Six weeks later she stops you in the open courtyard. "Where does the north gutter go?" You tell her, down to the loose grating. Her shoulders come down by the width of a finger.
    ~ trait("calm", 5)
    ~ like("shen_lan", 8)
    ~ setflag("shen_map")
+ ["Come with me, then. Both of us, down the gutter."]
    She stops in the middle of a word. You can see that in all the times she has redrawn that line, she never once drew it for two.
    "Somebody has to stay and be surprised," says Shen Lan. She touches the top of your head, very quickly, as if it might be hot. "But I'll think about it. I will. It's a nice drain."
    ~ trait("loyal", 8)
    ~ like("shen_lan", 11)
    ~ setflag("shen_map")
+ ["I'm not running from an old man and his fish."]
    "You are fifteen kinds of idiot," says your master, in the voice she uses for drains. "So was Wen Zhao. So was I. Learn the map, and then *don't* use it. That will be just as brave, and I'll sleep."
    ~ trait("proud", 6)
    ~ like("shen_lan", 2)
    ~ setflag("shen_map")
- -> END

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
She has set out the board again: the nineteen black stones from the first day.
"I lied to you," says Shen Lan. "There isn't one stone that makes it harmless. I've looked for eleven years. That's his formation. It's under the whole mountain, and it's under your bed; it was laid so that somebody could be moved from one house into another." She doesn't say what she means by a house. She looks at your hands, your shoulders, your face. "He's waiting until yours is built. Nascent Soul, I think. He's in no hurry. He's so *fond* of you."
She holds something out to you on her palm. It's a white stone, worn smooth.
"I can't take a stone away. I can add one. It has to be put down from the inside, by the person he's trying to move into. It'll hurt them both. I've no idea if it works." Her hand isn't quite steady. "I should have told Wen Zhao. I was going to. I was waiting for a good moment."
+ [Take the white stone]
    It's heavier than it looks. It is warm from her hand.
    "Now I've told you," says your master. "Whatever comes, I've told you." And Shen Lan, elder of the Xuanji Sect, who has buried six disciples with a straight back, puts her forehead down on the edge of the board, and stays there for a while. You keep watch on the door.
    ~ trait("loyal", 6)
    ~ like("shen_lan", 12)
    ~ setflag("shen_stone")
+ ["Then we'll let him think that the house is falling down."]
    She lifts her head. You explain it to her: the cough, the trembling hand, the sixth gate and then the fifth. A treasure with a crack in it. Who'd move in?
    She starts counting on her fingers. By midnight the two of you have designed your ruin, in four stages, with symptoms. She has never looked so young. "You are a *dreadful* child," she says happily.
    ~ trait("cunning", 8)
    ~ like("shen_lan", 12)
    ~ setflag("shen_ruin")
+ ["Why didn't you go to the sect? To anybody?"]
    "I went to four people. Three of them were surprised." She lets you work out the fourth. "It's a mountain that has had the same Patriarch for a thousand years. He taught the men who taught the men who guard the door. He isn't *in* the Xuanji Sect." She closes your fingers over the stone herself. "I did ask, though. I want you to know that I asked."
    ~ trait("righteous", 6)
    ~ like("shen_lan", 9)
    ~ setflag("shen_stone")
- ~ setflag("ally_shen_lan")
~ log("Elder Shen Lan told you what the Patriarch wants you for.")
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
The training ground is white, although it's a mild morning. In the middle of the white a woman is doing one cut, over and over again. When she stops, it's because you're standing on the edge of her frost.
"This hour is mine," says Bai Ruxue. "It has been mine for nine years." She looks at your sword. "Is that how you hold it, or are you handing it to someone?"
+ ["Show me."]
    She does. You draw, and the cold comes at you like an opened door. # fight: scene_ice
    {won:
        There's a line of thawed grass across her circle, about a hand long. She crouches and looks at it as if it were an insect that she hadn't known lived here.
        "Come at this hour," says Bai Ruxue. "Stand there. Don't talk."
        ~ trait("proud", 4)
        ~ like("bai_ruxue", 9)
    - else:
        You're lying on your back, and your eyelashes have frozen. "You didn't step back," she says from somewhere above you. "It was the wrong decision, and you made it all the way through. Come tomorrow. Bring a hat."
        ~ trait("hot", 4)
        ~ like("bai_ruxue", 8)
    }
+ [Step back off the frost, bow, and watch from the wall]
    You watch four hundred cuts. At the end of them she wipes her blade. "What did you see?"
    "The last hundred were quieter."
    She thinks about that. "Yes," she says. "You may stand closer tomorrow."
    ~ trait("calm", 6)
    ~ like("bai_ruxue", 8)
+ ["Nine years, and still only the one cut?"]
    Somewhere behind you a disciple drops his broom. "Yes," says Bai Ruxue, after consideration. "It's nearly right." She isn't offended. You realise that she has simply answered your question, and that she's gone back to work.
    ~ trait("proud", 5)
    ~ like("bai_ruxue", 2)
- -> END

=== bai_ruxue_2 ===
# id: bai_ruxue_2
# title: The Sword She Won't Lend
# trigger: person
# who: bai_ruxue
# scene: 2
# gap: 45
# layer: 3
# cg: p_bai_ruxue
# kind: people
There are two swords on Bai Ruxue's wall. One is hers. The other one is plain, with a chipped guard and a cord in a cheerful, ugly yellow.
Your own blade broke this morning; it was bound to. You've come to ask for the loan of one, and your eyes have gone to the yellow cord.
"Not that," she says. The water in the vase has a skin of ice. "It isn't mine to lend. The person it belongs to hasn't come back for it."
+ ["Then I'll wait until they do."]
    She looks at you sharply, to see if you're being clever. You aren't. "He won't," says Bai Ruxue. It's possible that she has never said so out loud. She takes her own sword from the wall, and holds it out to you by the blade. "Bring it back dry."
    ~ trait("loyal", 5)
    ~ like("bai_ruxue", 10)
+ ["Whose is it?"]
    "Wen Zhao's. He chose that cord because I said it was hideous." She sets the vase straight. It was straight. "Elder Shen's last disciple. We trained together at this hour. That's why I need all of it: half of it's his."
    ~ trait("honest", 5)
    ~ like("bai_ruxue", 7)
+ [Say nothing, and tie the loose end of the yellow cord]
    It's been coming undone for years. You do it with a flat knot, and a second, and step back. She doesn't stop you. She stands looking at the knot for so long that you let yourself out.
    The next day there's a sword outside your door, wrapped against the damp.
    ~ trait("calm", 6)
    ~ like("bai_ruxue", 10)
+ ["He's dead, Senior Sister. A sword's a sword."]
    "Yes," she says. "He is, and it is." The door has closed, and you're on the other side of it, and there's frost all round the frame.
    ~ trait("ruthless", 6)
    ~ like("bai_ruxue", -9)
- -> END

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
Someone is sitting on the roof opposite your window. The tiles around her are white.
"I'm not watching you," says Bai Ruxue when you climb up. She moves her scabbard so that there's room. From here you can see your own door, and, beyond it, across the whole dark valley, one small gold light: the Patriarch's garden.
"I'm watching who comes from there to here," she says. "Eight nights. Twice it was a servant, with a gift. Once it was nobody. The gravel moved, and there was nobody on it."
+ [Watch with her until morning]
    You don't talk. About the fourth hour, down on the path, the gravel moves. Her hand closes on your wrist, cold as a well chain. Nobody walks up to your door. Nobody stands there for a hundred breaths. Nobody goes away.
    "Now you've seen it as well," says Bai Ruxue. She sounds, very slightly, less alone.
    ~ trait("calm", 5)
    ~ like("bai_ruxue", 10)
    ~ setflag("bai_watch")
+ ["Why are you doing this for me?"]
    "I'm not. I'm doing it for the person who slept in that room before you." She thinks this over, because she's honest. "At first," she adds.
    ~ trait("honest", 5)
    ~ like("bai_ruxue", 7)
+ [Jump down, and stand on the gravel]
    You hear her hiss your name. You stand there in your bare feet, in the middle of the path, and the gravel stops moving about an arm's length in front of you. It's a warm night. You can smell fish food, and very old silk. Then the pebbles go away again, quicker than they came.
    "You're mad," says Bai Ruxue on the roof. It's the warmest thing that she's ever said to you.
    ~ trait("hot", 8)
    ~ like("bai_ruxue", 9)
    ~ like("qin_wuya", -4)
    ~ setflag("bai_watch")
- -> END

=== bai_ruxue_4 ===
# id: bai_ruxue_4
# title: The Seventh Disciple
# trigger: person
# who: bai_ruxue
# scene: 4
# gap: 60
# layer: 7
# like: 0
# cg: p_bai_ruxue
# kind: people
"Hit me if you want to," says Bai Ruxue. "When I've finished."
She's kneeling, very straight. Her sword is on the floor between you, with the hilt on your side.
"I'm the seventh disciple. After Wen Zhao, the Patriarch asked for me. My meridians are ice; it doesn't suit him. He was very nice about it." She breathes in. "He asked if I knew of anyone who might suit him better. I'd heard that there was a gifted child in the lower valley. I said so. I was twenty, and I was *glad*. It wasn't going to be me."
"That was you," she says. "I told him about you. {start == "xuanji": They came for you within the month.|He's had somebody looking for you ever since. It isn't an accident that the door of this sect was open to you.}"
+ [Pick up the sword, and give it back to her]
    She doesn't take it. You have to put it into her hands and close her fingers on it. "That isn't what's supposed to happen," says Bai Ruxue. Her voice has cracked down the middle, like river ice. "You're supposed to be angry."
    "I am. Get up. It's nearly your hour."
    ~ trait("righteous", 8)
    ~ like("bai_ruxue", 15)
    ~ setflag("bai_told")
+ ["You were afraid. So am I."]
    She stares at you. It takes some time for her to find the other thing that her face can do. "I have never been afraid," she says; and then: "I have been afraid every day for eight years." She laughs, one startled breath of it. It smokes in the cold.
    ~ trait("honest", 7)
    ~ like("bai_ruxue", 13)
    ~ setflag("bai_told")
+ [Hit her]
    She doesn't move out of the way. It hurts your hand a good deal. "Again," says Bai Ruxue, but you've found that you don't want to; and the two of you sit there on the cold floor, she with her split lip and you with your knuckles in the snow she has made for you.
    ~ trait("hot", 8)
    ~ like("bai_ruxue", 7)
    ~ setflag("bai_told")
+ ["Then you owe me a life. I'll tell you when I want it."]
    "Yes," she says at once. She's relieved: you can see it. Somebody has finally given her the bill. "That is correct. I'll wait."
    ~ trait("ruthless", 6)
    ~ like("bai_ruxue", 6)
    ~ setflag("bai_told")
    ~ setflag("bai_debt")
- -> END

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
She comes in without knocking, and she's in white from head to foot. It takes you a moment to see that it's the robe of the Patriarch's own guard.
"He offered. I accepted. An hour ago." She speaks quickly and without any expression. "I'll stand at his door. I'll carry his cup. I shall know the day before he sends for you, and I'll know which wards are down. In exchange I'll have to be his, in front of everyone, and in front of you. I'll have to be good at it. I'm not good at lying. I practised on the way here. I told a tree that I hated you."
"How did it go?"
"The tree believed me," says Bai Ruxue. She seems upset about it.
+ ["Then I'll hate you, too. Loudly. It'll help."]
    You have it out in the main court at noon, and it's magnificent. You call her a frozen lapdog. She calls you a jar with a crack in it, and freezes your shoes to the flagstones. Elders come out to watch.
    As she turns away her sleeve brushes yours, and something small drops into your hand: a wooden rabbit, off the pommel of a child's sword.
    ~ trait("cunning", 7)
    ~ like("bai_ruxue", 13)
    ~ setflag("bai_spy")
+ ["Don't. If he catches you, there'll be two empty rooms."]
    "There have been six empty rooms," says Bai Ruxue. "I'd like to stop counting them. That's all. It isn't noble." But she stands there a moment longer. "No one's ever told me *don't* before," she says. "They only tell me *well done*."
    ~ trait("righteous", 5)
    ~ trait("loyal", 4)
    ~ like("bai_ruxue", 14)
    ~ setflag("bai_spy")
+ ["How do I know that you aren't really his?"]
    She draws, and you've no time to move. The yellow cord is lying on your table, cut from its hilt. "Keep it," she says. "I don't leave that with people." And she goes, in her white robe, across the dark court, to the wrong side.
    ~ trait("honest", 4)
    ~ like("bai_ruxue", 8)
    ~ setflag("bai_spy")
- ~ setflag("ally_bai_ruxue")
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
There's one cushion left in the lecture hall, in the second row. You sit down on it. The hall goes quiet, from the front to the back.
"How charming," says a voice. The young man in gold trim, standing over you, has a crowd at his shoulders and a smile that he has plainly practised. "That one's mine. It's been mine for ten years; there's a dent. But they do tell me that everything of mine is yours now. The cushion. The elders' hopes. Shall I fetch you my slippers?"
Xiao Chengfeng, the golden disciple. He bows, wonderfully low.
+ ["Yes, please. Are they warm?"]
    There's a frightful silence. Then somebody at the back snorts, and Xiao Chengfeng's smile slips and shows you, just for an instant, a real one. "Oh, you're *awful*," he says. The next morning there's a pair of slippers on the cushion. One of them has a frog in it.
    ~ trait("proud", 6)
    ~ like("xiao_chengfeng", 8)
+ [Get up, give him the cushion, and sit on the floor]
    He sits down. He's won. He fidgets through the whole lecture as if the thing were stuffed with thistles, and at the end of it he says, without turning his head, "If you do that again, I'll scream."
    ~ trait("humble", 6)
    ~ like("xiao_chengfeng", 2)
+ [Move over. There's room for two if neither of you breathes.]
    You sit through two hours on *The Eight Errors of the Outer Ring*, shoulder against shoulder, each with half a cushion. Around the fifth error he mutters, "There are nine." "Ten," you mutter back. He looks at you sidelong. You can hear him counting.
    ~ trait("calm", 4)
    ~ like("xiao_chengfeng", 7)
+ ["It's a cushion. Grow up."]
    "I have," says Xiao Chengfeng. "I'm twenty-nine. That *is* the trouble." He says it so lightly that everyone laughs, and it's only afterward that you wonder about it.
    ~ trait("honest", 5)
    ~ like("xiao_chengfeng", 0)
- -> END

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
"A demonstration," announces the elder, "of the Turning Wheel formation, by two of our best." He means Xiao Chengfeng, and he means you, and he means that he'd like to see blood.
The two of you stand in chalk circles in front of the entire hall. "We could make it dull," says Xiao Chengfeng, hardly moving his lips. "Nine passes, a draw, and home for lunch. Or I could find out whether they threw me away for something."
+ ["Find out."]
    "Thank you," he says, and he means it. The chalk catches fire. # fight: scene_lecture
    {won:
        He's on one knee in the smoke, looking at the place where his guard was. Then he looks up at the gallery. You see him see that no one up there is looking at him. They're all looking at you.
        "Well," says Xiao Chengfeng softly. "It wasn't for nothing, at any rate."
        ~ trait("proud", 4)
        ~ like("xiao_chengfeng", 5)
    - else:
        The hall roars. He helps you up with a flourish and holds your arm in the air, as though you had won. "I had to use the seventh form," he says into your ear, savagely cheerful. "I was saving that for somebody *important*. Do you know what you've cost me?"
        ~ trait("humble", 3)
        ~ like("xiao_chengfeng", 8)
    }
+ ["Lunch."]
    It's the most beautiful fake that anyone has ever seen. You both nearly die, twice. The elder weeps. At lunch Xiao Chengfeng laughs so hard that he has to put down his bowl. "The *limp*," he says. "Where did you get that limp?"
    ~ trait("cunning", 7)
    ~ like("xiao_chengfeng", 9)
+ ["Teach me the Wheel instead. Let them watch that."]
    He looks quite blank. Then he takes the chalk out of your hand, turns his back to the gallery, and explains the thing to you as if there were nobody there, and it's the best lecture that the hall has heard in years. The elder tries to interrupt. Two hundred disciples tell him to hush.
    ~ trait("humble", 5)
    ~ insight(0.06)
    ~ like("xiao_chengfeng", 10)
- -> END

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
Something heavy falls on your roof and swears in verse.
Xiao Chengfeng is lying on the tiles with a jar on his stomach. "My place," he explains, waving at the sky, your room and you. "I lived here. Did they tell you that? I had that window. He used to send me *pears*."
"Who did?"
"The Patriarch. Every new moon. He'd hold my wrist, and he'd say, *Such a colour!*" He imitates it perfectly, and it raises the hair on your arms. "Then one spring he held it, and he didn't say anything. And there weren't any more pears. I trained till I bled. I thought that I'd done something *wrong*." He tips the jar up. It's empty. "What do you have that I haven't got?"
+ ["I don't know. But I think you were lucky, not unlucky."]
    He laughs; and then he turns his head and looks at you, and he's a good deal less drunk than he was. "Say that again," says Xiao Chengfeng, "slowly." You don't have to. You can see him going back over it: the pears, the wrist, and the names of the ones who went on getting pears.
    ~ trait("honest", 7)
    ~ like("xiao_chengfeng", 10)
    ~ setflag("xiao_pears")
+ [Take the jar away and cover him with your blanket]
    "Don't be *nice*," he says, outraged, and falls asleep. You sit on the edge of the roof so that he can't roll off it. In the morning he's gone. He has mended the broken tile, and he's signed it.
    ~ trait("righteous", 5)
    ~ like("xiao_chengfeng", 9)
+ ["A better root, a better master, and half your talk."]
    There's a pause. "Two out of three," says Xiao Chengfeng to the stars. "I'd give you the talk." He rolls off the roof, lands on his feet by sheer habit, and walks away with great dignity in the wrong direction.
    ~ trait("proud", 7)
    ~ like("xiao_chengfeng", -2)
- -> END

=== xiao_chengfeng_4 ===
# id: xiao_chengfeng_4
# title: His Test Results
# trigger: person
# who: xiao_chengfeng
# scene: 4
# gap: 60
# layer: 7
# cg: p_xiao_chengfeng
# kind: people
"I've committed a small burglary," says Xiao Chengfeng, "in the archive. I wanted to see my own file. One does."
He spreads the papers on your floor. There's his Testing Stone sheet, from when he was twelve. There are his marks for every year, and they're splendid. And there's a second set of pages, in another hand, that he has never seen before. They don't list what he knew. They list how wide his meridians were, how many breaths his heart took, and the shape of his bones.
On the last page there's one line. *Closes at the shoulder. Will not take the weight. Release him.*
"Release," says Xiao Chengfeng. "It's a word one uses about fish."
Under his file there's another. He hasn't opened it. It has your name on it.
+ [Open it, together]
    It's longer than his. It's much, much longer. There are drawings. On the last page there isn't any line at all, just a date for the next measurement, and after that another date, and another, on and on, in a patient hand, for fifty years.
    He reads it to the end. Then he does something remarkable: he takes your file, tears out one page, and with his beautiful handwriting puts another in its place. *Shoulder doubtful*, it says.
    "There," says Xiao Chengfeng. "Now we're both rejects."
    ~ trait("loyal", 5)
    ~ like("xiao_chengfeng", 14)
    ~ setflag("xiao_file")
+ ["Burn it. Both of them."]
    "He'll only measure you again," he says, but he's already holding the lamp. You watch twelve-year-old Xiao Chengfeng turn into smoke. "I was such a *pleased* little boy," he says.
    ~ trait("hot", 6)
    ~ like("xiao_chengfeng", 9)
    ~ setflag("xiao_file")
+ ["Put them back exactly as they were. He mustn't know we know."]
    He thinks about it, and nods slowly. "You've got a horrible sort of mind," he says with respect. "I always thought it was only marks you were beating me at." He even remembers which way the string was tied.
    ~ trait("cunning", 7)
    ~ like("xiao_chengfeng", 8)
    ~ setflag("xiao_file")
+ ["So you were never good enough, after all."]
    He takes it without blinking. He's had practice. "No," says Xiao Chengfeng. "And *you* are. I hope you'll be very happy together." He takes your file with him when he leaves.
    ~ trait("ruthless", 7)
    ~ like("xiao_chengfeng", -20)
- -> END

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
He has picked a spot behind the waterfall, where nobody can hear and it's impossible to look elegant. He's soaked. He's holding a small paper parcel over his head.
"I've written a speech," shouts Xiao Chengfeng, "but it's *wet*." He throws it over his shoulder. "The short version! I'm not going to be your friend! I've hated you since the cushion, I've put a lot of work into it, and I'm not going to waste it!"
"All right!" you shout.
"But nobody's going to *wear* you!" yells the golden disciple of the Xuanji Sect. "I want to beat you, and it has got to be *you* in there! Is that clear?"
He holds out the parcel. It has a pear in it.
+ [Eat half of the pear, and give him the other half]
    You stand under the waterfall and eat a pear. It's rather a good one. "I bought it," he says. "In a market. With money. It's just a pear." He looks as if he might start to laugh, or something else. "Do you know, I haven't been able to eat one for six years."
    ~ trait("loyal", 6)
    ~ like("xiao_chengfeng", 15)
+ ["When it comes to it, I'll need someone he isn't watching."]
    "Nobody watches me!" he shouts, with bitter triumph. "I'm *released*! I can walk into any room on this mountain, and they talk right through me!" He stops. You see him hear what he just said. A slow and truly wicked smile spreads over Xiao Chengfeng's wet face.
    ~ trait("cunning", 6)
    ~ like("xiao_chengfeng", 12)
    ~ setflag("xiao_ghost")
+ ["Beat me now. Get it over with."]
    "Not while you're worried!" He's appalled. "What do you take me for? I want you at your *best*! I want you smug!" He points at you with a dripping sleeve. "So stay alive, and be unbearable, and I'll see you at Core Formation!"
    ~ trait("proud", 6)
    ~ like("xiao_chengfeng", 13)
- ~ setflag("ally_xiao_chengfeng")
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
You've got lost, and the garden you've got lost in is very beautiful. An old man in a plain robe is throwing crumbs into a pond.
"Ah, you'll be the new one," he says. "Sit, sit. I'm only the gardener." There's a red sun embroidered on the cushion behind him, and a guard at every gate, and he's enjoying himself so much that it would be rude to notice.
"See that big gold fellow? I've had him for two hundred years. Not the same fish, of course. When he gets old and slow, I pick out a strong young one, and I give him the name." He dusts off his fingers. "He never seems to mind. It's a great honour, for a fish."
+ [Bow to the ground. "Patriarch."]
    "Oh, you've spoiled it," he says, not at all cross. He makes you get up; he brushes the gravel from your knees himself. His hands are thin and dry and remarkably strong. "Sharp eyes. Good knees. What a pleasure you're going to be."
    ~ trait("humble", 5)
    ~ like("qin_wuya", 5)
+ ["Does the fish know?"]
    The crumbs stop falling. He turns all the way round to look at you, and the whole of his kind old face is lit up with interest.
    "Do you know," says Patriarch Qin Wuya, "in eleven hundred years nobody has asked me that?" He considers it. "No," he says. "I'm very careful that it doesn't."
    ~ trait("honest", 5)
    ~ like("qin_wuya", 6)
    ~ setflag("qin_fish")
+ [Play along. Ask the gardener about his roses.]
    He tells you about the roses. He knows a great deal about grafting: how you cut the young stock low, while it's strong, and bind the old wood to it; and how in a year or two you can't tell where the one ends. "People weep for the stock," says the gardener. "But look at the *rose*."
    ~ trait("cunning", 5)
    ~ like("qin_wuya", 6)
+ [Say you're expected elsewhere, and go]
    "Of course you are! The young are always expected." You look back from the gate. He's still smiling at you, and his hand's still moving, and the crumbs are falling on the path. The fish have all gone to the other side of the pond.
    ~ trait("free", 5)
    ~ like("qin_wuya", 0)
- -> END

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
The Patriarch visits the dormitories at every new moon. It's a famous kindness. He carries a basket of pears and he remembers everyone's mother.
He comes to your room last. "Give me your hand, child," he says. Three fingers settle on your wrist, light as moths, and he shuts his eyes.
You feel him look. It isn't like a healer's looking. It's like somebody walking through the rooms of a house, opening the cupboards, trying the floors. He goes from your wrist to your elbow and your shoulder. He's heading for the middle of your chest, where the seed is.
+ {attr("qi_control") >= 20} [Stir your qi, and make the floors creak (Qi Control 20)]
    You let a meridian flutter; you let another one drag. The fingers pause. "Tsk," says the Patriarch gently. "A touch narrow, here. You've been overdoing it." He has turned back at the shoulder. He gives you two pears.
    ~ trait("cunning", 5)
    ~ like("qin_wuya", 2)
    ~ setflag("qin_fooled")
+ {attr("qi_control") < 20} [§lock:Qi Control 20§Stir your qi, and make the floors creak]
+ [Hold still, and let the seed deal with it]
    He opens the last door. You feel him lean in.
    Something in there leans back.
    The Patriarch's eyes come open. For a heartbeat he looks every day of his eleven hundred years. He takes back his hand and looks at the fingertips, which have gone grey. "Well, well," he whispers. "Somebody has been here before me." He doesn't seem discouraged. He looks like a man who's found that the house has a cellar.
    ~ trait("calm", 5)
    ~ like("qin_wuya", 12)
    ~ setflag("qin_mark")
+ [Pull your hand away]
    "Ticklish," you say.
    "So was my last disciple!" He laughs until he coughs. When he's gone there are three small marks on your wrist, as pale as rice. They don't hurt. They don't wash off either.
    ~ trait("hot", 5)
    ~ like("qin_wuya", -2)
    ~ setflag("qin_mark")
- -> END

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
"My children," says the Patriarch, and lifts the lamp.
They run the length of the hall on both sides, each in a gold frame: young men and women in the robes of the sect, one for every generation. A hundred years, and another hundred. "Every one of them came to me for guidance. Every one was so *promising*." He strolls beside you with his hand tucked under your arm. "I never forget a face."
You look at the faces. They have different noses and different chins. It takes you half the hall to see what's wrong. From the second frame on, whoever they were, they're all standing in the same way: weight on the left foot, thumb tucked into the belt. The Patriarch is standing like that now.
The last frame is empty.
+ ["They all stand like you."]
    You hear him breathe out slowly through his nose. "I expect they admired me," says the Patriarch. After a moment he takes his thumb out of his belt. He looks down at it, as though it had spoken out of turn.
    ~ trait("honest", 6)
    ~ like("qin_wuya", -3)
    ~ setflag("qin_portraits")
+ ["Who's the empty one for?"]
    "Now, now. That would be telling." He squeezes your arm. "But I had it made last spring. It took the carver the whole winter. I told him, *a little taller*."
    ~ trait("calm", 4)
    ~ like("qin_wuya", 6)
    ~ setflag("qin_portraits")
+ [Admire the frames, and count the steps to the nearest door]
    Twenty-two, and two guards; but the third window has a broken catch. You say how fine the gilding is. "What a good eye you have," the old man says. He's not looking at the frames. "Do you know, I used to have weak eyes. They were such a trial. And then one day they were better."
    ~ trait("cunning", 6)
    ~ like("qin_wuya", 5)
    ~ setflag("qin_portraits")
- -> END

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
Two servants carry it in: a bronze mirror as tall as you are, on a stand of carved clouds. There's a note. *Every young person should see themselves as I see them. Q.*
It's a very good mirror. It shows the room, the window and you. You raise your hand, and it raises its hand. You turn to go, and in the corner of your eye it is, you think, a very little late.
At night you wake up. You're lying with your face to the wall. In the mirror you're lying with your face to the room.
+ [Hang a cloth over it]
    You sleep well. In the morning the cloth is on the floor, folded, with the corners neatly matched.
    ~ trait("calm", 4)
    ~ like("qin_wuya", 0)
    ~ setflag("qin_mirror")
+ [Break it]
    It takes a bench. The pieces show a hundred ceilings; and in one of them, for as long as it takes to blink, an old man lifts his eyebrows. A new mirror arrives before noon. *Clumsy hands!* says the note. *They will improve.*
    ~ trait("hot", 7)
    ~ like("qin_wuya", -5)
+ [Teach the mirror bad habits]
    You start to stoop in front of it. You cough. You drop things with your left hand. You practise a small tremor and go to bed early, and night after night the mirror takes it all in.
    At the next new moon the Patriarch doesn't bring pears. He brings medicine, and he looks thoroughly worried, as you might look at a crack in a wall you'd just paid for.
    ~ trait("cunning", 8)
    ~ like("qin_wuya", -2)
    ~ give("healing_pill", 1)
    ~ setflag("qin_fooled")
+ {persona("proud") >= 25} [Look yourself in the eye, and say: "This one is taken." (Proud)]
    You both say it. Its lips are, for the first time, exactly in time with yours. Then the thing in the mirror looks down first.
    In the garden across the valley, somebody drops a bowl of crumbs.
    ~ trait("proud", 5)
    ~ insight(0.06)
    ~ like("qin_wuya", 4)
    ~ setflag("qin_defied")
+ {persona("proud") < 25} [§lock:Proud 25§Look yourself in the eye, and say: "This one is taken."]
- -> END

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
Supper for two, in the garden, with the lamps lit on the water. He has had all your favourites made. You never told him what they were.
"I'm dying," says the Patriarch comfortably, helping you to fish. "Oh, not tonight. A hundred years, perhaps. One gets so *tired*. This hip isn't even mine." He puts down his chopsticks. "You know. I can see that you know; you've been so careful with your left hand. They usually don't. It's almost a relief. I haven't had anyone to talk to since I was your age."
He leans over and tucks a cloth into your collar.
"You'd live in the best of everything until then. And afterward there'd still be you, you know, in a way. I remember all their songs." In the lamplight his eyes are wet, and it's quite real. "I do love you all. Eat, child. You're so thin."
+ [Eat. Every bite. Look him in the eye.]
    You clean your plate. You ask for more rice. The old man watches you chew with an expression that you can't read, and that he seems to be having some trouble with too. "The others always lost their appetite," he says at last.
    "I'm going to need my strength," you say.
    ~ trait("calm", 7)
    ~ like("qin_wuya", 5)
+ ["I'm sorry for you. It'll still be no."]
    He's silent for a while. A fish turns over in the dark water. "No one has been sorry for me in nine hundred years," he says wonderingly. "How *strange* it feels." He pats your cheek. "I'll keep that. When it's mine."
    ~ trait("righteous", 7)
    ~ like("qin_wuya", 7)
+ ["Whose songs do you remember? Tell me their names."]
    He starts gladly enough. "Wen Zhao, such a mimic! And before him the Lu girl; she sang flat. And before her..." He stops. His lips move. Something crosses his face that you'd call fear in anybody else.
    "Before her," says the Patriarch slowly, "there was me. I'm almost sure that there was me."
    ~ trait("honest", 6)
    ~ like("qin_wuya", -6)
    ~ setflag("qin_forgets")
+ [Turn the table over, into the pond]
    The fish have never had such a supper. The Patriarch sits there with sauce on his sleeve, and begins, helplessly, to laugh. "That *temper*!" he says, wiping his eyes. "Oh, I'd forgotten what it's like! I can hardly wait."
    ~ trait("hot", 8)
    ~ like("qin_wuya", 3)
- ~ setflag("qin_open")
~ log("Patriarch Qin Wuya told you, over supper, what he means to do with you.")
-> END
