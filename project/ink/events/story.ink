// DESIGN/32: the main story, "Three Disciples". Trigger "story": played by Story.take at a quiet moment at home.
// When each scene may come is written in scripts/core/story.gd (BEATS), not here.
// The hero is fifteen when it begins, in body, in life and in law. The disciples are never romances.
// night("tea") and night("disciples") give what you answered in the opening ("" when it was skipped).

// ================================================================ Opening
=== gem_awakening ===
# id: gem_awakening
# title: A Star in the Grass
# trigger: story
# cg: sc_gem_found
# kind: fortune
You sit up on your mat with your heart pounding, and your hand flies to your chest. There is no sword in it. There is no blood.
Nine burning mountains. Three weeping faces. A sword that came straight and slow. It cannot have been a dream. You remember the weight of the jade mask, and you remember how the wind smelled on the ninth terrace.
But your hands are the thin hands of a poor youth, and outside the window a neighbour's rooster is crowing.
Then something calls you. It has no voice. It is a pull, deep behind your ribs, and it leads you out of the back door and up the hill behind the last house. The old people say that a star fell here on the night you were born, and that nobody ever found it.
You dig with your bare hands until your nails bleed. Under a flat stone lies a pebble, grey and dirty, no larger than a pigeon's egg. It looks worthless. But it is warm.
+ [Close your bleeding hand around it]
    Your blood touches the stone, and the stone drinks it.
- (light) Green light bursts between your fingers! The dirt falls away, and in your palm lies a jade as clear as deep water. The grass around you turns grey and withers. The thin Qi of the whole hillside streams towards you, and the stone swallows it. When it gives the Qi back, it is so pure that tears come to your eyes.
You know this jade. You carried it in your chest for nine hundred years. This is the Heaven-Mending Gem, the treasure that they killed you for.
Then it sinks into your skin like water into sand. You feel it settle beside your heart, and it begins to beat.
~ log("Woke from a dream of nine burning mountains, and found the Heaven-Mending Gem on the hill behind the last house.")
+ ["Gu Yunshan. Luo Xuanyin. Han Lie. I will find what is left of you."]
    You say the three names aloud, and hatred burns in your throat. Three thousand years have passed, and they are honoured as saints. It does not matter. A cultivator's revenge is not late after ten years, and it will not be late after three thousand.
    ~ trait("hot", 5)
    ~ setflag("vow_revenge")
+ ["Why did they weep?"]
    You press your hand to your chest, and you see their faces again. Murderers do not kneel. Murderers do not beg. There is something that you do not know, and one day you will tear it out of Heaven itself if you must.
    ~ trait("calm", 5)
    ~ setflag("vow_truth")
+ ["That life is over. This one belongs to me."]
    The Sovereign stood above everybody, and died alone. You are young, you are poor, and you are alive. With this gem you will walk your own road, and nobody will ever look down on you again.
    ~ trait("proud", 5)
    ~ setflag("vow_self")
- You cover the hole with earth and look around. Nobody has seen you. That is good. People have killed whole families for a treasure a thousand times poorer than this one.
The sun rises. From today on, your cultivation begins.
-> END

// ================================================================ Chapter 1 · The Statue
=== gem_burning_night ===
# id: gem_burning_night
# title: The Night of Burning
# trigger: story
# cg: sc_burning_night
# kind: story
It is the longest night of the year, the Night of Burning. In every village and every city on the continent, people come out into the cold with torches in their hands.
In the middle of the square stands a figure of straw, three times as tall as a man. It wears a white robe and a mask of painted wood. You know that mask. You feel the blood leave your face.
"Burn the Mad Sovereign!" shout the children, and they jump up and down with joy. "Burn! Burn!"
An old storyteller lifts his hands, and the crowd becomes quiet. "Three thousand years ago the Mad Sovereign murdered ten thousand disciples in one night!" he cries. "Then the Three Saints wept, and they drew their swords, and they saved us all! Remember them! And spit on the monster!"
A little girl pulls at your sleeve and holds out a bundle of straw. "You have not thrown yours yet," she says.
+ [Throw the straw into the fire with everybody else]
    You throw it. The flames leap up, and the painted mask turns black and splits in two. The crowd roars. You are standing among them with a smile on your face, and nobody sees that your hands are shaking.
    ~ trait("calm", 4)
+ ["Tell me, honoured storyteller. Did anybody see it happen?"]
    The old man blinks. "See it? Everybody who was there died!" "Then who told the story?" you ask. The people beside you stop laughing. The storyteller opens his mouth and closes it again, and cold sweat appears on his forehead. "It... it is written on the old stones," he says at last. "It has always been told so."
    Somebody wrote it, then. Somebody was there, and lived.
    ~ trait("honest", 4)
    ~ rumour("The storyteller of the Night of Burning does not know who first told the tale of the Mad Sovereign.")
+ {attr("dao_heart") >= 22} [Look into the fire until your heart is still (Dao Heart 22)]
    You look at yourself burning, and you do not turn away. Anger rises, and then grief, and you let both of them pass like clouds. When the fire has burned down, something in you has become very quiet and very hard.
    ~ dao(0.02)
    ~ insight(0.05)
+ {attr("dao_heart") < 22} [§lock:Dao Heart 22§Look into the fire until your heart is still]
+ [Give the straw back to the child and go home]
    "Are you afraid of him?" she asks with big eyes. "No," you say. You walk home through the dark streets, and behind you ten thousand people cheer because you are dead.
    ~ trait("humble", 4)
- ~ log("On the Night of Burning, the whole world burned a straw figure of the Mad Sovereign.")
-> END

