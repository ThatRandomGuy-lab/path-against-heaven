// DESIGN/28: Qinghe City. The names and numbers of the proud bidder come from Auction (grudge("name"), "item", "fee").

=== auction_grudge ===
# id: auction_grudge
# title: A Bidder Who Cannot Lose
# trigger: service
# weight: 1
# cg: ev_ambush_toll
# kind: ambush
A carriage stands across the road with its curtains drawn. When you come near, {grudge("name")} steps down, still in the robe from the auction hall. Two hired fighters get up from the grass beside the wheels.
"The {grudge("item")}," says {grudge("name")}. "I wanted it, and you knew it. You threw spirit stones at me in front of half the city until I had to sit down."
+ {attr("charm") < 18} [§lock:Charm 18§Give them their face back] -> END
+ {attr("charm") >= 18} [Give them their face back (Charm 18)]
    You bow, deeper than you have to. In the city, you say, they already tell it differently: you paid far too much, and {grudge("name")} was the only one in the hall wise enough to stop.
    There is a long silence. "They say that?" The curtain moves. "Well. It is only the truth." The carriage makes room for you.
    ~ grudge_end("talked")
    -> END
+ {attr("charm") < 18} [§fate:it depends on your tongue, and yours is not golden§Try to talk your way past]
    ~ temp heard = chance(0.3 + 0.01 * attr("charm"))
    {heard:
        You say that you paid far too much, and that the whole hall knows it. It is not elegant, but it is what {grudge("name")} wants to hear. The carriage makes room for you.
        ~ grudge_end("talked")
        -> END
    - else:
        You say that it was only business. It is the wrong word. {grudge("name")} climbs back into the carriage and pulls the curtain shut. "Then this is business too." # fight: auction_blades
        -> auction_grudge_after
    }
+ {stones >= grudge("fee")} [Pay for the insult: {grudge("fee")} spirit stones]
    {grudge("name")} lets one of the fighters count them, twice. "Now we have both paid too much," the bidder says, almost friendly, and the carriage makes room for you.
    ~ grudge_end("paid")
    -> END
+ {stones < grudge("fee")} [§lock:You need {grudge("fee")} spirit stones§Pay for the insult] -> END
+ [Fight]
    "In front of the whole city," you say, "and I would do it again." {grudge("name")} climbs back into the carriage and pulls the curtain shut. # fight: auction_blades
    -> auction_grudge_after

