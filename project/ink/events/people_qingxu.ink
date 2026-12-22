// M1b.3 part E (DESIGN/20): the Qingxu Sect's people, five scenes each. Trigger "person"; played from the People
// screen, or (visit) when you are back at the sect. like(who, n) and trait(name, n) show what a choice did.
// Everybody here is an adult and the player may be fifteen: nothing in these scenes is romantic.
// Rewritten to DESIGN/30 Part 0; the secrets are those of DESIGN/32 §7. The Sovereign is never "he" or "she".
// Old Liu cannot say Ning Yu's name before the fourth name has come back (gem_scratched_name).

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
The gate of the Qingxu Sect stands at the end of a long stone stairway, grey and very old. On the bench beside it an old man is asleep with a wine gourd on his chest. This is Old Liu, the gatekeeper. People say that he is over seventy and has never cultivated for a single day, and the disciples step over his legs without looking down. # mood: 0=closed, you=calm
As you walk past him, he opens his cloudy eyes, and his whole body begins to tremble. "Master!" he cries, and he falls to his knees in the dust. The gourd rolls away and disappears down the slope. # mood: 0=shock, you=surprise
For a moment you cannot breathe. In your dream of the nine burning mountains, ten thousand voices called you by that word. # mood: you=shock
Then he sees your face clearly. The joy in his eyes slowly goes out, and only grief is left. "Forgive this old man," he says hoarsely. "I have drunk too much, child. I took you for somebody else." He turns his head away so that you will not see his tears. # mood: 0=sad, you=think
+ ["Who did you take me for?"]
    "For the master I served," he says, and every word is heavy. "It was long ago. Master went away one night, and I was told to wait at the gate until Master came home." He wipes his face with his sleeve, and then he looks at you in surprise. "Nobody ever asks me that, child. They only laugh." # mood: 0=tired, you=surprise
    ~ trait("honest", 5)
    ~ like("old_liu", 6)
+ [Climb down the slope and fetch his gourd]
    You climb down through the thorns, find the gourd and bring it back to him. Old Liu takes it with both hands and bows deeply, as a servant takes a gift from his lord. He only notices what he is doing when his forehead has almost touched the ground. # mood: 0=moved, you=calm
    "The young masters kick this gourd down the slope for fun," he says, and his lips tremble. "You are the first one who has ever brought it back. This old man will remember it." # mood: 0=fear, you=surprise
    ~ trait("humble", 5)
    ~ like("old_liu", 8)
+ ["I am not your master. Watch your gate, old man."]
    "No," he says quietly. "You are not." He does not defend himself. He sits down on his bench again, slowly, and you feel his eyes on your back until you have passed under the arch. # mood: 0=sad, you=think
    "Master used to speak to me in just that voice," you hear him murmur. There is no anger in it, only longing. # mood: 0=sad, you=calm
    ~ trait("proud", 5)
    ~ like("old_liu", 1)
- When you look back from the path, he is standing at the gate with a broom in his hands, and his back is as straight as a guard's. In the window behind him a small bronze lamp is burning, although it is bright day. # mood: 0=resolve, you=surprise
~ remember("old_liu", "He fell on his knees and called you Master. Then he saw his mistake and wept.")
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
Long after midnight somebody knocks at your shutter. Old Liu is standing outside with a small bronze lamp in his hand. Its flame is white, and it does not move in the wind. For once he does not smell of wine. # mood: 0=calm, you=surprise
"Forgive this old man for waking you," he says. "There is something I want to show you, child. Please." There is so much hope in his voice that you put on your shoes and follow him. # mood: 0=smile, you=doubt
He leads you to the great gate and kneels down on the paving stones. Everybody knows that a mighty formation once protected this gate. It has been dead for four hundred years, and three hundred scholars have tried in vain to wake it. Old Liu pushes one stone a finger's width to the left. A deep hum runs through the ground, blue lines flare up in the wall as high as the roof, and then all of it goes dark again. # mood: 0=sad, you=shock
You stare at him. A mortal gatekeeper has just done what no elder of this sect can do! "It wakes, but it does not stay awake," he says hoarsely, and he does not take his eyes off your hands. "What would you do, child?" # mood: 0=think, you=awe
+ {attr("comprehension") >= 20} [Follow the lines, and turn a second stone (Comprehension 20)]
    You do not need to think, and that is what frightens you. Your hand goes to a stone beside the left post by itself, and it gives the stone a quarter turn. # mood: 0=surprise, you=fear
    Blue light floods the gate from one end to the other! For eleven breaths the night is as bright as noon, and a pressure rolls down the mountain that silences every bird in the forest. Old Liu has sunk to the ground, and tears are running into his beard. "A quarter turn," he whispers. "Three hundred scholars, and not one of them ever thought of turning it." # mood: 0=weep, you=shock
    ~ insight(0.08)
    ~ like("old_liu", 8)
    ~ setflag("liu_gate")
+ {attr("comprehension") < 20} [§lock:Comprehension 20§Follow the lines, and turn a second stone]
+ ["Why do you ask me? Ask the scholars."]
    "The scholars would give me an answer out of a book," he says. "This old man wants to hear what you say when you do not know." You look at the dark wall for a while, and in the end you shake your head. "I do not know," you admit. # mood: 0=calm, you=think
    He nods, and he is not disappointed at all. "That is an answer too," he says. "Proud people cannot give it." Then he pushes the stone back into its place. # mood: 0=smile, you=calm
    ~ trait("honest", 4)
    ~ like("old_liu", 3)
+ [Sit down beside him, and look at the wall until dawn]
    You sit on the cold ground until you no longer feel your legs. Old Liu puts half of his coat around your shoulders and does not say a word. Shortly before dawn you understand something, and a shiver runs down your back. The lines do not point outwards, against enemies. All of them point inwards, towards the path. # mood: 0=warm, you=shock
    "It was not made to keep people out," you say slowly. "It was made to bring somebody home." The old man covers his eyes with his hand. "Yes, child," he says. "That is what it was made for." # mood: 0=moved, you=think
    ~ trait("calm", 6)
    ~ insight(0.05)
    ~ like("old_liu", 7)
+ ["If the Law Hall hears of this, they will ask how you can do it."]
    Fear appears in his face. "Will you tell them?" he asks. You shake your head, and only then does he breathe again. # mood: 0=fear, you=calm
    "You see the danger before others see it," he says. "That is good. The people in that hall are friendly when they talk to you, child. Do not let that deceive you." # mood: 0=think, you=doubt
    ~ trait("cunning", 6)
    ~ like("old_liu", 3)
- He brings you back to your door and shields the lamp with his hand the whole way. "Tell nobody that the gate has moved," he says before he leaves. "There is one who would hear of it, and he must never come here." He does not say who it is. # mood: 0=fear, you=think
-> END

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
Old Liu waits until the stairway is empty. Then he pulls you into the gatehouse and bars the door, and his hands are shaking. "This old man has only one treasure," he says. "Nobody has seen it for longer than you would believe. I want to show it to you, child." # mood: 0=fear, you=surprise
He lifts a flagstone from the floor under his bench. In the hole stands a wooden box, and in the box, wrapped in a cloth that has been washed until it is as thin as mist, lies half of a jade seal. The broken edge is black, and on the back somebody has carved nine circles, one inside the other. # mood: 0=sad, you=think
In your chest the gem begins to beat faster. This is no ornament. It is a gate seal, the key to the greatest formation of a sect. Whoever holds such a seal holds the lives of all the people behind the gate. # mood: 0=think, you=shock
"It was given into my hands, and it broke in my hands," says the old man, and he cannot look at you for shame. "I am keeping it for somebody. Would you... would you hold it once?" # mood: 0=shame, you=surprise
+ [Take the jade in your bare hand]
    It is warm. For the length of one breath you are standing high above the clouds, and below you burn ten thousand lamps. In front of you a thin man in a gatekeeper's coat bows so low that his cap falls off. "This servant will guard it with his life, Master!" he says, and he is so proud that his voice cracks. # mood: 0=smile, you=awe
    Then you are back in the gatehouse with half a piece of jade in your palm. Old Liu is holding on to your sleeve with both hands. He does not dare to ask what you have seen. He lets go of you slowly, one finger after the other. # mood: 0=fear, you=calm
    ~ trait("hot", 5)
    ~ insight(0.1)
    ~ like("old_liu", 8)
    ~ setflag("liu_jade")
+ ["Tell me about your master first."]
    The words burst out of him. "Master forgot to eat," he says. "Master read until dawn, and I stood outside the door with the soup and did not dare to knock. Once I broke a cup that was worth a whole town, and Master only asked whether I had cut my hand." # mood: 0=moved, you=think
    His voice fails, and he folds the cloth over the jade again. "All the world was afraid of Master. I never was. And then I did something, child, and I have not been able to wash it off." # mood: 0=shame, you=sad
    ~ trait("calm", 5)
    ~ like("old_liu", 10)