=== gem_statue ===
# id: gem_statue
# title: The Saint on the Altar
# trigger: story
# cg: sc_statue_qingxu
# kind: story
VAR saint = ""
{
- sect == "Xuanji Sect":
    ~ saint = "Luo Xuanyin"
- sect == "Xuesha Sect":
    ~ saint = "Han Lie"
- else:
    ~ saint = "Gu Yunshan"
}
Every new disciple must burn incense in the Hall of the Founder. You kneel in the last row among forty others. The smoke is so thick that your eyes water, and no one dares to cough.
"Lift your heads," says the elder at the altar, and his voice is full of awe. "Look upon the one whose teaching feeds you. Before the founding, there was the Saint. Without the Saint, there would be no {sect}, and there would be no world."
You lift your head, and it is as if a hand of ice closes around your heart.
{
- saint == "Luo Xuanyin":
    She is made of pale green jade, twenty feet tall, with a star on her breast and closed eyes. The sculptor never saw her, for he made her gentle. But she holds her head as high as she always did. Luo Xuanyin. When she was nine years old, she told you that your star map was wrong, and she was right. # cg: sc_statue_xuanji
- saint == "Han Lie":
    He is made of black iron, twenty feet tall, and he stretches out both empty hands, as if he were begging somebody to come back. Han Lie. You carried him home from a battlefield when he was six years old. He held on to your robe with both fists, and he did not let go for three days. # cg: sc_statue_xuesha
- else:
    He is made of grey stone, twenty feet tall, and both his hands rest on the hilt of a sword. Gu Yunshan. The sculptor made him handsome, and he never was. But the hands are right. They are the hands of a woodcutter, broad and patient, and you put the first sword into them yourself.
}
"Saint {saint}!" cry forty voices, and forty foreheads touch the floor. Only you are still kneeling upright. The elder's eyes narrow, and the pressure of his cultivation falls on your shoulders like a mountain.
"You there. Why do you not bow?"
+ [Bow, and touch your forehead to the floor]
    You bow to your murderer. The stone is ice cold against your forehead. You count to nine, because that is the custom, and with each number you engrave this moment into your bones. When you lift your head, the elder has already forgotten you.
    ~ trait("calm", 5)
    ~ setflag("bowed_to_saint")
+ ["Forgive me, Elder. For a moment I thought that the Saint was crying."]
    A whisper runs through the hall. The elder turns quickly and looks up at the statue, and then he looks at you again. There is something new in his eyes. "Three founders have said the same thing," he says slowly. "Bow, child. And do not speak of it outside this hall."
    ~ trait("honest", 5)
    ~ setflag("saint_weeps")
+ {attr("body") >= 24} [Stay upright, and bear the pressure (Body 24)]
    Your bones creak. Sweat runs into your eyes, and the disciples beside you are pressed flat on the floor. Still you do not bend. Ten breaths pass. Then the elder lifts his sleeve, and the weight is gone. "A stubborn back," he says coldly. "Take care that nobody breaks it." But he asks another elder for your name.
    ~ trait("proud", 6)
    ~ injure(5)
    ~ cp(10)
+ {attr("body") < 24} [§lock:Body 24§Stay upright, and bear the pressure]
- That night you cannot sleep. All the great sects of this world stand on the graves of your disciples. And you are a disciple of your own disciple.
~ log("Knelt before the statue of Saint {saint}, and knew the face.")
-> END

=== gem_first_form ===
# id: gem_first_form
# title: The First Form
# trigger: story
# cg: sc_first_form
# kind: fortune
In the middle of the night the gem grows warm, and your sleep opens like a door.
You are standing in a small courtyard with a broken wall. It is long before the nine mountains, before the mask and the title. A boy of twelve stands in front of you with a wooden sword. His ears are red from the cold. He is a woodcutter's son, and he holds the sword like an axe.
"Again," you hear yourself say.
He strikes. He stumbles over his own feet and falls into the snow. He gets up without a word, and he strikes again. He has already done this eight hundred times today. The skin of his palms has burst, and the wood is red.
"Master," he says suddenly, and he does not dare to look at you. "The others say that I am stupid. When I have learned the first form, may I stay?"
+ ["You may stay even if you never learn it."]
    His lips tremble. He turns away quickly and rubs his sleeve across his face. "This disciple will learn it," he says in a rough voice. "This disciple swears that he will never leave Master's side."
    ~ dao(0.02)
    ~ setflag("yunshan_stay")
+ ["Your left foot. The weight is wrong. Again."]
    He looks down, moves his foot, and strikes. This time the snow in front of the blade parts in one straight line, as far as the wall. He stares at it with his mouth open. Then he begins to laugh, and you have never heard him laugh before.
    ~ insight(0.06)
+ ["In thirty years you will kill me with this form."]
    The boy cannot hear you. He nods as if you had praised him, and he lifts the sword again. That is how it is with memories. You can look at them, and you cannot change them.
    ~ trait("hot", 4)
- You wake with wet cheeks, and your right hand is closed around a sword that is not there. The body has forgotten. But the gem has not. When you go outside and strike at the empty air, the frost on the ground parts in one straight line.
~ insight(0.1)
~ log("The gem returned the first memory: Gu Yunshan, a boy of twelve, learning the first form.")
-> END

=== gem_hunger ===
# id: gem_hunger
# title: The Withered Garden
# trigger: story
# cg: sc_herbs_withered
# kind: story
You wake before dawn because somebody is screaming.
People are running towards the spirit herb garden, and you run with them. Then you stop, and a chill climbs up your back. Yesterday two thousand stalks of Moondew Grass stood here in full leaf. Now everything is grey. When the wind touches the leaves, they turn to dust.
"Three years of work!" The keeper of the garden, an old man in patched clothes, has fallen on his knees, and his whole body shakes. "Three years! The owner will have my life for this!"
"Poison," says one voice in the crowd. "No, a demonic art!" says another. "Something drank all the Qi out of the ground!"
In your chest the gem is beating slowly and heavily, and it is hot. It is full. While you were cultivating last night, it was hungry, and it reached out farther than ever before.
"I made the rounds at midnight, and I saw nobody," the old man sobs. The guards are already tying his hands. They will beat him to death, and he has done nothing.
+ {stones >= 60} [Step forward and pay for the herbs (60 spirit stones)]
    You put a bag of spirit stones into the guard captain's hand. The crowd falls silent. "Why would you pay for this old man?" the captain asks suspiciously. "Because he once gave me water," you say. It is a lie. The old man looks up at you, and then he kowtows until his forehead bleeds. "Benefactor! This old servant will never forget it!"
    Your ears burn with shame.
    ~ money(-60)
    ~ trait("righteous", 6)
    ~ dao(0.02)
    ~ setflag("garden_paid")
