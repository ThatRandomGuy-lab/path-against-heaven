// DESIGN/40 §4, §5, §7 (L6): children who grow up, and what the dead leave behind. Trigger "soul", like souls.ink.
// child_*: soul("name") is your child, soul("other") the other parent (ask soul_is("both") first: that parent may be dead).
//   Below 18 only the kid_ words of soul_do count, and every choice needs at least one, or the scene would come again.
//   Below 15 nobody is shown, so the mood tags speak only of you.
// heir_*: soul("name") is somebody who remembers, soul("other") the name of the dead hero (never a pronoun: the game does not
//   know one). Ask soul_is("stranger") before soul_is("son"): a stranger has no soul("role").
VAR heir_blood = false   // was it a blood feud before the fight? Then soul_mercy comes next, and the text must lead to it.

// ================================================================ Small: a name, a word, a question, a jar
=== child_birth ===
# id: child_birth
# title: Three Names on a Sheet of Paper
# trigger: soul
# cg: room_night
# kind: people
{
- soul_is("mother"):
    You have been wounded often enough to believe that you knew pain. This night has taught you something else. {soul_is("both"): Again and again, between two breaths, you heard steps outside the door: {soul("other")} was walking up and down there, eleven paces to one side and eleven to the other.|{soul("other")} is dead, and you had thought that you would have to go through this night alone. The midwife did not let go of your hand once.} # mood: you=tired
- soul_is("both"):
    You have waited through many nights in your life, and none of them was as long as this one. You are walking up and down in front of the door, eleven paces to one side and eleven to the other, and behind the door is {soul("other")}. "Can I do something?" you ask when the midwife comes out for hot water. "Yes," she says. "Do not stand in the way." # mood: you=fear
- else:
    You have waited through many nights in your life, and none of them was as long as this one. You are walking up and down in front of the door, eleven paces to one side and eleven to the other. {soul("other")} is dead. It should have been the two of you who waited for this morning, and now you are waiting alone. # mood: you=fear
}
Then somebody cries, thinly and very angrily, somebody who was not in the world a moment ago. It is the most beautiful sound that you have ever heard. Tears are running down your face, and you do not notice them until they drop on your hands. "A {soul("child")}," says the midwife, and she lays the bundle in your arms. "Healthy." # mood: you=weep
The bundle weighs less than your weapon. {soul_is("hot"): It goes on shouting, so loudly that the lamps in the neighbours' windows are lit one after the other.|{soul_is("calm"): It has already stopped crying. It is lying there quite still and seems to be listening to you.|{soul_is("proud"): It is shouting at you as if you were late, and as if it expected an explanation.|It holds on to your finger, and it is much stronger than you had expected.}}} You are happy, and in the same breath you are more afraid than ever before in your life. You know what is walking about out there on the roads. From today on you will never again be quite without fear. # mood: you=moved
"The name," the midwife reminds you. It must be spoken before sunrise, so that no wandering spirit gives the child one first. For weeks a sheet of paper has been lying on the table, and three names are left on it. Behind the paper window the sky is already turning grey. # mood: you=think
+ ["{soul("name1")}."]
    ~ soul_do("name1")
    "{soul("given")}," you say, quite softly, and it becomes quiet in the room. {soul_is("both"): "{soul("given")}," repeats {soul("other")}, and tries out how it sounds, and nods with wet eyes.|You say it a second time, a little louder, so that {soul("other")} can hear it, too, wherever that is.} Then the first ray of sunlight falls through the window, and no spirit has come. # mood: you=warm
    You had wanted to swear something great at this moment, something with Heaven and a thousand years in it. But you only say: "I am here." {soul_is("loyal"): The hand around your finger does not let go, not even in sleep.|That is all. It seems to be enough, for {soul("given")} has fallen asleep.} # mood: you=moved
    ~ soul_do("kid_love")
    ~ trait("calm", 4)
    ~ log("Gave your {soul("child")} the name {soul("name")} before the sun rose.")
+ ["{soul("name2")}."]
    ~ soul_do("name2")
    You wrap your cloak around the bundle and carry it out into the yard, although the midwife is scolding. The morning star is standing above the roofs. "This is {soul("name")}!" you say loudly to the sky, to the wall, and to a surprised cat. "Remember this name!" # mood: you=proud
    {soul_is("hot"): {soul("name")} answers with a cry that makes the pigeons fly up.|{soul_is("humble"): {soul("name")} blinks at the light and sneezes.|{soul("name")} looks up at the sky for the first time, and the sky is very large.}} You feel how something settles in your chest that has been restless there for as long as you can remember. {soul_is("both"): Then {soul("other")} calls from the window that you will all catch cold, and you go in.|Then you go in, for it is cold, and from now on you have to think of such things.} # mood: you=joy
    ~ soul_do("kid_love")
    ~ trait("proud", 4)
    ~ log("Carried your {soul("child")} out under the morning star and called the name {soul("name")} to the sky.")
+ ["{soul("name3")}."]
    ~ soul_do("name3")
    You take the brush, and you write it into the old family book, below your own name: {soul("name")}. Your hand is not as steady as it should be, and the last stroke has become a little crooked. You do not correct it. # mood: you=smile
    {soul_is("both"): {soul("other")} looks over your arm at the page and says nothing, and is weeping.|Above it stands the name of {soul("other")}. That ink has long been dry.} There are many pages in this book on which names were crossed out too early. You swear to yourself that whoever wants to cross out this name must first cross out yours. # mood: you=resolve
    ~ soul_do("kid_love")
    ~ trait("loyal", 4)
    ~ log("Wrote the name of your {soul("child")} into the family book: {soul("name")}.")
+ {soul_is("both")} [Lay the sheet in {soul("other")}'s hand: "You choose."]
    ~ soul_do("name3")
    {soul("other")} looks at the sheet, then at you, and then at the bundle. "You have been quarrelling with me about this for weeks," {soul("other_he")} says. "Yes," you say. "And now I have looked at this face, and I no longer know why." {soul("other_He")} laughs, tired and happy, and reads all three names aloud, slowly, one after the other. # mood: you=smile
    At the third one the bundle {soul_is("hot"): stops shouting|moves}. "Did you see that?" asks {soul("other")}. "{soul("name")}," you say both at the same time, and so it is decided, and strictly speaking neither of you decided it. # mood: you=laugh
    ~ soul_do("kid_love")
    ~ soul_do("other_warm")
    ~ trait("humble", 4)
    ~ log("Your {soul("child")} was given the name {soul("name")}, and seems to have chosen it alone.")
- -> END

=== child_word ===
# id: child_word
# title: The First Word
# trigger: soul
# cg: room_day
# kind: people
For three weeks you have been practising in secret. "{male:Father|Mother}," you say slowly, and you point at yourself, and {soul("name")} looks at you with great interest and says nothing. {soul_is("both"): You know that {soul("other")} is practising, too, whenever you are out of the house. A jug of wine is at stake.|The neighbour's wife claims that all children say it at their birthday feast. She has bet a jug of wine on it.} # mood: you=smile
{soul("age") == "1": Today is the first birthday|The feast for the first birthday had to be put off because you were on the road. Today it is being held at last}, and the room is full of people. As custom demands, the things are lying in a circle on the red cloth: a brush, an abacus, a wooden sword, a spirit stone and a small bronze bell. Whatever a child takes hold of first shows the road that lies before it. "The brush!" call some. "The spirit stone!" call others. "A clever child takes the money!" # mood: you=proud
{soul("name")} is sitting in the middle, looks at all the things, and then at all the people. It becomes quiet. {soul("He")} lifts one arm, and points past the brush, past the sword and past you, and says loudly and clearly the first word of {soul("his")} life. # mood: you=surprise
{
- soul_is("proud"):
    "No." Then {soul("he")} looks around to see whether everybody has understood it. # mood: you=shock
- soul_is("hot"):
    "More!" It is not clear of what. Probably of everything. # mood: you=surprise
- soul_is("cunning"):
    "Mine." {soul("He")} means the plate with the honey cakes, and {soul("he")} had been looking at it only from the corner of {soul("his")} eye the whole time. # mood: you=surprise
- soul_is("humble"):
    "Bird." On the windowsill sits a sparrow that nobody else had noticed. # mood: you=surprise
- else:
    "Dog." In the doorway sits the neighbour's old dog, and wags its tail, for nobody has ever greeted it so solemnly. # mood: you=surprise
}
The guests burst out laughing and clap their hands. You laugh with them. And beneath the laughter you feel a small, hot, quite unreasonable disappointment, and right behind it such joy that you would like to run through the streets. # mood: you=laugh
+ [Kneel down on the red cloth, and repeat the word with great respect]
    You repeat it, as seriously as it was said. {soul("name")} looks at you in surprise. Then {soul("he")} says it again, and you say it again, and so it goes back and forth between you like a secret password, while the guests drink your wine. # mood: you=joy
    {soul_is("calm"): {soul("He")} does not laugh. {soul("He")} only looks at you with great attention, as if {soul("he")} had finally found somebody with whom one can talk.|At the seventh time {soul("he")} laughs so hard that {soul("he")} falls over on the cloth, and {soul("he")} stretches out both arms to you.} That night you lie awake and say the word to yourself in the dark. You think that you have never heard a better one. # mood: you=warm
    ~ soul_do("kid_love")
    ~ soul_do("kid_proud")
    ~ trait("humble", 4)
    ~ log("{soul("name")} has said a first word. It was not the one that you had been practising.")
+ ["Good. And now say: {male:Father|Mother}." Do not give up]
    You practise the whole afternoon, before all the guests. "{male:Father|Mother}." {soul("name")} repeats {soul("his")} own word. "{male:Father|Mother}." {soul("He")} repeats it louder. {soul_is("hot"): At the end you are shouting it at each other, and an old uncle leaves the house with a headache.|At the end the guests are saying it, too, in chorus, but not the one that you mean.} You have lost the bet. # mood: you=shame
    In the evening you carry {soul("him")} to bed, tired and defeated. You are already at the door when somebody behind you in the dark says quite calmly: "{male:Father|Mother}." You stand there and do not move. You tell nobody about it until the next morning, so that it belongs to you alone for one whole night. # mood: you=weep
    ~ soul_do("kid_love")
    ~ soul_do("kid_loyal")
    ~ trait("loyal", 4)
    ~ log("{soul("name")} said the right word after all, in the evening, when nobody else was listening.")
+ [Push the wooden sword a little closer with your foot]
    You believe that nobody has seen it. {soul_is("cunning"): {soul("name")} has seen it. {soul("He")} looks at your foot, and then at you, and {soul("he")} takes hold of the sword with a smile that makes you uneasy.|{soul_is("proud"): {soul("name")} looks at the sword, and then {soul("he")} pushes it back to where it was. Only after that does {soul("he")} take hold of it.|{soul("name")} forgets the word and everything else, takes hold of the hilt with both hands, and does not let go of it any more.}} The guests cheer. "A sword! Did you see that? A sword!" # mood: you=proud
    For the rest of the day the cups are not safe. When {soul("he")} falls asleep in the evening, {soul("he")} is still holding it. You carefully try to take it out of {soul("his")} hand, and you do not succeed, and you feel pride, and also a cold little fear. You know where that road leads. # mood: you=think
    ~ soul_do("kid_skill")
    ~ soul_do("kid_hot")
    ~ trait("cunning", 3)
    ~ log("At the birthday feast {soul("name")} took hold of the wooden sword. You helped a little.")
+ [Smile, leave the guests to celebrate, and go back to your meditation]
    There will be many more words, you think. You are standing close before a barrier, and your Qi has been restless since the morning. You close the door behind you, and the voices become quiet. It is a good meditation. Something moves that has not moved for weeks. # mood: you=closed
    When you come out, it is dark, and the red cloth has been put away. {soul_is("both"): "There were four more words," says {soul("other")}. {soul("other_He")} tells you what they were, and you nod, and you can tell that it is not the same.|"There were four more words," says the neighbour's wife, and she tells you what they were. She says it kindly, and that is why it hurts.} {soul("name")} is already asleep. # mood: you=shame
    ~ insight(0.05)
    ~ soul_do("kid_cold")
    ~ trait("calm", 2)
    ~ log("{soul("name")} has said a first word, and four more. You were there for one of them.")
- -> END

=== child_question ===
# id: child_question
# title: Why Does the Moon Follow Us?
# trigger: soul
# cg: ev_road_cultivator
# kind: people
It has grown late on the way home. {soul("name")} is {soul("age")} years old, and {soul("he")} walked bravely as far as the last village. Since then {soul("he")} has been riding on your back, with both arms around your neck. The moon is hanging above the fields, large and yellow. # mood: you=calm
"{male:Father|Mother}," says a voice close beside your ear. "Why does the moon follow us?" # mood: you=surprise
{
- soul_is("hot"):
    "Run!" {soul("he")} demands. "Let us see whether it is faster than you!" You run until you gasp for breath. The moon is still there. "It has won," says {soul("name")}, deeply impressed. # mood: you=laugh
- soul_is("proud"):
    "I think it is following me," {soul("he")} adds after some thought. "You it only follows because you are carrying me." # mood: you=laugh
- soul_is("humble"):
    "Perhaps it has nobody," {soul("he")} adds quietly. "We could wave to it." And so you both wave to the moon, in the middle of an empty road. # mood: you=warm
- soul_is("cunning"):
    "It wants to know where we live," {soul("he")} whispers. "We must not go straight home." And so you make a detour around a whole field of turnips. # mood: you=smile
- else:
    You stop, and the moon stops. You take three steps, and it comes with you. "Do you see?" {soul("he")} says, very satisfied. "It is doing it again." # mood: you=smile
}
You are still thinking about an answer when you pass a house with white lanterns at the gate. Somebody is weeping inside. {soul("name")} turns {soul("his")} head and looks at the lanterns until they have disappeared behind the trees. For a while one hears only your steps. "Will you die, too?" {soul("he")} asks then. # mood: you=shock
Your heart misses a beat. You are a cultivator. You may live for hundreds of years, or you may be lying in a ditch tomorrow. And nobody knows yet whether there is a spiritual root in this child at all. It may be that one day you will look as you do today, and that {soul("name")} will be old, and that you will be the one who hangs up the white lanterns. You have never said that aloud to anybody. The arms around your neck are waiting. # mood: you=fear
+ ["Yes. One day. But I am here today, and I will be here tomorrow, too."]
    {soul("name")} thinks about it. You feel the breath on your neck, and you wait for tears. {soul_is("honest"): "Good," {soul("he")} says at last. "The others always say that I should ask about that later."|"And the day after tomorrow?" {soul("he")} asks. "Then, too," you say. "And the day after that?" You go through the whole week like this, and half of the next.} # mood: you=moved
    Then the head becomes heavy on your shoulder. You walk the last li very slowly, so as not to wake {soul("him")}. You have told the truth, and it was not as terrible as you had thought. It is only a little cold between your shoulder blades, in the place where nobody is leaning against you. # mood: you=warm
    ~ soul_do("kid_honest")
    ~ soul_do("kid_love")
    ~ trait("honest", 5)
    ~ dao(0.01)
    ~ log("{soul("name")} asked you on the way home whether you will die, too. You told the truth.")
+ ["That is why I practise so much. So that it takes a very, very long time."]
    "Is that what you do when you sit there with closed eyes?" asks {soul("name")}. "I thought that you were sleeping." "No," you say. "That is what I do then." {soul("name")} is silent for so long that you think that {soul("he")} has fallen asleep. # mood: you=smile
    "Then I want to practise, too," {soul("he")} says into your collar. "So that we are both finished at the same time." You have to stop for a moment, because you cannot see the road any more. {soul_is("loyal"): The next morning a small cushion is lying beside your own, exactly beside it, and {soul("name")} is already sitting there.|The next morning {soul("he")} sits down beside you with closed eyes. {soul("He")} endures it for ten breaths, and you have never been so proud.} # mood: you=weep
    ~ soul_do("kid_loyal")
    ~ soul_do("kid_love")
    ~ trait("loyal", 4)
    ~ log("{soul("name")} asked whether you will die, too. Since then a small cushion has been lying beside yours.")
+ ["What do you think happens then?"]
    {soul("name")} takes the question very seriously. {soul_is("calm"): "I think that it becomes quiet," {soul("he")} says after a long time. "As it is in the snow. And then one listens."|{soul_is("hot"): "Then one becomes thunder!" {soul("he")} says. "And one can shout as loudly as one likes, and nobody is allowed to say anything!"|"I think that one goes up there," {soul("he")} says and points at the moon. "And then one follows the others, so that they are not alone on the way home."}} # mood: you=surprise
    You walk on, and you say nothing, because you have to think about it. You know eleven scrolls about life and death, by patriarchs and masters. In none of them is there anything that you like better. The next morning you write it down, on a page of its own, and put it with the others. # mood: you=awe
    ~ soul_do("kid_calm")
    ~ soul_do("kid_skill")
    ~ insight(0.04)
    ~ trait("humble", 4)
    ~ log("Asked {soul("name")} what happens after death, and wrote down the answer.")
+ ["I? Never! Do you not know that your {male:father|mother} is an immortal?"]
    "Really?" The arms press your neck so tightly that you can hardly breathe. "Really," you say. "Promise it!" And you promise it, on an empty road, under the moon, and you have never in your life given a promise that you knew so well to be false. # mood: you=hollow
    {soul_is("proud"): "I knew it," says {soul("name")}, satisfied. By the evening of the next day every child in the neighbourhood knows it, too.|{soul("name")} breathes out, long and relieved, and falls asleep at once.} You carry {soul("him")} home. {soul("He")} sleeps deeply and well that night. You do not sleep, and you think of the day on which {soul("he")} will remember this road. # mood: you=sad
    ~ soul_do("kid_proud")
    ~ soul_do("kid_love")
    ~ trait("cunning", 4)
    ~ dao(-0.01)
    ~ log("{soul("name")} asked whether you will die, too. You promised that you never will.")
- -> END

=== child_sword ===
# id: child_sword
# title: The Jar on the Top Shelf
# trigger: soul
# cg: room_day
# kind: people
You hear the crash as far as the yard. When you come running in, the big jar is lying in the middle of the room in a hundred pieces, and the plum wine is running along the cracks between the boards. For nine years you had kept it for the day of your next great breakthrough. Its smell fills the whole house. # mood: you=shock
Beside it stands {soul("name")}, {soul("age")} years old, with wet shoes. {soul("He")} is holding something behind {soul("his")} back, and it is a little too long to be hidden there: the wooden sword that you carved yourself. # mood: you=angry
{
- soul_is("honest"):
    "It was me," says {soul("name")} before you have asked anything. {soul("He")} is pale, but {soul("he")} looks at you. # mood: you=surprise
- soul_is("cunning"):
    "There was a very strong wind," says {soul("name")}. You both look at the window. It is closed. "It has stopped again," {soul("he")} adds. # mood: you=doubt
- soul_is("proud"):
    "The jar was in the way," says {soul("name")}, and {soul("his")} chin goes up. But it is trembling. # mood: you=doubt
- soul_is("hot"):
    "Did you see it?" shouts {soul("name")}. "It was the third form! I can do it! I can really..." Then {soul("he")} sees the floor, and then your face, and becomes very quiet. # mood: you=surprise
- else:
    "I only wanted to do it the way you do it," says {soul("name")}, and tears run down {soul("his")} face. # mood: you=think
}
You are angry. Nine years! You draw in your breath to say something loud. Then your eyes fall on the shelf. The jar was not standing on the floor. It was standing at the very top, higher than your own head, and the cut on the largest shard is as smooth as if somebody had measured it. To hit it there one has to jump, turn in the air and strike at the highest point, and all that with a piece of wood. # mood: you=surprise
At that age you could not have done it. You are not sure whether you could have done it at sixteen. Nobody has shown it to {soul("name")}, either. {soul("He")} must have watched you from the window, morning after morning, and you never noticed it. # mood: you=shock
+ ["Show me. The same stroke, once more, exactly as before."]
    {soul("name")} stares at you. Then {soul("he")} wipes {soul("his")} nose, takes three steps back and jumps. It is crooked, it is much too wild, and {soul("he")} ends up sitting in the plum wine. But for the length of one heartbeat everything was right up there. "The left foot," you say hoarsely. "Turn it out before you jump." # mood: you=awe
    You practise until the lamps are lit, and the house smells of wine for a whole week. {soul_is("humble"): "Was it good?" asks {soul("name")} in the evening, already half asleep. "Yes," you say. "It was very good."|"Again tomorrow?" asks {soul("name")} in the evening, already half asleep. "Again tomorrow," you say.} You put a new jar on the shelf. This time it is empty. # mood: you=proud
    ~ soul_do("kid_skill")
    ~ soul_do("kid_love")
    ~ trait("free", 4)
    ~ log("{soul("name")} struck a jar from the top shelf with a wooden sword. You asked to see it again.")
+ [Fetch the glue, and put the jar together again with {soul("him")}, piece by piece]
    It takes four evenings. At first {soul("name")} wants to be finished quickly, and nothing holds. Then {soul("he")} learns to wait for the glue. {soul_is("hot"): It is the first time that you have seen {soul("him")} sit still for an hour, and {soul("he")} is as surprised about it as you are.|{soul("He")} sorts the shards by the curve of their edges, and {soul("he")} is better at it than you are.} You do not talk much. # mood: you=calm
    One piece remains missing, right in the middle. "Now one can see that it was broken," says {soul("name")}, disappointed. "Yes," you say. "And one can also see that somebody mended it." You put it back on the shelf. It will never hold wine again, and you would not exchange it for ten others. # mood: you=warm
    ~ wait(4)
    ~ soul_do("kid_calm")
    ~ soul_do("kid_love")
    ~ trait("calm", 5)
    ~ log("{soul("name")} broke a jar with a wooden sword. It took you both four evenings to mend it.")
+ ["A sword is not a toy. It stays with me until the next new moon."]
    You hold out your hand. {soul("name")} looks at it, and then {soul("he")} gives you the wooden sword, with the hilt first, as you do it yourself. {soul_is("proud"): {soul("He")} does not weep before {soul("he")} has left the room.|{soul("His")} lips are trembling.} "Whoever carries one must know at every moment what stands behind the target," you say. "Today it was a jar." # mood: you=resolve
    {soul("He")} has understood it. Every morning you see {soul("him")} in the yard, doing the stroke with {soul("his")} empty hand, slowly, and before every stroke {soul("he")} looks around. At the new moon you give the sword back to {soul("him")}. {soul("He")} bows as one bows to a master. Then {soul("he")} laughs, and {soul("he")} is a child again. # mood: you=proud
    ~ soul_do("kid_righteous")
    ~ soul_do("kid_skill")
    ~ trait("righteous", 5)
    ~ log("Took the wooden sword away from {soul("name")} until the new moon. {soul("He")} understood why.")
+ ["Do you know what that was worth? Out of my sight!" Shout]
    {soul("name")} flinches and runs. You hear the door, and the steps on the stairs, and then nothing more. You kneel in the wine and gather up the shards, and with every piece your anger grows smaller, until only the shards are left. # mood: you=rage
    In the evening {soul("he")} does not come down to eat. {soul_is("humble"): On the table lies all that {soul("he")} owns: four copper coins, a blue glass bead and a dried beetle. "For the jar," says a sheet of paper.|You find the wooden sword in the yard. It has been broken in two, and the break is not smooth at all.} You sit in front of it for a long time. Then you go up the stairs and knock, and nobody answers. # mood: you=shame
    ~ soul_do("kid_cold")
    ~ trait("hot", 5)
    ~ dao(-0.01)
    ~ log("{soul("name")} broke a jar with a wooden sword, and you shouted. You would like to have that hour back.")
- -> END

// ================================================================ Bigger: a theft, a bag by the door, somebody on the step
=== child_secret ===
# id: child_secret
# title: What Was Wrapped in the Cloth
# trigger: soul
# cg: room_night
# kind: people
Late in the evening a pedlar is standing at your door, with his hat in both hands, and he is afraid. "I do not want any trouble with a cultivator," he says. "But since noon a silver clasp has been missing from my stall. It is worth six spirit stones. And your {soul("child")} was the last one who stood there." # mood: you=surprise
You turn around. {soul("name")} is standing on the stairs. # mood: you=doubt
{
- soul_is("honest"):
    {soul("His")} face is burning, and {soul("he")} has pressed {soul("his")} lips together, as if something might otherwise jump out. # mood: you=think
- soul_is("cunning"):
    "I have never seen this man before," {soul("he")} says calmly, and looks you straight in the eyes. {soul("He")} does it so well that a chill runs down your back. # mood: you=fear
- soul_is("proud"):
    "Are we thieves now, because a pedlar cannot count?" {soul("he")} says. But {soul("his")} hand has moved to {soul("his")} sleeve. # mood: you=doubt
- else:
    {soul("He")} is looking at {soul("his")} feet, and {soul("he")} does not say anything at all. # mood: you=think
}
"{soul("name")}," you say. Nothing more. It is quiet for ten breaths. Then {soul("he")} pulls a folded cloth out of {soul("his")} sleeve, and in it lies the clasp, a crane with spread wings, for a grown person's cloak. # mood: you=shock
{soul_is("close"): "It is for you," {soul("he")} says, so quietly that you can hardly understand it. "Today is your birthday. Nobody thought of it, not even you. I had no money. And if I had asked you for some, you would have known." It is true. You had forgotten the day.|"You only ever look at me when something has gone wrong," {soul("he")} says, and now {soul("his")} voice breaks. "I thought that you would notice it. I thought that you would at least shout." You try to remember when the two of you last ate at one table. You do not find the day.} The pedlar looks at the floor. Shame rises hot in your face, and you no longer know which of the three of you should feel it most. # mood: you=shame
+ ["We will give it back together. You will speak, and I will stand beside you."]
    {soul("name")} turns pale. Then {soul("he")} goes down the stairs and stops in front of the man. {soul_is("cunning"): You see how three good excuses come into {soul("his")} mind, and how {soul("he")} lets all three of them go.|You see how {soul("his")} hands are shaking.} "I took it," {soul("he")} says. "It was not a mistake. I am sorry." And {soul("he")} bows deeply. # mood: you=resolve
    You bow, too, just as deeply. No cultivator has ever bowed to the pedlar, and he does not know where to look. "I will not say a word about it," he stammers. When the door has closed, {soul("name")} leans against you, only for a moment. "That was worse than a tribulation," {soul("he")} says. "Yes," you say. "And you were standing." # mood: you=proud
    ~ soul_do("kid_honest")
    ~ soul_do("kid_love")
    ~ trait("honest", 4)
    ~ dao(0.02)
    ~ log("{soul("name")} had stolen a silver clasp. You went to the pedlar together, and both of you bowed.")
+ {stones >= 6} ["A misunderstanding. I had promised to pay for it." Give the man six spirit stones]
    ~ money(-6)
    The pedlar looks at the money, and at you, and he understands very well. "Of course," he says, relieved. "A misunderstanding." He bows three times and is gone. {soul("name")} is still standing there with the open cloth. "You lied," {soul("he")} says in wonder. "For me." # mood: you=calm
    {soul_is("righteous"): "I do not want you to do that again," {soul("he")} adds after a while. "I would rather have said it myself." You have no answer to that, and {soul("he")} goes to bed.|A small smile appears on {soul("his")} face, and it does not quite please you.} You put on the clasp, for it has been paid for now. It is beautiful. It holds your cloak well, and you never forget that you are wearing it. # mood: you=doubt
    ~ soul_do("kid_cunning")
    ~ soul_do("kid_loyal")
    ~ trait("loyal", 4)
    ~ log("{soul("name")} had stolen a silver clasp. You paid for it and called it a misunderstanding.")
+ {stones < 6} [§lock:6 spirit stones§"A misunderstanding. I had promised to pay for it."]
+ [Give the clasp back to the man, and then kneel down in front of {soul("name")}]
    When the pedlar has gone, you kneel down on the floorboards, so that your eyes are lower than {soul("his")} eyes. {soul("name")} takes a step back, startled. A cultivator kneels before Heaven, before a master, and before nobody else. "What you did was wrong," you say. "And I have not looked at you properly for a long time. That was wrong, too." # mood: you=shame
    {soul_is("hot"): "Get up!" {soul("he")} cries, and {soul("he")} pulls at your sleeve. "Get up, you must not do that!" And then {soul("he")} is hanging around your neck and sobbing.|{soul("He")} says nothing. {soul("His")} face twists, and then {soul("he")} is a small child again and lets you hold {soul("him")}.} You sit on the stairs until the lamp burns low, and {soul("he")} tells you everything that you have missed. # mood: you=weep
    ~ soul_do("kid_love")
    ~ soul_do("kid_humble")
    ~ trait("humble", 6)
    ~ dao(0.02)
    ~ log("{soul("name")} had stolen a silver clasp. You found out why, and asked for forgiveness.")
+ ["A thief, in my house! Go to your room, and do not let me see you!"]
    {soul("name")} looks at you as if you had said it in a foreign language. Then {soul("his")} face closes. You see it happen, and you cannot stop it any more. "Yes, {male:Father|Mother}," {soul("he")} says, quite politely, and goes up the stairs. The pedlar takes his clasp and hurries away. # mood: you=angry
    {soul_is("proud"): The next morning {soul("he")} greets you like a guest.|The next morning {soul("his")} eyes are red, and {soul("he")} says that {soul("he")} slept well.} Nothing is ever missing again. No question is ever asked again, either, and when you come into the room, a conversation ends. You were right, you tell yourself. You say it to yourself rather often in these weeks. # mood: you=bitter
    ~ soul_do("kid_cold")
    ~ soul_do("kid_ruthless")
    ~ trait("proud", 4)
    ~ log("{soul("name")} had stolen a silver clasp, and you called {soul("him")} a thief before a stranger.")
- -> END

=== child_road ===
# id: child_road
# title: The Bag by the Door
# trigger: soul
# cg: ev_village_boars
# kind: people
Yesterday {soul("name")} laid one hand on the testing stone, and the stone gave light. How bright it was, the whole square is still arguing about. For you only one thing counts: there is a root in {soul("him")}, and so there is a road. Now a bag is standing by the door. For a hundred days those who have been tested learn their first breaths together, up on the mountain, and before the first snow they come home again. # mood: 0=calm, you=moved
{
- soul_is("proud"):
    "I do not need any help," says {soul("name")}, and {soul("he")} ties the bag for the third time, because it keeps coming open again. "I have read everything about it. I know what is coming." # mood: 0=proud, you=smile
- soul_is("humble"):
    "What if I am the worst one of all?" asks {soul("name")}. {soul("He")} is not looking at you while {soul("he")} asks it. "What if they send me back after three days, and everybody has seen the light for nothing?" # mood: 0=fear, you=moved
- soul_is("cunning"):
    "One purse is in the bag, one is in my belt, and one is in the lining of my boot," says {soul("name")}. "The one in the bag is meant to be found." {soul("He")} says it as if it were something that everybody does. # mood: 0=smile, you=surprise
- soul_is("hot"):
    "Can we go now?" asks {soul("name")}. The cart does not leave until noon. {soul("He")} has been standing at the gate since before dawn, and {soul("he")} has already said goodbye to the neighbours twice. # mood: 0=joy, you=laugh
- else:
    "It is only a hundred days," says {soul("name")}, and you do not know which of you two {soul("he")} is saying it to. # mood: 0=smile, you=moved
}
"You do not have to come with me as far as the gate," {soul("he")} adds. {soul_is("close"): And then {soul("he")} stands there and waits until you have put on your shoes.|"I thought that you surely had something important to do." There is no reproach in {soul("his")} voice. {soul("He")} is used to it, and that is what hurts you.} # mood: 0=shy, you=sad
You know this road. You know the first evening on which nobody asks whether you have eaten, and the first person who smiles and lies. You would like to walk it for {soul("him")}, every step of it, and you cannot. {soul("He")} is {soul("age")} years old. You were not much older when you stood at a gate with a bag of your own. The only thing that you can do is to give {soul("him")} something to take along. # mood: 0=calm, you=think
+ [Give {soul("him")} the old knife that you carried when you set out yourself]
    The handle is worn, and there are three notches in it. "What are they for?" asks {soul("name")}. "For three nights on which I thought that I would not see the morning," you say. "I saw it each time." {soul("He")} weighs the knife in {soul("his")} hand, and {soul("his")} face becomes very serious. # mood: 0=awe, you=calm
    {soul_is("hot"): "I will bring it back to you with ten!" "You will bring it back to me with none," you say, and {soul("he")} laughs.|"I will bring it back to you," {soul("he")} says. "Bring yourself back," you say. "The knife is not so important."} Then {soul("he")} climbs onto the cart, and as long as you can see {soul("him")}, {soul("he")} keeps one hand on {soul("his")} belt. # mood: 0=resolve, you=moved
    ~ soul_do("kid_hot")
    ~ soul_do("kid_love")
    ~ trait("hot", 3)
    ~ log("{soul("name")} set out for the first training. Your old knife went along.")
+ [Give {soul("him")} a thin notebook: everything that you know about breathing]
    You wrote on it for eleven nights. It is all in there: the mistakes, too, and above all the mistakes. "Page nine," you say. "If your chest burns, you are doing it as I did it then. Do not do it as I did it then." {soul("name")} turns the pages, and {soul("his")} lips move silently. # mood: 0=surprise, you=smile
    {soul_is("calm"): "You drew a small frog in the margin," {soul("he")} says. "That is how your breath should sit," you say. {soul("He")} nods, as if that were the clearest thing in the world.|"You wrote all this for me?" {soul("he")} asks. "There is only one reader," you say. "So make an effort."} When the cart leaves, {soul("he")} is already reading, and {soul("he")} almost forgets to wave. Almost. # mood: 0=warm, you=warm
    ~ soul_do("kid_skill")
    ~ soul_do("kid_calm")
    ~ trait("calm", 3)
    ~ log("{soul("name")} set out for the first training, with a notebook that you wrote in eleven nights.")
+ ["Trust slowly. Whoever praises you on the first day wants something from you."]
    You speak faster and faster while the driver is harnessing the horses: about people who lend money, about tea that somebody else has poured, about friends who ask for your secrets and never tell you theirs. {soul("name")} listens to all of it. # mood: 0=think, you=think
    {soul_is("honest"): "But somebody must have been good to you, too," {soul("he")} says at the end. "Otherwise you would not be standing here." It takes you a while to find an answer. "Yes," you say. "Look out for those above all."|"And how do I notice who means it well?" {soul("he")} asks at the end. "By who is still there on the bad days," you say. "There are not many. Hold on to them."} {soul("He")} repeats it to {soul("himself")} as {soul("he")} climbs onto the cart, word by word. # mood: 0=resolve, you=moved
    ~ soul_do("kid_cunning")
    ~ soul_do("kid_skill")
    ~ trait("cunning", 3)
    ~ log("{soul("name")} set out for the first training, with a head full of warnings.")
+ ["The door is not bolted. Whatever happens, by day or by night. Do you hear me?"]
    "I hear you," says {soul("name")}. "Even if you fail," you say. "Even if you have done something of which you are ashamed. Above all then." {soul_is("proud"): "I will not fail," {soul("he")} says. "I know," you say. "I only want you to know where the door is."|{soul_is("close"): {soul("He")} throws both arms around you, in front of the driver and the whole street.|{soul("He")} looks at you as if {soul("he")} saw you for the first time. "Do you mean that?" {soul("he")} asks. "Yes," you say.}} # mood: 0=moved, you=resolve
    The cart disappears behind the last trees. You go back into the house, and it is much larger than it was this morning. In the evening your hand is already lying on the bolt, out of old habit. You take it away again. From this night on the door stays unbolted, and you sleep lightly, and you do not mind it. # mood: 0=closed, you=sad
    ~ soul_do("kid_love")
    ~ soul_do("kid_loyal")
    ~ trait("loyal", 4)
    ~ dao(0.01)
    ~ log("{soul("name")} set out for the first training. Your door is no longer bolted at night.")
- -> END

=== child_absent ===
# id: child_absent
# title: Somebody on the Doorstep
# trigger: soul
# cg: village_dusk
# kind: people
Somebody is sitting on the step in front of your door, with a bundle on {soul("his")} knees. A messenger, you think. You need three breaths before you recognise your own {soul("child")}. # mood: 0=cold, you=shock
{soul("name")} is {soul("age")} years old. You have to work it out, and you are ashamed that you have to work it out. "I came alone," {soul("he")} says. "I asked people the way. It is not difficult. One only has to say your name, and everybody knows something about you." {soul("He")} looks at you attentively, from your shoes up to your hair. "I wanted to see whether it is true." # mood: 0=think, you=shame
{
- soul_is("proud"):
    "I do not want anything from you," {soul("he")} says at once. "I only want you to know that I can do everything alone. I learned to read alone. I learned to swim alone. I only wanted to tell you that." # mood: 0=proud, you=sad
- soul_is("humble"):
    "They always say that you are very busy," {soul("he")} says. "I do not want to disturb you. I only wanted to ask whether I did something wrong. Back then. Because you did not come any more." # mood: 0=sad, you=shock
- soul_is("hot"):
    "The others have a {male:father|mother} who stands at the gate in the evening!" {soul("he")} bursts out. "I had a name! Everybody knows your name! One cannot tell anything to a name!" # mood: 0=weep, you=shock
- soul_is("cunning"):
    "I tell everybody that you are dead," {soul("he")} says. "It was simpler. Then nobody asks any more why you do not come." {soul("He")} watches your face very closely while {soul("he")} says it. # mood: 0=cold, you=shock
- else:
    {soul("He")} takes a folded sheet of paper out of the bundle. "I made a list," {soul("he")} says. "The days on which I would have needed you. It is not complete, for at first I could not write yet." And {soul("he")} begins to read it aloud to you, in a calm voice. # mood: 0=calm, you=shock
}
{soul_is("both"): "{soul("other")} says that you had no choice," {soul("he")} adds. "{soul("other_He")} always says that. And then {soul("other_he")} goes out to fetch wood, although there is enough wood there."|"Since {soul("other")} died, there is nobody whom I could ask about you," {soul("he")} adds.} You had always told yourself that you were climbing for the family as well. Later there would be time, you thought, when the next realm was reached. Now it is later. # mood: 0=sad, you=shame
+ ["You are right. I was not there. I have no excuse for it."]
    {soul("name")} had expected something else. One can see that {soul("he")} had answers ready, a whole row of them, for every excuse that you might have found. Now {soul("he")} does not know what to do with them. "None at all?" {soul("he")} asks. "None," you say. # mood: 0=surprise, you=shame
    Then {soul("he")} begins to weep, angrily, with clenched fists, and {soul("he")} does not want you to touch {soul("him")}, and you do not touch {soul("him")}. You sit down on the ground, two steps away, and stay there. {soul_is("ruthless"): "I have not forgiven you," {soul("he")} says when it is dark. "I know," you say.|After a long time {soul("he")} moves the bundle to one side. Now there is room for somebody on the step.} # mood: 0=weep, you=sad
    ~ soul_do("kid_love")
    ~ soul_do("kid_honest")
    ~ trait("honest", 5)
    ~ dao(0.01)
    ~ log("{soul("name")} came to you alone, and asked where you had been. You had no excuse.")
+ [Sit down on the step beside {soul("him")}: "Have you eaten?"]
    {soul("name")} opens {soul("his")} mouth, and closes it again. "No," {soul("he")} says. You go in and cook, badly, because you have not cooked for years. You put two bowls on the step, and you eat side by side and look at the street. "Too much salt," says {soul("name")}. "Yes," you say. # mood: 0=surprise, you=calm
    {soul("He")} eats everything. Then {soul("he")} holds out the empty bowl to you, and you fill it once more. {soul_is("loyal"): "I always kept your place at the table free," {soul("he")} says into the steam. "Even when they laughed at me for it."|"What do you like to eat, really?" you ask, and it is a terrible question for a {male:father|mother}. {soul("He")} tells you. You will never forget it again.} When it gets dark, you hang up a second lamp. # mood: 0=moved, you=weep
    ~ soul_do("kid_love")
    ~ soul_do("kid_calm")
    ~ trait("humble", 5)
    ~ log("{soul("name")} came to you alone. You cooked, for the first time in years, and it had too much salt.")
+ ["Stay here with me for a month. I will send everybody else away."]
    "A whole month?" asks {soul("name")} suspiciously. "And if somebody comes and it is important?" "Then I will say that I already have somebody here who is important," you say. On the third day somebody does come, with a seal and a loud voice. You do say it, and {soul("name")} is standing behind the door and hears it. # mood: 0=doubt, you=resolve
    You learn that {soul("he")} is afraid of geese, and that {soul("he")} can whistle through two fingers. {soul_is("hot"): You quarrel twice, loudly, and afterwards it is better each time.|You do not talk much about the past, but you do not make a detour around it either.} On the thirtieth day {soul("he")} packs the bundle, very slowly. "I could come again," {soul("he")} says. # mood: 0=smile, you=moved
    ~ wait(30)
    ~ soul_do("kid_love")
    ~ soul_do("kid_love")
    ~ soul_do("kid_loyal")
    ~ trait("loyal", 5)
    ~ log("Sent everybody away for a month, because {soul("name")} was there.")
+ ["Everything that I did, I did for you! One day you will understand that!"]
    "No," says {soul("name")}. It is not defiance. {soul("He")} has been thinking about it for years. "I never asked for that. I asked whether you were coming." # mood: 0=cold, you=angry
    You talk about spirit stones, about enemies, about the safety that only strength can give. Every word of it is true. {soul_is("proud"): {soul("He")} listens to you to the end, politely, as one listens to a stranger, and then {soul("he")} stands up.|{soul("He")} looks at your mouth while you speak, as if {soul("he")} were waiting for one particular word, and it does not come.} "I have to go before it gets dark," {soul("he")} says. You stand at the gate and look after {soul("him")}, and only when {soul("he")} has gone do you know which word it was. # mood: 0=sad, you=hollow
    ~ soul_do("kid_cold")
    ~ soul_do("kid_free")
    ~ trait("proud", 4)
    ~ dao(-0.02)
    ~ log("{soul("name")} came to you alone, and asked where you had been. You talked about spirit stones.")
- -> END

// ================================================================ Grown up: a face in the crowd, an empty room
=== child_proud ===
# id: child_proud
# title: A Face in the Crowd
# trigger: soul
# cg: ev_outer_exam
# kind: people
The bells are ringing, and people are running together from all sides. "Somebody has broken through!" "Who?" "{soul("name")}!" You stop as if you had been struck. Then you run, too, and you push your way through until you are standing in the middle of the crowd, between a fat merchant and a woman with a basket of ducks. # mood: 0=calm, you=shock
At the top of the great stairs a gate opens, and your {soul("child")} comes out into the light. {soul("He")} is {soul("age")} years old, and since this morning {soul("he")} stands at {soul("realm")}. The air trembles around {soul("him")}. {soul_is("stronger"): That is a whole realm above you. You feel it in your knees, and for one breath there is a small sting beneath the pride.|{soul_is("weaker"): You have left this realm behind you, and you know what the last night before it is like. Nobody can hold your hand in that night, and nobody held {soul("his")}.|It is the realm in which you stand yourself. You have never thought about the day on which this would happen, and now it is here.}} # mood: 0=power, you=awe
{
- soul_is("proud"):
    {soul("He")} stands there quite straight, with {soul("his")} chin raised, as if all this were self-evident. Only you see that {soul("he")} is holding on to the gatepost with two fingers. # mood: 0=proud, you=moved
- soul_is("humble"):
    {soul("He")} looks behind {soul("him")} to see for whom the bells are ringing. Then {soul("he")} understands it, and {soul("he")} turns red. # mood: 0=shy, you=smile
- soul_is("hot"):
    "I did it!" {soul("he")} roars down the stairs, and {soul("his")} voice breaks like thunder over the roofs, and a thousand people roar back. # mood: 0=joy, you=joy
- else:
    {soul("He")} breathes in deeply, like somebody who has been under water for a long time. {soul("His")} eyes go over the crowd, slowly, from one side to the other, as if {soul("he")} were looking for somebody. # mood: 0=calm, you=moved
}
"At that age!" "Whose {soul("child")} is that?" "Nobody knows. They say that the family is quite ordinary." Your eyes are burning. You do not see the robe, nor the light. You see somebody with a wooden sword that was much too long. {soul_is("close"): You were there on almost all of those days, and today you know what they were for.|You think of all the days on which you were not there, and you no longer know whether you have any right to be proud.} # mood: 0=smile, you=weep
+ [Shout, as loudly as you can, together with all the others]
    You shout until your voice cracks. You shout the name that you once chose from a sheet of paper, and the woman with the ducks looks at you in alarm and moves a little to one side. There are a thousand voices on this square. # mood: 0=surprise, you=joy
    And at the top of the stairs {soul("name")} turns {soul("his")} head. Among a thousand voices {soul("he")} has heard one. {soul("His")} eyes find you, and suddenly there is no cultivator at {soul("realm")} standing up there any more, only your {soul("child")}, who beams at you and lifts an arm. {soul_is("close"): "Did you see it?" {soul("his")} lips say. You nod and nod.|Then {soul("his")} face twists, and {soul("he")} wipes it quickly with {soul("his")} sleeve.} # mood: 0=joy, you=weep
    ~ soul_do("favour")
    ~ soul_do("kid_love")
    ~ trait("hot", 3)
    ~ dao(0.01)
    ~ log("{soul("name")} has broken through. You stood in the crowd and shouted until you had no voice left.")
+ ["That is my {soul("child")}!" Tell the merchant, and then everybody else]
    "Of course," says the merchant, "and I am the Emperor." "I carried {soul("him")} home on my back!" you say. "{soul("He")} broke a jar with a wooden sword! I still have the shards!" Your voice becomes louder and louder. After a while a whole circle is listening to you, and somebody gives you a cup of wine. # mood: 0=calm, you=proud
    "Is that true?" asks somebody behind you, and everybody turns around. {soul("name")} is standing there with crossed arms. {soul_is("proud"): "I had hoped that you would leave out the jar," {soul("he")} says, and the tips of {soul("his")} ears are red.|"And the beetle?" {soul("he")} asks. "Have you told them about the beetle, too?"} The merchant looks from one of you to the other, turns pale, and pays for the whole jug. # mood: 0=smile, you=laugh
    ~ soul_do("respect")
    ~ soul_do("kid_love")
    ~ trait("proud", 5)
    ~ rumour("{name} stood in the crowd and told everybody that {soul("name")} is {male:his|her} {soul("child")}. And it was true!")
    ~ log("{soul("name")} has broken through, and you told everybody on the square whose {soul("child")} that is.")
+ [Climb the stairs, and bow to {soul("him")} as one bows to an equal]
    It becomes quiet while you climb, for one can see in your walk that you belong to somebody up there. In front of {soul("name")} you stop, cup your fists and bow, neither less deeply nor more deeply than one cultivator bows to another. "Congratulations, fellow Daoist," you say. Your voice almost obeys you. # mood: 0=shock, you=resolve
    {soul("name")} has gone pale. {soul_is("humble"): "Do not do that," {soul("he")} whispers. "Please, {male:Father|Mother}. Not you."|{soul("He")} returns the bow, and nobody but you sees that {soul("his")} hands are shaking.} All the masters and elders have congratulated {soul("him")} today. "I waited for this one," {soul("he")} says so quietly that only you can hear it. "All the way up." Then {soul("he")} forgets the crowd, and {soul("he")} puts {soul("his")} arms around you. # mood: 0=weep, you=moved
    ~ soul_do("favour")
    ~ soul_do("respect")
    ~ trait("humble", 5)
    ~ dao(0.02)
    ~ log("{soul("name")} has broken through. You climbed the stairs and bowed as one bows to an equal.")
+ [Leave before {soul("he")} sees you. This day belongs to {soul("him")} alone]
    You pull your hood down over your forehead and let yourself be carried out of the crowd. If you stand beside {soul("him")} now, you think, then they will say: "Ah, the {soul("child")} of {name}." {soul("He")} has not deserved that. This name up there {soul("he")} has made for {soul("himself")}. # mood: 0=calm, you=calm
    { soul_is("close"):
        In the evening somebody knocks at your door. "I looked for you the whole day," says {soul("name")}. {soul("He")} is still wearing the robe from the stairs. "I would rather have had you there than all the others." You explain it to {soul("him")}. {soul("He")} understands it, and it has hurt {soul("him")} all the same. # mood: 0=sad, you=shame
        ~ soul_do("kid_cold")
    - else:
        Some days later a courier brings a small packet, without a letter. In it lies one of the red ribbons from the great gate. So {soul("he")} did see you. You look at the ribbon for a long time, and then you hang it where you can see it in the morning. # mood: 0=warm, you=moved
        ~ soul_do("respect")
    }
    ~ trait("free", 4)
    ~ log("{soul("name")} has broken through. You were there, and you left without a word.")
- -> END

=== child_lost ===
# id: child_lost
# title: The Room Nobody Enters
# trigger: soul
# cg: room_day
# kind: people
The door at the end of the corridor has been closed since the news came. You walk past it every day, and every day you walk a little faster. This morning you have stopped. {soul("name")}, your {soul("child")}, is dead. You say the sentence to yourself, quite slowly, and it is still a sentence in a foreign language. # mood: you=hollow
{
- soul("how") == "old age":
    There was no enemy. {soul("He")} grew old, and you did not. Whoever climbs high must reckon with it, the elders say, and you had reckoned with everything but this: that one can hold a hand when it is tiny, and hold it again when it is old, and that it is the same hand. # mood: you=weep
- soul("how") == "your hand":
    Nobody needs to tell you how it happened. You were there. People have told you that you had no choice, and you have stopped answering them. There is no realm so high that one can no longer hear one's own thoughts there. # mood: you=shame
- else:
    They have told you how it happened: {soul("how")}. You asked the messenger three times, as if he could have made a mistake. He had walked for two days, and he was weeping himself. "They said that it was quick," he told you. You do not know whether that is true, or whether he was only kind. # mood: you=weep
}
You push the door open. The bed is made. On the shelf stand a wooden sword, a row of stones from some river, and a cup without a handle. {soul_is("proud"): On the wall hangs the first certificate, in a frame that is much too large for it.|{soul_is("humble"): Everything is very tidy, as if somebody had not wanted to leave any trouble behind.|{soul_is("hot"): There is a dent in the wall at the height of a fist. You never asked about it.|It still smells a little of the ink that {soul("he")} always used.}}} On the table lies a sheet of paper with a list of things to be done. Three of the seven have been crossed out. # mood: you=sad
{soul_is("both"): {soul("other")} has followed you and has stopped in the corridor. You hear the breathing behind you. Neither of you dares to take the first step.|{soul("other")} did not have to live through this day. For the first time you are glad about that, and it frightens you.} The grief is so great that you do not know where one could take hold of it. # mood: you=weep
+ [Take the list from the table, and do what has not been crossed out]
    It is nothing great. "Take the boots to the cobbler. Return the book to old Wen. Look at the waterfall again when it freezes. Write home." You take the boots away. You find old Wen, who has long forgotten the book, and who then reads aloud to you from it for a whole afternoon. In the frost you stand before the waterfall, and it is as silent as you are. # mood: you=sad
    The last line remains. You sit down and write the letter yourself, to yourself, with everything that {soul("he")} might have told you. {soul_is("loyal"): {soul("He")} always wrote on the first day of the month. So you wait until the first.|{soul("He")} never wrote enough. This time it is a long letter.} Then you cross out the last line, and you weep, and it is a different weeping than before. # mood: you=relief
    ~ wait(10)
    ~ trait("loyal", 6)
    ~ dao(0.04)
    ~ log("{soul("name")} is dead. You did everything that was still on the list.")
+ [Give the wooden sword to the neighbours' child, who has been looking over the fence for days]
    It is a small person with a runny nose who does not dare to take hold of it. "But that belongs to somebody," you hear. "Yes," you say. "It belongs to {soul("name")}. You are only looking after it." The child nods very seriously and takes the sword in both hands. # mood: you=moved
    The next morning you wake up because somebody out there is shouting and hitting a tree with a piece of wood. For one breath you do not know what year it is. The pain comes at once, and it takes your breath away. But then you go to the window and look out. "The left foot," you call. "Turn it out before you jump!" # mood: you=weep
    ~ trait("righteous", 5)
    ~ dao(0.04)
    ~ log("{soul("name")} is dead. The wooden sword is now with the neighbours' child.")
+ {soul_is("both")} [Turn around, take {soul("other")} by the hand, and go in together]
    The hand is ice-cold. You take the step together, over the threshold, and nothing happens. It is only a room. {soul("other")} takes a stone from the shelf. "We found this one on the day it rained so hard," you hear, "and somebody absolutely had to go swimming." You did not know that story. # mood: you=moved
    You sit on the floor and tell each other what the other one does not know. There is more of it than you had thought. {soul_is("hot"): Once you even laugh, about a goat and a burned robe, and it frightens you both.|Once you are both silent for a very long time.} When it gets dark, there is one child more in this room than each of you had alone, and it is the same one. # mood: you=weep
    ~ soul_do("other_favour")
    ~ trait("honest", 4)
    ~ dao(0.04)
    ~ log("{soul("name")} is dead. You and {soul("other")} went into the room together, and told each other everything.")
+ {not soul_is("both")} [Sit down on the floor, and stay until the light has wandered once through the whole room]
    The sun begins at the shelf. It goes over the stones, one after the other, and each of them has a different colour in the light. You had not known that. Towards noon it reaches the table, and in the evening it is lying on the pillow. You have not moved. # mood: you=sad
    So this is what {soul("he")} saw every day, you think. This is where the light was when {soul("he")} woke up, and this is where it was when {soul("he")} was supposed to be asleep and was not. It is a very small knowledge. You take it with you when you get up. You leave the door open behind you. # mood: you=calm
    ~ wait(1)
    ~ trait("calm", 5)
    ~ dao(0.04)
    ~ log("{soul("name")} is dead. You sat in the empty room until evening, and left the door open.")
+ [Close the door again, and train until you can no longer think]
    You do not want to understand it. You want something that offers resistance. You strike the cliff behind the house until the stone splits, and then you strike the next one. The Qi comes when you call it, and it comes wildly, and at night the neighbours see lightning without clouds. # mood: you=rage
    You have become stronger. Everybody can see it, and nobody congratulates you. One evening you stand before the door at the end of the corridor again with your bandaged hand on the latch. Not today, you think. You have been thinking that for a long time now. # mood: you=hollow
    ~ wait(20)
    ~ insight(0.1)
    ~ trait("hot", 5)
    ~ dao(-0.03)
    ~ log("{soul("name")} is dead. You trained until you could no longer think. The door is still closed.")
- -> END