+ {persona("cunning") >= 25} [Say that you have seen the other half, and watch his face (Cunning)]
    It is a lie, and the blood leaves his face. "Where?" he cries, and he grips your arm so hard that it hurts. "Who had it? Did he walk without a sound? Did he smile at you?" In this moment you learn a great deal. There is another half, somebody took it, and Old Liu is more afraid of that person than of death. # mood: 0=terror, you=doubt
    Then he looks into your eyes and understands. He lets go of your arm. "You must not do that to an old man," he says in a broken voice. "Not with this." # mood: 0=hurt, you=shame
    ~ trait("cunning", 4)
    ~ like("old_liu", -2)
    ~ setflag("liu_jade")
+ {persona("cunning") < 25} [§lock:Cunning 25§Say that you have seen the other half, and watch his face]
+ ["Some things should stay in the ground."]
    He is silent for a while. "I tell myself that every morning," he says. He lays the jade back into the box and puts the heavy stone over it, and he strokes the stone once with his hand. "And every evening I take it out again." # mood: 0=tired, you=calm
    ~ trait("free", 5)
    ~ like("old_liu", 1)
- Before he opens the door, he bends down close to your ear. "If a stranger ever asks you about this seal, run," he says. "Do not answer him, even if he is kind. Do not drink what he offers you. Run to this old man." # mood: 0=fear, you=surprise
-> END

=== old_liu_4 ===
# id: old_liu_4
# title: The Carts Go South
# trigger: person
# who: old_liu
# scene: 4
# visit: true
# gap: 60
# layer: 6
# like: -10
# cg: p_old_liu
# kind: people
It is raining when Old Liu steps into your room. He is completely sober, and that alone makes your heart sink. He closes the door, listens for a moment, and then he speaks faster than you have ever heard him speak. # mood: 0=resolve, you=surprise
"There are three things, child. The first is the south farm. The Law Hall sends servants there, always those whom nobody would miss. I have guarded this gate for a long time, and I have seen every cart go out. Thirty people a year. A cart that goes to a farm carries tools. These carts carry straps." # mood: 0=angry, you=shock
He holds up a second finger. "At the bottom of the road somebody is waiting for them. He wears a grey robe, and every time he has a different face. But his feet make no sound on the gravel. In my whole life I have known only one person who walked like that." Fear appears in his eyes, and he does not go on. # mood: 0=fear, you=think
"And the third thing?" you ask. "The third is you," he says. "Elder Fang Ji has begun to ask me when you go out and when you come home. If he gives you something to carry, or if his nephew invites you for a walk, what will you do?" # mood: 0=think, you=doubt
+ ["I will open whatever he gives me, and look."]
    "That is good. Then close it again exactly as it was, and come to me first," he says. "At any hour, even if the whole mountain is asleep." He puts his hand on your shoulder, and you almost cry out. This old drunkard has a grip of iron. # mood: 0=calm, you=surprise
    There is no sadness in his eyes now, only resolve. "This old man was too late once," he says. "He will not be too late again." # mood: 0=resolve, you=calm
    ~ trait("hot", 4)
    ~ trait("free", 4)
    ~ like("old_liu", 5)
+ ["I will refuse, and I will tell him why."]
    "Heaven, you really would," he groans, and he rubs his eyes. There is fear in his voice, and there is pride as well. # mood: 0=moved, you=resolve
    "Then do it at noon, in the great courtyard, with a loud voice. Do it where three hundred people can hear you. He never acts in front of witnesses, child. If you must be brave, be brave in the light." # mood: 0=resolve, you=think
    ~ trait("honest", 6)
    ~ trait("righteous", 4)
    ~ like("old_liu", 5)
+ ["I will carry it. Then I will know where it goes."]
    He looks at you, and such pain comes into his face that you lower your eyes. "I knew one who thought like that," he says. "The strongest person under Heaven. That one also went alone, and told nobody." # mood: 0=pain, you=shame
    Then he takes a small tin whistle from his belt and presses it into your hand. "If you must do it, blow this. I will hear it, wherever you are." # mood: 0=warm, you=surprise
    ~ trait("cunning", 6)
    ~ like("old_liu", 3)
+ ["What is it to you what happens to servants?"]
    "I was a servant," says Old Liu, and his voice is very quiet. "There were three thousand of us. We carried the water and lit the lamps, and today nobody knows our names. Nobody except me." # mood: 0=sad, you=sneer
    You have hurt him, and he does not hide it. He goes to the door and stops with his hand on the wood. "I hope that you did not mean it, child," he says. # mood: 0=hurt, you=shame
    ~ trait("ruthless", 5)
    ~ like("old_liu", -6)
- He steps out into the rain without a hat. "Thirty a year," he says, more to himself than to you. "I let them pass, because a gatekeeper does not ask questions. I did not ask any on that other night either." # mood: 0=tired, you=sad
~ setflag("liu_warned")
-> END

=== old_liu_5 ===
# id: old_liu_5
# title: The Ninth Gate
# trigger: person
# who: old_liu
# scene: 5
# gap: 90
# layer: 8
# like: 10
# cg: p_old_liu
# kind: people
The first snow of the winter is falling. Old Liu has swept nine circles in front of the gate, one inside the other, and he is standing in the middle of them with the bronze lamp at his feet. Not one snowflake stays on the ground inside the circles. # mood: 0=calm, you=awe
"This old man has lied to you, child," he says. "I am more than three thousand years old. Gu Yunshan gave me this lamp, the one whom you call the Saint. As long as it burns, I cannot die. He told me to wait at the gate until Master comes home." He lays his hand on the grey stones. "This is the ninth gate of Jiuchong. He carried it here on his own back, stone by stone." # mood: 0=moved, you=shock
Your mouth is dry. Somebody who was on the mountain that night is standing in front of you, and he is alive! Then his strength leaves him, and he falls on his knees in the snow. # mood: 0=sad, you=shock
"You must hear the rest," he says. "When this gate was closed, no army in the world could break it. On the last night somebody came to me. It was the gentle one who carried Master's tea, and who never forgot to greet me. {flag("named_him") or flag("blames_him") or flag("blames_self"):Ning Yu. For three thousand years I could not remember his name, and now it has come back to me.|I still see his face. But his name has been cut out of my head, and every night I search for it.} 'Uncle Liu,' he said, 'open the ninth gate a little. There are guests who want to say farewell to Master.' He asked so kindly, child. So I opened it. Three hundred killers walked past me, and I was still bowing to them." # mood: 0=weep, you=think
He bends down until his forehead touches the stone. "It was I who opened the ninth gate. I have waited for my punishment, and I can no longer bear it. Tell me, child. Shall I put out the lamp?" # mood: 0=shame, you=surprise
+ ["No. Guard the gate a little longer."]
    He closes his eyes. The snow falls on his grey eyebrows, and for the first time since you have known him there is peace in his face. "Yes, Master," says Old Liu. # mood: 0=relief, you=sad
    Then he stands up, takes his broom and places himself beside the gate, as he must have stood there three thousand years ago. "Nobody will pass here again," he says. "Not if he begs me, and not if he smiles." # mood: 0=resolve, you=calm
    ~ trait("loyal", 8)
    ~ like("old_liu", 15)
+ ["You have waited long enough. Go and live."]
    "Live," he repeats, and it sounds like a word from a foreign language. He covers his face with both hands and weeps aloud. "Master would have said that too," he sobs. "Master would have sent me away, and then forgotten to eat." # mood: 0=weep, you=sad
    After a long time he picks up the lamp and holds it against his chest. "Thank you, child. In three thousand years nobody has offered it to me. But I opened this gate, and I will be the one who closes it." # mood: 0=moved, you=warm
    ~ trait("righteous", 5)
    ~ trait("free", 4)
    ~ like("old_liu", 12)
+ ["I am not your master. But I will be your friend, if you want one."]
    He looks down at the nine circles, and it is a long time before he can answer. "Master never had a friend," he says at last. "Master had servants and disciples, and all of us were on our knees. Perhaps that is why it ended as it did." # mood: 0=think, you=sad
    He holds out his hand to you, awkwardly, because he has only ever seen others do it. The hand is as cold as ice, and it does not want to let go. # mood: 0=shy, you=surprise
    ~ trait("honest", 8)
    ~ like("old_liu", 14)
+ {persona("ruthless") >= 25} ["Then pay for it. There is work to do in the Law Hall." (Ruthless)]
    He lifts his head. Slowly he stands up, and only now do you see how tall he is. The drunkard is gone. The air grows heavy, and the snow stops in the middle of its fall. # mood: 0=power, you=awe
    "As you command," says Old Liu softly. "Thirty a year have gone through my gate, and I know everybody who led them there." The broom in his hand no longer looks like a broom. # mood: 0=smile, you=resolve
    ~ trait("ruthless", 4)
    ~ like("old_liu", 10)
    ~ setflag("ally_liu_sword")