+ {stones < 60} [§lock:60 spirit stones§Step forward and pay for the herbs]
+ [Let the gem give a little of it back]
    You kneel down as if you wanted to look at the soil, and you press your palm against it. Give it back, you think. For a moment the gem resists, and its hunger is like a hand around your throat. Then a green warmth flows down your arm. One stalk trembles, straightens and opens a new leaf. Then ten. Then a hundred.
    "They are alive!" screams the old man. "The roots are alive!" Nobody is looking at you. You walk away on weak legs, with an ache in your meridians that will not leave for days.
    ~ injure(12)
    ~ dao(0.03)
    ~ setflag("gem_gives")
+ [Say nothing, and go]
    You turn around and leave. Behind you the first stroke of the staff falls, and the old man cries out. The strong eat the weak. It has always been so. You repeat it to yourself the whole way home, and it does not become true.
    ~ trait("ruthless", 6)
    ~ dao(-0.04)
    ~ insight(0.08)
    ~ setflag("garden_silent")
- From this day on you know that the gem is never satisfied. What it gives to you, it takes from somewhere else.
~ log("The gem drank a whole herb garden dry in one night.")
-> END

=== gem_grey_robe ===
# id: gem_grey_robe
# title: The Man in the Grey Robe
# trigger: story
# cg: ev_city_market
# kind: story
It is market day, and the street is full of people. You have just paid for a bowl of noodles when the gem stops beating.
It has never done that before. A cold spreads from your chest into your arms, and the bowl slips out of your fingers and breaks on the stones.
On the other side of the street, a man in a grey robe has stopped walking. He is neither young nor old, and he has a friendly face that you would forget at once. People walk around him without looking at him, as water flows around a stone.
Slowly he turns his head. His eyes pass over the crowd, face after face, and he breathes in through his nose like somebody who smells a flower that he has not smelled for a very long time.
+ [Hold your breath, and press your Qi down]
    You force every thread of your Qi down into your dantian and pick up the pieces of the bowl like a clumsy youth. The grey eyes pass over you. They stop. They go on. When you dare to look up again, the street is empty where he stood.
    ~ trait("calm", 4)
+ {attr("divine_sense") >= 24} [Look at him with your divine sense (Divine Sense 24)]
    You send out one thin thread of divine sense and touch him, and you nearly scream. There are two of him! The body is thirty years old, and the soul inside it is as old as the mountains. It is stitched to the flesh with black threads, and the flesh is already beginning to rot.
    His smile becomes a little wider. He felt it. Then he lifts one finger to his lips, as if the two of you shared a secret, and the crowd closes in front of him.
    ~ insight(0.05)
    ~ setflag("saw_two_souls")
+ {attr("divine_sense") < 24} [§lock:Divine Sense 24§Look at him with your divine sense]
+ [Turn around and run]
    You run through the back streets until your lungs burn. No footsteps follow you. But when you finally stop in front of your own door, there is a cup of tea standing on the step. It is still hot.
    ~ dao(-0.02)
    ~ setflag("tea_on_step")
- For three nights the gem stays cold and silent. You do not know who that man was. But the gem knows him, and it is afraid.
~ log("A man in a grey robe stopped in the crowd, and the gem turned cold.")
~ rumour("A man in a grey robe walks through the towns. Children say that he had another face last year.")
-> END

// ================================================================ Chapter 2 · The Fourth Name
=== gem_four_cups ===
# id: gem_four_cups
# title: Four Cups
# trigger: story
# cg: sc_four_cups
# kind: story
Your foundation is complete, and your sea of Qi is wide and calm. When you close your eyes, the gem rises in it like a green moon, and the last night comes back to you. This time it is so clear that you can count the stars.
The ninth terrace. The low table. The tray.
"Your last tea in this world," says the gentle voice beside you.
You try to turn your head, to see who is speaking. The memory shudders. Where his face should be, there is only a grey blur, as if somebody had rubbed it out with a wet thumb. But you can see the tray, and what stands on it makes your heart beat faster.
In front stands your own cup. Behind it there are four more.
You remember now. It was the custom of your house. On the longest night you drank tea with your disciples, and there was one cup for each of them. Yunshan's had a crack in the rim. Xuanyin's was always turned to the north. Han Lie's had a lid, because he talked so much that his tea grew cold.
And the fourth one stood a little apart from the others, where nobody would notice it.
+ ["Who are you?"]
    "Master is tired," the voice says kindly. "Do not think about it." And for the length of a breath you want to obey. A cold shiver runs down your back. He is speaking to you from inside your own memory!
    ~ setflag("asked_the_blur")
+ [Pick up the fourth cup]
    It is small, plain and very clean. On the bottom somebody has scratched a word with a needle, in letters so tiny that you must hold it up to the moon. "Yu", it says. The one who is left over.
    ~ insight(0.05)
    ~ setflag("cup_yu")
+ {attr("soul") >= 28} [Tear the grey blur away with your soul (Soul 28)]
    You throw your whole soul at the blur, and for one moment it rips. You see a thin young man with a tired smile. He has the face of somebody who has not slept for years because of pain. Then the memory breaks into pieces, and blood runs out of your nose.
    ~ injure(10)
    ~ insight(0.08)
    ~ setflag("saw_ning_yu")
+ {attr("soul") < 28} [§lock:Soul 28§Tear the grey blur away with your soul]
- You open your eyes. The whole world prays to three saints. In all the books, on all the altars, there are three.
But you had four disciples. Somebody has cut the fourth one out of the world, and out of your memory as well.
Somewhere there must be traces. In your chest the gem begins to pull: to a shrine in Qinghe, to a cave in the Yunmu Mountains, to an altar in the red marsh.
~ log("A memory of the last night: there were four cups on the tray. There was a fourth disciple.")
-> END

=== keep_sword ===
# id: keep_sword
# title: The Wooden Sword
# trigger: story
# cg: sc_first_form
# kind: fortune
You have brought a long narrow box back from the Ancient Shrine. It lay beneath the altar, behind the inheritance that everybody looked for. Nobody had ever taken it, because there is no Qi in it at all.
You open the lid, and your breath stops.
Inside lies a sword of plain wood. It is small, made for the hands of a child. The grip is dark with old blood. You cut this sword yourself, on a winter evening, from the branch of a plum tree.
Under it lies a strip of bamboo with a few clumsy words. He never learned to write well.
"This disciple built this shrine with his own hands. He may not write Master's name on it. He has no right to. Whoever finds this place, please burn one stick of incense for the one who has no grave. As for me, I must go up now. Somebody must hold it. If I do not come back, that is as it should be."
Hold what? You read the strip again and again, and you do not understand it.
+ [Burn a stick of incense]
    You light the incense and put it into the earth before your door. You are burning it for yourself, and for a boy who fell into the snow eight hundred times. The smoke rises in one straight line, although the wind is blowing.
    ~ dao(0.03)
    ~ insight(0.06)
    ~ setflag("sword_incense")
