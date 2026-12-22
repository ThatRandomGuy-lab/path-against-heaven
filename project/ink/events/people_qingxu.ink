// M1b.3 part E (DESIGN/20): the Qingxu Sect's people, five scenes each. Trigger "person"; played from the People
// screen, or (visit) when you are back at the sect. like(who, n) and trait(name, n) show what a choice did.
// Everybody here is an adult and the player may be fifteen: nothing in these scenes is romantic.

// ================================================================ Old Liu 老刘
=== old_liu_1 ===
# id: old_liu_1
# title: The Wrong Name
# trigger: person
# who: old_liu
# scene: 1
# open: true
# cg: p_old_liu
# kind: people
The gatekeeper of the Qingxu Sect is asleep on his bench with a wine gourd on his chest. He has been asleep there, people say, since before the wall was built.
As you pass he opens one eye. He sits up so fast that the gourd rolls into the ditch.
"Master," he says. Then he looks again, at your face, your hands and your shoes, and something goes out of him, like a lamp being carried into another room. "Ah. No. Sun was in my eyes. Go on through."
The sun is behind him.
+ ["Who did you think I was?"]
    "Somebody who owed me wages." He climbs down into the ditch after the gourd, and he takes a long time finding it. When he comes up, he has wiped his face. "You ask straight out. That's a good habit. It'll get you killed, but it's a good habit."
    ~ trait("honest", 5)
    ~ like("old_liu", 6)
+ [Fetch the gourd out of the ditch for him]
    You hand it up. He takes it in both hands, the way a servant takes something from a lord, and then he notices that he's doing it and scratches his neck instead.
    "Nobody your age climbs into a ditch for an old man," he says. "What's wrong with you?"
    ~ trait("humble", 5)
    ~ like("old_liu", 8)
+ ["I'm not your master. Watch your gate, old man."]
    "No," he agrees. "You aren't." He lies down again and puts his hat over his eyes. You're ten steps on when he says, quite clearly, to the inside of the hat: "He was rude, too."
    ~ trait("proud", 5)
    ~ like("old_liu", 1)
- ~ remember("old_liu", "He called you Master, and took it back.")
-> END

=== old_liu_2 ===
# id: old_liu_2
# title: One Stone
# trigger: person
# who: old_liu
# scene: 2
# visit: true
# gap: 40
# layer: 2
# cg: p_old_liu
# kind: people
It is long past the last bell when somebody throws a pebble at your shutter. Old Liu is standing outside with a lantern that he hasn't lit.
"Can't sleep," he says. "Come and look at a stone."
He takes you to the gate. Everyone knows the gate has a guarding formation, and everyone knows it has been dead for four hundred years; the sect pays a scholar to say so. Old Liu kneels, grunting, and pushes one paving stone a finger's width to the left.
The whole wall breathes in. Blue lines run up through it, thin as hairs, and go out again.
"Now," he says, very carefully not looking at you. "If you were a fool who wanted it to stay lit. What would you do?"
+ {attr("comprehension") >= 20} [Follow the lines, and move a second stone (Comprehension 20)]
    You don't think about it. That is the strange part. Your hand goes to a stone by the left post, as it would go to the latch of your own door, and turns it a quarter round.
    The gate lights from end to end and stays lit for eleven breaths. You can hear it humming. It sounds pleased.
    Old Liu has sat down on the ground. "A quarter turn," he says. "Three hundred scholars. Not one of them ever thought to turn it."
    ~ insight(0.08)
    ~ like("old_liu", 8)
    ~ setflag("liu_gate")
+ {attr("comprehension") < 20} [§lock:Comprehension 20§Follow the lines, and move a second stone]
+ ["Why ask me? Ask the scholar."]
    "The scholar would tell me," he says. "I want to know what you'd say when you don't know." He waits. When you still say nothing, he nods, as if that were an answer as well, and pushes the stone back with his heel.
    ~ trait("honest", 4)
    ~ like("old_liu", 3)
+ [Sit down beside him and look at it until you see something]
    You sit until your legs go dead. Nothing comes. Then, just before dawn, you see that the lines don't guard the gate at all. They point inward. Whoever built this wasn't keeping anyone out.
    "There," says the old man softly. He has been watching you and not the wall. "That's more than the elders got."
    ~ trait("calm", 6)
    ~ insight(0.05)
    ~ like("old_liu", 7)
+ ["If the Law Hall hears you can do this, they'll want to know how."]
    "Are you going to tell them?"
    You let him wonder for a moment before you shake your head. He laughs, a short dry bark. "That's better," he says. "I was afraid they'd sent me a nice one."
    ~ trait("cunning", 6)
    ~ like("old_liu", 3)
- -> END

=== old_liu_3 ===
# id: old_liu_3
# title: The Broken Jade
# trigger: person
# who: old_liu
# scene: 3
# gap: 60
# layer: 4
# like: -10
# cg: p_old_liu
# kind: people
"You want to earn a cup of tea?" says Old Liu. "Lift that."
Under his bench is a flagstone, and under the flagstone is a box, and in the box, wrapped in a cloth that has been washed until it's nearly air, is half of a jade seal. The break is black. Something burned it in two.
"I've kept it for someone. He's late." He turns it over. On the underside nine circles are cut, one inside the other. "I'm not asking you to do anything. I only thought I'd like to see it in a hand again. Mine's no good. Mine's only for carrying."
The seed in your chest is perfectly still, the way a dog goes still when it hears a step it knows.
+ [Take it in your bare hand]
    It's warm. For the space of a breath you're standing on a high place in the wind, and below you a hundred thousand lamps are lit, and you know who lit every one of them. Someone small is holding your sleeve. "Master, it's cold," he says. "Come in."
    Then it's half a piece of jade. Old Liu's fingers are closed around the edge of your sleeve. He lets go of it one finger at a time.
    ~ trait("hot", 5)
    ~ insight(0.1)
    ~ like("old_liu", 8)
    ~ setflag("liu_jade")