+ {persona("ruthless") < 25} [§lock:Ruthless 25§"Then pay for it. There is work to do in the Law Hall."]
- You have not told him who you are, and he has not asked. But when you walk away, the old gate begins to hum behind you, and all its blue lines are burning in the snow. # mood: 0=resolve, you=calm
~ setflag("liu_knows")
~ setflag("ally_old_liu")
~ log("Old Liu, the gatekeeper, confessed that he opened the ninth gate on the last night of Jiuchong.")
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
The kitchen has closed for the night. {rank == "servant": The steward rang the supper bell a quarter of an hour too early, and whoever was still at work gets nothing.|You have come late from the training ground, and after the bell even a disciple gets nothing.} You are about to leave with an empty stomach when somebody speaks to you out of the dark. # mood: 0=calm, you=tired
"Excuse me, I'm sorry, but I have some rice, if you don't mind that it's burnt." On the back step sits a young woman in the grey robe of a servant, with two bowls in her lap. She is about nineteen, thin and pale, and there is so little Qi in her that you can hardly feel it. "I'm Su Wan. I clean the east rooms, all nineteen of them," she says, and she blushes as she pushes one bowl towards you. # mood: 0=shy, you=surprise
A servant gets one bowl a day for her work, and nobody here gives any of it away. But there is no one else on the step. Both bowls belong to her. # mood: 0=calm, you=think
+ [Eat the rice, and thank her with a bow]
    You eat, and she watches you anxiously until the bowl is empty. "It was very good," you say, and you bow to her. Nobody bows to a servant on this mountain. Her eyes grow wide, and then she smiles for the first time. # mood: 0=joy, you=calm
    "I'm here every evening," she says quickly. "I mean, if you're ever late again. I'm sorry, I didn't mean that you should be late." # mood: 0=shy, you=smile
    ~ trait("humble", 4)
    ~ like("su_wan", 7)
+ [Divide the rice, and give her the bigger half]
    You push the bigger half back into her bowl. She apologises and pushes it over to you again, and you argue about it for longer than the meal takes. In the end she gives in, and she eats so fast that your heart aches. # mood: 0=shame, you=sad
    "My brother does that too," she says when the bowl is empty. "He always tells me that he isn't hungry." # mood: 0=sad, you=think
    ~ trait("righteous", 5)
    ~ like("su_wan", 9)
+ ["Who is the second bowl for?"]
    "For my brother," she says, and then she turns as white as the wall. "Su Ping. They sent him to the south farm. I still fetch his bowl, because if I stop, they'll take his name off the list. If the steward finds out, I'll get twenty strokes." She waits for your answer and does not dare to breathe. # mood: 0=terror, you=surprise
    You look out into the empty yard. "I saw only one bowl," you say. Her shoulders sink down, and she wipes her eyes with her sleeve. # mood: 0=relief, you=calm
    ~ trait("cunning", 4)
    ~ like("su_wan", 7)
+ ["I do not eat what servants leave."]
    "No, of course not," says Su Wan. "I'm sorry that I asked." She takes the bowl back, and shame burns on her cheeks. She does not say one word to defend herself. She only turns to the wall, so that you will not have to watch her eat. # mood: 0=shame, you=cold
    ~ trait("proud", 6)
    ~ like("su_wan", -8)
- When you go, you hear her whisper behind you. She is not praying, she is counting. "One hundred and eighty-one," she says into the dark. "One hundred and eighty-one days, Ping. I haven't forgotten any of them." # mood: 0=sad, you=shame
-> END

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
At noon Su Wan is standing in front of your door with a broom, so that everybody can see that she has a reason to be here. "I'm sorry to disturb you," she says quickly. "Can you read? I mean, can you really read? I only know the signs on the doors." # mood: 0=shy, you=surprise
From her sleeve she takes four letters, folded very small. They come from the Law Hall's farm in the south, from her younger brother Su Ping. He was seventeen when they sent him there. With the letters she keeps a drawing that she has made of him herself. It is clumsy and full of love: a round, honest face, a great many freckles, and one ear that stands out. # mood: 0=warm, you=think
"The steward read them to me. The food is good, the work is light, and he's getting fat," she says. "They told me that he writes every month. But the fifth letter should have come sixty-three days ago." Fear makes her voice thin. # mood: 0=fear, you=calm
You read the letters. They say exactly what she has told you, in a neat and even hand. # mood: 0=shy, you=think
+ {attr("comprehension") >= 18} [Lay all four side by side (Comprehension 18)]
    You put the four sheets next to each other, and your heart sinks. The same words stand in the same order, and in every letter the same stroke is missing from the character for "south". They were written in four different months, by a hand that was never tired, never happy and never homesick. Nobody writes home like that. This is the work of a clerk. # mood: 0=surprise, you=sad
    You tell her, and Su Wan sits very still. "He can't write at all," she says at last. "I thought he had found a friend who wrote for him. I was so glad that he had a friend." Then she lifts her head, and there is no fear in her voice any more. "Where is my brother?" # mood: 0=resolve, you=calm
    ~ trait("honest", 4)
    ~ like("su_wan", 8)
    ~ setflag("su_letters")
+ {attr("comprehension") < 18} [§lock:Comprehension 18§Lay all four side by side]
+ ["Something is wrong with these letters. I do not know yet what it is."]
    "You see it too!" she whispers, and tears of relief come into her eyes. "I've thought so for weeks, and I told myself that I was only being stupid. I'm sorry, I didn't mean that you are stupid." # mood: 0=moved, you=resolve
    She folds the letters along their old lines, one after the other. "Thank you," she says. "Until today I was the only one who was asking. Now there are two of us." # mood: 0=moved, you=smile
    ~ trait("honest", 6)
    ~ like("su_wan", 7)
+ ["He is well. There is much work on a farm in this season."]
    "Yes, that must be it," says Su Wan. "Of course. I'm sorry that I troubled you." She thanks you twice, and the fear disappears from her face. Tonight she will sleep. # mood: 0=relief, you=hollow
    You watch her walk away with her broom, and shame rises in you, because you lied so well. # mood: 0=smile, you=shame
    ~ trait("cunning", 5)
    ~ like("su_wan", 3)
+ ["Ask the Law Hall aloud, in front of everybody."]
    The blood leaves her face. But the next morning at roll call a small voice speaks up in the third row. "Honoured steward, my name is Su Wan. My brother Su Ping went to the south farm in the autumn. Please tell me when he may visit us." # mood: 0=fear, you=surprise
    Sixty servants turn their heads. Nobody has ever dared to ask this question. The steward smiles kindly and says that he will look into it. Then he takes out his brush and writes down her name. # mood: 0=resolve, you=fear
    ~ trait("hot", 6)
    ~ like("su_wan", 4)
- Later she tells you something that you cannot forget. "He was afraid of the dark when he was small," she says. "So I taught him to count until the fear goes away. Wherever he is, if he's afraid, then he is counting." # mood: 0=sad, you=think
-> END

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
In the middle of the night somebody scratches at your door. Su Wan is standing outside barefoot, with her shoes in one hand and a key in the other, and her teeth are chattering. # mood: 0=terror, you=surprise
"I clean the Law Hall on the ninth of every month," she whispers. "They give me this key for the brooms, but it also opens the ledger room. I'm sorry, I know what happens to people who go in there. They get fifty strokes, and then they're thrown off the mountain." Then she looks up at you, and all at once her voice is steady. "But Ping is in those books. I can't read fast enough. You can." # mood: 0=resolve, you=think
The ledger room smells of lamp oil and old paper. At the end of the shelf you find the book of the south farm, and when you open it, a chill runs down your back. There is no field in it and no harvest. There are thirty names for every year, and beside each name stand an age, a village and a price in pills. Under every page somebody has written the same sentence: "Left the mountain of their own will." # mood: 0=fear, you=shock
On the stairs a board creaks. # mood: 0=terror, you=fear
+ [Tear out the page, and jump through the window]
    The paper tears with a terrible noise. You seize Su Wan by the sleeve and jump. Behind you somebody shouts and lamps flare up, and the two of you run over the roof tiles until your lungs burn. Nobody follows you beyond the wall. The man who shouted does not want to explain to anyone what is written in that book. # mood: 0=shock, you=angry
    Under the pines you read the page to her by moonlight. The nineteenth name is Su Ping. "Three pills," she says slowly. "They sold my brother for three pills." You have the proof in your hand now, and the Law Hall knows that somebody has it. # mood: 0=sad, you=resolve
    ~ trait("hot", 7)
    ~ like("su_wan", 8)
    ~ setflag("law_ledger")
    ~ setflag("law_alarm")
+ {attr("soul") >= 20} [Read it once, learn it by heart, and put it back (Soul 20)]
    You read the page a single time, and your soul holds it fast, all thirty names and all thirty prices. When the night clerk opens the door, he sees only two people on their knees who are scrubbing the floor. "You've missed a corner," he says with a yawn, and he goes away again. # mood: 0=fear, you=calm
    Under the pines you make her sit down before you tell her. "Su Ping is the nineteenth name," you say. "He was never on a farm. They sold him." She does not scream, and she does not weep. She asks you for the price, and then she repeats it three times, so that she will never forget it. # mood: 0=hollow, you=sad
    ~ trait("calm", 6)
    ~ like("su_wan", 10)
    ~ setflag("law_ledger")