+ ["You kill me, and then you build me a shrine?"]
    Your hand closes around the wooden blade until it creaks. You want to break it over your knee. You stand like that for a long time, and in the end you cannot do it.
    ~ trait("hot", 4)
    ~ insight(0.08)
+ [Strike the first form with it]
    The sword is too short for you now. You strike anyway. There is no Qi in it and no light, only wood and habit. Ten steps away, the trunk of a dead tree slides slowly to one side and falls. Your heart is pounding. What sort of man has practised with this, and for how many years after he had no master any more?
    ~ insight(0.12)
- You wrap the wooden sword in cloth and keep it.
~ log("Gu Yunshan's shrine held a wooden sword, and a letter: \"I must go up now. Somebody must hold it.\"")
-> END

=== keep_mirror ===
# id: keep_mirror
# title: A Shard of the Mirror
# trigger: story
# cg: sc_star_room
# kind: fortune
The treasure hunters took everything from the Fallen Immortal's Cave Abode, the pills, the scrolls, and even the lamps. They left one room alone, because there was nothing in it but numbers.
You remember that room, and at night you see it again. Star charts cover all four walls from the floor to the ceiling, line over line, year after year. It was the same handwriting everywhere, small, proud and impatient. The last lines had been scratched into the stone with a fingernail.
"If the Sovereign goes, the sky opens. I have counted it nine times. If the Sovereign goes, the sky opens. I have counted it ten times. Why does Master not answer? WHY DOES MASTER NOT ANSWER?"
It was Luo Xuanyin's hand. You would know it anywhere.
And under the dust in the corner you found this: a shard of a bronze mirror, no larger than your palm. You hold it up to the lamp. Your own face looks back at you. Then, behind your shoulder, something moves.
+ ["Xuanyin?"]
    The bronze becomes ice cold. A white hand appears on the other side of the metal and presses against it, and the lips of a woman form words that you cannot hear. She is crying. Then the picture is gone, and only your own pale face is left.
    ~ setflag("called_xuanyin")
    ~ insight(0.06)
+ {attr("comprehension") >= 28} [Read her numbers to the end (Comprehension 28)]
    You write down what you remember, and you count with her for the whole night. At dawn the brush falls from your hand. She was right. She was always right! On the day the Sovereign left this world with the gem, the old crack in the sky would have torn open, and everything that breathes would have died.
    You never knew it. If somebody had told you, you would have known it.
    ~ insight(0.14)
    ~ dao(-0.02)
    ~ setflag("read_her_numbers")
+ {attr("comprehension") < 28} [§lock:Comprehension 28§Read her numbers to the end]
+ [Cover the shard with a cloth]
    You throw a cloth over it, and your hand trembles. For three thousand years she has been honoured as a saint. But saints do not sit behind the glass and weep. You are not ready to hear what she has to say.
    ~ dao(0.01)
- The shard is only a small piece. The rest of the mirror must still exist, and somebody must own it.
~ log("Luo Xuanyin's star room: \"If the Sovereign goes, the sky opens.\" Somebody moves in the shard of her mirror.")
-> END

=== keep_lamp ===
# id: keep_lamp
# title: The Lamp on the Altar
# trigger: story
# cg: sc_lamp_altar
# kind: fortune
Since you came back from the Blood Altar, you smell of iron, and washing does not help.
All the world knows what the altar is for. The demonic sect kills there. But in the innermost hall, beneath three thousand years of dried blood, you found the oldest signs of all, and you can read them, because you taught them. They do not say "kill". They say "return".
And in the middle of the altar stood a small oil lamp of clay, and it was burning.
You brought it home under your cloak. There is no oil in it and no wick. The flame is as small as a grain of rice, and it leans towards you, wherever you go.
There is writing around the foot of the lamp. The strokes are so wild that they have cut through the clay. "MASTER, COME HOME. I HAVE LIT THE LAMP. I HAVE GIVEN IT MY BLOOD. IT IS NOT ENOUGH. I WILL FIND MORE. COME HOME, MASTER. YOUR FOOL IS SORRY."
Your vision blurs. Han Lie. You carried him home once, and so he tried to carry you home, from the land of the dead. He gave his own blood until he had no more. And those who came after him saw only the blood.
+ [Hold your hand around the flame]
    It does not burn you. It lies down in your palm like a tired animal that has finally found the right door. "I am here, you fool," you say hoarsely. "I am home." The flame flares up once, high and golden, and then it burns quietly.
    ~ dao(0.04)
    ~ setflag("lamp_answered")
    ~ insight(0.06)
+ ["How many people died for this lamp?"]
    You ask it, and the flame shrinks. A whole sect of murderers grew out of one man's grief. If you had not died, they would never have existed. If he had been able to let you go, they would never have existed. You sit before the lamp until morning, and you find no answer.
    ~ insight(0.1)
    ~ trait("honest", 4)
+ [Blow it out]
    You bend down and blow. The flame disappears. You wait for ten breaths, and your chest hurts. Then it is there again, as small as a grain of rice, and it leans towards you. He was always stubborn.
    ~ trait("calm", 4)
    ~ insight(0.06)
- You put the lamp beside your bed. That night, for the first time in this life, you sleep without a dream.
~ log("Han Lie's altar was built to bring the dead back. The lamp he lit for you still burns.")
-> END

