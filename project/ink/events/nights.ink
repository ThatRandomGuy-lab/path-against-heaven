// DESIGN/40 §7: the nights of two adults who love each other. They play only if soul_can("adult") is true: the 18+ switch is
// on, both are 18 or older today, not related, and lovers or Dao companions (Kin.can_love, Love.open). Without it the same
// knot tells of a quiet evening. Sensual and warm; the light goes out before the most explicit part.

=== love_night ===
# id: love_night
# title: The Door Is Open
# trigger: soul
# adult
# cg: room_night
# kind: adult
{adult_ok(age, soul("age")) && soul_can("adult"):
    The rain has been falling since noon, and nobody will come up this path tonight. {soul("name")} has made tea, forgotten it, and made it again. Now you sit on the floor beside the brazier, shoulder against shoulder, and for quite some time neither of you has said anything. # mood: 0=shy, you=warm
    "You could stay," says {soul("name")} into the fire. {soul_is("proud"): "I am not going to say that twice."|{soul_is("cunning"): "The road is terrible. I am only thinking of the road."|{soul_is("calm"): {soul("He")} says it quite simply, and then looks at you, and does not look away.|"I mean, if you want to. Only if you want to."}}} {soul("His")} ear is red, down to the neck. You can hear your own heart. # mood: 0=shy, you=shy
    + ["I want to. Do you?"]
        "Yes," {soul("he")} says. "Yes. For weeks." And then you both have to laugh, two grown people who can split rocks and do not know what to do with their hands. # mood: 0=laugh, you=laugh
        {soul("He")} stops laughing first. {soul("He")} touches your face with the backs of {soul("his")} fingers, slowly, from the temple to the corner of your mouth, as if {soul("he")} wanted to learn it by heart. The kiss tastes of tea. The second one does not taste of tea any more. "Tell me if I should stop," {soul("he")} murmurs against your lips, and you say, "Do not stop." # mood: 0=love, you=love
        -> love_night_go
    + ["Not tonight. But let me stay beside you until the rain is over."]
        "That is good, too," says {soul("name")}, and you hear that it is no phrase. {soul("He")} pulls the blanket around you both. The rain is not over until morning. You talk about your first swords, and about what you are afraid of, and at some point you fall asleep with {soul("his")} hand in yours. # mood: 0=warm, you=calm
        ~ soul_do("warm")
        ~ dao(0.02)
        ~ log("Sat beside {soul("name")} by the fire until the rain was over.")
        -> END
- else:
    -> love_evening
}

=== love_night_go ===
The knots of a travelling robe are made for the wind, and not for two pairs of impatient hands. {soul("He")} swears under {soul("his")} breath, and you help, and get in the way. Then cloth slides from {soul("his")} shoulders and falls, and the light of the embers runs over bare skin, over an old scar below the collarbone and down along the ribs. You lay your lips on the scar. {soul("He")} draws in {soul("his")} breath sharply and holds on to you. # mood: 0=love, you=love
"Here," {soul("he")} whispers, and leads your hand. {soul_is("hot"): There is nothing patient in {soul("him")} tonight, and nothing patient in you.|{soul_is("humble"): {soul("He")} closes {soul("his")} eyes, and opens them again, because {soul("he")} wants to see you.|{soul("He")} takes time, as if this night had no end.}} {soul("His")} back is hot under your palms, {soul("his")} mouth wanders from your throat downwards, and where it has been, your skin burns in the cool air. You say {soul("his")} name. It comes out quite differently from any time before. # mood: 0=closed, you=love
You sink down on the blankets, and {soul("he")} comes with you, all weight and warmth. For a moment you both lie quite still, forehead against forehead, and breathe the same air. "Yes?" "Yes." Then nobody is thinking about the rain any more. The Qi of the one runs into the other like two rivers in the thaw, the embers flare up by themselves, and the last lamp goes out... # mood: 0=love, you=closed
...
In the grey of the morning you wake because somebody is looking at you. {soul("name")} is lying on one elbow, with hair like a bird's nest, and does not seem to be ashamed of it. "You talk in your sleep," {soul("he")} says. "What did I say?" {soul("He")} smiles, and pulls the blanket over both your heads. "I will tell you when we are old." # mood: 0=love, you=relief
    ~ soul_do("night")
    ~ soul_do("warmer")
    ~ dao(0.03)
    ~ wait(1)
    ~ log("Spent the night with {soul("name")}.")
