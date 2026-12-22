// DESIGN/28: Qinghe City. The names and numbers of the proud bidder come from Auction (grudge("name"), "item", "fee").

=== auction_grudge ===
# id: auction_grudge
# title: A Bidder Who Cannot Lose
# trigger: service
# weight: 1
# cg: ev_ambush_toll
# kind: ambush
On a lonely stretch of road, a carriage with closed curtains blocks your way. {grudge("name")} steps down from it, still in the silk robe from the auction hall, and two hired fighters rise from the grass beside the wheels. # mood: 0=sneer, you=surprise
"The {grudge("item")}," says {grudge("name")} with cold anger. "I wanted it, and you knew it. You threw your spirit stones at me before half the city, until I had to sit down like a beggar." # mood: 0=angry, you=calm
Among the great families, face is worth more than spirit stones. Blood has been spilled for smaller insults, and nobody on this road would see it. # mood: 0=threat, you=think
+ {attr("charm") < 18} [§lock:Charm 18§Give them their face back] -> END
+ {attr("charm") >= 18} [Give them their face back (Charm 18)]
    You cup your fists and bow deeply. "I paid far too much, and now the whole city is laughing at me," you say. "They say that only {grudge("name")} was wise enough to stop." # mood: 0=doubt, you=resolve
    There is a long silence. "They say that?" The anger fades, and a satisfied smile takes its place. "Well, it is only the truth. Let our friend pass!" # mood: 0=proud, you=relief
    ~ grudge_end("talked")
    -> END
+ {attr("charm") < 18} [§fate:it depends on your tongue, and yours is not golden§Try to talk your way past]
    ~ temp heard = chance(0.3 + 0.01 * attr("charm"))
    {heard:
        "I paid far too much, and the whole hall knows it," you say with your eyes on the ground. It is exactly what {grudge("name")} wanted to hear. After a cold snort the carriage makes room for you. # mood: 0=sneer, you=cold
        ~ grudge_end("talked")
        -> END
    - else:
        "It was only business," you say, and the face before you turns white with rage. "Then this is business too! Break this fool's legs!" # fight: auction_blades # mood: 0=rage, you=calm
        -> auction_grudge_after
    }
+ {stones >= grudge("fee")} [Pay for the insult: {grudge("fee")} spirit stones]
    One of the fighters counts the spirit stones twice, and {grudge("name")} watches your face to see how much it hurts. "Now we have both paid too much," says {grudge("name")} with satisfaction, and the carriage makes room for you. # mood: 0=proud, you=pain
    ~ grudge_end("paid")
    -> END
+ {stones < grudge("fee")} [§lock:You need {grudge("fee")} spirit stones§Pay for the insult] -> END
+ [Fight]
    "I would do it again," you say loudly, "and before the whole city!" {grudge("name")} trembles with rage and points at you. "You are courting death! Teach this insolent wretch a lesson!" # fight: auction_blades # mood: 0=rage, you=angry
    -> auction_grudge_after

=== auction_grudge_after ===
{won:
    Both fighters lie in the grass. The driver whips the horses, and for a moment you see a face between the curtains, as white as paper. {grudge("name")} will never dare to bid against you lightly again. # mood: 0=terror, you=proud
    ~ grudge_end("won")
    ~ log("Beat the hired blades of a bidder you had shamed at the auction.")
- else:
    You lie in the dust with a boot on your neck. One of the fighters takes {grudge("fee")} spirit stones out of your pouch, or as many as there are. "I am no robber, so keep the {grudge("item")}," says the cold voice behind the curtain. "This is for the insult." # mood: 0=cold, you=pain
    ~ grudge_end("lost")
}
-> END

// ---- d: the law. law("fine") = one spirit stone per point of infamy, law("double") = twice that. gate_end(how) settles it
// and says what it cost; the numbers live in CityLaw.