=== gem_grey_talk ===
# id: gem_grey_talk
# title: A Guest for Tea
# trigger: story
# cg: ev_tavern_gossip
# kind: story
You are sitting alone in a tavern when somebody puts a cup of tea in front of you. The gem turns to ice.
"The leaves are from the Yunmu Mountains, picked before the rain," says a gentle voice. "Master always liked those."
The man in the grey robe sits down on the other side of the table. This time he is a young scholar with a pale and handsome face. The noise of the tavern goes on, but it sounds far away, as if the two of you were sitting under water. You try to stand up. Your legs do not obey you. The gap between your cultivation and his is like the gap between a pond and the sea.
"Please do not be afraid," he says, and he means it. "If I wanted to take it by force, I would have done it on the day you dug it up. But the gem cannot be taken. It breaks. It must be given."
{night("tea") == "thanked": He turns his cup slowly in his fingers. "On the last night, Master thanked me. It was the only time in a hundred years. I have thought about it more often than you would believe."}
{night("tea") == "cold": He turns his cup slowly in his fingers. "'Put it down and go.' That was the last thing Master ever said to me," he says with a smile. "I put it down. And I went."}
{night("tea") == "silent": He turns his cup slowly in his fingers. "On the last night, Master did not even look at me," he says with a smile. "I waited for ten breaths. I counted them."}
"You have been to the shrine, or the cave, or the altar," he goes on. "So you know that they wept for you. How touching. But whose sword was it, Master? Mine?"
+ ["You were the fourth."]
    For the first time the smile leaves his face. What is under it is not hatred. It is something much more tired. "So Master remembers that there was a fourth," he says quietly. "But Master does not remember his name. No. I made very sure of that."
    ~ setflag("told_him_fourth")
    ~ insight(0.05)
+ ["What do you want?"]
    "To live," he says simply, and he pulls back his sleeve. The skin of his arm is grey, and black lines run through it. "This one is only four years old, and it is already failing. The first one lasted for two hundred years. I am running out of time, Master, and only one thing in this world can mend me. You are carrying it."
    ~ setflag("knows_he_dies")
    ~ dao(0.01)
+ ["Did you put the poison into my tea?"]
    He looks at you, and he does not blink. "The others picked the leaves," he says. "That was true. I have never told a lie in my whole life, Master. I have only told people what they already believed." He pushes the cup a little closer to you. "Drink. It is only tea. This time."
    ~ setflag("asked_poison")
    ~ insight(0.05)
- He stands up and bows to you, deeply and correctly, as a disciple bows to his master. "I can wait. I have become very good at waiting. When the truth begins to hurt too much, call me, and I will take the gem from you, and you can sleep."
Then there is only an empty chair, and the noise of the tavern rushes back into your ears.
~ log("The man in the grey robe sat down at your table and called you Master.")
-> END

=== gem_scratched_name ===
# id: gem_scratched_name
# title: The Fourth Name
# trigger: story
# cg: sc_tablet
# kind: story
You lay them side by side on the floor: the wooden sword, the shard of the mirror, and the clay lamp.
For a long moment nothing happens. Then the flame of the lamp bends, and its light falls through the bronze onto the blade. On the wall in front of you a picture appears, made of light and shadow.
It is a stone tablet. You know where it stood: at the first gate of the first mountain, where every visitor could read it. "Direct disciples of the Jiuchong Sovereign", it says at the top. Below it stand the names.
Gu Yunshan. Luo Xuanyin. Han Lie.
And under them there is a scar. Somebody has scratched the stone again and again with something sharp. He did it so furiously that the point broke off, and it is still sticking in the stone.
You lift your hand, and the gem beats once. The scar begins to close, for this gem mends what is broken. Stroke by stroke, the fourth name returns.
Ning Yu.
Memory rushes into you like a river through a broken dam. A thin child at the gate in the rain, with a root so badly broken that no sect would take him. "Can it be healed, Master?" A youth who learned to walk without a sound because every loud step hurt him. A hundred years of tea. He never complained. And you never asked.
He did not scratch the name out because he hated you. He scratched it out because he hated the name.
+ ["Ning Yu. I remember you."]
    You say it aloud. Somewhere far away, a man in a grey robe stops in the middle of the road. You do not see it, and yet you know it. The gem has grown cold, and under the cold there is something like a sob.
    ~ dao(0.03)
    ~ setflag("named_him")
+ ["So it was you. You lied to them, and you lied to me."]
    The pieces fall into place, and rage makes your hands shake. He was the only one who went in and out of your door. Every word that your disciples sent you passed through his mouth. "They want the gem," he told you. What did he tell them?
    ~ trait("hot", 5)
    ~ insight(0.06)
    ~ setflag("blames_him")
+ ["Why did I forget him?"]
    You search your memory, and you find the places where he should be. There are a great many of them. In each of them he is standing at the edge, with a tray in his hands. He did not have to do much to make you forget him. You had hardly looked at him.
    ~ dao(-0.01)
    ~ insight(0.08)
    ~ setflag("blames_self")
- The picture fades. But the shard of the mirror is still shining, and behind the bronze a woman lifts her head, as if she had heard a voice that she had been waiting for.
She is trying to speak. You are still too weak to hear her. When your golden core has formed, you will come back to her.
~ log("Sword, mirror and lamp showed the fourth name on the tablet: Ning Yu.")
-> END

// ================================================================ Chapter 3 · What the Mirror Saw
=== mirror_speaks ===
# id: mirror_speaks
# title: What the Mirror Saw
# trigger: story
# cg: sc_star_room
# kind: story
Your golden core turns once, and light falls from your fingers onto the bronze. This time the hand behind the metal does not disappear.
"...ster," says a voice, thin and full of cracks. "Master. It is you. It is really you." A woman with stars in her hair looks at you out of the shard, and the tears run down her transparent face. The proud Luo Xuanyin, who never lowered her head before anybody, kneels down in a mirror and strikes her forehead against the ground.
"I have waited for three thousand years to say this," she whispers. "I do not have much strength. Please let me say it."
{night("disciples") == "accused": "You said that we wanted it too. Master, we never wanted it. Not for one breath."}
{night("disciples") == "asked": "On that night you asked us why. And we were so full of fear and anger that we shouted at you. I have answered you every day since then, and nobody could hear me."}
{night("disciples") == "drew": "You drew your sword without a word, and so we believed that he had told us the truth about you."}
"The sky is not whole. It was mended once, long ago, and one stone was left over. You carried that stone in your chest. If you had stepped through the gate of Heaven with it, the old crack would have opened, and all the Qi of the world would have run out like water from a broken jar. I counted it ten times. So we came to your door, and we begged. A hundred days, Master! Yunshan knelt in the snow until his knees froze to the stone."
"I never heard you," you say.
"No." Her voice becomes very quiet. "Ning Yu came out to us with the tray, and he said: Master has heard you. Master says, let the world find its own road."
It is as if thunder strikes beside your ear. He told them that you knew, and that you did not care. He told you that they were thieves. And then he brought the tea.
+ ["You came to stop me. You did not come to kill me."]
    "We came to take the gem and to beg for your punishment afterwards," she sobs. "But you fought like a god, and Yunshan... You did not block it. Why did you not block it, Master? It was the first form! You always blocked it!" You have no answer for her. You were tired. You looked at him, and you saw a boy in the snow.
    ~ dao(0.04)
    ~ setflag("forgave_xuanyin")