-> END

=== love_evening ===
The rain falls on the roof, and you sit beside the brazier with {soul("name")} until late in the night. You talk about everything and about nothing. When the fire has burned down, you lie down to sleep, back against back, and it is warmer than any fire. # mood: 0=warm, you=calm
    ~ soul_do("warm")
    ~ wait(1)
    ~ log("Spent a quiet evening with {soul("name")}.")
-> END

=== love_night_2 ===
# id: love_night_2
# title: The Lamp Burns Low
# trigger: soul
# adult
# cg: roof_night
# kind: adult
{adult_ok(age, soul("age")) && soul_can("adult"):
    You have found the way over the roof, for the stairs creak, and {soul("name")} has said that {soul("he")} would be waiting. {soul("He")} is. {soul("He")} sits on the ridge under the stars with bare feet, a jar of wine and one single cup. "One?" you ask. "I thought that we would share," says {soul("name")}, and moves over. # mood: 0=smile, you=smile
    {soul_is("hurt"): "Careful with my side," {soul("he")} says when you put your arm around {soul("him")}. "No, do not take it away. Only be careful."|The tiles are still warm from the day. {soul("He")} leans back against you, and you feel {soul("him")} breathe, slowly, all the way down.} Below you the last windows grow dark, one after the other. "Now nobody is awake any more but us," {soul("he")} says quietly, and turns {soul("his")} head. {soul("His")} mouth is very close. # mood: 0=love, you=love
    + [Kiss {soul("him")}, and forget the wine]
        The cup rolls down the roof and breaks somewhere in the yard, and a dog barks. You hold your breath, both of you, mouth against mouth, shaking with silent laughter. Then {soul("he")} catches your lower lip gently between {soul("his")} teeth, and it stops being funny. "Inside," {soul("he")} says hoarsely. "Now." # mood: 0=love, you=laugh
        You climb in through the window more badly than any thief. This time your hands know the way. They know the place at the nape that makes {soul("him")} shiver, and {soul("he")} knows what it does to you when {soul("he")} says your name so close to your ear that you only feel it. Robes lie on the floor, on the chest, on the lamp. {soul("He")} pushes you down on the bed with one finger on your chest and looks at you, all of you, in the starlight, until your skin grows hot under that look alone. # mood: 0=love, you=shy
        "Come here," you say. {soul_is("proud"): "Ask nicely," says {soul("he")}, and comes before you can.|{soul("He")} comes.} There is no hurry tonight. There are fingertips that draw a meridian from your hip to your heart, and lips that follow the line, and a warmth that rises in slow waves until you no longer know whose breath it is that breaks. Your fingers find each other above your heads and close. Outside the wind gets up, all the bells on the eaves begin to ring at once, and nobody hears them... # mood: 0=closed, you=love
        ...
        "The wine," says {soul("name")} much later into the darkness. "We left the wine on the roof." Neither of you gets up. # mood: 0=laugh, you=relief
        ~ soul_do("night")
        ~ soul_do("warm")
        ~ dao(0.02)
        ~ wait(1)
        ~ log("Climbed over the roof to {soul("name")}, and left the wine behind.")
        -> END
    + [Only sit here, and look at the stars]
        You drink from one cup, in turns, and {soul("he")} shows you a star that has no name. "Then give it one," you say. {soul("He")} thinks about it until the jar is empty, and then whispers it into your ear. You will never tell it to anybody. # mood: 0=smile, you=moved
        ~ soul_do("warm")
        ~ dao(0.02)
        ~ log("Gave a name to a star, together with {soul("name")}.")
        -> END
- else:
    -> love_evening
}