+ ["Tell me about him first."]
    "He couldn't cook," says Old Liu at once, as if the words had been standing behind his teeth. "He forgot to eat. He'd draw on the good tablecloths. He never hit me, and he had cause." He folds the cloth over the jade. "One day he sent me out to buy ink. I was cross about it. It was raining." He puts the flagstone back. "I'm still out buying the ink, you might say."
    ~ trait("calm", 5)
    ~ like("old_liu", 10)
+ {persona("cunning") >= 25} [Say you've seen the other half, and watch his face (Cunning)]
    It's a lie, and he goes white, and in that white instant you learn a good deal: that there is another half, that he believes it's lost, and that he's more afraid of who might have it than of its being gone.
    Then he sees what you did. "Oh, that's nasty," he says slowly. "That's just what he'd have done." You can't tell whether he's going to laugh or weep. He doesn't seem to know either.
    ~ trait("cunning", 4)
    ~ like("old_liu", -2)
    ~ setflag("liu_jade")
+ {persona("cunning") < 25} [§lock:Cunning 25§Say you've seen the other half, and watch his face]
+ ["Some things should stay in the ground."]
    "That's what I tell people," he says, and he puts the stone back over it. "It's good advice. I've been sitting on it for a long time."
    ~ trait("free", 5)
    ~ like("old_liu", 1)
- -> END

=== old_liu_4 ===
# id: old_liu_4
# title: Don't Carry Anything Heavy
# trigger: person
# who: old_liu
# scene: 4
# visit: true
# gap: 60
# layer: 6
# like: -10
# cg: p_old_liu
# kind: people
Old Liu is sober. It's so unusual that you look for a wound.
"Three things," he says, shutting your door behind him. "One. The farm in the south, where the Law Hall sends servants who aren't doing well. I have been the gatekeeper for a long time, and I've seen the carts go out. I know what a cart looks like when it's going to a farm. It has tools in it."
He holds up a second finger. "Two. Elder Fang Ji has started asking me what time you go in and out."
"And three?"
"Three is what I'm asking you. If he sends you off this mountain with something to carry, and it's heavy, and he tells you not to open it: what do you do?"
+ ["I open it."]
    "Good. And then you shut it again, just the way it was, and you come here first." He grips your shoulder. He's much stronger than a drunk of seventy-one has any right to be. "Here first. Whatever the hour."
    ~ trait("hot", 4)
    ~ trait("free", 4)
    ~ like("old_liu", 5)
+ ["I refuse, and I tell him why."]
    "Oh, Heaven, you would." He rubs his eyes. "Another honest one. All right. All right. Then do it in the big courtyard at noon, in front of the Sect Master's window, in a loud voice. If you must be brave, be brave where there are witnesses."
    ~ trait("honest", 6)
    ~ trait("righteous", 4)
    ~ like("old_liu", 5)
+ ["I carry it. Then I know where it goes."]
    He looks at you for some time. "There was a man who thought like that," he says. "He was the cleverest man in the world, and he always knew just where everything went. It didn't save anybody." But he takes a tin whistle from his belt and gives it to you. "If you must. Blow that. I'll hear it."
    ~ trait("cunning", 6)
    ~ like("old_liu", 3)
+ ["What is it to you, what happens to servants?"]
    "I was one," says Old Liu. "I was the last one. It's a bad thing to be the last of." He goes to the door, and stops with his hand on it. "You didn't mean that as hard as it came out. I'd like to think so."
    ~ trait("ruthless", 5)
    ~ like("old_liu", -6)
- ~ setflag("liu_warned")
-> END

=== old_liu_5 ===
# id: old_liu_5
# title: What the Gatekeeper Is
# trigger: person
# who: old_liu
# scene: 5
# gap: 90
# layer: 8
# like: 10
# cg: p_old_liu
# kind: people
It is the first snow. Old Liu has swept a circle in front of the gate, and another inside it, and another. He's on the ninth when you come, and he doesn't stop.
"I'm three thousand and some," he says, sweeping. "I lost count around the drought. There's an art for it. It isn't a good one. You burn your cultivation to keep the candle, and when that's gone you burn the name, and then you burn whatever you were going to be instead." He leans on the broom. "I kept one thing back. I kept what I was for."
Nobody else is on the road. The snow is falling into the circles, and it isn't lying there.
"I'm a servant," says Old Liu. "I'm waiting for my master. And I can't tell you his name, not because I won't, but because there's something up there," and he doesn't look up, "that listens for it. So I'll ask, and you needn't say anything. Would you like me to stop waiting?"
+ ["No. Wait a little longer."]
    He shuts his eyes. He stands there with snow on his eyebrows, an old drunk in a bad coat, and you have never seen anyone look so rested.
    "Yes, Master," says Old Liu, and picks up his broom. "Mind the step. It's icy."
    ~ trait("loyal", 8)
    ~ like("old_liu", 15)
+ ["You've waited long enough. Go and live."]
    "Live," he says, trying the word out. He laughs until he has to hold on to the gate. "He'd have said that too! He'd have said just that, and then he'd have wanted his tea." He wipes his eyes. "No, no. But thank you. Nobody ever offered."
    ~ trait("righteous", 5)
    ~ trait("free", 4)
    ~ like("old_liu", 12)
+ ["I am not him. I'll never be him. I'll be your friend, if that's any use."]
    That goes in deep; you see it go. He looks down at the circles for a long time. "He didn't have friends," the old man says at last. "He had us. I think it was the trouble with him." He holds out a hand, awkwardly, like someone who has only seen it done. You shake it. "Well," says Old Liu. "That's new. At my age."
    ~ trait("honest", 8)
    ~ like("old_liu", 14)
+ {persona("ruthless") >= 25} ["Then serve. There's work to do in the Law Hall." (Ruthless)]
    He straightens. It takes a while; there's a good deal of him to straighten. The drunk goes out of his face, and what's left has seen armies.
    "Now that," says Old Liu softly, "I know how to do."
    ~ trait("ruthless", 4)
    ~ like("old_liu", 10)
    ~ setflag("ally_liu_sword")
+ {persona("ruthless") < 25} [§lock:Ruthless 25§"Then serve. There's work to do in the Law Hall."]
- ~ setflag("liu_knows")
~ setflag("ally_old_liu")
~ log("Old Liu, the gatekeeper, told you what he is waiting for.")
-> END

// ================================================================ Su Wan 苏婉
=== su_wan_1 ===
# id: su_wan_1
# title: Two Bowls of Rice
# trigger: person
# who: su_wan
# scene: 1
# cg: p_su_wan
# kind: people
The kitchen has shut. {rank == "servant": You've missed supper by a quarter of an hour, because somebody moved the bell.|You've come down late from practice, and even disciples get nothing after the bell.}
A young woman in a servant's grey is sitting on the back step with two bowls. She looks at you, then at the bowls, and you can see her doing a sum.
"I'm Su Wan. I do the east rooms." She pushes one bowl along the step. "It's burnt on the bottom. If you eat it fast you don't notice."
There is no one else with her. Both bowls were hers, and she's as thin as a rake.
+ [Eat it, fast, and thank her]
    You eat. It is very burnt. She watches you anxiously until you've finished, and then she smiles for the first time. "See?" she says. "Hardly noticed."
    ~ trait("humble", 4)
    ~ like("su_wan", 7)
+ [Split it, and make her take the bigger half]
    You argue about which half is bigger for longer than it takes to eat them. She loses. She doesn't look like someone who has lost.
    ~ trait("righteous", 5)
    ~ like("su_wan", 9)
+ ["Who's the second bowl for?"]
    "My brother." She says it easily, and then looks as if she wished she hadn't. "He's been sent to the south farm. I still collect for two. If they find out, they'll dock me." She waits to see what you'll do with that.
    You tell her that you've never been able to count past one. She lets out her breath.
    ~ trait("cunning", 4)
    ~ like("su_wan", 7)
+ ["I don't eat servants' leavings."]
    "No," says Su Wan. "Of course." She takes the bowl back. She doesn't look angry. She looks like someone who has put her hand on a stove she had been told was hot.
    ~ trait("proud", 6)
    ~ like("su_wan", -8)
- -> END

=== su_wan_2 ===
# id: su_wan_2
# title: Four Letters
# trigger: person
# who: su_wan
# scene: 2
# gap: 40
# layer: 2
# cg: p_su_wan
# kind: people
"Can you read?" Su Wan asks. "I mean, properly. Not just the signs."
She has four letters, folded very small. They're from her brother Su Ping, from the Law Hall's farm. She knows them by heart, because the steward read them to her. The food is good. The work is light. He is getting fat.
"He's never been fat," she says. "And he promised there'd be a fifth by now."
You read them. They say just what she says they say. The writing is neat, even and rather handsome.
+ {attr("comprehension") >= 18} [Lay all four side by side (Comprehension 18)]
    All four use the same words in the same order, down to a small mistake in the character for "south". Different months, different ink; but the hand never hurried and never got tired. Nobody writes home like that. Clerks write like that.
    You tell her. She sits very still. "He can't write at all," she says at last. "I thought he'd got someone to help him. I thought, how nice, he's made a friend."
    ~ trait("honest", 4)
    ~ like("su_wan", 8)
    ~ setflag("su_letters")
+ {attr("comprehension") < 18} [§lock:Comprehension 18§Lay all four side by side]
+ ["Something is wrong with these. I don't know what yet."]
    She nods, several times, quickly. "I thought so too, and then I thought I was only being stupid." She folds the letters along their old lines. "Thank you for not saying I'm being stupid."
    ~ trait("honest", 6)
    ~ like("su_wan", 7)
+ ["He's fine. Farms are busy in this season."]
    "Yes," says Su Wan. "That's it. That'll be it." She thanks you twice. You're good at this, you notice: she'll sleep tonight. You aren't sure that you will.
    ~ trait("cunning", 5)
    ~ like("su_wan", 3)
+ ["Ask the Law Hall. Loudly, and with people there."]
    She goes grey. But the next morning, at roll call, a small voice from the third row asks the steward when the men at the south farm will be visiting home. Forty heads turn. The steward says he'll look into it. He writes something down.
    ~ trait("hot", 6)
    ~ like("su_wan", 4)
- -> END

=== su_wan_3 ===
# id: su_wan_3
# title: The Ledger Room
# trigger: person
# who: su_wan
# scene: 3
# visit: true
# gap: 60
# layer: 4
# like: -10
# cg: p_su_wan
# kind: people
She scratches at your door in the middle of the night, with her shoes in her hand.
"I clean the Law Hall on the ninth," Su Wan whispers. "They give me the key for the brooms. It's the same key as for the ledgers. I don't think they know that. I don't think they know that I'd *notice*." She swallows. "I can't read fast enough. You can."
The Law Hall at night smells of lamp oil and old paper. The ledger for the south farm is at the end of the shelf, thin and clean. There's a column of names. Beside each one is a weight, and beside each weight a price.
On the stairs, a board creaks.
+ [Tear out the page and go through the window]
    The paper sounds like a scream. You're over the sill with Su Wan's wrist in your hand before the door opens. You run bent double along the ridge tiles, and somebody shouts, and nobody follows, because nobody who shouts in the Law Hall at night wants to explain what they were doing there.
    You have the page. They'll know that somebody has it.
    ~ trait("hot", 7)
    ~ like("su_wan", 8)
    ~ setflag("law_ledger")
    ~ setflag("law_alarm")
+ {attr("soul") >= 20} [Read it once, learn it, and leave it where it was (Soul 20)]
    Thirty-one names. Thirty-one weights. You close your eyes and they're still there, white on black. You put the book back, square to the shelf. When the night clerk looks in, there's only a servant girl on her knees with a brush, and her helper, scrubbing.
    "You've missed a bit," says the clerk.
    Su Ping is the nineteenth name. You tell her outside, under the pines, holding on to both her hands.
    ~ trait("calm", 6)
    ~ like("su_wan", 10)
    ~ setflag("law_ledger")
+ {attr("soul") < 20} [§lock:Soul 20§Read it once, learn it, and leave it where it was]
+ {persona("cunning") >= 25} [Drop the lamp, and shout "Fire!" (Cunning)]
    It's a very small fire. It is a very loud one. In a hall full of paper, nobody asks the two people passing buckets who they are, and you pass buckets until the sleeves of half the Law Hall are black. The ledger is wet at one corner, missing a page, and officially a casualty.
    ~ trait("cunning", 5)
    ~ like("su_wan", 7)
    ~ setflag("law_ledger")
+ {persona("cunning") < 25} [§lock:Cunning 25§Drop the lamp, and shout "Fire!"]
+ [Pull her behind the shelves, and leave empty-handed]
    The clerk comes in, yawns, takes his forgotten scarf and goes. You both breathe again. Su Wan doesn't want to leave without the book, and you have to carry her the first few steps. "He's in there," she keeps saying. "He's in there, in the list."
    ~ trait("calm", 4)
    ~ like("su_wan", 1)
- -> END

=== su_wan_4 ===
# id: su_wan_4
# title: The Thirty-Second Name
# trigger: person
# who: su_wan
# scene: 4
# gap: 60
# layer: 6
# like: -10
# cg: p_su_wan
# kind: people
Su Wan has cleaned the same window three times. You can see your face in it, and hers.
"The steward was kind to me today," she says. "He asked how I was. He asked if I had any family who'd miss me." The cloth goes round. "He said I look tired. He said the air is better in the south."
She puts down the cloth and folds it into a square.
"They weighed me," says Su Wan. "They said it was for the winter coats."
+ ["Then we have until the coats arrive. I'll find a way."]
    "You say that as if you were sure." She's looking at your reflection, not at you. "Would you mind doing it again? I don't have to believe it. I'd just like to hear it."
    You say it again. The window mists over between you.
    ~ trait("loyal", 7)
    ~ like("su_wan", 9)
+ [Teach her to hit, tonight, and every night]
    She's hopeless at it. She says sorry to the post. On the sixth night she forgets to say it, and the post breaks, and the two of you stare at the pieces. "That was Second Layer," she says in a tiny voice. "Wasn't it? No: that was *Third*."
    ~ trait("hot", 4)
    ~ trait("righteous", 3)
    ~ like("su_wan", 10)
    ~ setflag("su_trained")
+ [Go to Zhou Hao. He's a bully, but he's Fang Ji's nephew.]
    "What do I get?" says Zhou Hao, by habit. Then you tell him about the scales, and he stops smiling, and he starts talking much too loudly about something else. But the next morning Su Wan is moved to the kitchens, by order of nobody in particular, and the kitchens don't send people south.
    It'll hold for a month. Perhaps two.
    ~ trait("cunning", 5)
    ~ like("su_wan", 7)
    ~ like("zhou_hao", 3)
+ ["Run now. Don't tell me where."]
    "I thought of that. The gate book says which servants went out, and the Law Hall reads the gate book." She almost smiles. "And I'd have to leave Ping. If I go, then there's nobody left who's still asking."
    ~ trait("free", 6)
    ~ like("su_wan", 4)
- -> END

=== su_wan_5 ===
# id: su_wan_5
# title: Stay or Run
# trigger: person
# who: su_wan
# scene: 5
# visit: true
# gap: 60
# layer: 8
# like: 0
# cg: p_su_wan
# kind: people
The winter coats have come. There's a cart standing behind the Law Hall with its lamps out, and it has no tools in it.
Su Wan is in your room, sitting on her hands so that they won't shake. She has a bundle. It's the size of a loaf.
"I made up my mind on the stairs," she says, "and then I made it up the other way at the top. You tell me. No, don't tell me. Say what you'd do, and I'll see if I'm brave enough."
+ ["Go to Old Liu. Nobody ever looks in the gatehouse."]
    Old Liu opens the door before you knock. He looks at her bundle, and at the snow on her shoes. "Can you make soup?" he asks. She can. "Then you're my niece. You've been here for years. I'll tell you all about it."
    In the morning a servant is missing, and the gatekeeper has a cousin's girl with him, a deaf one, he says; and the clerk who comes to ask gets a bowl of soup, and goes away again.
    ~ trait("loyal", 6)
    ~ like("su_wan", 14)
    ~ like("old_liu", 5)
    ~ setflag("su_hidden")
+ ["Go home to Willow Ferry. I'll walk you to the river."]
    You walk all night. At the ferry she stands on the plank with her bundle and can't seem to step off either end.
    "When you find out what they did," says Su Wan, "come and tell me. Even if it's the worst thing. I'd rather have it than not." Then the boat takes her into the mist. She's still holding up her hand, long after you can't see her.
    ~ trait("righteous", 6)
    ~ wait(4)
    ~ like("su_wan", 12)
    ~ setflag("away_su_wan")
+ {persona("hot") >= 25} [Break the axle of the cart. Now. Where they can see it. (Hot-blooded)]
    You use a fence post, and your voice. By the time you've finished, the cart is on its side, there are lamps in every window, and sixty servants are standing in the yard in their nightshirts, looking at a cart with straps in it. Nobody says anything. Everyone has seen the straps.
    Not one servant goes south that winter. And in the window of the Law Hall, a man with a kind face is looking at you, and at nobody else.
    ~ trait("hot", 5)
    ~ like("su_wan", 13)
    ~ like("fang_ji", -15)
    ~ setflag("su_stays")
    ~ setflag("law_enemy")
+ {persona("hot") < 25} [§lock:Hot-blooded 25§Break the axle of the cart. Now. Where they can see it.]
+ ["Stay, and I'll stay beside you. They can't take a servant with a witness."]
    So you sit on the kitchen step together, all night, with two bowls between you, talking about nothing. Twice somebody comes to the corner with a lantern, sees two people, and goes away. At dawn the cart leaves. It's empty, and it goes slowly, as if it were ashamed.
    "One night," says Su Wan. Her teeth are chattering. "That's one. We only need all the others."
    ~ trait("calm", 4)
    ~ trait("loyal", 5)
    ~ like("su_wan", 13)
    ~ setflag("su_stays")
- ~ setflag("ally_su_wan")
-> END

// ================================================================ Zhou Hao 周豪
=== zhou_hao_1 ===
# id: zhou_hao_1
# title: Somebody Else's Buckets
# trigger: person
# who: zhou_hao
# scene: 1
# cg: p_zhou_hao
# kind: people
There are three hundred and sixty steps from the spring to the kitchens. At the hundredth, Zhou Hao is sitting on the wall with two friends and four full buckets.
"You're new," he says. "New people carry. It's a tradition." One of his friends giggles. "Ninth Layer," he adds, pointing at himself with his thumb, in case you had missed it.
The buckets aren't his either. A little way below, an old servant is pretending to look at the view.
+ [Carry them, all four, without a word]
    You carry them. You don't spill. Zhou Hao walks beside you, making jokes, and the jokes get slower as the steps go by; around the three-hundredth he's quiet, and he has begun, without noticing, to carry one of them himself.
    ~ trait("humble", 6)
    ~ like("zhou_hao", 4)
+ ["They aren't yours. Give them back to him."]
    "Or what?" says Zhou Hao, honestly interested. You say it again, no louder. The old servant begs you, with his eyes, to stop. After a while it isn't funny any more, and Zhou Hao hops down off the wall. "Righteous, are we?" he says. "That's a long road. Mind the steps."
    ~ trait("righteous", 6)
    ~ like("zhou_hao", -5)
+ ["Ninth Layer? At the gate they said Eighth."]
    "Who said? *Who* said that?" He's off the wall and halfway down the steps, looking for whoever it was. His friends run after him. You and the old servant carry two buckets each, and he laughs all the way to the kitchens, wheezing, with his hand on his side.
    ~ trait("cunning", 6)
    ~ like("zhou_hao", -1)
+ [Kick the buckets over]
    Four buckets of spring water go down two hundred and sixty steps, very beautifully. Everybody watches them go. "Well," says Zhou Hao in the silence. You can see him decide between hitting you and laughing. It's close. It's extremely close. He laughs.
    ~ trait("hot", 7)
    ~ like("zhou_hao", 5)
- -> END

=== zhou_hao_2 ===
# id: zhou_hao_2
# title: The Wager on the Steps
# trigger: person
# who: zhou_hao
# scene: 2
# gap: 40
# layer: 2
# cg: p_zhou_hao
# kind: people
"Wager," says Zhou Hao. A crowd has come with him; he never travels without one. "You and me, here on the steps. First one off the landing loses. If I win, you say in front of everybody that I'm the best sword in the outer hall."
"And if you lose?"
It's plain that he hasn't thought about this. "Then I say you are," he says, and goes a little pale.
+ [Fight him]
    He bows, and he does it properly. He's had good teachers. # fight: scene_steps
    {won:
        He goes backward off the landing, into the arms of his own friends. It's very quiet.
        "{name} is the best sword in the outer hall," says Zhou Hao. It comes out like a tooth. Then he says it again, louder, with his chin up, because a wager is a wager. You hadn't expected that of him. Nor had they.
        ~ trait("proud", 5)
        ~ like("zhou_hao", 3)
    - else:
        You land on your back on the wet stones. "Say it," says Zhou Hao, breathing hard; and you say it, and they cheer. He holds down a hand to pull you up. "That thing you did with your wrist," he says under the noise. "Do that earlier."
        ~ trait("humble", 4)
        ~ like("zhou_hao", 7)
    }
+ ["You're the best sword in the outer hall. There. What have you won?"]
    He opens his mouth. The crowd looks at him. He has got just what he asked for, and it seems to weigh nothing at all. "You're meant to *lose* first," he says, almost pleading.
    ~ trait("calm", 6)
    ~ like("zhou_hao", -3)
+ ["For stakes like that? Put up twenty stones."]
    His eyes light up. In the end the two of you hold the bets together, and by sunset nobody has fought anyone, everybody has lost a little money, and Zhou Hao thinks that you may be the cleverest person he's ever met.
    ~ trait("cunning", 5)
    ~ money(20)
    ~ like("zhou_hao", 7)
- -> END

=== zhou_hao_3 ===
# id: zhou_hao_3
# title: Uncle's Tea
# trigger: person
# who: zhou_hao
# scene: 3
# visit: true
# gap: 60
# layer: 4
# cg: p_zhou_hao
# kind: people
Zhou Hao comes alone. You hadn't known that he could.
"I'm not here," he says, and he sits down on your bed. He has a bruise on the back of his neck, four small marks and a large one: the shape of a hand that held him there while somebody talked. "I spilled his tea. That's all. He's very particular about the cups."
He turns his face so that you can't see it. "He paid for everything, you know. My teachers, my sword. He says so. He says it very nicely."
+ ["You can sleep here. I'll take the floor."]
    "I don't need..." he says, and then he's asleep with his boots on. In the morning he's gone. He has folded the blanket, badly, and left his second-best sword polish on top of it.
    ~ trait("righteous", 5)
    ~ like("zhou_hao", 12)
+ ["He's hurting you. Say it as it is."]
    "He's *training* me." But he's looking at the wall. "He's hurting me," says Zhou Hao, trying it, in a very small voice, as if somebody might be standing behind the door. Then he gets up and leaves, fast. At roll call the next day he's twice as loud as usual, and he won't look at you, and he puts himself between you and the steward.
    ~ trait("honest", 7)
    ~ like("zhou_hao", 7)
+ [Ask what his uncle was talking about while he held him there]
    He tells you. It takes a while, because he doesn't know which part matters. A cart. A number. "Thirty-two by winter." A buyer who has complained about the quality. "It's about the farm," says Zhou Hao. "It's only pigs, or something. Isn't it?"
    You say that it probably is. You're careful with your face.
    ~ trait("cunning", 6)
    ~ like("zhou_hao", 4)
    ~ setflag("zhou_number")
+ ["So the great Zhou Hao cries, too."]
    He stands up. He looks, for a moment, exactly like his uncle. "You'll wish you hadn't seen that," he says. And you see the bully come down over his face again, like a shutter; you've just learned what it's for.
    ~ trait("ruthless", 7)
    ~ like("zhou_hao", -16)
- -> END

=== zhou_hao_4 ===
# id: zhou_hao_4
# title: The Pass
# trigger: person
# who: zhou_hao
# scene: 4
# gap: 60
# layer: 6
# cg: p_zhou_hao
# kind: people
"Come for a walk," says Zhou Hao. He's sweating. It's a cold day. "Up to the pass. I want to show you something."
All the way up, he talks about nothing. At the last bend he stops talking. There are two men on the road with cloths across their faces, and one of them is holding a sack that is just about your size.
"That's the one?" says the man with the sack. "Looks thin."
"I didn't..." says Zhou Hao to you. "He said they'd only *talk* to you. He said..." He looks at the sack. You watch him understand what it's for.
+ [Fight. See which side he's on.]
    You don't wait for him to decide. # fight: scene_pass
    {won:
        When it's over, there's a third set of footprints in the snow beside yours, and blood on Zhou Hao's good sword. He's staring at it. "I hit him," he says. "I think I was on your side. Was I on your side?"
        ~ trait("hot", 5)
        ~ like("zhou_hao", 10)
        ~ setflag("zhou_turned")
    - else:
        The sack is over your head when you hear Zhou Hao screaming his uncle's name, and his rank, and what the Law Hall will do to them, over and over, in a cracked voice. The hands let go. When you get the cloth off, there's only him, with a split lip, holding his sword the wrong way round.
        ~ trait("humble", 3)
        ~ like("zhou_hao", 8)
        ~ setflag("zhou_turned")
    }
+ {persona("cunning") >= 25} ["You're early. Elder Fang said to send the fat one." (Cunning)]
    They look at each other. They look at Zhou Hao, who is, it's fair to say, better fed than you are. "He's the nephew," says one of them uncertainly.
    "Did the elder tell you that, or did *he*?" you say.
    They take so long to argue it out that the two of you are over the ridge before they finish. Zhou Hao laughs hysterically for half a mile. Then he's sick in a bush. Then he says, "He'd have let them. If they'd believed you. He'd have said it was a pity."
    ~ trait("cunning", 5)
    ~ like("zhou_hao", 9)
    ~ setflag("zhou_turned")
+ {persona("cunning") < 25} [§lock:Cunning 25§"You're early. Elder Fang said to send the fat one."]
+ [Take Zhou Hao by the collar, and jump]
    It's a long slope and there's a lot of snow. You arrive at the bottom together, mostly by way of trees. No one follows. Zhou Hao lies on his back and looks up at the sky. "You took me with you," he says. "Why did you take me with you?"
    ~ trait("righteous", 6)
    ~ injure(5)
    ~ like("zhou_hao", 14)
    ~ setflag("zhou_turned")
+ [Step behind Zhou Hao. Let them take what's in front.]
    They aren't choosy men. He shouts your name once. Later that night he comes back over the wall with a broken wrist, having talked or bought his way out of it, and he stands under your window for a long time. He doesn't throw anything. He doesn't say anything.
    ~ trait("ruthless", 9)
    ~ like("zhou_hao", -30)
- -> END

=== zhou_hao_5 ===
# id: zhou_hao_5
# title: What Was in the Cellar
# trigger: person
# who: zhou_hao
# scene: 5
# gap: 60
# layer: 8
# like: -20
# cg: p_zhou_hao
# kind: people
He finds you behind the practice hall. There's no crowd. There has been no crowd for weeks.
"The side door," says Zhou Hao. "I told you it sticks. It doesn't stick." He's holding a shoe, a servant's shoe, made of straw, very small. "There are shelves. They've got jars on them, and the jars have got *labels*, in his writing. He's got such nice writing. He taught me to write."
He holds out the shoe to you, as if you might know where it goes.
"I carried their buckets, once," he says. "No. I made them carry mine."
+ ["You didn't know. Now you do. What will you do?"]
    He thinks about it. You have the feeling that nobody has ever asked him that before and then waited. "I'm a coward," says Zhou Hao at last. "But I'm *his* coward. He never locks a door against me." He puts the shoe inside his robe. "Tell me what you need carried."
    ~ trait("righteous", 5)
    ~ like("zhou_hao", 12)
    ~ setflag("ally_zhou_hao")
+ ["You knew. You just didn't look."]
    "Yes," he says. It isn't even an argument. He sits down in the dirt and puts his arms over his head, and you stand there, being right. After some time you sit down as well.
    "I'll look now," says Zhou Hao, from under his arms. "I'll look at all of it. I'll write it down. In his nice writing."
    ~ trait("honest", 7)
    ~ like("zhou_hao", 8)
    ~ setflag("ally_zhou_hao")
+ ["Good. Go home, pour his tea, and don't spill it."]
    He stares at you. Then, slowly, he gets it, and you watch a bully put his only real talent to use. "Uncle!" he says to the wall, grinning, loud and stupid and warm. "What a wonderful cup!" The grin holds. Only his hands are shaking. "How long?" he asks, through it.
    "Until I'm strong enough."
    "Hurry," says Zhou Hao.
    ~ trait("cunning", 6)
    ~ like("zhou_hao", 9)
    ~ setflag("ally_zhou_hao")
    ~ setflag("zhou_spy")
+ ["Forget it. People who talk about that cellar end up in it."]
    "That's what he said," says Zhou Hao. "Those words." He looks at you with a dull sort of wonder, and then he puts the shoe down in front of you, very neatly, side on, as you'd leave it at a door; and he goes away.
    ~ trait("ruthless", 6)
    ~ like("zhou_hao", -18)
- -> END

// ================================================================ Elder Fang Ji 方忌
=== fang_ji_1 ===
# id: fang_ji_1
# title: A Kind Old Man
# trigger: person
# who: fang_ji
# scene: 1
# cg: p_fang_ji
# kind: people
Everyone says that the Elder of the Law Hall is a kind man, and he is. He gets up when you come in. He asks about your journey, your bed and your feet.
"And the Testing Stone," says Elder Fang Ji, pouring. "Such a cold thing to do to a young person. {shown == 0 && root_tier >= 4: Pseudo root, wasn't it?|One hears such different things. Your root, now. Remind me?} I always think the weak ones have the hardest road. No one looks out for them. No one would notice, would they, if one of them simply stopped coming to breakfast?"
He smiles, and holds out the cup. The tea is excellent.
+ ["Somebody would notice. I would."]
    "Would you?" He's delighted. "What a very good heart. I'll remember that you said so." You have the oddest feeling that he will: the date, and the hour, and what you were wearing.
    ~ trait("righteous", 6)
    ~ like("fang_ji", -4)
+ [Thank him, humbly, and tell him as little as you can]
    You say that the elder is too kind. You say it four times, in different ways. He nods along to it like a man listening to rain. At the door he says, "Well done, child," softly, and you can't tell which part he means.
    ~ trait("humble", 4)
    ~ trait("cunning", 3)
    ~ like("fang_ji", 5)
+ [Tell him the truth about your root]
    He listens with his head on one side. "Thank you," says the elder. "Truth is so useful." The brush is already in his hand, and he's writing it down, and the thing he writes it in isn't the sect register.
    ~ trait("honest", 6)
    ~ like("fang_ji", 6)
    ~ setflag("fang_root")
+ [Let the tea go cold in front of you]
    He sees. He goes on talking, pleasantly, about the harvest. After a while he reaches over, takes your cup, drinks it to the bottom, and sets it down again with a small click. "Prudence," says Elder Fang Ji, "in one so young."
    ~ trait("calm", 5)
    ~ like("fang_ji", 2)
- -> END

=== fang_ji_2 ===
# id: fang_ji_2
# title: The Sealed Box
# trigger: person
# who: fang_ji
# scene: 2
# visit: true
# gap: 50
# layer: 3
# cg: p_fang_ji
# kind: people
A clerk brings you a box and a note in a beautiful hand. *Would you be so good? The carter at the lower road, before dark. It is fragile, so I needn't ask you not to open it. F.*
It's the length of your arm, sealed with wax, and heavier than it looks. When you tilt it, something inside slides, and settles again with a soft knock.
+ [Open it]
    You warm a knife and lift the seal whole. Inside, packed in salt and red silk, are bones. They're clean, very white, and drilled along their length as a flute is drilled. Each one has a number.
    They're too long for a pig, and too fine for an ox. You put back the silk just as it was. Your hands know how; you wish that they didn't.
    ~ trait("free", 5)
    ~ dao(-0.01)
    ~ setflag("fang_box")
+ [Deliver it, sealed, and watch who takes it]
    The carter has a marsh accent and a red thread sewn inside his cuff. He weighs the box in his hands and pays in stones that smell faintly of iron. "Tell the old elder the last lot was *stringy*," he says.
    You tell him. He laughs until he has to put down his cup.
    ~ trait("cunning", 5)
    ~ money(15)
    ~ like("fang_ji", 6)
    ~ setflag("fang_buyer")
+ [Send it back: "Too fragile for me to carry, Elder."]
    The clerk returns within the hour. There's no box this time, only a slip of paper. *How wise.* He has underlined it once.
    ~ trait("calm", 4)
    ~ like("fang_ji", -4)
+ [Let it fall down the kitchen stairs, in front of everyone]
    Forty people see it burst. Forty people see what rolls out. There's a long, long silence, and then a cook says, "That's for the medicine, that is. That's ox," very firmly, and everybody agrees with him at once, and nobody will look at anyone else.
    The elder isn't angry. He sends you ointment for your fingers.
    ~ trait("hot", 7)
    ~ like("fang_ji", -14)
    ~ setflag("fang_box")
- -> END

=== fang_ji_3 ===
# id: fang_ji_3
# title: The Hearing
# trigger: person
# who: fang_ji
# scene: 3
# gap: 60
# layer: 5
# cg: p_fang_ji
# kind: people
Old Peng from the stables is accused of stealing a spirit stone. He's on his knees in the middle of the Law Hall, and he has already said sorry several times, though not for anything in particular.
"I dislike this," says Elder Fang Ji from the high seat, and he really seems to. "I'd so much rather believe him. The rule, of course, is a year's work on the south farm. Unless somebody saw something?" He looks along the wall of witnesses, and his eyes stop on you. "You were near the stables that morning, weren't you, child?"
You were. You saw nothing, and there was nothing to see.
+ ["I saw him all morning. He was mucking out. He took nothing."]
    It's a lie, a plain one, and you tell it standing up straight. The brush stops. "Well!" says the elder warmly. "What a relief." Old Peng kisses your sleeve on the stairs. Behind you a clerk writes your name in a different column.
    ~ trait("righteous", 5)
    ~ trait("cunning", 3)
    ~ like("fang_ji", -8)
    ~ like("su_wan", 5)
    ~ setflag("peng_saved")
+ ["I saw nothing at all, Elder. Neither did anyone else here. Is that enough to send a man away?"]
    A stir goes along the wall. Nobody has ever answered a question in that hall with a question. "In law?" says Fang Ji thoughtfully. "No. In law it is not." He lets Peng go, and compliments you on your mind, and the compliment feels like a hand closing.
    ~ trait("honest", 7)
    ~ like("fang_ji", -3)
    ~ like("su_wan", 4)
    ~ setflag("peng_saved")
+ [Say nothing]
    The silence goes on until it's an answer. "A year, then," says the elder sadly. "The air will do him good." Old Peng says thank you. He goes past you with his cap in his hands, and he isn't angry; he just looks at you, as you'd look at a door you'd thought was open.
    ~ trait("calm", 3)
    ~ trait("ruthless", 4)
    ~ like("fang_ji", 6)
    ~ like("su_wan", -8)
+ {dark} ["Yes. I saw him take it." (dark)]
    Old Peng looks up. He seems more puzzled than hurt. They have him out by the side door before he's found the word he wanted.
    "Thank you, child," says Elder Fang Ji. A purse is waiting for you on the clerk's desk, and it was already waiting there, you realise, when you came in.
    ~ trait("ruthless", 10)
    ~ dao(-0.04)
    ~ infamy(4)
    ~ money(60)
    ~ like("fang_ji", 14)
    ~ like("su_wan", -25)
    ~ like("old_liu", -15)
    ~ setflag("peng_sold")
- -> END

=== fang_ji_4 ===
# id: fang_ji_4
# title: A Place at the Table
# trigger: person
# who: fang_ji
# scene: 4
# visit: true
# gap: 60
# layer: 7
# cg: p_fang_ji
# kind: people
He comes himself, with one servant to carry the lamp, and admires your room. He straightens a scroll that was already straight.
"I'll speak plainly, since I think you prefer to be paid that compliment," says Elder Fang Ji. "A mountain eats. Pills, stones, fires, lamps. Somebody has to pay for all this *clean air*. I pay. I take what the mountain doesn't use, and I turn it into what the mountain needs. And the Sect Master has never once asked me how, though he thanks me every New Year."
He sits down on the end of your bed, like an uncle.
"I'm getting on. Hao is a dear boy and a fool. I should like someone to do the sums after me. You'd never want for anything. What do you say?"
+ ["No."]
    He waits, in case there's more. There isn't. "Just that?" says the elder. "No speech? Do you know, that's the first one I've believed." He pats the blanket flat where he's been sitting. "It's a pity. I do so hate waste."
    ~ trait("righteous", 8)
    ~ trait("honest", 3)
    ~ like("fang_ji", -12)
    ~ setflag("fang_refused")
+ ["I'd need to see the books first, Elder."]
    He laughs with real pleasure. "Oh, *very* good. Not yet. But that is the right question." He sends you, next day, a page of last year's sums with the names cut out. You keep it. Someday it'll be worth more than he thinks.
    ~ trait("cunning", 8)
    ~ like("fang_ji", 10)
    ~ setflag("fang_books")
+ ["I'm not worthy. Let me think about it until I'm stronger."]
    "Modest. Yes. Take your time." He gets up; his knees crack. "Not too much of it," adds the elder, from the door, in the same voice.
    ~ trait("humble", 5)
    ~ like("fang_ji", 3)
+ {persona("proud") >= 25} ["You're a servant who learned to sell servants. I don't sit at that table." (Proud)]
    The servant with the lamp stops breathing. Something very old and very cold looks out of the elder's pleasant face, and it isn't one hundred and ninety: it's eleven, and it's carrying two buckets.
    "Yes," says Fang Ji quietly. "I was very good at stairs." He doesn't say goodnight.
    ~ trait("proud", 5)
    ~ like("fang_ji", -20)
    ~ setflag("fang_refused")
+ {persona("proud") < 25} [§lock:Proud 25§"You're a servant who learned to sell servants. I don't sit at that table."]
- -> END

=== fang_ji_5 ===
# id: fang_ji_5
# title: The Door He Leaves Open
# trigger: person
# who: fang_ji
# scene: 5
# gap: 90
# layer: 9
# cg: p_fang_ji
# kind: people
The side door of the Law Hall is open. It is never open. There's a lamp at the bottom of the stairs.
"Do come down," calls the elder. "It's only the first step that creaks."
The cellar is clean and dry. There are shelves on three walls. The jars are labelled in that lovely hand: names, dates, weights. In the middle of the room stand a scale, a chair, and Elder Fang Ji with his sleeves tied back, like a cook's.
"I thought we might stop pretending," he says. "It's so tiring, at my age. You've been looking at my door all this time. Well, this is what's behind it. Now you know, and I know that you know, and I'm Core Formation, and you," he says kindly, "are not. So. What does one do?"
On the lowest shelf there's an empty jar. The label is already written. It is your name, and he's left the date blank.
+ [Look at every jar. Read every name aloud.]
    It takes a long time. He doesn't stop you. He holds the lamp, in fact, and once he corrects how you say a name.
    When you come to the end, you don't look at him. You say, "I'll remember them." And you walk up the stairs with your back to a Core Formation elder, one step at a time, and the first one creaks.
    "Yes," you hear him say, below, to the shelves. "I do believe that's the one that will be trouble."
    ~ trait("righteous", 8)
    ~ trait("calm", 4)
    ~ like("fang_ji", -12)
    ~ setflag("fang_named")
+ ["One waits, Elder. You're patient. So am I."]
    He bows to you. It isn't mockery. "You would have been so *good* at this," says Fang Ji, with real regret. He takes the empty jar down, wipes it, and puts it back on the shelf with the label facing the wall. "When you're ready, then."
    ~ trait("calm", 7)
    ~ like("fang_ji", 6)
+ {flag("law_ledger")} ["One makes copies. Your ledger's in four different places, and one of them is a gossip." (the ledger)]
    For the first time since you've known him, nothing at all happens in his face. The lamp hisses.
    "Four," says Elder Fang Ji.
    "It may be five."
    He unties his sleeves, slowly, and rolls them down. "Then I think that we must *both* take very good care of your health," he says. It's the nicest threat you've ever made anyone swallow.
    ~ trait("cunning", 8)
    ~ like("fang_ji", -10)
    ~ setflag("fang_leash")
+ {not flag("law_ledger")} [§lock:the ledger from Su Wan's story§"One makes copies."]
+ [Smash the jar with your name on it]
    It breaks very loudly in that quiet place. He looks at the pieces, and then he takes a small brush and a pan down from a nail. He had them ready.
    "I have others," says the elder, sweeping. "But I'm glad to see you've got it out of your system. The last one wept."
    ~ trait("hot", 7)
    ~ like("fang_ji", -8)
- ~ setflag("fang_cellar")
~ log("Elder Fang Ji showed you what is under the Law Hall.")
-> END