+ ["You believed him. You had known me for four hundred years, and you believed him."]
    She flinches as if you had struck her. "Yes," she says. "We believed him, because for a hundred years you had not opened the door. We no longer knew who was behind it." She does not weep any more. "That is our guilt, and I do not ask you to take it from us. But part of it is yours."
    ~ insight(0.1)
    ~ setflag("angry_xuanyin")
+ ["Where is Gu Yunshan now?"]
    She lifts her transparent hand and points upwards. "The sky tore on that night, even without the gate," she says. "The scar that everybody calls the Tianhen. Have you never wondered why it does not grow? He is holding it. He has been standing up there for three thousand years, and he has never once put it down."
    ~ insight(0.06)
    ~ setflag("knows_pillar")
- Her picture trembles, and black threads appear around her throat. "He has noticed me. The Patriarch of the Xuanji Sect owns the mirror, and he drinks from my soul to know the future. Listen, Master! Ning Yu lives on what three men bring him. An elder of Qingxu sells him bodies. The Patriarch learns from him how to steal one. The lord of the Xuesha builds a throne for your corpse. Take his hands away from him, and he must come to you himself!"
The shard goes dark.
~ log("Luo Xuanyin spoke from the mirror. They came to beg you, and Ning Yu stood between you and them.")
-> END

=== settle_choice ===
# id: settle_choice
# title: Three Hands
# trigger: story
# cg: sc_statue_xuanji
# kind: story
VAR hand = ""
For weeks you have been asking questions, and you have paid for answers. Now three names lie on the table in front of you.
Elder Fang Ji of the Law Hall, in the Qingxu Sect. Every year thirty servants disappear, and in his book it says: "Left the mountain of their own will."
Patriarch Qin Wuya of the Xuanji Sect. He is dying. In his hall hang seven portraits of seven gifted disciples, and all seven have the same eyes.
Sect Master Ku Rong of the Xuesha Sect. In his gallery of puppets there is one empty place, wider than all the others, and it is waiting for a body with a jade mask.
Each of them believes that he is using the man in the grey robe. You are only at Core Formation, and an old sect master can crush you with one finger. But a secret is also a weapon. If the right people read the right letter, even a patriarch can fall.
You can only strike once before the others are warned.
+ [Send the list of names to the families of the servants (Fang Ji)]
    ~ hand = "fang"
    You find the book itself, behind a loose stone in the Law Hall. Fang Ji wrote down every name, every age and every village. Nine hundred and twelve names. On the first day of the month a thousand people come up the mountain in white mourning clothes. They do not shout. They stand before the gate and read the names aloud, one after the other, and it lasts until evening.
    Elder Fang comes out to them. His face is as grey as ash. "I know them all," he says. He kneels in the dust, and he recites the names from memory together with the crowd. In the morning he is gone from the Law Hall, and the sect no longer sells anybody.
    ~ setflag("settled_fang")
    ~ dao(0.03)
+ [Show the core disciples the seven pairs of eyes (Qin Wuya)]
    ~ hand = "qin"
    You send seven small drawings to seven proud families, and under each of them you write one question: "When did your child stop laughing?" Then you wait.
    In the ninth night the bells of the Xuanji Sect begin to ring. Elder Shen Lan walks into the Patriarch's hall with a naked sword, and behind her walk two hundred disciples. "Where is Wen Zhao?" she asks. The old man on the throne opens his mouth, and out of it comes the voice of a young man, crying for help. After that nobody hesitates any more.
    ~ setflag("settled_qin")
    ~ dao(0.03)
+ [Tell the living puppets that they can stop (Ku Rong)]
    ~ hand = "ku"
    You take Han Lie's lamp and go into the marsh at new moon. In the gallery stand four hundred puppets in long rows, and their dead eyes shine. Once they were people. You hold up the lamp, and you speak the old words that you taught him yourself. Not "obey". "Return."
    Four hundred heads turn towards you. Then all of them turn towards the throne. You hear Ku Rong scream for a long time while you walk back through the reeds. When it is quiet, small lights rise from the roof of the gallery like fireflies, and they go up and up, until you can no longer tell them from the stars.
    ~ setflag("settled_ku")
    ~ dao(0.03)
- {hand == "fang": The other two double their guards. But a hand that sold bodies has been cut off, and that is the one he needs most.}
{hand == "qin": The other two double their guards. But in a dark hall a mirror is no longer guarded, and a woman with stars in her hair smiles for the first time in three thousand years.}
{hand == "ku": The other two double their guards. But there will be no throne for your corpse, and no army that never sleeps.}
On the table beside your bed stands a cup of tea. You did not make it. It has already gone cold, and under it lies a note in fine, clean writing: "Master should not have done that."
~ insight(0.12)
~ log("Struck one of the three men who served the man in the grey robe.")
-> END

=== grey_face ===
# id: grey_face
# title: A Borrowed Face
# trigger: story
# cg: sc_burning_night
# kind: story
It is dusk. A young man is waiting for you on the road, and he is sitting on a milestone with his hands in his sleeves.
He is perhaps twenty years old, with a round, honest face, freckles, and one ear that stands out. You have never seen him, and yet you know him. {flag("wan_brother"): Su Wan has described him to you so often. The ear. The freckles.|In every town between the mountains and the marsh hangs the same yellowed notice, with the same clumsy drawing. The ear. The freckles.} "Missing: Su Ping. If you have seen my brother, please write to his sister."
"He was seventeen when they brought him to me," says the young man, and it is the gentle voice from the tavern. "He asked me whether it would hurt. I told him the truth. I always tell the truth."
Killing intent rises in you like a flood, and stones begin to float around your feet. He does not even look at them.
"Strike," says Ning Yu with Su Ping's mouth. "The body will die, and I will wake up in the next one. Do you want to tell his sister that you killed him a second time? He is still in here, you know. Very small. He counts, so that he does not go mad."
+ [Lower your hand]
    You lower your hand, although every vein in it is burning. "Good," he says softly, and for a moment he looks almost grateful. "Master has changed. The Sovereign would not have looked at the face."
    ~ dao(0.03)
    ~ setflag("spared_suping")