+ {attr("soul") < 20} [§lock:Soul 20§Read it once, learn it by heart, and put it back]
+ {persona("cunning") >= 25} [Drop the lamp, and shout "Fire!" (Cunning)]
    It is a small fire, and you shout very loudly. In a hall full of paper nobody asks who is passing the buckets. Su Wan and you stand in the row between clerks and guards until everybody is black with soot. When the smoke is gone, the book of the south farm is wet and burnt, and one page is missing. # mood: 0=fear, you=angry
    Su Wan has carried it out under her robe. Under the pines you read it to her, and at the nineteenth name she presses both hands to her mouth, so that nobody will hear her. # mood: 0=weep, you=sad
    ~ trait("cunning", 5)
    ~ like("su_wan", 7)
    ~ setflag("law_ledger")
+ {persona("cunning") < 25} [§lock:Cunning 25§Drop the lamp, and shout "Fire!"]
+ [Pull her behind the shelves, and leave without the book]
    You pull her behind the last shelf and hold your breath. A clerk comes in with a candle, picks up the scarf that he has forgotten and goes out again. You are safe, but Su Wan does not want to leave. You have to drag her the first few steps. # mood: 0=fear, you=resolve
    "He's in there," she sobs. "Ping is in that book, and we're leaving him behind!" # mood: 0=weep, you=pain
    ~ trait("calm", 4)
    ~ like("su_wan", 1)
- The next morning Su Wan cleans her nineteen rooms, as she does every day. But she no longer says that she is sorry when a man from the Law Hall walks past her. She looks at him, and she remembers his face. # mood: 0=cold, you=think
-> END

=== su_wan_4 ===
# id: su_wan_4
# title: The Thirtieth Name
# trigger: person
# who: su_wan
# scene: 4
# gap: 60
# layer: 6
# like: -10
# cg: p_su_wan
# kind: people
It is evening, and the Law Hall is almost empty. Su Wan is kneeling in the corridor beside a great bronze basin, and she is polishing it for the third time. In the metal you can see her face and yours. # mood: 0=calm, you=calm
"The steward was kind to me today," she says quietly. "He asked if I was tired. He asked if I had any family left who would miss me. He said that the air is better in the south." The cloth goes round and round. "Then they weighed me. They said it was for the winter coats." # mood: 0=hollow, you=think
A chill runs through you. {flag("law_ledger"):You remember the last page of the ledger. There were twenty-nine names on it, and one empty line.|Thirty servants go to the south farm every year. This year only twenty-nine have gone.} # mood: 0=tired, you=fear
"It's my own fault," she says. "In spring they tested my root again. I have two elements. I could be an outer disciple by now, with a robe and a room. But disciples live on the east peak, and only servants may clean this hall. So I pressed my Qi down until the stone stayed grey. I wanted to be close to the people who took Ping." She tries to smile, and her lips tremble. "They only take the weak ones. I was so proud of how weak I looked." # mood: 0=shame, you=shock
+ ["Then we have time until the coats come. I will find a way."]
    "You say that as if you were certain," she whispers. She is looking at your reflection and not at you. "Would you say it again? I'm sorry, I don't have to believe it. I only want to hear it once more." # mood: 0=sad, you=resolve
    You say it again, slowly, and you mean every word as an oath. She nods, and her hands stop trembling. # mood: 0=moved
    ~ trait("loyal", 7)
    ~ like("su_wan", 9)
+ [Teach her to fight, tonight and every night]
    Behind the woodshed you show her the first blow. She is terrible at it, and she apologises to the wooden post each time she hits it. But she no longer hides her root, and night after night her Qi grows like a fire that has been given air. # mood: 0=resolve, you=smile
    On the sixth night the post breaks in two, and both of you stare at the pieces. "I went up a layer," she says breathlessly. "I'm sorry, but I think I really went up a whole layer!" # mood: 0=joy, you=surprise
    ~ trait("hot", 4)
    ~ trait("righteous", 3)
    ~ like("su_wan", 10)
    ~ setflag("su_trained")