=== city_fine ===
# id: city_fine
# title: A Name on the List
# trigger: service
# weight: 1
# cg: ev_city_gate
# kind: law
At the gate of Qinghe City the captain of the guard compares every traveller with a long list. When your turn comes, a finger stops on the paper, and two guards step quietly behind you. # mood: 0=cold, you=surprise
"{name}," the captain reads aloud. "You stand in the black book of the city. By the law of the city lord, you pay one spirit stone for every evil thing that is said about you. That makes {law("fine")} spirit stones. Then you are a guest for two months, and nobody will trouble you." # mood: 0=calm, you=think
+ {stones < law("fine")} [§lock:You need {law("fine")} spirit stones§Pay the fine] -> END
+ {stones >= law("fine")} [Pay the fine: {law("fine")} spirit stones]
    With burning ears you put the bag on the table, for the whole queue is watching. The captain counts slowly and nods. "The law is satisfied, and you are welcome in Qinghe City." # mood: 0=smile, you=shame
    {gate_end("paid")}
    -> END
+ {stones < law("fine")} [Turn out your purse]
    A few poor spirit stones roll over the table, and somebody in the queue laughs. For a moment there is pity in the captain's strict eyes. "Then the law will take this, and close its eyes to the rest." # mood: 0=sad, you=shame
    {gate_end("paid")}
    -> END
+ [§fate:the harbour has more eyes than it seems§Turn round, wait for dusk, and come in by the harbour]
    ~ temp unseen = chance(0.35 + 0.01 * attr("divine_sense"))
    {unseen:
        At dusk the fish carts roll into the harbour. You walk in the shadow of the last one, with a basket on your shoulder and a pounding heart. A guard lifts his lantern, yawns, and lets you pass. # mood: 0=tired, you=fear
        {gate_end("slipped")}
        -> END
    - else:
        You have already passed the first crane when a heavy hand falls on your shoulder. "People with a bad name always come this way," says the captain coldly. "The price has just gone up." # mood: 0=cold, you=shock
        {gate_end("caught")}
        -> END
    }