+ {flag("gem_gives") or attr("soul") >= 34} [Reach for the boy, not for the thief]
    You take one step forward and lay your palm on his chest, and the gem wakes. It mends what is broken. For three breaths the honest eyes become wide and wet, and a hoarse young voice stammers: "Six thousand and four... six thousand... Is somebody there? Please, tell Wan that I..." Then Ning Yu tears himself away and falls into the dust. He is as white as chalk.
    "You reached him," he says, and he stares at your hand with naked hunger. "In three thousand years nobody has ever reached one of them. So it can be done. It can be done!"
    ~ insight(0.1)
    ~ setflag("reached_suping")
+ {not (flag("gem_gives") or attr("soul") >= 34)} [§lock:Soul 34, or a gem that has learned to give§Reach for the boy, not for the thief]
+ [Strike]
    You strike, and the light of your core turns the evening into day. When you can see again, a young man with freckles is lying in the road with open eyes, and there is no breath in him. Far away, on the next hill, somebody in a grey robe stands up and shakes the grass from his sleeves. He bows to you, and goes.
    You bury Su Ping under an old pine. It takes you the whole night to find the words for the letter.
    ~ dao(-0.05)
    ~ trait("ruthless", 6)
    ~ setflag("killed_suping")
- "I will tell you why I came," says the voice. "You believe that you remember everything now. You know what they did, and you know what I did. But there is one evening that the gem has not shown you. Ask it, Master. Ask it what you said to me."
~ log("Ning Yu came with the face of Su Ping, a lost brother.")
-> END

=== gem_remembers ===
# id: gem_remembers
# title: The Evening You Forgot
# trigger: story
# cg: sc_four_cups
# kind: story
You ask. For seven nights the gem gives no answer. On the eighth night it opens, slowly and unwillingly, like a wound.
Rain is falling on the ninth terrace. You are sitting before your scrolls, and you do not look up. Ning Yu is kneeling at the door. He must have been kneeling there for a long time, because the water has made a pool around him.
"Master," he says. His voice is calm, but his lips are blue with pain. "The physician says that I have ten years left. This disciple has never asked for anything. He asks only once. Is there really no way to mend a broken root?"
In your chest the gem is beating. It mends what is broken. It mended you when you were a beggar at a river. You could take it out for one night and lay it on his heart, and he would live. But you would have to tell him what it is. And you would be weak for a whole year, so close to the gate of Heaven.
You turn a page.
"There is no way," you say. "Accept your fate."
He is silent for a very long time. Then he touches his forehead to the wet stone. "This disciple thanks Master for telling him," he says. He stands up without a sound, goes out and closes the door carefully behind him, so that the draught does not disturb you.
He knew. You see it now. He had been carrying your tea for forty years, and he could hear it beat.
+ ["I killed him first."]
    You say it into the dark, and nobody contradicts you. It does not wash the blood from his hands. A thousand people have died for his life, and none of them had ever lied to him. But the first lie was yours.
    ~ dao(0.05)
    ~ setflag("owns_guilt")
+ ["I should have told him. But he chose what he became."]
    Pain is a reason. It is not a right. Luo Xuanyin was in pain, and she became a witness. Gu Yunshan was in pain, and he became a pillar. You carry your part of the guilt, and you will not carry his.
    ~ dao(0.03)
    ~ insight(0.08)
    ~ setflag("shares_guilt")
+ ["The Sovereign said that. I am not the Sovereign."]
    You look at your own hands. They have hauled water and pulled weeds, and nobody ever knelt before them. That one on the terrace had your voice, but he had forgotten what hunger is. You will not forget it. Whatever you decide, you will decide it as the one you are now.
    ~ insight(0.12)
    ~ setflag("not_sovereign")
- At dawn the gem lies quietly beside your heart. It has nothing more to hide from you. Now you know the whole last night, from its first hour to its last, and there is no monster in it. There are only five people who no longer spoke to each other.
Above the clouds a white scar runs across the sky. For the first time you can feel how it pulls.
~ log("The last memory: Ning Yu once asked you for a cure. You held it in your chest, and you told him that there was none.")
-> END

// ================================================================ Chapter 4 · The Man Who Holds Up the Sky
=== road_to_tianhen ===
# id: road_to_tianhen
# title: The Man Who Holds Up the Sky
# trigger: story
# cg: sc_tianhen_road
# kind: story
VAR sky = ""
Your Nascent Soul opens its eyes, and the world becomes thin. You can hear the sky now. It groans like a ship in a storm.
You go to the place that no road leads to. Nine mountains once stood here. Now their broken pieces hang in the air like islands, and lightning crawls between them. Here is the first gate. Here is a stone with your own footprint. You climb for seven days, and nobody stands in your way, because nobody alive can breathe up here.
-> top

= top
# cg: sc_tianhen_top
On the last step of the ninth terrace the wind stops.
The Tianhen is right above you, a white wound from one end of the sky to the other. And under it, on the bare stone, stands a man. His hair is white and reaches to the ground. Moss grows on his shoulders. Both his arms are stretched upwards, and his palms hold the edges of the torn sky together. The stone has melted around his feet and grown over them. The weight is a little too far on the left foot.
He hears your steps. He cannot turn his head.
"Go back, young friend," says a voice like grinding stones. "It is not safe here."
Your throat is so tight that you can hardly speak. "Your left foot," you say. "The weight is wrong. Again."
For the space of three breaths there is no sound under Heaven. Then something runs down through the dust on the old face. It leaves two clean lines.
"Master," says Gu Yunshan. "This disciple has guarded the gate for three thousand years. He never put it down. Please... please punish him now."
+ ["You have been punished enough. I have come to take you home."]
    The arms that hold up the sky begin to tremble. In three thousand years they have never trembled. "Home," he repeats, like somebody who has forgotten the meaning of the word.
    ~ setflag("yunshan_home")