=== love_wedding_night ===
# id: love_wedding_night
# title: Red Candles
# trigger: soul
# adult
# cg: room_night
# kind: adult
{adult_ok(age, soul("age")) && soul_can("adult"):
    The last guests have been pushed out of the door, still singing. You turn the key. Then it is so quiet that you can hear the two red candles burning. {soul("name")} is standing in the middle of the room in all that heavy red silk, with a paper flower behind one ear, and looks at you as if {soul("he")} were seeing you for the first time. # mood: 0=moved, you=moved
    "So," says {soul("he")}. "So," you say. {soul("He")} shakes {soul("his")} head and laughs, and suddenly there are tears in {soul("his")} eyes. "I did not think that I would ever belong to a place. And now it is not even a place. It is you." # mood: 0=tears, you=love
    + [Take the paper flower out of {soul("his")} hair]
        You put it on the table beside the candles. After the flower come the pins, and after the pins comes the belt with its nine knots, one for each year that somebody has to be patient, as the old women say. "Whoever thought of that was never in love," {soul("he")} murmurs at the fourth one. At the seventh you tear the thread. # mood: 0=laugh, you=smile
        Red silk makes a sound like water when it falls. Then there is only {soul("he")}, bare in the candlelight, and without any armour for the first time since you have known {soul("him")}. "Look at me," {soul("he")} says, and is not hiding anything, neither the scars nor how much {soul("he")} wants you. You look. You let {soul("him")} look, too. {soul("His")} palms glide over your shoulders and take the last cloth with them, and every place that they touch wakes up. # mood: 0=love, you=love
        You have crossed swords, you have nursed each other's wounds, and still you find new things tonight: that {soul("he")} is ticklish below the knee, that a kiss on the inside of the wrist can bring a cultivator to {soul("his")} knees, that one can moan and laugh in one single breath. You move together, slowly at first, eyes open, and then no longer slowly. Your two hearts strike the same beat, and somewhere deep in your dantian something answers, bright as a bell. The candles burn down, first the one, then the other... # mood: 0=love, you=closed
        ...
        "Three hundred years," says {soul("name")} at dawn, with {soul("his")} head on your chest. "If we are careful." You run your fingers through {soul("his")} hair. "And if we are not careful?" You feel {soul("him")} smile. "Then they will at least not be boring." # mood: 0=love, you=relief
        ~ soul_do("night")
        ~ soul_do("warmer")
        ~ dao(0.05)
        ~ insight(0.05)
        ~ wait(2)
        ~ log("Burned two red candles with {soul("name")}, your {soul("spouse")}.")
        -> END
    + ["We have danced since noon. Lie down beside me, and sleep."]
        "Heavens, I love you," says {soul("name")} from the bottom of {soul("his")} heart, and falls on the bed in all {soul("his")} silk. You pull off {soul("his")} boots. By the second one {soul("he")} is already asleep, and is holding on to your sleeve so tightly that you have to sleep in your wedding robe. # mood: 0=relief, you=love
        ~ soul_do("warm")
        ~ dao(0.03)
        ~ wait(1)
        ~ log("Fell asleep on your wedding night beside {soul("name")}, in all your silk.")
        -> END
- else:
    The last guests have been pushed out of the door, still singing. You blow out the lamp and leave the two red candles burning. Then you sit side by side on the edge of the bed, too tired to speak and too happy to sleep, and hold hands until it grows light. # mood: 0=love, you=love
    ~ soul_do("warm")
    ~ dao(0.03)
    ~ wait(1)
    ~ log("Sat up until dawn beside {soul("name")}, your {soul("spouse")}.")
    -> END
}