=== auction_grudge_after ===
{won:
    The carriage is already turning, one wheel in the ditch. For a moment a white face looks out between the curtains. That one will count twice before bidding against you again.
    ~ grudge_end("won")
    ~ log("Beat the hired blades of a bidder you had shamed at the auction.")
- else:
    They do not take the {grudge("item")}. {grudge("name")} has one of them open your pouch and count out exactly {grudge("fee")} spirit stones, or what there is. "For the insult," says the voice behind the curtain.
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
The gate captain does not look at your face first. The captain looks at a sheet of paper, and then at your face.
"{name}. It says so here." Two guards behind them find something interesting on the wall. "There is a fee for people on this list. {law("fine")} spirit stones, one for each thing we have heard about you. Then you are a guest like any other, for two months."
+ {stones < law("fine")} [§lock:You need {law("fine")} spirit stones§Pay the fine] -> END
+ {stones >= law("fine")} [Pay the fine: {law("fine")} spirit stones]
    The captain counts, nods, and turns the sheet over. "Welcome to Qinghe City."
    {gate_end("paid")}
    -> END
+ {stones < law("fine")} [Turn out your purse]
    The captain looks at what lies on the table, and then, for longer, at your boots. "Is that all of it? A bad name should pay better." They take it anyway.
    {gate_end("paid")}
    -> END
+ [§fate:the harbour has more eyes than it seems§Turn round, wait for dusk, and come in by the harbour]
    ~ temp unseen = chance(0.35 + 0.01 * attr("divine_sense"))
    {unseen:
        The fish carts roll in when the lamps are lit. You walk on the dark side of the last one, with a basket on your shoulder and your eyes on the ground. Nobody has ever looked twice at a basket.
        {gate_end("slipped")}
        -> END
    - else:
        You are past the first crane when a hand falls on your shoulder. "The fish," says the captain, "were a nice idea."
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
The gate is very quiet. The fruit sellers have pulled their carts back against the walls. In the middle of the road stands the gate captain with three guards, and beside them, on the gatepost, hangs a drawing of you. It is not a bad likeness.
"{name}," the captain says. "In the name of the city lord. You can come along, or we can carry you."
+ {stones >= law("double")} [Press {law("double")} spirit stones into the captain's hand]
    The captain looks at the purse for the length of a long breath. Then the drawing comes off the gatepost. "The wind took it," the captain tells the guards. "For two months."
    {gate_end("double")}
    -> END
+ {stones < law("double")} [§lock:You need {law("double")} spirit stones§Buy your way in] -> END
+ {attr("charm") < 25} [§lock:Charm 25§Laugh, and ask who drew you with such ears] -> END
+ {attr("charm") >= 25} [Laugh, and ask who drew you with such ears (Charm 25)]
    One of the guards laughs before he can stop himself. By the time you have told them about the real villain, who has your nose but none of your manners, the captain is rubbing both eyes. "Go. Go in. If I hear one thing about you this month, one, I will draw the next one myself."
    {gate_end("talked")}
    -> END
+ {attr("charm") < 25} [§fate:they have heard every story there is§Say that it is all a mistake]
    ~ temp heard = chance(0.15 + 0.01 * attr("charm"))
    {heard:
        You talk until your mouth is dry. The captain compares you with the drawing, holds it further away, holds it closer. "The ears are wrong," the captain says at last, and does not sound sure. "Go. But I will ask about you."
        {gate_end("talked")}
        -> END
    - else:
        "They all say that," says the captain, and draws. # fight: city_guards
        -> city_arrest_after
    }
+ [§fate:half the time your legs are better than theirs§Run]
    ~ temp fled = chance(0.5)
    {fled:
        You go over a fruit cart, along the top of a wall, and down the river road with whistles behind you. By night you see the lamps of Willow Ferry, and nobody follows you any more. The city can wait.
        ~ temp gone = gate_end("fled")
        ~ goto("willow_ferry")
        -> END
    - else:
        You go over a fruit cart, and there is a fourth guard behind it. # fight: city_guards
        -> city_arrest_after
    }
+ [Hold out your hands]
    "Well," says the captain, almost disappointed. They are not rough about it.
    -> city_cells
+ [Fight]
    The captain sighs and draws. "Carry, then." # fight: city_guards
    -> city_arrest_after

=== city_arrest_after ===
{won:
    The captain sits against the gatepost and breathes. None of them gets up. The whole market has seen it, and the whole market looks somewhere else as you walk in.
    {gate_end("won")}
    -> END
- else:
    You remember the paving stones, and then you remember a door.
    -> city_cells
}

=== city_cells ===
# cg: ev_city_cells
The cells under the City Lord's Hall are dry, and that is the best that can be said about them. There is one window, with four bars and a piece of the hills in it. You learn the hours by the bells of the harbour, and you circulate what little Qi the stone lets through.
{gate_end("cells")}
On the last morning a clerk gives you back your things, one by one, against a list. Everything is there but the money. "The city thanks you for your visit," says the clerk, without looking up.
-> END

=== city_watch ===
# id: city_watch
# title: Ten Nights on the Wall
# trigger: service
# weight: 1
# cg: ev_city_wall_night
# kind: job
They give you a lantern, a bell, and the stretch of wall between the Harbour and the river gate. "If you see something, ring," says the captain. "If you see something with a sword, ring louder."
~ wait(10)
~ temp calm = chance(0.6)
{calm:
    Nine nights you see the moon, the river, and a cat who thinks the wall is hers. On the tenth she lets you sit in her place.
    {job_done("watch")}
    -> END
- else:
    On the sixth night a rope comes over the wall, and after the rope a bale of salt, and after the salt a figure in black who has clearly done this before. You look at each other. The bell is in your hand.
}
+ [Ring the bell and hold him]
    You ring. He sighs, puts down the salt, and draws. # fight: city_smuggler
    {won:
        When the others come running, he is sitting on his own salt. The captain puts something extra into your hand.
        ~ money(8)
    - else:
        When the others come running, he is gone, and so is the salt. "You rang," says the captain. "That is the job."
    }
    {job_done("watch")}
    -> END
+ [Ring the bell and let him run]
    You ring, slowly. He looks at the bell, at you, and at the rope. The salt stays on the wall. The captain is content with salt.
    {job_done("watch")}
    -> END
+ [§fate:somebody else will hear of it§Look at the moon for a while]
    You look at the moon. When you look back, there are fifteen spirit stones on the wall and no rope. In the morning the captain asks whether it was a quiet night. You say that it was. That is the last night they want you on the wall.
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
"Two of them, half a day upriver," says the captain. "They take the salt carts, and last week they took a carter's ear. I would go myself, but then who would stand here and look at people?"
You find them where the reeds come close to the road. They have a rope across it, and they are quarrelling about who gets to say the line.
+ [Step over the rope]
    "Your money or..." begins the first. "I wanted to say it!" says the second, and then they see your face, and draw. # fight: city_robbers
    -> city_road_after
+ {not talent("tyrant") and attr("body") < 30} [§lock:Body 30§Pick up the cart that lies across the ditch, and put it down again] -> END
+ {talent("tyrant") or attr("body") >= 30} [Pick up the cart that lies across the ditch, and put it down again (Body 30)]
    You put the cart back on its wheels with one hand, quietly, and look at them. There is a long silence. They put their knives on the ground, beside each other, very neatly, and walk ahead of you to the city.
    {job_done("road")}
    -> END

=== city_road_after ===
{won:
    You take the rope with you as proof. The captain hangs it over the guardroom door.
    {job_done("road")}
- else:
    They argue about your boots while you lie in the reeds. In the end nobody gets them. The captain hears you out and does not write anything down.
}
-> END

=== city_wall ===
# id: city_wall
# title: The River Wall
# trigger: service
# weight: 1
# cg: ev_river_wall
# kind: job
The river has eaten a hole into the harbour wall, as wide as two carts. The foreman looks at your hands, then at the pile of stones, then at your hands again. "Up on your shoulder, down on the wall. Mind the third step, it is not there."
+ [Work like everybody else]
    ~ wait(20)
    By the third day nobody asks who you are. By the tenth somebody keeps a place for you at the soup. On the twentieth the hole is gone, and the foreman scratches a small sign into the last stone. It is yours, more or less. It looks like a duck.
    {job_done("wall")}
    -> END
+ {attr("qi_control") < 20} [§lock:Qi Control 20§Lift the big stones with your Qi] -> END
+ {attr("qi_control") >= 20} [Lift the big stones with your Qi (Qi Control 20)]
    ~ wait(12)
    The first stone rises by itself, and forty people stop breathing. After that they only show you where. In twelve days it is done. "Come back," says the foreman. "Come back every year."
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
When the lamps are out, you and {wish("giver")} sit down behind a pile of baskets. {wish("giver")} has brought a ladle, "for the fight". Now and then the ladle nods, and wakes up again.
You look at the place where the {wish("goods")} are kept.
{
- who == 1:
    The cloth over them has a hole near the ground, no wider than a hand. Three grey hairs hang on its edge.
- who == 2:
    On the paving stones there is a drop of lamp oil, and then another. They come from the street, stop here, and go back to the street, always at the same distance.
- else:
    Nothing is broken. The cloth was lifted and laid back carefully, even the fold is right. And on the board lie two copper coins that were not there in the evening.
}
+ {attr("divine_sense") < 18} [§lock:Divine Sense 18§Close your eyes and listen to the whole street] -> END
+ {attr("divine_sense") >= 18} [Close your eyes and listen to the whole street (Divine Sense 18)]
    You let your sense run over the stones like water. It does not take long.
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
    She comes a little after midnight: a grey cat, thin, with a white foot. She takes one thing, very politely, and carries it under the steps, where four small voices are waiting. {wish("giver")} lowers the ladle. "Well," says {wish("giver")} after a while. "Then I will have to put out five."
- wish("twist") == 2:
    The night watchman comes round the corner, looks left, looks right, and lifts the cloth. "Good evening," you say. He drops the lantern. "It is a long street," he says at last, "and nobody ever offers." From tomorrow on, somebody will. He will also look at this door twice as often.
- else:
    An old boatman comes, without a lantern. He lifts the cloth, takes the smallest one, lays down a coin, and puts the fold back. Then he sees you both. Nobody says anything. {wish("giver")} gets up, takes the coin, and puts it back into his hand. "You are paying too much," says {wish("giver")}. "Come by day. We will talk about the price."
}
{wish_end("yes")}
-> END

=== wish_thief_lost ===
You stare at the wrong shadow until your eyes water. Behind you there is a small sound, no louder than a breath, and when you turn round, the {wish("goods")} are fewer.
"It is always like that," says {wish("giver")}, and looks at the ladle.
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
{wish("giver")} takes you along, three steps ahead, and stops in front of {wish("other")}. They look past each other, at two different clouds.
{
- what == 1:
    It is about a ladder. {wish("other")} borrowed it in spring, and gave back two halves of a ladder. "It was half broken when I got it," says {wish("other")}. "Then you had half of it to break," says {wish("giver")}.
- what == 2:
    It is about two words. In front of witnesses, {wish("other")} called the work of {wish("giver")} "good enough". "But that was praise!" says {wish("other")}. "It was not," says {wish("giver")}. "I saw your eyebrows."
- else:
    It is about the boat race. They had a bet, five spirit stones, and both boats sank. "Mine sank later," says {wish("giver")}. "Mine sank further ahead," says {wish("other")}.
}
Then they both look at you.
+ {attr("charm") < 15} [§lock:Charm 15§Sit them down at one table, and order for three] -> END
+ {attr("charm") >= 15} [Sit them down at one table, and order for three (Charm 15)]
    You ask about something else: the first winter here, the year of the big flood, who pulled whom out of the water. By the second cup they are correcting each other's stories, and by the third they are correcting yours.
    {wish_end("yes")}
    -> END
+ {attr("charm") < 15} [§fate:some donkeys are funnier than others§Tell them the one about the two donkeys]
    ~ temp laughed = chance(0.5)
    {laughed:
        You tell it badly. You forget which donkey is which, and have to start again. {wish("other")} is the first to make a sound, and then {wish("giver")} has to sit down on a crate.
        {wish_end("yes")}
        -> END
    - else:
        There is a long silence. "And which of us," asks {wish("other")}, "is the donkey?" Now they are of one mind, at least.
        {wish_end("no")}
        -> END
    }
+ {stones < 5} [§lock:You need 5 spirit stones§Put five spirit stones on the crate between them] -> END
+ {stones >= 5} [Put five spirit stones on the crate between them]
    ~ money(-5)
    "The city has settled it," you say, "and the city pays." It is not true, and all three of you know it. {wish("other")} pushes two of the stones across. {wish("giver")} pushes one back. It takes a while until the sum is right, and by then they are talking.
    {wish_end("yes")}
    -> END
+ [Say that {wish("giver")} is right]
    "You see," says {wish("giver")}. {wish("other")} looks at you, not angry, only tired, and goes back to work. You were asked to say it, and you have said it.
    {wish_end("half")}
    -> END
+ [Say that {wish("other")} is right]
    "You see," says {wish("other")}. {wish("giver")} looks at you for a long time. "I brought you along," says {wish("giver")}, "for that?"
    {wish_end("no")}
    -> END