+ ["The first form was good. I did not block it because it was good."]
    He makes a sound, and you need a moment before you understand that he is laughing. He laughs and weeps, and stones roll down the mountain. "Eight hundred times a day," he says. "Every day. In my head. I wanted to do it better, if I ever met Master again."
    ~ setflag("yunshan_praised")
+ [Kneel down in front of him]
    You kneel, and you touch your forehead to the stone. "Master, no!" he cries in horror, and he cannot lift you up, because his hands are full. "I closed my door," you say. "You knelt in the snow for a hundred days, and I did not come out. It is I who must ask."
    ~ dao(0.05)
    ~ setflag("knelt_yunshan")
- "How touching," says a gentle voice behind you.
-> ning

= ning
# cg: sc_tianhen_top
Ning Yu comes up the last steps. He is no longer wearing anybody's face. A thousand stolen years are peeling off him like old paint, and what is left is a thin young man in a wet grey robe, half made of shadow. Every step hurts him, and he makes no sound.
"Good evening, elder brother," he says to the pillar. "Good evening, Master. All of us are here. Only the tea is missing." His eyes are fixed on your chest. "I have no bodies left. I have this night. Give it to me, or I will break him, and the sky will come down on all of us. Then at least it will be fair."
{flag("named_him"): "Ning Yu," you say. He shivers when he hears his name.}
The air turns black, and he comes at you like a storm.
# fight: story_ning_yu
-> after

= after
# cg: sc_tianhen_top
{
- won: He falls, and he does not get up again. The shadow runs out of him like ink. He lies on his back under the torn sky, small and thin, and he looks astonished. "It has stopped hurting," he whispers.
- else: You are on your knees, and his cold fingers are already on your chest. They touch the gem. And there they stop. He feels it beating, and his face breaks. "I wanted to hate you," he says. "It would have been so much easier." His strength leaves him, and he sinks down beside you.
}
Then the mountain shudders. The fight has shaken the pillar, and one of Gu Yunshan's hands slips. A new crack runs through the sky with a sound like breaking ice. "Master," he groans. "I cannot... hold it..."
The gem burns in your chest. You know what it is now. It is the last stone, the one that was left over. It has been trying to come back here for longer than there have been people.
+ [Give the gem back to the sky]
    ~ sky = "mend"
    ~ setflag("sky_mended")
    You reach into your own chest. It hurts less than you feared. For the last time it lies in your hand, clear as deep water, and it beats. "Thank you," you say. Then you lift it up into the wound.
    -> mended
+ [Keep the gem, and brace the pillar with your own strength]
    ~ sky = "keep"
    ~ setflag("gem_kept")
    You will not give it away. Not now, and not ever again. You step beside your disciple and pour your Qi into the cracking stone, and the gem drinks, and drinks, and gives. The hand that slipped finds its hold again. The crack stops.
    -> kept
+ {flag("owns_guilt") or flag("reached_suping") or flag("knelt_yunshan")} [Lay the gem on Ning Yu's heart, as you should have done long ago]
    ~ sky = "ning"
    ~ setflag("ning_holds")
    You kneel down beside him and press the gem against his chest. "It can be healed," you say. "It always could. I lied to you. Forgive me."
    -> healed
+ {not (flag("owns_guilt") or flag("reached_suping") or flag("knelt_yunshan"))} [§lock:Only for one who understands him§Lay the gem on Ning Yu's heart]

= mended
# cg: sc_mended_sky
Light of five colours runs along the edges of the wound, and where it passes, the sky is blue. The groaning stops. For the first time in three thousand years there is silence up there. Then it begins to rain, softly and warm, and every drop is full of Qi.
It falls on Qingxu and on Xuesha, on the fields of the poor and on the gardens of your enemies. In a thousand villages people run out of their doors and lift their faces.
Gu Yunshan stands with his arms still raised. He does not know how to put them down. You have to do it for him. {won:Ning Yu has closed his eyes. The rain falls on his face, and he looks like somebody who is finally asleep.|Ning Yu watches the rain run over his fingers. "So this is what it was for," he says. Then the wind takes him, and he is gone.}
In your chest it is quiet. A second heart has beaten there for as long as you can remember. You are only yourself now. You find that it is enough.
~ story_end("mend")
~ dao(0.1)
~ log("Gave the Heaven-Mending Gem back to the sky. The Tianhen is closed, and Qi rains on the whole world.")
-> END

= kept
# cg: sc_tianhen_top
"Master," says Gu Yunshan after a long while. "It will not hold for ever."
"I know," you say. "How long?"
"A thousand years, perhaps. If I do not grow tired." He tries to smile, and moss falls from his cheeks. "I am not tired."
You look down on the clouds, and the gem beats strong and hungry beside your heart. A thousand years are enough to become stronger than Heaven. You have promised him that you will come back, and you mean it. The Sovereign also meant it.
{won:Where Ning Yu lay, there is only a wet grey robe.|When you turn around, Ning Yu is gone. On the last step stands an empty cup.}
~ story_end("keep")
~ insight(0.3)
~ log("Kept the Heaven-Mending Gem. Gu Yunshan still holds up the sky.")
-> END

= healed
# cg: sc_mended_sky
Green light floods through the thin body. The black threads burn away one after another. He draws a breath, a whole breath, down to the bottom of his lungs, and he has not done that since he was born. "Oh," says Ning Yu. He sounds very young.
He lies there and breathes, and he weeps without a sound, as he has always done everything. Then he sits up, and he looks at Gu Yunshan, and at the crack in the sky.
"Elder brother," he says. "You must be tired. Let me take that." 
Before you can speak, he has walked to the pillar and put his hands beside the old, trembling hands. The gem shines in his chest, and the sky shines with it. "A thousand people paid for my life," he says. "I know all their numbers, but I never asked for their names. I will have time now. Will you send me the list, Master?"
He holds it up without any effort. And Gu Yunshan, for the first time in three thousand years, lets his arms sink.
~ story_end("ning")
~ dao(0.1)
~ log("Healed Ning Yu with the gem. He has taken Gu Yunshan's place, and he holds up the sky.")
-> END