+ [Go to Zhou Hao. He is a bully, but he is Fang Ji's nephew]
    "And what do I get for it?" Zhou Hao asks loudly. Then you tell him about the scales, and his face turns white. He knows exactly what the scales mean. He shouts at you for a while about something else entirely, and then he leaves you standing there. # mood: 0=fear, you=resolve
    But the next morning Su Wan is moved to the kitchens, and nobody can say who gave the order. The kitchens never send anybody south. It will protect her for a month, or perhaps for two. # mood: 0=relief, you=think
    ~ trait("cunning", 5)
    ~ like("su_wan", 7)
    ~ like("zhou_hao", 3)
+ ["Run away tonight. Do not tell me where."]
    "I've thought of that," she says. "The gate book says which servants have gone out, and the Law Hall reads it every evening. I'd get as far as the river." She folds the cloth into a small square and puts it down. # mood: 0=sad, you=think
    "And if I run, nobody here will ask for Ping any more. There are three thousand people on this mountain, and I'm the only one who still says his name." # mood: 0=resolve, you=sad
    ~ trait("free", 6)
    ~ like("su_wan", 4)
- The first snow is thirty days away. In the yard behind the Law Hall, a carpenter is already mending the wheels of the cart. # mood: 0=fear, you=resolve
-> END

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
The winter coats have come, and there is none for Su Wan. Behind the Law Hall stands a cart without a light. There are no tools in it, only straps. # mood: 0=calm, you=shock
She is sitting in your room with her hands under her knees, so that they will not shake. Beside her lies a bundle no larger than a loaf of bread. In it are a pair of shoes, the four letters, and forty sheets of paper. On every sheet she has drawn the same round face with the same ear. # mood: 0=fear, you=sad
"On the stairs I decided to run," she says. "At the top of the stairs I decided to stay. I'm sorry, I know that it can't be both. They'll come for me before sunrise." She takes a deep breath. "Please don't tell me what I must do, {given}. Tell me what you would do, and then I'll see if I'm brave enough." # mood: 0=sad, you=think
+ ["Go to Old Liu. Nobody ever looks into the gatehouse."]
    Old Liu opens the door before you have knocked. He looks at her bundle, and then at the snow on her shoes, and anger comes into his tired eyes. "They want to lead another one through my gate," he says hoarsely. "Not this one." He takes the bundle out of her hands. "From today on you are my niece, child. You have always been my niece." # mood: 0=surprise, you=calm
    In the morning a clerk comes to ask about a missing servant. The gatekeeper's deaf niece gives him a bowl of soup, and he goes away again without having looked at her face. # mood: 0=relief, you=smile
    ~ trait("loyal", 6)
    ~ like("su_wan", 14)
    ~ like("old_liu", 5)
    ~ setflag("su_hidden")
+ ["Go home to Willow Ferry. I will walk with you to the river."]
    You walk the whole night and the days after it, and at every inn she nails one of her sheets to the wall. When you reach the ferry, she stands on the plank with her small bundle and cannot take the last step. # mood: 0=sad, you=calm
    "When you find out what they did with him, come and tell me," says Su Wan, and her voice is calm. "Even if it's the worst thing of all. I want to know it." Then the boat carries her into the mist. You can see her lifted hand for a long time. # mood: 0=resolve, you=sad
    ~ trait("righteous", 6)
    ~ wait(4)
    ~ like("su_wan", 12)
    ~ setflag("away_su_wan")
+ {persona("hot") >= 25} [Break the axle of the cart, so loudly that everybody comes to look (Hot-blooded)]
    You take a fence post, and you do not even try to be quiet. "Come out!" you roar. "Come out, all of you, and see what takes you to the farm!" By the time the axle breaks, there is a light in every window, and two hundred servants are standing in the snow. They look at the straps in the cart, and nobody says a word. # mood: 0=shock, you=rage
    That winter no servant goes south. But at the window of the Law Hall stands a thin old man with a calm face. He is looking at you, and at nobody else. # mood: 0=relief, you=doubt
    ~ trait("hot", 5)
    ~ like("su_wan", 13)
    ~ like("fang_ji", -15)
    ~ setflag("su_stays")
    ~ setflag("law_enemy")
+ {persona("hot") < 25} [§lock:Hot-blooded 25§Break the axle of the cart, so loudly that everybody comes to look]
+ ["Stay, and I will stay beside you. They take nobody in front of a witness."]
    You sit down together on the kitchen step where you first met, with two bowls of rice between you. The night is bitterly cold. Twice somebody comes around the corner with a lantern, sees two people and goes away again. At dawn the cart rolls out through the gate, and it is empty. # mood: 0=calm, you=cold
    "That was one night," says Su Wan with chattering teeth, and she begins to laugh and to cry at the same time. "One night! Now we only need all the others." # mood: 0=joy, you=relief
    ~ trait("calm", 4)
    ~ trait("loyal", 5)
    ~ like("su_wan", 13)
    ~ setflag("su_stays")
- That winter, boatmen and peddlers carry her sheets into every town between the mountains and the marsh. She drew the face, and you wrote the words that she told you: "Missing: Su Ping. If you have seen my brother, please write to his sister." # mood: 0=sad, you=resolve
~ setflag("ally_su_wan")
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
Three hundred and sixty steps lead from the spring up to the kitchens of the Qingxu Sect. At the hundredth step a broad young man in a brand-new robe is sitting on the wall, with a golden pin in his hair and two followers at his side. Four full buckets stand at his feet. In front of him an old servant is bowing with empty hands, and his knees are shaking. # mood: 0=proud, you=calm
"So you have no family?" the young man asks him. "Nobody at all who would ask for you?" The old servant shakes his head, and the young man writes it down on a slip of paper. Then he sees you, and he jumps to his feet. # mood: 0=surprise
"You there, stop at once!" he shouts, so loudly that people turn round on the stairs. "Do you know who I am? I'm Zhou Hao, twenty-two years old, and I'm already at the ninth layer of Qi Condensation! And do you know who my uncle is? Elder Fang Ji of the Law Hall! One word from me, and you'll sweep the south farm until you die!" # mood: 0=angry, you=surprise
He kicks one of the buckets towards you, and cold water splashes over your shoes. "New people carry the water here," he says. "All four buckets, and be quick about it!" # mood: 0=sneer, you=calm
+ [Carry all four buckets, without a word]
    You lift the buckets and climb. Zhou Hao walks beside you and makes jokes about your shoes, but you do not answer him, and you do not spill a drop. At the two-hundredth step he stops joking. At the three-hundredth he looks round to see whether anybody is watching, and then he pulls one bucket out of your hand. # mood: 0=surprise, you=resolve
    "You're only too slow for me!" he shouts, and his face is red. "I want my breakfast, that's all!" # mood: 0=angry, you=smile
    ~ trait("humble", 6)
    ~ like("zhou_hao", 4)
+ ["Those are not your buckets. Give them back to him."]
    "And what will you do if I don't?" roars Zhou Hao. He comes so close that you can smell the wine on his breath, and the Qi of the ninth layer presses against your chest. You look him in the eyes and say it a second time. "He's insulting Senior Brother Zhou!" somebody whispers. "He must be tired of living!" The old servant begs you with both hands to be silent. # mood: 0=rage, you=resolve
    In the end it is Zhou Hao who looks away. "Keep your stupid water, then!" he shouts. "I'll remember your face, do you hear me? My uncle will remember it too!" # mood: 0=shame, you=cold
    ~ trait("righteous", 6)
    ~ like("zhou_hao", -5)
+ ["The ninth layer? At the gate they told me the eighth."]
    "Who said that?" His voice jumps up and breaks. "Show me the man, and I'll break both his legs!" He storms down the stairs to find the liar, and his two followers run after him with their robes in their hands. # mood: 0=rage, you=think
    The old servant stares at you. Then he laughs until the tears run down his wrinkled cheeks, and you carry the buckets up together, two for him and two for you. "I haven't laughed since the spring," he tells you at the top. "Thank you, young one." # mood: 0=calm, you=laugh
    ~ trait("cunning", 6)
    ~ like("zhou_hao", -1)
+ [Kick the buckets down the stairs]
    Four buckets of spring water rush down a hundred steps, and the noise echoes between the walls. Everybody falls silent. The blood rises into Zhou Hao's face, his fist goes up, and for the length of three breaths you are certain that he will strike. # mood: 0=rage, you=cold
    Then he throws back his head and laughs. "This one has courage!" he shouts at his followers. "Did you two see that? That's what courage looks like! And what do I have? I have you!" # mood: 0=laugh, you=surprise
    ~ trait("hot", 7)
    ~ like("zhou_hao", 5)
- That evening one bed in the servants' hall is empty. The old man from the stairs has been sent to the south farm, people say, because the air is better there. Zhou Hao fetched him himself. # mood: 0=calm, you=shock
-> END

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
On the day of rest Zhou Hao comes looking for you, and half of the outer hall is walking behind him. "{surname}!" he roars, and it echoes from the roofs. "You and me, here on the stairs! Whoever is thrown off the landing first has lost!" # mood: 0=rage, you=surprise
The crowd pushes closer, and everybody speaks at once. "Is Senior Brother Zhou serious?" "He has had five sword teachers, and that blade cost four hundred spirit stones!" "Then the other one is finished." "I bet two spirit stones on Senior Brother Zhou!" # mood: 0=proud, you=doubt
Zhou Hao hears it, and his chest swells with pride. "If I win, you'll say in front of all these people that I'm the best sword of the outer hall!" he shouts. # mood: 0=proud, you=calm
"And if you lose?" you ask. He opens his mouth and closes it again. It is clear that he has never thought about it, and a trace of fear crosses his face. "Then I'll say that you are," he answers, and this time he does not shout. # mood: 0=fear, you=think
+ [Step onto the landing, and fight him]
    Zhou Hao bows, and he does it correctly. He has had good teachers. # fight: scene_steps # mood: 0=calm, you=calm
    {won:
        He flies backwards off the landing, straight into the arms of his followers. The crowd is dead silent. Everybody waits for him to scream for his uncle. Zhou Hao gets up, and his lips are trembling with shame. # mood: 0=shame, you=proud
        "{name} is the best sword of the outer hall," he says. Then he lifts his chin and shouts it so loudly that they must hear it at the gate, because a wager is a wager. Nobody expected that of him, and he himself least of all. # mood: 0=resolve, you=surprise
        ~ trait("proud", 5)
        ~ like("zhou_hao", 3)
    - else:
        You land on your back on the wet stones, and the crowd roars. "Say it!" pants Zhou Hao. You say it, everybody cheers for him, and his whole face shines with joy. # mood: 0=joy, you=pain
        Then he holds out his hand and pulls you to your feet. "That last turn of yours was good," he mutters, so that nobody else can hear it. "If you had done it sooner, I'd have been in trouble." # mood: 0=shy, you=surprise
        ~ trait("humble", 4)
        ~ like("zhou_hao", 7)
    }
+ ["You are the best sword of the outer hall. Now what have you won?"]
    The crowd falls silent. Zhou Hao has received exactly what he wanted, and there is no joy in his face at all. "You have to lose first!" he cries. "It doesn't count like that! It doesn't count, do you hear me?" # mood: 0=angry, you=smile
    Somebody in the last row giggles. His ears turn red, and he looks at you almost pleadingly. You understand that he has never in his life been praised by anybody who was not afraid of him. # mood: 0=shame, you=think
    ~ trait("calm", 6)
    ~ like("zhou_hao", -3)
+ ["Only for honour? Let them put spirit stones on it."]
    His eyes light up. The two of you hold the bets for the whole crowd, and you let them quarrel about the rules until the sun goes down. In the end nobody has fought, everybody has lost a little money, and twenty spirit stones are lying in your hand. It is more than an outer disciple gets in two months. # mood: 0=joy, you=smile
    Zhou Hao puts his heavy arm around your shoulders. "You're a clever one, {surname}!" he laughs. "My uncle would like you!" Then he hears what he has said, and the laughter dies on his lips. # mood: 0=laugh, you=surprise
    ~ trait("cunning", 5)
    ~ money(20)
    ~ like("zhou_hao", 7)
- When the crowd has gone home, he is still sitting on the landing in the dusk. All the windows of the Law Hall are lit. He looks up at them, and he does not stand up. # mood: 0=sad, you=calm
-> END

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
It is the middle of the night when somebody kicks against your door. Zhou Hao is standing outside, and for the first time he has no followers with him. "I'm not here!" he says, much too loudly, and he pushes past you and sits down on your bed. "If anybody asks, I was never here! Do you know who my..." He does not finish the sentence. # mood: 0=angry, you=surprise
In the light of your lamp you see dark rings under his eyes. On the back of his neck there are five bruises, and together they have the shape of a hand. # mood: 0=tired, you=shock
"I spilled his tea, that's all," he says. "He pressed my face down on the table, and he went on talking to his guest for a whole hour. He wasn't even angry. My uncle is never angry." His voice breaks, and he shouts so that you will not notice it. "He paid for everything I have, for my teachers, my sword and this robe! I owe him my life! And I can't sleep, do you understand? I haven't slept through a night for months!" # mood: 0=rage, you=sad
+ ["You can sleep here. I will take the floor."]
    "I don't need your pity!" he snaps. Ten breaths later he is asleep with his boots on. Twice in the night he screams, and both times it is the same words. "Don't look at me! Please, don't look at me!" # mood: 0=terror, you=think
    In the morning he is gone. He has folded the blanket, and he has done it very badly, because servants have always done it for him. On top of it lies a flask of sword oil that costs more than your bed. # mood: 0=calm, you=surprise
    ~ trait("righteous", 5)
    ~ like("zhou_hao", 12)
+ ["He is hurting you. Say it as it is."]
    "He's TRAINING me!" he shouts. Then he looks at the wall, and all the anger runs out of his face. "He's hurting me," he whispers, as if somebody were standing behind the door. He jumps up and runs out into the dark. # mood: 0=fear, you=sad
    The next day at roll call he is twice as loud as usual, and he does not look at you once. But when the steward of the Law Hall comes down the row towards you, Zhou Hao is suddenly standing in between. # mood: 0=resolve, you=surprise
    ~ trait("honest", 7)
    ~ like("zhou_hao", 7)
+ ["What did your uncle talk about while he held you down?"]
    He tells you, and his voice becomes smaller with every word. There was a guest in a grey robe, very polite, whose steps he had not heard. There was a number: thirty before the winter. And there was a complaint that the last ones had not kept long enough. # mood: 0=fear, you=think
    "It's about the farm," says Zhou Hao. "It's only about pigs, it must be about pigs!" He looks at you, and there is naked fear in his eyes. He knows very well that nobody was speaking of pigs. # mood: 0=terror, you=shock
    ~ trait("cunning", 6)
    ~ like("zhou_hao", 4)
    ~ setflag("zhou_number")
+ ["So the great Zhou Hao can cry."]
    He stands up. For the length of one breath he looks exactly like his uncle, calm and cold, and a chill runs down your back. "You'll wish that you had never seen it," he says, and this time he does not shout. # mood: 0=cold, you=fear
    The door falls shut behind him. He came to you because he did not know where else he could go, and you have sent him back. # mood: 0=sad, you=shame
    ~ trait("ruthless", 7)
    ~ like("zhou_hao", -16)
- Later that night the side door of the Law Hall opens and closes again. You are standing at your window, and you see nobody come out. You do not hear any steps either. # mood: 0=calm, you=fear
-> END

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
"Come for a walk with me!" says Zhou Hao. "We'll go up to the pass, because the view is famous!" It is a freezing morning, and the sweat is running down his face. # mood: 0=fear, you=doubt
The whole way up he talks without stopping, about his sword, about his five teachers and about his uncle. At the last bend he suddenly falls silent. Two men with cloths over their faces are standing in the snow, and killing intent lies in the air. One of them holds a sack, and it is just large enough for you. # mood: 0=fear, you=shock
"Is that the one from the list?" he asks. "Our master in grey pays double for this one." # mood: 0=shock, you=angry
The blood leaves Zhou Hao's face. "You said that you only wanted to talk!" he cries. "My uncle swore it to me! He said..." Then his eyes fall on the sack, and his voice dies. You look at him, and you see shame in his face, but no surprise. He has known it the whole way up, and he was only hoping that it would not be true. # mood: 0=shame, you=cold
+ [Fight, and see on whose side he stands]
    You do not wait until he has made up his mind. # fight: scene_pass # mood: 0=fear, you=resolve
    {won:
        When it is over, the two men are lying in the snow. Beside your footprints there is a second line of them, and Zhou Hao is staring at the blood on his expensive sword. His whole body trembles. # mood: 0=terror, you=tired
        "I hit him," he says. "I really hit one of them! I was on your side, wasn't I?" He seizes your sleeve like a drowning man. "Tell me that I was on your side!" # mood: 0=fear, you=surprise
        ~ trait("hot", 5)
        ~ like("zhou_hao", 10)
        ~ setflag("zhou_turned")
    - else:
        You are on the ground, and the sack is already over your head. Then you hear Zhou Hao scream. He screams his uncle's name and rank, and what the Law Hall will do to these men and to their families, again and again, until his voice cracks. The hands let go of you. # mood: 0=rage, you=fear
        When you pull off the sack, he is standing in front of you with a split lip. He is holding his sword with both hands, and he has turned his back to you, because he is protecting you. # mood: 0=resolve, you=surprise
        ~ trait("humble", 3)
        ~ like("zhou_hao", 8)
        ~ setflag("zhou_turned")
    }
+ {persona("cunning") >= 25} ["You are early. Elder Fang said that you should take the nephew." (Cunning)]
    The two men look at each other, and then they look at Zhou Hao. "The nephew?" one of them asks slowly. "The elder said nothing about that." "Of course not," you say. "Would he tell it to you while the nephew is listening?" They begin to quarrel about it in low voices. By the time they have finished, the two of you are on the other side of the ridge. # mood: 0=surprise, you=smile
    Zhou Hao laughs wildly for half a mile. Then he falls on his knees and vomits into the snow. "They believed you," he says. "They believed it at once, and so do I. He would have let them take me, and he would have said that it was a pity." # mood: 0=hollow, you=sad
    ~ trait("cunning", 5)
    ~ like("zhou_hao", 9)
    ~ setflag("zhou_turned")
+ {persona("cunning") < 25} [§lock:Cunning 25§"You are early. Elder Fang said that you should take the nephew."]
+ [Seize Zhou Hao by the collar, and jump down the slope]
    The slope is steep and long. You roll through snow and branches, and at the bottom you lie there with a bleeding forehead and fight for air. Nobody follows you. Zhou Hao is lying on his back beside you, and he is staring at the sky. # mood: 0=tired, you=pain
    "You took me with you," he says. "I led you to them, and you took me with you." Tears run down his temples into the snow. "Why would anybody do that for me?" # mood: 0=weep, you=calm
    ~ trait("righteous", 6)
    ~ injure(5)
    ~ like("zhou_hao", 14)
    ~ setflag("zhou_turned")
+ [Step behind Zhou Hao, and let them take what stands in front]
    You take one step back. The two men do not care who fills their sack. He shouts your name once, and there is more surprise in it than fear. You walk down the mountain and do not turn round. # mood: 0=fear, you=cold
    Late in the night he comes back over the wall with a broken wrist. Nobody knows what he promised them. He stands under your window for a long time, and for the first time since you have known him, Zhou Hao has nothing to say. # mood: 0=shame, you=surprise
    ~ trait("ruthless", 9)
    ~ like("zhou_hao", -30)
- The next morning Elder Fang Ji meets you in the great courtyard. He returns your bow politely, and he asks how you liked the view from the pass. # mood: 0=fear, you=cold
-> END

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
Zhou Hao is waiting for you behind the practice hall. He has had no followers for weeks. He has grown thin, and the golden pin is gone from his hair. In both hands he is holding a single shoe, a worn shoe of straw, such as servants wear. # mood: 0=sad, you=surprise
"I fetch them," he says. He tries to shout it, and he cannot. "My uncle gives me a name, and I go to the servants' hall and say: come along, you're lucky, you're going to the farm. And they thank me, every one of them." # mood: 0=shame, you=shock
"Once I hid behind the cellar stairs, because I wanted to know. A man in a grey robe came, and he was friendly to them. He asked a gardener whether he was afraid, and he took his face between his hands. Then the man in grey fell down like an empty coat." Zhou Hao is shaking so hard that he can hardly speak. "And the gardener stood up and smoothed his sleeves. He looked straight at me, behind the stairs. 'Good evening, young man,' he said. 'You should be asleep.' It was not the gardener's voice." # mood: 0=terror, you=fear
Cold sweat runs down your back. "This belongs to one called Su Ping," he goes on, and he lifts the shoe. "Freckles, and one ear that stands out. He'd lost it on the path, and I promised that I'd bring it to him. The grey man looked at him and said, 'What an honest face. I will keep this one for later.'" Tears run down his cheeks. "I haven't slept since that night. And I still went and fetched the next ones. I fetched the old man with the buckets, and he thanked me too." # mood: 0=weep, you=shock
+ ["You were afraid. What will you do now?"]
    He thinks about it for a long time. You have the feeling that nobody has ever asked him that and then waited for his answer. "I'm a coward," says Zhou Hao at last. "Everybody knows it. But I'm HIS coward, and he never locks a door when I'm in the room." # mood: 0=think, you=calm
    He puts the shoe inside his robe, over his heart. His hands are still trembling, but there is resolve in his eyes. "Tell me which door you need." # mood: 0=resolve, you=surprise
    ~ trait("righteous", 5)
    ~ like("zhou_hao", 12)
    ~ setflag("ally_zhou_hao")
+ ["You knew what comes for them, and you still fetched them."]
    "Yes," he says. He does not shout, and he does not speak of his uncle. He sits down in the dust and puts his arms over his head. After a while you sit down beside him, because there is nobody else who would. # mood: 0=shame, you=sad
    "I'll write it down," he says from under his arms. "Everybody I fetched, with the day and the name and what they said to me on the way. I remember all of it, and I wish that I didn't." # mood: 0=sad, you=calm
    ~ trait("honest", 7)
    ~ like("zhou_hao", 8)
    ~ setflag("ally_zhou_hao")
+ ["Good. Go home, pour his tea, and do not spill it."]
    He stares at you. Slowly he understands, and he wipes his face with his sleeve. Then he plants his feet on the ground and takes a deep breath. "UNCLE!" he shouts at the wall, loud and stupid and cheerful. "What a wonderful cup! Is your guest coming tonight?" Nobody in the world would suspect him. # mood: 0=joy, you=smile
    The grin stays on his face, but it cannot reach his eyes. "How long must I do it?" he asks. "Until I am strong enough," you say. "Then hurry," says Zhou Hao, and his voice is full of fear. "Please, hurry." # mood: 0=fear, you=resolve
    ~ trait("cunning", 6)
    ~ like("zhou_hao", 9)
    ~ setflag("ally_zhou_hao")
    ~ setflag("zhou_spy")
+ ["Forget it. Whoever talks about that cellar ends up in it."]
    "That's what my uncle said," says Zhou Hao. "Those were his very words." He looks at you, and something goes out in his eyes. You believe that it was hope. # mood: 0=sad, you=cold
    He puts the shoe down in front of your feet, very carefully, as one puts shoes before a door. Then he walks away, and he does not boast, and he does not threaten you, and he does not look back. # mood: 0=hollow, you=shame
    ~ trait("ruthless", 6)
    ~ like("zhou_hao", -18)
- One foot of Su Ping is bare, wherever he is. You think of his sister, who counts the days, and you do not know how you will tell her. # mood: 0=sad, you=sad
-> END

// ================================================================ Elder Fang Ji 方忌
=== fang_ji_1 ===
# id: fang_ji_1
# title: A Kind Old Man
# trigger: person
# who: fang_ji
# scene: 1
# cg: p_fang_ji
# kind: people
On the third day of the month a clerk calls you to the Law Hall. The Elder of this hall is one hundred and ninety years old, and he has reached Core Formation. With one finger he could kill everybody in the outer sect. But all the servants say that Fang Ji is a kind man, and when you come in, he stands up from his desk and pours the tea for you himself. # mood: 0=smile, you=calm
"Please sit down, Disciple {surname}," he says in a calm and friendly voice. "There are three thousand and eleven people on this mountain, and I try to know every one of them. You sleep in the fourth bed from the door. You take two bowls of rice in the morning. Your roof was leaking, and I have had it repaired." You did not tell anybody that your roof was leaking. # mood: 0=smile, you=shock
{shown >= 4:"The Testing Stone found {shown == 4:four|five} elements in you. A pseudo root," he goes on, and there is real pity in his voice. "Such people have the hardest road of all.|"I have read what the Testing Stone said about your root," he goes on. "But a stone does not know everything, and it is a cold way to judge a young person.} I often think of those who are weak and alone. If one of them did not come to breakfast one morning, would anybody notice it?"
He smiles, and he holds out the cup to you with both hands. The tea smells wonderful, and the hair on the back of your neck stands up. # mood: 0=smile, you=fear
+ ["I would notice it, Elder."]
    "Would you?" He puts down the teapot and looks at you attentively. "That is a good heart, Disciple {surname}. Eleven people have given me that answer in this room, and I still remember all of their names." # mood: 0=think, you=doubt
    He means it as praise. But a shiver runs down your back, because you are certain that he will not forget this day either, nor the hour, nor a single word that you have said. # mood: 0=calm, you=fear
    ~ trait("righteous", 6)
    ~ like("fang_ji", -4)
+ [Thank him humbly, and tell him as little as you can]
    You bow and thank the elder for his great kindness. He asks about your parents, your village and your friends, and to every question you give a polite answer with nothing in it. The brush in his hand does not move. # mood: 0=calm, you=smile
    "You have thanked me four times, and you have told me nothing," he says when you stand up to go. He does not sound angry. "You are careful. Careful people grow old in this sect. I am the proof of it." # mood: 0=smile, you=doubt
    ~ trait("humble", 4)
    ~ trait("cunning", 3)
    ~ like("fang_ji", 5)
+ [Tell him the truth about your root]
    You tell him everything, and he listens with his head slightly bent. "Thank you," says the elder. "The truth saves so much time." His brush is already moving, and he writes down every word in small, beautiful characters. # mood: 0=think, you=calm
    Only when you are standing on the stairs again do you understand what troubled you. The book in which he wrote was not the register of the sect. There was no title on it. # mood: 0=calm, you=shock
    ~ trait("honest", 6)
    ~ like("fang_ji", 6)
    ~ setflag("fang_root")
+ [Leave the tea on the table, and do not touch it]
    He sees it, of course. He goes on speaking about the harvest, which was two hundred and six sacks smaller than last year. Then he reaches across the table, takes your cup and drinks it himself, down to the last drop. # mood: 0=calm, you=surprise
    "It is only tea," he says gently. "But you are right. In one so young, caution is worth more than talent." You bow, and you feel sweat between your shoulder blades. # mood: 0=smile, you=fear
    ~ trait("calm", 5)
    ~ like("fang_ji", 2)
- When the door has closed behind you, you hear a brush scratch over paper. You stand still and listen. He is writing for a long time. # mood: 0=calm, you=think
-> END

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
In the afternoon a clerk of the Law Hall puts a box down on your table, and with it a note in beautiful handwriting. "Would Disciple {surname} be so kind as to carry this to the lower road before dark? A carter is waiting there. The box weighs nine pounds, and it bears three seals. I need not ask you to leave them closed. Fang Ji." # mood: 0=smile, you=doubt
It sounds like a request, but the request of an elder is an order. Whoever disobeys the Law Hall can be driven from the mountain the same evening, and no other sect will open its gate to somebody like that. # mood: 0=calm, you=cold
The box is as long as your arm. When you tilt it a little, something inside clinks softly, like a great many small bottles. The clerk is watching you, and he looks frightened. "I have never asked what is in it," he says quickly, and he goes. # mood: 0=calm, you=think
+ [Open the box]
    You warm a knife and lift off the three seals without breaking them. Inside, packed in red silk, lie thirty little jade bottles. There are a few drops of blood in each of them, and around each neck somebody has tied a lock of hair. You read the labels, and your stomach turns. A name, an age, a village and a weight. # mood: you=shock
    Somebody will sit down before this box and choose, as rich people choose silk at the market. You close it exactly as it was, seal by seal. Only when you have finished do your hands begin to shake. # mood: you=fear
    ~ trait("free", 5)
    ~ dao(-0.01)
    ~ setflag("fang_box")
+ [Deliver it with the seals unbroken, and see who takes it]
    The carter is a silent man with grey cloth wound around his hands. He counts the seals, weighs the box in his arms and puts fifteen spirit stones into your palm. "Tell the elder that my master is not content," he says. "The last ones did not keep. Four years, and they were finished." # mood: 0=calm, you=calm
    You carry the message to the Law Hall. Elder Fang Ji listens to it with a calm face, but his fingers close tightly around the brush. "Four years," he repeats. "Then thirty will soon not be enough for him." He looks up as if he had forgotten that you were there. "You were very punctual, Disciple {surname}. You may go." # mood: 0=think
    ~ trait("cunning", 5)
    ~ money(15)
    ~ like("fang_ji", 6)
    ~ setflag("fang_buyer")
+ [Send it back with a note: "It is too fragile for my clumsy hands, Elder."]
    Within the hour the clerk is standing at your door again. This time he brings no box, only a slip of paper with two words on it. "How wise." The second word is underlined. # mood: 0=smile, you=fear
    You hold the paper into the flame of your lamp and watch it burn. Then you push your table against the door, and you sleep in your clothes. # mood: 0=calm, you=resolve
    ~ trait("calm", 4)
    ~ like("fang_ji", -4)
+ [Let it fall down the great stairs, in front of everybody]
    The box bursts on the seventh step, and little jade bottles roll down between forty people. A kitchen maid picks one of them up and reads the label aloud. It is her own name. She reads it a second time, and then her voice is gone. # mood: 0=calm, you=shock
    "Medicine," says a steward at last, much too loudly. "That is for medicine!" Everybody agrees with him at once, because the other thought is too terrible. The elder is not angry with you. In the evening he sends you ointment for your fingers. # mood: 0=smile, you=surprise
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
The gong of the Law Hall has been struck, and sixty people are standing along the walls. In the middle of the hall kneels Old Peng, who has cleaned the stables of this sect for twenty years. One spirit stone is missing, and he is accused of having stolen it. "I am sorry, honoured Elder," he stammers. "I took nothing. I am sorry." # mood: 0=calm, you=surprise
"I would much rather believe you, Old Peng," says Elder Fang Ji from the high seat, and his voice is full of regret. "But a sect of three thousand people cannot live without rules, and the sect must live. For theft, the rule is one year of work on the south farm." A whisper of fear runs along the walls. Nobody has ever come back from the south farm. # mood: 0=sad, you=cold
"Unless somebody saw something," the elder adds. His calm eyes wander from face to face, and they stop at yours. The whole hall turns to look at you, and your heart beats up in your throat. "Disciple {surname}. On that morning you were forty steps away from the stables. What did you see?" # mood: 0=calm, you=fear
You were there. You saw nothing at all, because nothing had happened. # mood: 0=smile, you=think
+ ["I saw him the whole morning. He cleaned the stables, and he took nothing."]
    It is a lie, and you tell it with a straight back. The clerk's brush stops in the middle of a word. "Well," says the elder after three breaths. "Then all of us are relieved." # mood: 0=surprise, you=resolve
    Outside on the stairs Old Peng falls on his knees and presses your sleeve against his face, and he weeps so hard that he cannot thank you. When you look back through the open door, the clerk is writing your name into a second book. # mood: 0=calm, you=relief
    ~ trait("righteous", 5)
    ~ trait("cunning", 3)
    ~ like("fang_ji", -8)
    ~ like("su_wan", 5)
    ~ setflag("peng_saved")
+ ["I saw nothing, Elder, and nobody else did. Is that enough to condemn a man?"]
    "Who dares to question the elder?" somebody whispers. The hall is so quiet that you can hear the lamps burn. Fang Ji lays the tips of his fingers together and considers it. "By the law?" he says at last. "No. By the law it is not enough." # mood: 0=think, you=cold
    He lets Old Peng go, and in front of all sixty people he praises your clear mind. He smiles while he does it, and you feel as if a hand were slowly closing around your neck. # mood: 0=smile, you=fear
    ~ trait("honest", 7)
    ~ like("fang_ji", -3)
    ~ like("su_wan", 4)
    ~ setflag("peng_saved")
+ [Say nothing]
    The silence lasts until it has become an answer. "One year, then," says the elder sadly. "The air there will do him good." Old Peng thanks him with his forehead on the floor. # mood: 0=sad, you=shame
    When they lead him past you, he lifts his head. There is no anger in his eyes. He is only surprised, and you know that you will see that look again when you try to sleep. # mood: 0=calm, you=sad
    ~ trait("calm", 3)
    ~ trait("ruthless", 4)
    ~ like("fang_ji", 6)
    ~ like("su_wan", -8)
+ {dark} ["Yes. I saw him take it." (dark)]
    Old Peng looks up at you, and he does not understand. They have already led him out through the side door before he finds his first word. # mood: 0=calm, you=bitter
    "Thank you, Disciple {surname}," says Elder Fang Ji. "That was useful." On the clerk's desk lies a purse with sixty spirit stones, and your name is written on it. It was already lying there when you came in. # mood: 0=smile, you=shame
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
Elder Fang Ji comes to your room himself, with a single servant who carries the lamp. An elder of Core Formation does not visit disciples, he sends for them. You kneel down to greet him, and he lifts you up with his own hands. # mood: 0=smile, you=surprise
"I will be open with you, because you have earned it," he says when he has sat down. "Twenty-eight years ago the spirit vein under this mountain began to dry up. We had three thousand people, and pills for two hundred. The Xuanji Sect had already drawn our fields on its maps. Then a man in a grey robe came to my door. He offered me nine hundred pills a year and his protection. For that he asked for thirty people." # mood: 0=calm, you=think
He folds his hands, and they are completely still. You cannot find any shame in his face. "Thirty die, and three thousand live. That is one in a hundred. I have done this sum every night for twenty-eight years, and I have never found a mistake in it. The sect must live. On every New Year's Day the Sect Master thanks me for the pills, and he has never once asked me where they come from." # mood: 0=calm, you=shock
Cold sweat stands on your forehead. He has said it aloud, and he did not even lower his voice. "I am growing old, and my nephew is a fool," he says. "I need somebody who can do this sum after me. You would never lack anything again. What do you say, Disciple {surname}?" # mood: 0=tired, you=fear
+ ["No."]
    He waits for more, but there is no more. "Nine people have refused me," he says slowly. "All of them made long speeches about justice, and three of them came back a week later. You are the first one whom I believe." # mood: 0=surprise, you=calm
    He stands up and smooths the blanket where he was sitting. For a moment there is something like sorrow in his face. "It is a great pity," says Elder Fang Ji. "I do not like to waste anything." # mood: 0=sad, you=cold
    ~ trait("righteous", 8)
    ~ trait("honest", 3)
    ~ like("fang_ji", -12)
    ~ setflag("fang_refused")
+ ["First I would have to see the books, Elder."]
    For the first time you see him truly smile. "That is the right question," he says. The next day the clerk brings you one page of last year's accounts. Everything is on it, the pills, the rice and the oil for the lamps. But on the left side, where the names stood, somebody has cut thirty little holes into the paper. # mood: 0=joy, you=think
    You hide the page under a floorboard. He believes that he has bought you with it. One day it will be worth more than he thinks. # mood: 0=calm, you=cold
    ~ trait("cunning", 8)
    ~ like("fang_ji", 10)
    ~ setflag("fang_books")
+ ["I am not worthy, Elder. Please let me grow stronger first."]
    "Modesty is a good quality," he says. "Take your time." He stands up, and the servant lifts the lamp. You bow until you no longer see his shoes. # mood: 0=smile, you=calm
    At the door he turns round once more, and his voice is as friendly as before. "I can wait for two years, Disciple {surname}. After that I shall have to find another use for you." # mood: 0=smile, you=fear
    ~ trait("humble", 5)
    ~ like("fang_ji", 3)
+ {persona("proud") >= 25} ["You were a servant who learned to sell servants. I do not sit at such a table." (Proud)]
    The servant with the lamp stops breathing. The air grows as heavy as stone, and your knees want to bend. For the length of one breath the calm face is gone, and behind it you see a hungry child of eleven, who carries two buckets up a mountain. # mood: 0=cold, you=shock
    "Yes," says Fang Ji quietly. "I carried water for nine years. That is how I learned what a servant weighs." The pressure disappears. He leaves without wishing you a good night, and the lamp trembles in his servant's hand. # mood: 0=tired, you=fear
    ~ trait("proud", 5)
    ~ like("fang_ji", -20)
    ~ setflag("fang_refused")
+ {persona("proud") < 25} [§lock:Proud 25§"You were a servant who learned to sell servants. I do not sit at such a table."]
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
The side door of the Law Hall is always locked. Tonight it stands open, and at the bottom of the stairs a light is burning. "Please come down, Disciple {surname}," calls a calm voice. "Only the first step creaks." # mood: 0=calm, you=surprise
You expected chains and blood. But the cellar is clean and quiet, and it looks like the hall of ancestors in a great family. Small wooden tablets cover three of the walls, row above row, and before each row a lamp is burning. On every tablet stand a name, an age and a village. You begin to count them, and your throat grows tight. # mood: 0=calm, you=awe
"Eight hundred and fifty-two," says Elder Fang Ji. He is going from lamp to lamp with a can of oil, and he does not hurry. "I come here every evening. The first one is Ma Shun. When I was a servant, he gave me half of his rice, and I would have died without it. I chose him before all the others. If I had spared him, what right would I have had to take a stranger?" # mood: 0=sad, you=shock
Then he turns to you. "You have been watching my door for a long time. Now you know what is behind it, and I know that you know. I have reached Core Formation, and you have not. What shall we do?" On the lowest shelf stands a new tablet. Your blood turns cold, because it bears your own name. Only the date is missing. # mood: 0=calm, you=fear
+ [Read every name aloud, from the first to the last]
    It takes half the night. He does not stop you, and he holds the lamp for you. After the third row you hear that he is speaking with you, softly and from memory. He does not look at the tablets once, and he does not miss a single name. At "Su Ping, seventeen years, Willow Ferry" your voice fails, and he says it for you. # mood: 0=warm, you=sad
    "I will remember them too," you say when the last name has been read. Then you turn your back on a cultivator of Core Formation, and you climb the stairs, one step after the other. "Yes," you hear him say behind you, very quietly. "This one will be the end of me." # mood: 0=tired, you=resolve
    ~ trait("righteous", 8)
    ~ trait("calm", 4)
    ~ like("fang_ji", -12)
    ~ setflag("fang_named")
+ ["We wait, Elder. You are patient, and so am I."]
    He bows to you, and there is no mockery in it. "You would have been so good at this," he says, and the regret in his voice is real. # mood: 0=sad, you=sneer
    He takes the tablet with your name from the shelf, wipes a drop of oil from it and puts it back with its face to the wall. "I will not write the date today," says Elder Fang Ji. "Come back when you are strong enough to end it. Or come back when you are wise enough to go on with it." # mood: 0=think, you=cold
    ~ trait("calm", 7)
    ~ like("fang_ji", 6)
+ {flag("law_ledger")} ["Your ledger has been copied, Elder. It lies in four different towns." (the ledger)]
    For the first time since you have known him, nothing moves in his face at all. "Four towns," he repeats. "You once asked me whether anybody would notice if somebody did not come to breakfast," you say. "If I do not come to breakfast, four people will stand up in four markets and read thirty names aloud." # mood: 0=shock, you=resolve
    A lamp hisses in the silence. Elder Fang Ji sets down the can of oil, and cold sweat is shining on his forehead. "Then it seems that I must take very good care of your health," he says politely. From this night on, nobody in the Law Hall dares to touch you. # mood: 0=smile, you=proud
    ~ trait("cunning", 8)
    ~ like("fang_ji", -10)
    ~ setflag("fang_leash")
+ {not flag("law_ledger")} [§lock:the ledger from Su Wan's story§"Your ledger has been copied, Elder."]
+ [Break the tablet with your name on it]
    The wood breaks with a loud crack, and you throw the two pieces at his feet. "I am not one of your thirty!" you shout, and all the little flames tremble. # mood: 0=calm, you=rage
    He looks at the pieces without anger. Then he takes a clean tablet out of his sleeve, and a brush. "I always prepare two," says the elder. "Please, Disciple {surname}. Do not make me use the second one." # mood: 0=cold, you=resolve
    ~ trait("hot", 7)
    ~ like("fang_ji", -8)
- When the bell rings for breakfast the next morning, you are standing in the courtyard, and you are counting the servants. From this day on, you can no longer stop doing it. # mood: 0=calm, you=sad
~ setflag("fang_cellar")
~ log("Elder Fang Ji showed you the cellar under the Law Hall: eight hundred and fifty-two names on small wooden tablets.")
-> END
