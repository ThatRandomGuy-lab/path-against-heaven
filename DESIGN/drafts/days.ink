// DESIGN/41 §2 (L7): one great day in the year of every region. Trigger "soul": GreatDays.take_part starts these scenes, the big one
// the first time and "<id>_again" in the later years. An adult from here may be with you: then soul("name") and the rest speak of
// that person. There may also be nobody (soul("name") == ""), and every scene works without them. The person may be a friend or
// an enemy, so the first words ask for that. None of it is romantic: the hero may be fifteen.
// What the hero remembers of the old life: gem_awakening always sets one of the flags vow_revenge, vow_truth, vow_self.
VAR day_turn = 1   // which of the yearly variants this is

// ================================================================ Wanbao · The Feast of Ten Thousand Lamps
=== day_lamps ===
# id: day_lamps
# title: The Feast of Ten Thousand Lamps
# trigger: soul
# cg: ev_city_market_night
# kind: world
On the first full moon of the year Wanbao, the city in which everything has its price, gives something away. In every street people are pressing paper lamps into each other's hands, red ones and white ones, fish and dragons, and nobody asks for a single coin. "Take one! Take one!" "Ten thousand must swim, or it will be a bad year!" You let the crowd carry you down to the great canal. # mood: you=surprise
On the bank an old lamp-maker is sitting behind his last frames. He has folded lamps for sixty-one years, he says, and he holds out a white one to you, together with a brush. "One wish," he says. "Write it down, and tell nobody. The water carries it to Heaven, and Heaven does not read what has already been spoken aloud." # mood: you=calm
{soul("name") != "":
    {soul_is("feud"): A few steps farther on {soul("name")} is kneeling at the water, your enemy. {soul("He")} looks at the lamp in your hands, and at {soul("his")} own, and turns away without a word. Nobody draws a weapon on this night. # mood: 0=cold, you=doubt|{soul_is("friend"): "There you are!" calls {soul("name")}, and makes room for you on the bank. # mood: 0=smile, you=smile|Beside you {soul("name")} is kneeling, {soul("sect") == "": a rogue cultivator|of the {soul("sect")}}, with a brush between {soul("his")} teeth. You nod to each other. # mood: 0=calm, you=calm}}
    {soul_is("proud"): {soul("He")} hides {soul("his")} paper behind {soul("his")} sleeve while {soul("he")} writes, as if somebody could steal the wish.|{soul_is("humble"): "May one also wish something for others?" {soul("he")} asks the lamp-maker. "One may," says the old man. "Hardly anybody does it."|{soul_is("hot"): {soul("He")} writes in such large characters that {soul("he")} has to ask for a second lamp.|{soul_is("cunning"): {soul("He")} writes one wish on the outside for curious eyes, and the true one on the inside.|{soul("He")} thinks for a long time, and then {soul("he")} writes a single character.}}}} # mood: 0=think, you=smile
}
You dip the brush into the ink. Two or three characters would be enough, and yet you hesitate. {(flag("vow_revenge") or flag("vow_truth") or flag("vow_self")): For nine hundred years you wished for nothing, because you took what you wanted. Now you are kneeling in the cold among bakers and carters, and your heart is beating.|You have never had much to wish for that could be given away for nothing.} What do you write? # mood: you=think
+ ["Let me rise higher than anybody before me."]
    The characters stand there black and firm. When you set the lamp on the water, the current takes it at once, and it overtakes three others before the first bridge. "That one is in a hurry!" laughs a merchant beside you. You look after it until it is one light among thousands, and hunger burns in your chest. # mood: you=resolve
    ~ trait("proud", 4)
    ~ insight(0.03)
+ [Write only a name: somebody whom you do not want to lose]
    You write the name and nothing else, for you cannot think of anything that would have to stand beside it. The lamp swims slowly and keeps close to the bank. You walk beside it for a while. Then the canal bends, and you have to let it go on alone. # mood: you=moved
    ~ trait("loyal", 4)
    ~ dao(0.01)
+ [Write nothing, and let the lamp swim empty]
    The lamp-maker has seen it. "It happens once or twice in a year," he says. "Either such people have everything, or they do not dare." You set the lamp on the water. It carries nothing, and so it swims higher than all the others, and for a moment you envy it. # mood: you=calm
    ~ trait("calm", 4)
    ~ dao(0.01)
- Then a gong booms. From the Tower of Ten Thousand Treasures a strip of red silk rolls down, three floors long, and a steward of the Wanbao Pavilion lifts his arms. "The riddle of the year!" he cries. "One answer for each guest! Whoever solves it takes this box home!" The box is of black lacquer, and nobody has won it for three years. The crowd pushes forward. # mood: you=surprise
"The beggar receives as much of me every morning as the richest merchant," it says. "Nobody can lay me aside for tomorrow. In this city everybody sells me, and nobody has ever been able to buy me back." "Luck!" shouts somebody. "Rice!" shouts somebody else. The steward shakes his head and smiles. # mood: you=think
All faces are turned upwards. Only you happen to look down, and you see a pair of hands at work in the crowd, painted with gold up to the wrists. A purse disappears, and then a ring, and nobody feels anything. And behind you on the canal a single lamp has run aground in the reeds, and its flame is growing small. # mood: you=surprise
+ [Go up to the red silk, and give an answer]
    -> day_lamps_riddle
+ [Follow the golden hands]
    -> day_lamps_thief
+ [Go back to the water, and look after the lamp]
    -> day_lamps_reeds

=== day_lamps_riddle ===
"One answer," says the steward politely, and hundreds of people fall silent to hear it. You read the lines once more. Beggar and merchant receive the same. One cannot save it. Everybody sells it. # mood: you=think
+ ["Luck."]
    "The beggar would not agree with you, Fellow Daoist," says the steward, and the crowd laughs. It is not a wicked laugh. Somebody claps you on the shoulder, and somebody else at once shouts another wrong answer. # mood: you=shame
    You think about it on the whole way home. In the middle of a bridge you stop. You have been standing about for half the night because of this riddle, and nobody will ever give you that half of the night back. Of course! You laugh aloud, all alone, and two night watchmen look at you with concern. # mood: you=laugh
    ~ insight(0.03)
    ~ trait("humble", 4)
    ~ log("At the Feast of Ten Thousand Lamps you gave the wrong answer, and found the right one on the way home.")
+ ["Sleep."]
    "Not bad," says the steward. "But the beggar sleeps better than the merchant. They do not receive the same." The merchants in the first row laugh loudest of all, and there are dark rings under their eyes. # mood: you=smile
    A tired man with ink on his fingers gives you a cup of hot wine. "I would have said the same," he sighs. "I have sold mine for twenty years, day and night, and what do I have? A large house, and I am never in it." Then he turns pale, puts down his cup and runs home. You have not won the box. But you believe that somebody has just won something. # mood: you=surprise
    ~ insight(0.02)
    ~ trait("calm", 3)
    ~ dao(0.01)
    ~ log("At the Feast of Ten Thousand Lamps you gave a wrong answer, and it was the right one for somebody else.")
+ ["Time."]
    The smile disappears from the steward's face. He had hoped to put the box back into the cellar for a fourth year. "Time," he repeats. "A day has the same length for everybody. Correct." For one breath it is quiet, and then the whole square roars. # mood: you=joy
    In the box lie eighty spirit stones, and on top of them a slip of paper: "You have just spent some of it here." You laugh, and then you grow quiet. {(flag("vow_revenge") or flag("vow_truth") or flag("vow_self")): Three thousand years, you think. Nobody knows better than you do how that is.|You are a cultivator. All your struggle is about nothing else than a little more of it.} {soul("name") != "" and soul_is("friend"): "You will pay for the wine tonight," says a well-known voice behind you.|When you go home, strangers bow to you.} # mood: you=awe
    ~ money(80)
    ~ insight(0.05)
    ~ trait("proud", 3)
    ~ rumour("At the Feast of Ten Thousand Lamps {name} solved the riddle of the red silk. For three years nobody had been able to do it!")
    ~ log("Solved the riddle of the red silk at the Feast of Ten Thousand Lamps, and won the black box.")
- -> END

=== day_lamps_thief ===
The hands belong to a woman of about fifty in a dyer's apron. You follow her down three flights of steps, to a place where a narrow ditch branches off from the great canal. There she kneels down. She lays the stolen coins into paper lamps, lights them, and sets them on the black water. # mood: you=surprise
"You walk loudly for a cultivator," she says without turning around, but her shoulders are trembling. "This water runs down to the Lower Ring. Nobody there writes wishes on this night. They stand in the ditch with nets and wait. Call the guards, if you must. But let me light the last six first." # mood: you=think
+ [Hold her fast, and call the guards]
    They come quickly, for tonight there is a reward. A merchant gets his ring back and presses fifty spirit stones into your hand. The woman does not defend herself. When they lead her past you, she looks at the six lamps that are standing dark on the stones. # mood: you=cold
    You have done what the law demands. On the way back you see that gold paint has stuck to your fingers. You wash your hands in the canal, and it does not come off. Far below in the dark somebody is standing in the ditch with a net, and waiting. # mood: you=doubt
    ~ money(50)
    ~ trait("ruthless", 3)
    ~ dao(-0.03)
    ~ log("Caught the thief with the golden hands at the Feast of Ten Thousand Lamps, and received fifty spirit stones.")
+ {stones >= 20} [Kneel down beside her, and lay twenty spirit stones into the last lamps]
    ~ money(-20)
    She looks at the spirit stones, and then at you, and her mouth opens. A family in the Lower Ring lives for half a year on one of them. "They will believe that Heaven has made a mistake," she whispers. Then she shows you how to fold the paper so that the weight does not pull it under. # mood: you=smile
    You light the lamps, and they float away into the darkness, six small golden points. After a while a cry comes up from below, and then many voices. The woman holds her painted hands in front of her face. You have never heard such joy. # mood: you=moved
    ~ trait("righteous", 5)
    ~ dao(0.04)
    ~ log("At the Feast of Ten Thousand Lamps you helped a thief to send golden lamps down to the poor.")
+ {stones < 20} [§lock:20 spirit stones§Lay something of your own into the last lamps]
+ ["I have seen nothing." Turn around, and go]
    "Wait," she says when you are already on the steps. Something flies through the air, and you catch it. It is your own purse. You had not noticed that it was missing. "I did not know that you were a decent person," she says, and she is deeply ashamed. # mood: you=shock
    You count the money under the next lantern. Nothing is missing. On the contrary: there is a small brass token in it, with a hand on it, and no explanation. Weeks later a pickpocket will see it at your belt in the crowd, turn pale, and apologise to you. # mood: you=laugh
    ~ trait("free", 5)
    ~ insight(0.02)
    ~ rumour("On the night of the lamps there is a thief in Wanbao with golden hands, and she steals only from those who will not notice it.")
    ~ log("Saw the thief with the golden hands at the Feast of Ten Thousand Lamps, and saw nothing.")
- -> END

=== day_lamps_reeds ===
You wade into the reeds, and the water is so cold that it takes your breath away. The lamp is clumsily folded, out of the wrapping paper of a pill shop, and the wish is written on the outside, where everybody can read it. The one who wrote it did not know that one hides it. # mood: you=surprise
"Please let Mother wake up," it says in large, crooked characters. "We live at the dyers' bridge, behind the blue door. I can write no more, the paper is full." # mood: you=moved
+ {soul_can("pill")} [Go to the blue door, and take your Meridian Healing Pill with you]
    A child opens, looks at the lamp in your hand and says nothing at all. The woman on the mat has been lying there for nine days. For a mortal, one crumb of such a pill is enough. You dissolve it in water and hold up her head, and when the window grows grey, she asks for soup. # mood: you=resolve
    "Heaven is quick," says the child with great respect. You do not contradict it. The rest of the pill stays on the windowsill, wrapped in the paper of the lamp, and when you go home through the empty streets, the snow is squeaking under your shoes, and you are not cold. # mood: you=warm
    ~ give("healing_pill", -1)
    ~ trait("righteous", 6)
    ~ dao(0.05)
    ~ log("Found a wish in the reeds at the Feast of Ten Thousand Lamps, and fulfilled it with a Meridian Healing Pill.")
+ {not soul_can("pill")} [§lock:a Meridian Healing Pill§Go to the blue door with a pill that can wake her]
+ [Go to the blue door, and see what your two hands can do]
    A child opens, looks at the lamp in your hand and lets you in. The woman on the mat is burning with fever. But you can lead the heat out of the body with your own Qi, thread by thread, and so you kneel there for two nights with your palm on her forehead. # mood: you=tired
    On the second morning she opens her eyes and is frightened of you. The child is not. It has fallen asleep against your back. You can hardly stand when you go, and every meridian aches, and somebody has put three boiled eggs into your pocket. It is all that they had in the house. # mood: you=moved
    ~ wait(2)
    ~ injure(8)
    ~ trait("loyal", 4)
    ~ dao(0.04)
    ~ log("Found a wish in the reeds at the Feast of Ten Thousand Lamps, and sat for two nights beside a stranger's bed.")
+ [Shield the flame with your hand, and push the lamp back into the current]
    It is not for you, and you should not have read it. The flame grows large again behind your hand. Then you give the lamp a push, and it turns once around itself, and the current takes it. Among ten thousand lights it is the smallest. # mood: you=calm
    You stand in the water until you can no longer see it. Somebody up there will read it, you tell yourself. Somebody will be responsible for it. The whole way home you think of a blue door, and when you wake up in the night, you are still thinking of it. # mood: you=doubt
    ~ trait("calm", 4)
    ~ insight(0.04)
    ~ log("Pushed a stranded lamp back into the current at the Feast of Ten Thousand Lamps. You had read the wish.")
- -> END

=== day_lamps_again ===
# id: day_lamps_again
# title: Lamps on the Water
# trigger: soul
# cg: ev_city_market_night
# kind: world
~ day_turn = 1
{chance(0.34):
    ~ day_turn = 2
- else:
    {chance(0.5):
        ~ day_turn = 3
    }
}
{
- day_turn == 1:
    Again the first full moon of the year stands over Wanbao, and again ten thousand lamps are swimming on the great canal. This time there is fog. One sees neither the water nor the other bank, nor the people who are singing over there, only lights that come out of nowhere and go into nowhere. The old lamp-maker recognises you. "You are still alive," he says, satisfied, and he gives you a lamp. # mood: you=smile
- day_turn == 2:
    This year the great canal is frozen, for the first time in nineteen years. The people of Wanbao have set their lamps on the ice all the same, and the wind is pushing them along, so that ten thousand lights glide across the canal like a herd of glowing animals. The old lamp-maker recognises you. "Sixty years, and I am still learning something," he says, and he gives you a lamp. # mood: you=awe
- else:
    This year it is raining on the feast. All of Wanbao is standing on the bank and holding umbrellas over the lamps instead of over itself, merchants beside porters, wet to the skin and in the best of moods. The old lamp-maker's place is empty. A young woman with the same quick fingers gives you a lamp. "He is only at home with a cold," she says, before you can ask. # mood: you=relief
}
{soul("name") != "":
    {soul_is("feud"): On the other bank you see {soul("name")}. Neither of you greets the other. But when the wind puts out your lamp, a light comes over the water, as if by accident, and stops in front of you. # mood: 0=cold, you=surprise|{soul_is("hot"): "I know what I am wishing for!" {soul("name")} tells you, and has to be stopped at the last moment from saying it aloud. # mood: 0=laugh, you=laugh|{soul_is("proud"): {soul("name")}, who is standing beside you, says that the whole thing is childish nonsense. {soul("His")} lamp is the most carefully folded one far and wide. # mood: 0=proud, you=smile|{soul("name")} is standing beside you, and together you look after your two lamps, until nobody can say any more which one is whose. # mood: 0=calm, you=calm}}}
}
Then the gong booms, and the red silk rolls down from the tower with the riddle of the year. # mood: you=surprise
{
- day_turn == 1:
    You read: "I fall into the water and do not get wet. I climb over every wall and knock at no door. When the last lamp goes out, I am gone." # mood: you=think
- day_turn == 2:
    You read: "I answer in every language and have learned none. I always have the last word, and I have never said the first." # mood: you=think
- else:
    You read: "As long as I am with you, I belong to you alone. Give me to your best friend, and tomorrow the whole market owns me." # mood: you=think
}
+ ["A shadow."]
    { day_turn == 1:
        -> day_lamps_right
    - else:
        -> day_lamps_wrong
    }
+ ["An echo."]
    { day_turn == 2:
        -> day_lamps_right
    - else:
        -> day_lamps_wrong
    }
+ ["A secret."]
    { day_turn == 3:
        -> day_lamps_right
    - else:
        -> day_lamps_wrong
    }

=== day_lamps_right ===
"Correct!" cries the steward, and the square cheers. This year the box is smaller, for the Wanbao Pavilion has become careful. Forty spirit stones lie in it, and a ticket for next year's feast, although the feast has never cost anything. # mood: you=joy
{soul("name") != "" and not soul_is("feud"): "I knew it, too," says {soul("name")}. "I only wanted to be polite." You buy hot chestnuts for both of you, and you eat them on the bridge until your fingers are black.|You buy hot chestnuts and eat them on the bridge, all alone, and it is one of the best meals of the year.} Below you the lights drift out into the dark. One year more, you think. You look for your own lamp and wish it a good journey. # mood: you=warm
~ money(40)
~ insight(0.03)
~ trait("proud", 2)
~ log("Solved the riddle at the Feast of Ten Thousand Lamps.")
-> END

=== day_lamps_wrong ===
"Very fine," says the steward kindly, "and wrong." The crowd sighs with you. A small girl on her father's shoulders calls out the right answer, and the whole square turns around to her. The steward has to blow his nose before he can hand over the box. # mood: you=surprise
{soul("name") != "" and not soul_is("feud"): "I would have said the same," says {soul("name")} loyally. "Then we are both stupid," you answer, and you drink a cup of hot wine to it.|The girl carries the box past you with both arms and beams at you, and you have to beam back.} It is difficult to be angry about anything on this night. You set your lamp on the water, and this time you do not hesitate for so long over what you write. # mood: you=smile
~ dao(0.02)
~ trait("humble", 3)
~ log("At the Feast of Ten Thousand Lamps a child on her father's shoulders knew the riddle better than you.")
-> END

// ================================================================ Yunmu · The Thunder Lecture
=== day_thunder ===
# id: day_thunder
# title: The Thunder Lecture
# trigger: soul
# cg: ev_realm_abode
# kind: world
For three days the storm has been standing over the Yunmu Mountains and does not move on. Four hundred cultivators are sitting on the Thundercloud Cliffs, outer disciples beside elders, soaked to the bone. Everybody has tied a rope around the waist, and the other end is fastened to an iron ring in the rock. In some years the wind takes three or four of them all the same. # mood: you=awe
At the outermost point, where no ring has been driven into the stone, sits an old man in a patched robe. He has no rope. Nobody knows his name, his sect or his realm. Once a year he comes and speaks between two bolts, never more than three sentences, and people have broken through walls because of them on which they had been beating their fists for decades. Others have understood nothing at all. # mood: you=think
{soul("name") != "":
    {soul_is("feud"): Eight ropes away from you sits {soul("name")}. You have both noticed it, and you both know how easily a rope tears. For three days neither of you has slept. # mood: 0=threat, you=doubt|{soul_is("friend"): {soul("name")} has fastened {soul("his")} rope to the same ring as you. "If you fly, then I fly, too," {soul("he")} shouts against the wind. # mood: 0=laugh, you=smile|Beside you sits {soul("name")}, {soul("sect") == "": a rogue cultivator|of the {soul("sect")}}. The wind is so strong that you have only spoken with your hands so far, and all the same you have already shared your last dry cake. # mood: 0=smile, you=smile}}
    {soul_is("proud"): {soul("He")} sits quite upright, as if the storm had been told to take note of {soul("him")}.|{soul_is("hot"): {soul("He")} shouts back at every clap of thunder.|{soul_is("calm"): Rain is running over {soul("his")} closed eyelids, and {soul("he")} does not even blink.|{soul("He")} pulls {soul("his")} head between {soul("his")} shoulders at every bolt and is ashamed of it each time.}}} # mood: 0=closed, you=calm
}
One rule is older than all others here: whoever puts up a shield of Qi must go, for the lightning looks for Qi. So you sit in the rain like mortals. {(flag("vow_revenge") or flag("vow_truth") or flag("vow_self")): Once you sat above such a storm and sent it away with one word, because it disturbed you. It never occurred to you to listen to it.|You have never felt so small, and strangely enough it does you good.} There are still places to be had. Where do you want to sit when he speaks? # mood: you=resolve
+ [Out at the edge, close beside the old man]
    You crawl forward on hands and knees until your rope is stretched tight. Here the wind has teeth. A bolt strikes the rock ten paces away, and for a moment you see your own bones. But you hear the old man breathe, quietly and evenly, as if he were sitting in a garden. # mood: you=fear
    ~ trait("hot", 4)
    ~ injure(6)
+ [In the middle, where the ropes cross]
    Shoulder to shoulder with strangers one does not freeze so much. Somebody passes a leather bottle along the rows, and nobody asks whose it is. An elder with three gold rings on her sleeve moves aside to make room for you. In this rain all robes have the same colour. # mood: you=smile
    ~ trait("humble", 4)
    ~ dao(0.01)
+ [At the back, under the overhang, where it is dry]
    From here you see everything: the four hundred bent backs, the black wall of the clouds, and the small figure out there on the edge. You will not hear every word. But you see things that nobody notices up at the front. Before each bolt, for instance, the old man lifts his head a little. Before, not after. # mood: you=think
    ~ trait("cunning", 4)
    ~ insight(0.02)
- On the third evening the old man stands up, and four hundred people stop breathing. A bolt splits the sky. "The lightning does not hate the tree," he says into the silence behind it. He says it without raising his voice, and everybody hears it. # mood: cg: sc_tianhen_road # mood: you=awe
The second bolt is so near that the ropes hum. "Whoever makes a fist is holding only his own hand." Somebody behind you begins to weep and does not know why. # mood: you=surprise
Then for a long time nothing comes. The clouds turn slowly. The old man smiles like somebody who is waiting for a guest who always comes too late. The third bolt runs across the entire sky, from one end to the other, and in its light he looks straight at you. "Do not be where it strikes." # mood: you=shock
When you can see again, the edge is empty. The rain stops as if somebody had closed a door. "What did he mean?" "It was about tribulations!" "No, about swords!" Four hundred people are talking at the same time. You are not talking. It is still there in you, warm and unfinished, and you know: if you give it a meaning now, that will be the one that you keep. # mood: you=think
+ ["Heaven means nothing by it. It is not a punishment, and I need not be afraid of it."]
    The lightning does not hate the tree. You say it to yourself, and something that has sat behind your breastbone for as long as you can remember lets go. All the misfortune that has ever struck you was looking for nobody. You had always believed that you had to earn it somehow. # mood: you=relief
    You remain sitting on the wet stone until the stars are out, and you weep a little, and it does not hurt. When the next tribulation comes one day, you will be afraid of the pain, as everybody is. But you will no longer be afraid that Heaven knows your name. # mood: you=calm
    ~ dao(0.05)
    ~ trait("calm", 5)
    ~ log("Heard the Thunder Lecture on the cliffs: \"The lightning does not hate the tree.\"")
+ ["I am holding on too tightly. To everything."]
    You look down at yourself. You have wound the rope three times around your hand, and the hand is white. For three days you have not noticed it. Slowly you open your fingers, one after the other, and the Qi, which has been standing still in your arm for months, begins to flow. # mood: you=surprise
    {soul("name") != "" and soul_is("friend"): "What are you doing?" asks {soul("name")} in alarm. "Nothing," you say. "For the first time."|An old woman two rows farther on is watching you, and she opens her own hand, too, hesitantly, like a child that is to give something back.} It costs you a whole night to untie the knots. In the morning a barrier has disappeared in you that you had taken for a part of yourself. # mood: you=joy
    ~ insight(0.12)
    ~ trait("humble", 4)
    ~ log("Heard the Thunder Lecture on the cliffs: \"Whoever makes a fist is holding only his own hand.\"")
+ ["One must be faster than what is coming!" Untie the rope, and dance with the next bolt]
    You run out to the edge and laugh. The clouds are still there, and they still have one bolt left. You feel it before it falls, on the skin, in the teeth, and you leap. It strikes the place where you have just been standing, and the stone melts. And again! Four hundred voices cry out. # mood: you=power
    { chance(0.5):
        Three times you are not where it strikes. The fourth time you only stumble, and it goes past you by the width of a hand and splits the rock. In the glowing crack lies a piece of star iron, which fell here long before there were sects. "Madness!" whispers somebody full of envy. You are still laughing. # mood: you=joy
        ~ mat("Star Iron", 1)
        ~ insight(0.05)
    - else:
        Twice you are not where it strikes. The third time you are. When you come to yourself, two strangers are carrying you down the mountain, your hair is smoking, and you cannot feel your left arm. "What was it like?" asks one of them reverently. "Fast," you say. But something of it has stayed in your meridians. # mood: you=pain
        ~ injure(40)
        ~ insight(0.09)
    }
    ~ trait("hot", 5)
    ~ rumour("At the Thunder Lecture {name} untied the rope and danced with the lightning!")
    ~ log("Heard the Thunder Lecture on the cliffs, and danced with the lightning.")
+ {attr("comprehension") >= 24} ["It was not three sentences. It was one." (Comprehension 24)]
    The tree, the fist, the place. Everybody takes one of them home and quarrels about it with the others. But he lifted his head before every bolt and not after it, and he spoke in the pause. There is a place between one beat and the next where nothing has been decided yet. The lightning is not there, and neither is the fist, nor the one who is afraid. # mood: you=awe
    You close your eyes and look for this place in your own breath, and it has always been there. When you open them, the old man is sitting beside you and wringing out his sleeve. "One in ten years," he says contentedly. "That is enough for me." Then there is only a wet spot on the stone. # mood: you=shock
    ~ insight(0.2)
    ~ dao(0.03)
    ~ trait("calm", 4)
    ~ log("Heard the Thunder Lecture on the cliffs, and understood that the three sentences were one.")
+ {attr("comprehension") < 24} [§lock:Comprehension 24§"It was not three sentences. It was one."]
- -> END

=== day_thunder_again ===
# id: day_thunder_again
# title: The Hermit Speaks Again
# trigger: soul
# cg: ev_realm_abode
# kind: world
~ day_turn = 1
{chance(0.34):
    ~ day_turn = 2
- else:
    {chance(0.5):
        ~ day_turn = 3
    }
}
Again the clouds are standing over the Yunmu Mountains, and again four hundred ropes are humming on the Thundercloud Cliffs. You already know where the iron rings are, and which leather bottle one should not refuse. # mood: you=calm
{soul("name") != "":
    {soul_is("feud"): Not far from you {soul("name")} is tying {soul("his")} rope. You look at each other, and then you both look at the knot, and each of you ties his own one twice. # mood: 0=cold, you=doubt|{soul_is("proud"): "This year I will understand it before you do," says {soul("name")}, and {soul("he")} sits down beside you. # mood: 0=proud, you=smile|{soul_is("humble"): "Last year I understood nothing," says {soul("name")}, and {soul("he")} sits down beside you. "It was beautiful all the same." # mood: 0=shy, you=smile|{soul("name")} sits down beside you without a word, as if you had arranged it. # mood: 0=smile, you=smile}}}
}
{
- day_turn == 1:
    This year the old man waits for only one bolt. "The rain does not ask who is wet," he says, and then he goes, leaving four hundred people behind, open-mouthed. A sect master demands his travelling expenses back and does not know from whom. # mood: you=surprise
- day_turn == 2:
    This year the old man lets seven bolts pass. After the eighth he says: "I have forgotten what I wanted to say. It was something simple." He scratches his head, and he is really looking for it, and four hundred people look for it with him. It has not been so quiet up here for years. # mood: you=surprise
- else:
    This year another one is sitting out there on the edge, a woman with a grey braid who sat in the middle last year, among all the others. "He says that he has a cold," she explains in embarrassment. Then the bolt comes, and she lifts her head, before it and not after it. "Whoever is waiting for thunder does not hear the rain," she says. # mood: you=awe
}
+ [Take the sentence as it is, and let it work in you]
    You do not think about it. You let it lie in you as one lets a stone lie in a brook, and you feel how something in you begins to flow around it. The others are already quarrelling. When you get up, the storm is over, and you have been sitting there for a day and a half. # mood: you=closed
    There is a breath in you now that is a little deeper than all the others. You could not explain it to anybody. {soul("name") != "" and not soul_is("feud"): "Well?" asks {soul("name")} on the way down. "Yes," you say, and {soul("he")} nods, as if that were an answer.|On the way down you are whistling.} # mood: you=calm
    ~ insight(0.07)
    ~ dao(0.01)
    ~ log("Heard the Thunder Lecture once more, and took a single sentence home.")
+ [Argue about it with the others until the wine is finished]
    "It is about humility!" "It is about pills!" "It is about the rain, you fools!" You argue with an elder of a sect whose name you do not know, and with two brothers who agree about nothing. Towards midnight one of them suddenly falls silent. "But then I have been doing it wrong for eleven years," he says slowly. # mood: you=laugh
    All of you fall silent with him. It is the best moment of the whole night. {soul("name") != "" and not soul_is("feud"): {soul("name")} pours the last of the wine into his cup without asking.|The elder pours the last of the wine into his cup without asking.} In the morning you go down in different directions, and you will probably never see each other again. # mood: you=moved
    ~ insight(0.03)
    ~ dao(0.02)
    ~ trait("free", 3)
    ~ rumour("At the Thunder Lecture they argued until morning about one single sentence, and nobody drew a sword.")
    ~ log("Argued until midnight after the Thunder Lecture, with people whose names you never learned.")
+ [Look for the ones whom the wind has torn away]
    There are two this year. One is hanging in a pine tree, upside down, and praising Heaven. The other lies deep down in a cleft with a broken leg, and she has stopped calling, because she thinks that nobody hears her above all the talking. You hear her. # mood: you=resolve
    It takes half the night until you have her up. The rock cuts your hands, and the rope is too short by an arm's length, and in the end you hold her only by her sleeve. "What did he say?" is the first thing that she asks. You tell her. She thinks about it. "Then it was worth it," she says, and faints. # mood: you=tired
    ~ injure(5)
    ~ trait("righteous", 5)
    ~ dao(0.03)
    ~ log("After the Thunder Lecture you pulled a woman out of a cleft in the rock.")
- -> END