=== city_arrest ===
# id: city_arrest
# title: Wanted in Qinghe City
# trigger: service
# weight: 1
# cg: ev_city_gate
# kind: law
The gate of Qinghe City is strangely quiet, and the fruit sellers have pulled back their carts. "That is the one from the picture!" whispers a voice. "Quick, bring the children inside!" # mood: 0=calm, 1=cold, you=surprise
In the middle of the road stand the captain of the guard and three guards, all of them cultivators sworn to the city lord. A drawing of you hangs on the gatepost. It is a good likeness, except for the ears. # mood: 0=cold, 1=cold, you=think
"{name}!" calls the captain, and the voice echoes from the walls. "In the name of the city lord, you are under arrest. Come with us, or we will carry you!" # mood: 0=angry, 1=angry, you=surprise
+ {stones >= law("double")} [Press {law("double")} spirit stones into the captain's hand]
    The captain feels the weight of the bag and draws a cold breath, for it is years of a guard's pay. Then the captain tears the drawing from the gatepost. "The wind has taken it," the captain tells the guards. "It will take two months to draw a new one." # mood: 0=shock, 1=surprise, you=calm
    {gate_end("double")}
    -> END
+ {stones < law("double")} [§lock:You need {law("double")} spirit stones§Buy your way in] -> END
+ {attr("charm") < 25} [§lock:Charm 25§Laugh, and ask who drew you with such ears] -> END
+ {attr("charm") >= 25} [Laugh, and ask who drew you with such ears (Charm 25)]
    "Honoured captain, do I look like a donkey?" you ask, and the youngest guard bursts out laughing. You talk on, polite and cheerful, about the real villain with the large ears, until even the fruit sellers are nodding. # mood: 0=doubt, 1=laugh, you=smile
    "Go in," says the captain between clenched teeth. "But if I hear one evil word about you this month, I will come for you myself." # mood: 0=bitter, 1=smile, you=relief
    {gate_end("talked")}
    -> END
+ {attr("charm") < 25} [§fate:they have heard every story there is§Say that it is all a mistake]
    ~ temp heard = chance(0.15 + 0.01 * attr("charm"))
    {heard:
        You talk until your mouth is dry. The captain holds the drawing beside your face and begins to doubt. "The ears are different," says the captain at last. "I cannot arrest an innocent person. Go, but I will ask about you." # mood: 0=doubt, 1=calm, you=smile
        {gate_end("talked")}
        -> END
    - else:
        "Every murderer has told me that at this gate," says the captain coldly, and four swords leave their sheaths. # fight: city_guards # mood: 0=cold, 1=threat, you=fear
        -> city_arrest_after
    }
+ [§fate:half the time your legs are better than theirs§Run]
    ~ temp fled = chance(0.5)
    {fled:
        You jump over a fruit cart and run along the top of a wall, and whistles scream behind you. You do not stop until the lamps of Willow Ferry shine through the dark. Nobody has followed you, but they will not forget you either. # mood: 0=angry, 1=angry, you=fear
        ~ temp gone = gate_end("fled")
        ~ goto("willow_ferry")
        -> END
    - else:
        You jump over a fruit cart, and you land in front of a guard who has been waiting there with a drawn sword. # fight: city_guards # mood: 0=sneer, 1=threat, you=shock
        -> city_arrest_after
    }
+ [Hold out your hands]
    The captain looks at you in surprise, for few people do this. "That is wise," the captain says, and orders the guards not to tie the rope too tightly. # mood: 0=surprise, 1=calm, you=calm
    -> city_cells
+ [Fight]
    You draw your weapon, and screams rise from the market. "So be it!" cries the captain. "Seize this criminal!" # fight: city_guards # mood: 0=angry, 1=fear, you=threat
    -> city_arrest_after

=== city_arrest_after ===
{won:
    The captain leans against the gatepost, breathing heavily, and none of the guards can stand. When you walk through the gate, nobody in the market dares to meet your eyes. From today on, this city is afraid of you. # mood: 0=tired, 1=fear, you=cold
    {gate_end("won")}
    -> END
- else:
    The last thing that you see is the grey stone of the road. When you open your eyes again, you are lying behind an iron door. # mood: 0=cold, 1=calm, you=closed
    -> city_cells
}

=== city_cells ===
# cg: ev_city_cells
The cells lie under the City Lord's Hall. The walls are carved with signs that hold back Qi, so that even a cultivator is only a prisoner here. Through one small window you can see a piece of the hills. You count the days by the bells of the harbour, and loneliness grows in your heart. # mood: you=sad
{gate_end("cells")}
On the last morning a clerk gives you back your things, but only half of your spirit stones. "The rest belongs to the city," he says. "Live better, and we will not meet again." You step out into the sunlight, and you have to cover your eyes. # mood: you=relief
-> END

=== city_watch ===
# id: city_watch
# title: Ten Nights on the Wall
# trigger: service
# weight: 1
# cg: ev_city_wall_night
# kind: job
The captain of the guard gives you a lantern and a bell, and sends you up to the dark wall between the harbour and the river gate. "Ten nights," says the captain. "If somebody climbs over, ring, and twenty guards will come. The last man on this wall fell asleep, and we found him in the river." # mood: 0=calm, you=calm
~ wait(10)
~ temp calm = chance(0.6)
{calm:
    For ten nights you walk up and down under the moon, and nobody comes. On the last night a baker brings hot bread up to you. "Our children sleep better when somebody is up here," she says shyly, and warmth fills your heart. # mood: 0=calm, you=warm
    {job_done("watch")}
    -> END
- else:
    On the sixth night a sack of salt comes over the wall on a rope, and after it a smuggler with a covered face. When he sees you, he turns to stone. "Friend," he whispers, hoarse with fear, "for smuggling salt they cut off a hand. Let us both be blind tonight." The bell is in your hand. # mood: 0=calm, you=surprise
}
+ [Ring the bell and hold him]
    You ring with all your strength and step between him and the rope. "Then I have nothing to lose!" he cries, and he draws his blade. # fight: city_smuggler # mood: 0=threat, you=resolve
    {won:
        When the guards come running with torches, he is lying beside his salt, and your foot is on his blade. "Good work," says the captain, and presses a few more spirit stones into your hand. # mood: 0=smile, you=proud
        ~ money(8)
    - else:
        When the guards come running with torches, he is gone, and his salt with him. "You rang, and you stood your ground," says the captain. "I cannot ask for more." # mood: 0=calm, you=calm
    }
    {job_done("watch")}
    -> END
+ [Ring the bell and let him run]
    You ring slowly, and you look at the rope. He understands, bows to you, and slides down into the dark. The guards find only the salt, and the captain is content with that. # mood: 0=smile, you=think
    {job_done("watch")}
    -> END
+ [§fate:somebody else will hear of it§Look at the moon for a while]
    You turn your back and look at the moon. When you turn round again, fifteen spirit stones lie on the wall. "Was it a quiet night?" the captain asks you in the morning. You say that it was. The captain picks a grain of salt from the stones and gives you a long, cold look. Your work on this wall is over. # mood: 0=doubt, you=calm
    ~ money(15)
    ~ infamy(3)
    -> END

=== city_road ===
# id: city_road
# title: Robbers on the River Road
# trigger: service
# weight: 1
# cg: ev_river_road
# kind: job
"Two robbers, half a day up the river," says the captain of the guard with a dark face. "Last week they cut off a carter's ear because he was too slow. I cannot leave the gate, so I am sending you." # mood: 0=angry, 1=angry, you=calm
You find them where the reeds stand close to the road. They have stretched a rope across it, and they do not even notice you, because they are quarrelling. "It is my turn to say it!" shouts the younger one with tears of anger in his eyes. "You said it yesterday, and the day before!" # mood: 0=angry, 1=rage, you=surprise
+ [Step over the rope]
    "Your money or your life!" roars the older one. "That was mine!" screams the younger one. Then they see that you are a cultivator. The law hangs robbers, so they turn pale and draw their swords. # fight: city_robbers # mood: 0=rage, 1=angry, you=doubt
    -> city_road_after
+ {not talent("tyrant") and attr("body") < 30} [§lock:Body 30§Pick up the cart that lies across the ditch, and put it down again] -> END
+ {talent("tyrant") or attr("body") >= 30} [Pick up the cart that lies across the ditch, and put it down again (Body 30)]
    A salt cart lies in the ditch, and four men could not move it. You lift it with one hand and put it down on the road, and the ground trembles. The knees of both robbers give way at the same moment. "Spare us, Hero, we surrender!" They walk ahead of you to the city, and neither of them says another word. # mood: 0=terror, 1=terror, you=resolve
    {job_done("road")}
    -> END

=== city_road_after ===
{won:
    You bring the captain two swords and the rope. "Tonight the salt carts will come home safely," says the captain, and bows to you before all the guards. # mood: 0=smile, 1=shame, you=relief
    {job_done("road")}
- else:
    You lie in the reeds and cannot move, and above you they quarrel about who may have your boots. In the end they run away without them. The captain hears your report in silence. That evening another carter is robbed. # mood: 0=sneer, 1=laugh, you=hurt
}
-> END

=== city_wall ===
# id: city_wall
# title: The River Wall
# trigger: service
# weight: 1
# cg: ev_river_wall
# kind: job
The river has torn a hole into the harbour wall, as wide as two carts. If the water rises before it is closed, three streets will drown, and forty tired people are dragging stones from morning to night. The foreman looks you up and down. "A cultivator? Good! I don't care how high you can fly. Here, stones go on the shoulder!" # mood: 0=tired, you=surprise
+ [Work like everybody else]
    ~ wait(20)
    You carry stones from the first bell to the last until the skin of your shoulders breaks. On the third day they stop calling you "Immortal", and on the tenth somebody keeps a place for you beside the soup. # mood: 0=calm, you=tired
    On the twentieth day the hole is closed. The foreman cuts your name into the last stone. "This wall will stand for a hundred years," says the foreman proudly, "and so will that." # mood: 0=proud, you=smile
    {job_done("wall")}
    -> END
+ {attr("qi_control") < 20} [§lock:Qi Control 20§Lift the big stones with your Qi] -> END
+ {attr("qi_control") >= 20} [Lift the big stones with your Qi (Qi Control 20)]
    ~ wait(12)
    You lift one hand, and the largest stone rises out of the mud and floats through the air. "Heavens, it is flying!" Forty people stand there with open mouths. After twelve days the hole is closed. # mood: 0=shock, you=calm
    "My mother lives in the lowest street," says the foreman hoarsely, with tears in both eyes. "In this harbour you'll never pay for a meal again." # mood: 0=moved, you=warm
    {job_done("wall")}
    -> END

// ---- e: the wishes of the thirty. wish("giver"), wish("other"), wish("goods"), wish("twist") come from Wishes;
// wish_end("yes" | "half" | "no") settles the promise and says what you get.

=== wish_thief ===
# id: wish_thief
# title: Somebody Comes at Night
# trigger: service
# weight: 1
# cg: ev_city_market_night
# kind: wish
~ temp who = wish("twist")
~ wait(1)
For three nights somebody has stolen {wish("goods")} here, and never touched the money. Tonight you are sitting behind a pile of baskets with {wish("giver")}, who holds a soup ladle in both hands and trembles from head to foot. "If there are more than five of them," whispers {wish("giver")}, "you take the ones on the left." # mood: 0=fear, you=think
By the light of the moon you look for traces of the thief. # mood: you=think
{
- who == 1:
    The cloth over the goods has a hole close to the ground, no wider than a hand. Three grey hairs hang on its edge. # mood: you=surprise
- who == 2:
    There is a drop of lamp oil on the stones, and then another. They come from the street, stop here, and go back to the street, always at the same distance. # mood: you=doubt
- else:
    Nothing is broken, for somebody has lifted the cloth and laid it back carefully, fold on fold. On the board lie two copper coins that were not there in the evening. # mood: you=surprise
}
+ {attr("divine_sense") < 18} [§lock:Divine Sense 18§Close your eyes and listen to the whole street] -> END
+ {attr("divine_sense") >= 18} [Close your eyes and listen to the whole street (Divine Sense 18)]
    You let your divine sense flow over the stones like water. Every heartbeat in the street lies open before you, and soon you know who is coming. # mood: you=closed
    -> wish_thief_found
+ [Watch the ground: this one has four legs]
    {who == 1:
        -> wish_thief_found
    - else:
        -> wish_thief_lost
    }
+ [Watch the lantern of the night watchman]
    {who == 2:
        -> wish_thief_found
    - else:
        -> wish_thief_lost
    }
+ [Wait for somebody who is hungry, and ashamed of it]
    {who == 3:
        -> wish_thief_found
    - else:
        -> wish_thief_lost
    }

=== wish_thief_found ===
{
- wish("twist") == 1:
    A little after midnight the thief comes on silent paws: a grey cat, so thin that you can count her ribs. She drags what she can carry under the steps, and four tiny voices greet her. {wish("giver")} slowly lowers the ladle. "She has children," says {wish("giver")} softly. "From tomorrow on, there will be a bowl of food at this door." # mood: 0=warm, you=smile
- wish("twist") == 2:
    The night watchman comes round the corner, looks to both sides, and lifts the cloth. "Good evening," you say. The lantern falls from his hand, and his face turns red with shame. "They pay me so little," he says, "and the nights are so long." {wish("giver")} looks at him for a while. "Then knock next time," says {wish("giver")}. From that night on, no door in the city is guarded better. # mood: 0=calm, you=calm
- else:
    An old boatman comes without a lantern. He takes a little, lays down a copper coin, and folds the cloth back with trembling fingers. Then he sees you, and he covers his face with his hands. {wish("giver")} puts the coin back into his palm. "Come in the daytime, uncle," says {wish("giver")}. "You do not have to hide from us." # mood: 0=warm, you=surprise
}
{wish_end("yes")}
-> END

=== wish_thief_lost ===
You stare into the wrong shadow until your eyes water. Then you hear a soft sound behind you, no louder than a breath. You jump up, but the street is already empty, and somebody has taken {wish("goods")} again. # mood: 0=shock, you=shock
"I trusted you," says {wish("giver")}, close to tears, and the ladle sinks to the ground. # mood: 0=sad, you=shame
{wish_end("no")}
-> END

=== wish_quarrel ===
# id: wish_quarrel
# title: Two People Who Are Right
# trigger: service
# weight: 1
# cg: ev_city_market
# kind: wish
~ temp what = wish("twist")
{wish("giver")} marches through the market with you and stops in front of {wish("other")}. They used to drink tea together every evening. Now they have not spoken for a month, and both are red with anger.
{
- what == 1:
    It is about a ladder. "I lent it to you in spring, and you gave me back two halves," says {wish("giver")} bitterly. "It was cracked, and I could have broken my neck," cries {wish("other")}, "and you never even asked if I was hurt!" # mood: 0=bitter, 1=hurt, you=think
- what == 2:
    It is about two words. "Before eleven witnesses, you called my work good enough," says {wish("giver")} with trembling lips. "But that was praise," cries {wish("other")}, "and my own father never heard so much from me!" # mood: 0=hurt, 1=angry, you=surprise
- else:
    It is about the boat race. They had bet five spirit stones, and both boats sank. "Mine sank later," says {wish("giver")} with clenched fists. "But mine sank closer to the finish," shouts {wish("other")}, "and I swear it on my ancestors!" # mood: 0=angry, 1=rage, you=doubt
}
Then both of them turn to you, and their eyes demand justice. # mood: 0=doubt, 1=doubt, you=surprise
+ {attr("charm") < 15} [§lock:Charm 15§Sit them down at one table, and order for three] -> END
+ {attr("charm") >= 15} [Sit them down at one table, and order for three (Charm 15)]
    You ask them about the year of the great flood, and who pulled whom out of the water. "I would have drowned without you," says {wish("other")} quietly into the teacup. The anger leaves {wish("giver")}'s face, and soon both of them are wiping their eyes. By the third cup they have forgotten that you are there. # mood: 0=moved, 1=moved, you=smile
    {wish_end("yes")}
    -> END
+ {attr("charm") < 15} [§fate:some donkeys are funnier than others§Tell them the one about the two donkeys]
    ~ temp laughed = chance(0.5)
    {laughed:
        It is the story of two donkeys who starved in front of a full trough, because neither wanted to eat second. {wish("other")} begins to laugh, and then {wish("giver")} laughs too, and they hold on to each other so that they do not fall over. # mood: 0=laugh, 1=laugh, you=smile
        {wish_end("yes")}
        -> END
    - else:
        It is the story of two donkeys who starved in front of a full trough, because neither wanted to eat second. There is a terrible silence, and then {wish("other")} asks if you are calling them donkeys. Now both of them are angry with you. # mood: 0=angry, 1=angry, you=surprise
        {wish_end("no")}
        -> END
    }
+ {stones < 5} [§lock:You need 5 spirit stones§Put five spirit stones on the crate between them] -> END
+ {stones >= 5} [Put five spirit stones on the crate between them]
    ~ money(-5)
    "I would rather lose five spirit stones than see two friends become strangers," you say. Both of them turn red with shame. {wish("other")} pushes two of the spirit stones across the crate, and {wish("giver")} pushes one back. When the sum is finally right, they are talking to each other again. # mood: 0=shame, 1=shame, you=warm
    {wish_end("yes")}
    -> END
+ [Say that {wish("giver")} is right]
    "You see!" cries {wish("giver")} in triumph. {wish("other")} says nothing and goes back to work with bent shoulders. You have done what you were asked to do, but these two will not drink tea together this evening. # mood: 0=proud, 1=sad, you=think
    {wish_end("half")}
    -> END
+ [Say that {wish("other")} is right]
    "You see!" cries {wish("other")}. {wish("giver")} stares at you with hurt eyes. "I brought you here because I trusted you," says {wish("giver")}, and walks away alone through the crowd. # mood: 0=hurt, 1=proud, you=shame
    {wish_end("no")}
    -> END
