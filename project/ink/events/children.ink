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
    You hold out your hand. {soul("name")} looks at it, and then {soul("he")} gives you the wooden sword, with the hilt first, as you do it yourself. {soul_is("proud"): {soul("He")} does not weep before {soul("he")} has left the room.|{soul("His")} lips are trembling.} "Whoever carries one must always know what stands behind the target," you say. # mood: you=resolve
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
    {soul("name")} turns pale. Then {soul("he")} goes down the stairs and stops in front of the man. {soul_is("cunning"): You see how a good excuse comes into {soul("his")} mind, and how {soul("he")} lets it go.|You see how {soul("his")} hands are shaking.} "I took it," {soul("he")} says. "It was not a mistake. I am sorry." And {soul("he")} bows deeply. # mood: you=resolve
    You bow, too, just as deeply. The pedlar does not know where to look. "I will not say a word about it," he stammers. When the door has closed, {soul("name")} leans against you, only for a moment. "That was worse than a tribulation," {soul("he")} says. "Yes," you say. "And you were standing." # mood: you=proud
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
At the top of the great stairs a gate opens, and your {soul("child")} comes out into the light. {soul("He")} is {soul("age")} years old, and since this morning {soul("he")} stands at {soul("realm")}. The air trembles around {soul("him")}. {soul_is("stronger"): That is a whole realm above you. You feel it in your knees, and for one breath there is a small sting beneath the pride.|{soul_is("weaker"): You have left this realm behind you, and you know what the last night before it is like. Nobody can help you in that night, and nobody could help {soul("him")}.|It is the realm in which you stand yourself. You have never thought about the day on which this would happen, and now it is here.}} # mood: 0=power, you=awe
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
    "Of course," says the merchant, "and I am the Emperor." {soul_is("close"): "I carried {soul("him")} home on my back!" you say. "{soul("He")} broke a jar with a wooden sword!"|"I chose the name myself!" you say. "On the very first morning!"} Your voice becomes louder and louder. After a while a whole circle is listening to you, and somebody gives you a cup of wine. # mood: 0=calm, you=proud
    "Is that true?" asks somebody behind you, and everybody turns around. {soul("name")} is standing there with crossed arms. {not soul_is("close"): "Go on," {soul("he")} says. "I would like to hear what comes next."|{soul_is("proud"): "I had hoped that you would leave out the jar," {soul("he")} says, and {soul("his")} ears are red.|"Now tell them about the plum wine, too," {soul("he")} says.}} The merchant looks from one of you to the other, turns pale, and pays for the whole jug. # mood: 0=smile, you=laugh
    ~ soul_do("respect")
    ~ soul_do("kid_love")
    ~ trait("proud", 5)
    ~ rumour("{name} stood in the crowd and told everybody that {soul("name")} is {male:his|her} {soul("child")}. And it was true!")
    ~ log("{soul("name")} has broken through, and you told everybody on the square whose {soul("child")} that is.")
+ [Climb the stairs, and bow to {soul("him")} as one bows to an equal]
    It becomes quiet while you climb. In front of {soul("name")} you stop, cup your fists and bow, exactly as deeply as one cultivator bows to another. "Congratulations, fellow Daoist," you say. Your voice almost obeys you. # mood: 0=shock, you=resolve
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
You push the door open. The bed is made. On the shelf stand a wooden sword, a row of stones from some river, and a cup without a handle. {soul_is("proud"): On the wall hangs the first page that a teacher ever praised, on a scroll that is much too large for it.|{soul_is("humble"): Everything is very tidy, as if somebody had not wanted to leave any trouble behind.|{soul_is("hot"): There is a dent in the wall at the height of a fist. You never asked about it.|It still smells a little of the ink that {soul("he")} always used.}}} On the table lies a sheet of paper with a list of things to be done. Three of the seven have been crossed out. # mood: you=sad
{soul_is("both"): {soul("other")} has followed you and has stopped in the corridor. You hear the breathing behind you. Neither of you dares to take the first step.|{soul("other")} did not have to live through this day. For the first time you are glad about that, and it frightens you.} The grief is so great that you do not know where one could take hold of it. # mood: you=weep
+ [Take the list from the table, and do what has not been crossed out]
    It is nothing great. "Take the boots to the cobbler. Return the book to the teacher. Look at the waterfall once more. Write home." You take the boots away. You find the teacher, who has long forgotten the book, and who reads aloud to you from it for a whole afternoon. You stand before the waterfall. # mood: you=sad
    The last line remains. You write the letter yourself, to yourself, with everything that {soul("he")} might have told you. {soul_is("loyal"): {soul("He")} always wrote on the first day of the month, and so you wait until the first.|It is a long letter.} Then you cross out the last line and weep, and it is a different weeping than before. # mood: you=relief
    ~ wait(10)
    ~ trait("loyal", 6)
    ~ dao(0.04)
    ~ log("{soul("name")} is dead. You did everything that was still on the list.")
+ [Give the wooden sword to the neighbours' child, who has been looking over the fence for days]
    The child does not dare to touch it. "But that belongs to somebody," you hear. "Yes," you say. "It belongs to {soul("name")}. You are only looking after it." The child nods very seriously and takes the sword in both hands. # mood: you=moved
    The next morning you wake up because somebody out there is shouting and hitting a tree with a piece of wood. For one breath you do not know what year it is. The pain comes at once, and it takes your breath away. But then you go to the window and look out. "The left foot," you call. "Turn it out before you jump!" # mood: you=weep
    ~ trait("righteous", 5)
    ~ dao(0.04)
    ~ log("{soul("name")} is dead. The wooden sword is now with the neighbours' child.")
+ {soul_is("both")} [Turn around, take {soul("other")} by the hand, and go in together]
    The hand is ice-cold. You take the step together, over the threshold, and nothing happens. It is only a room. {soul("other")} takes a stone from the shelf. "We found this one on the day of the great rain," you hear, "when somebody absolutely had to go swimming." You did not know that story. # mood: you=moved
    You sit on the floor and tell each other what the other one does not know. {soul_is("hot"): Once you even laugh, about a goat and a burned robe, and it frightens you both.|Once you are both silent for a very long time.} When it gets dark, both of you know more about your {soul("child")} than you did in the morning. # mood: you=weep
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

// ================================================================ After a succession: a grave, a friend, an enemy, a secret
=== heir_funeral ===
# id: heir_funeral
# title: The Name on the Stone
# trigger: soul
# cg: ev_old_grave
# kind: people
{
- soul_is("stranger"):
    You found this grave by chance, when you were looking for shelter under the willow. Moss had grown over the stone, and beneath the moss there was a name: {soul("other")}. What was hidden under it you have carried with you since that day, and you know by now what it is worth. People have killed each other for less. Today you have come back, because one does not take something from the dead without bowing. # mood: you=resolve
- soul_is("son"):
    The earth in front of the stone is still dark. There is only the name on it: {soul("other")}. The mason wanted to know what else he should carve, and you could not tell him. How is one to put a whole life on one stone? You are the {soul("role")} of the person who lies here, and you are wearing white, and you have not yet wept, because everybody is looking at you. # mood: you=sad
- else:
    The earth in front of the stone is still dark. There is only the name on it: {soul("other")}. A master for a day is a parent for life, people say, and so you washed the body, carried the tablet and bowed to every guest, as a disciple should. Now the guests have gone. You still have questions, a hundred at least, and there is nobody left whom you could ask. # mood: you=sad
}
Behind you somebody clears {soul("his")} throat. "Forgive me," says {soul("name")}, {soul("sect") == "": a rogue cultivator|of the {soul("sect")}}, and lifts three sticks of incense, as if to show that there is no weapon in that hand. "I live not far from here. {soul_is("stranger"): Nobody has stood at this stone for twenty years. I wanted to see who it is.|I heard the bells, and I did not want to stay at home.}" # mood: you=surprise
{
- soul_is("humble"):
    "I did not know {soul("other")} well," {soul("he")} says. "Hardly anybody did. But once we met on a narrow bridge, and {soul("other")} stepped aside for me. For somebody like me! I have never forgotten that." # mood: you=think
- soul_is("proud"):
    "I did not like everything that I heard about {soul("other")}," {soul("he")} says, and {soul("he")} does not lower {soul("his")} voice. "But I bow to anybody who never asked whether a road was permitted." # mood: you=think
- soul_is("hot"):
    "What fights those were!" {soul("he")} says, and then {soul("he")} remembers where {soul("he")} is and turns red. "Forgive me. But it is true. One spoke of nothing else here for weeks!" # mood: you=smile
- else:
    "Whenever I heard the name {soul("other")}, there was a story behind it," {soul("he")} says. "It is strange to see it on a stone. One thinks that the stories will simply go on." # mood: you=think
}
{soul_is("stranger"): You look at the old stone. You have never heard the voice of the one who lies here, and yet you owe everything to this grave.|You look at the stone. Grief rises in you, and with it comes fear. All the enemies of {soul("other")} are still out there, and all the unfinished things, and from today on they are yours.} The wind has fallen. {soul("name")} holds out the incense to you. # mood: you=resolve
+ [Light the incense, and bow three times]
    The first bow is for the years that {soul("other")} lived. The second is for everything that was left undone. {soul_is("stranger"): The third is for the hand that hid something here so that one day somebody would find it.|{soul_is("son"): The third is only for you, and for a voice that you will never hear again. Now you do weep, and it no longer matters to you who sees it.|The third is for every lesson that you did not understand at the time and called unjust.}} # mood: you=weep
    {soul("name")} bows beside you and does not speak. The smoke rises straight up, without bending, as high as one can see. {soul_is("calm"): "The dead are content," {soul("he")} says after a long time.|"I have never seen that before," {soul("he")} whispers.} When you go down the hill, your heart is heavy, and it is quiet. # mood: you=calm
    ~ soul_do("respect")
    ~ trait("loyal", 5)
    ~ dao(0.03)
    ~ log("Bowed three times at the grave of {soul("other")}.")
+ ["What do people here say about {soul("other")}?"]
    {soul("name")} scratches {soul("his")} head. "That depends on whom you ask," {soul("he")} says. "In one tavern you will hear that {soul("other")} was a saint, and in the next one people spit on the floor at the name. {soul_is("honest"): I believe that both are true. It is like that with most people.|I always listened to both of them, and then I drank my wine and thought about it.}" # mood: you=surprise
    You sit down on the grass, and {soul("he")} tells you what {soul("he")} knows. Some of it makes you laugh, and some of it makes you ashamed. {soul_is("stranger"): By evening the name on the stone has turned into a person.|By evening the one whom you knew has become larger, and also stranger.} "It is a great name," says {soul("name")} as you part. "Make one of your own." # mood: you=think
    ~ soul_do("respect")
    ~ insight(0.05)
    ~ trait("calm", 4)
    ~ log("Sat at the grave of {soul("other")} and heard what people here tell.")
+ [Lay your hand on the stone: "I will go further than you did."]
    The stone is cold, and then, under your palm, it is no longer cold. Perhaps you only imagine it. "I will take the road up again where you had to stop," you say. "And I will not stop there." It is not disrespectful. There is hardly anything greater that one can promise to the dead. # mood: you=power
    {soul("name")} has taken a step back. {soul_is("proud"): "Good," {soul("he")} says. "Those are the only words that this one would have liked to hear."|"One could almost be afraid of you," {soul("he")} says, half in jest.} On the way down your Qi is running faster than it has done for weeks. Somewhere above the clouds is the place that {soul("other")} never reached. You look up. # mood: you=resolve
    ~ soul_do("respect")
    ~ insight(0.07)
    ~ trait("proud", 5)
    ~ log("Laid your hand on the gravestone of {soul("other")}, and swore to go further.")
+ {not soul_is("stranger")} ["You have left me alone with all of this!" Say it to the stone]
    You did not want to say it. It comes out hoarse and much too loud, and then you cannot stop it any more: the enemies, the debts, the promises that nobody told you about, and that there were still so many evenings on which one could have talked. The stone says nothing. # mood: you=angry
    When your voice fails, {soul("name")} is standing beside you. {soul_is("cunning"): "I have stood like that, too," {soul("he")} says, and for once {soul("he")} does not smile. "At another stone."|"I shouted, too," {soul("he")} says. "At another stone. It helps more than praying."} {soul("He")} lights the incense, because your hands are shaking. You are still angry. But it is an anger under which one can feel love again. # mood: you=weep
    ~ soul_do("favour")
    ~ trait("honest", 5)
    ~ dao(0.03)
    ~ log("Shouted at the gravestone of {soul("other")}, and wept afterwards.")
+ {soul_is("stranger")} [Pull out the weeds, and scrape the moss from the stone]
    You kneel down and begin, and after a while {soul("name")} kneels down on the other side. It takes until noon. Under the moss a second line appears, in small characters, which nobody has read for twenty years: "Whoever finds this, go on." # mood: you=awe
    You both look at it. {soul_is("hot"): "That was meant for you!" {soul("he")} says, and {soul("he")} has goose bumps on {soul("his")} arms.|"I have passed by here so often," {soul("he")} says softly. "I never looked."} You fetch water and wash the stone until it is as bright as on the first day. You did not know {soul("other")}. But from now on somebody will come here in spring. # mood: you=resolve
    ~ soul_do("respect")
    ~ trait("righteous", 5)
    ~ dao(0.03)
    ~ log("Cleaned the forgotten grave of {soul("other")}, and found a line that was meant for you.")
- -> END

=== heir_friend ===
# id: heir_friend
# title: A Hand Held Out
# trigger: soul
# cg: ev_tavern_gossip
# kind: people
You have hardly sat down when somebody at the other end of the room stands up so suddenly that a cup falls over. {soul("He")} stares at you as if you had risen from a grave. Then {soul("he")} comes to your table, slowly, and leaves {soul("his")} wine behind. # mood: 0=shock, you=doubt
"Forgive me," {soul("he")} says. "{soul_is("son"): You came through the door, and for one breath I saw {soul("other")}.|You were holding the cup with three fingers, and for one breath I saw {soul("other")}. You must have been taught by that hand.}" {soul("He")} cups {soul("his")} fists. "I am {soul("name")}, {soul("sect") == "": a rogue cultivator|of the {soul("sect")}}. You are the {soul("role")}, are you not? The whole road is talking about you." # mood: 0=moved, you=surprise
{
- soul_is("proud"):
    "There are few people of whom I say that they were better than I am," {soul("he")} says. "I said it of {soul("other")}. Only once, unfortunately, and {soul("other")} laughed at me for it." # mood: 0=proud, you=smile
- soul_is("humble"):
    "I never paid back what I owed," {soul("he")} says quietly. "I always wanted to do it the next time. One should not say that, you know. The next time." # mood: 0=sad, you=moved
- soul_is("hot"):
    "I heard it on the road, and I smashed a whole table!" {soul("he")} says, and {soul("his")} eyes are wet. "The innkeeper did not even want money for it. He had known {soul("other")}, too." # mood: 0=weep, you=moved
- soul_is("cunning"):
    "I have deceived many people in my life," {soul("he")} says. "{soul("other")} was the only one who noticed it every time and came again all the same. You cannot know what that means to somebody like me." # mood: 0=moved, you=surprise
- else:
    "When things went badly for me, {soul("other")} did not ask how it had come to that," {soul("he")} says. "Only what I needed. I have met that only once." # mood: 0=moved, you=moved
}
You do not know what to say. For weeks people have only come to you who wanted something: money, answers, revenge. {soul("name")} stands at {soul("realm")}, and {soul("he")} wants nothing. "I can no longer do anything for {soul("other")}," {soul("he")} says. "But you are here. I have some spirit stones, I have a good arm, and I have an old story. Take what you need. Take all of it, if you like." # mood: 0=warm, you=think
+ [Accept the bag with {soul("n")} spirit stones]
    "Good," says {soul("name")}, and one can see how relieved {soul("he")} is, for {soul("he")} had been afraid that you would be too proud. "It is not a present. It is what I owed, with a little interest." The bag is heavier than it looks. # mood: 0=relief, you=smile
    {soul_is("humble"): "Will you come here again?" {soul("he")} asks. "I am here every tenth day. I would like to see how things go with you."|"And eat something," {soul("he")} adds sternly. "You look the way {soul("other")} always looked before something stupid happened."} You cup your fists and bow more deeply than one bows for money. In this world it is not a small thing if somebody pays a debt that nobody could have claimed any more. # mood: 0=warm, you=moved
    ~ soul_do("get")
    ~ trait("humble", 3)
    ~ log("{soul("name")} paid you {soul("n")} spirit stones, an old debt to {soul("other")}.")
+ ["Stand beside me, as you once stood beside {soul("other")}."]
    {soul("name")} looks at you for a long time. {soul("He")} is not weighing whether {soul("he")} wants to, but whether you know what you are asking. "{soul("other")} never said it like that," {soul("he")} says at last. "{soul("other")} simply started running, and I ran after." # mood: 0=think, you=resolve
    Then {soul("he")} holds out {soul("his")} arm to you, and you grip each other by the wrist. {soul_is("loyal"): "Until the end of the road," {soul("he")} says. "That is what I promised then, and it still holds."|"I cannot promise you that I am still as fast as I was then," {soul("he")} says. "But if you call, I will come."} You notice that you are sitting more upright than before. There is one person more in this world whom you can trust. # mood: 0=resolve, you=power
    ~ soul_do("favour")
    ~ trait("loyal", 5)
    ~ dao(0.01)
    ~ log("{soul("name")}, who once stood beside {soul("other")}, will now stand beside you.")
+ ["Tell me the story."]
    "It was winter," says {soul("name")}, "and we had one blanket and two enemies." The story takes three jugs. It is about a wrong map, a frozen river and a decision that had to be made in one breath. # mood: 0=smile, you=think
    "Do you know what {soul("other")} said to me then?" {soul("he")} asks. "'Do not look at the enemy. Look at the place where you want to stand afterwards.' I have never forgotten it. Now it belongs to you." {soul_is("calm"): {soul("He")} gets up, bows, and leaves the rest of the wine to you.|{soul("He")} wipes {soul("his")} eyes with {soul("his")} sleeve and orders something to eat, much too much for two.} You say the sentence to yourself the whole way home. # mood: 0=moved, you=awe
    ~ soul_do("respect")
    ~ insight(0.07)
    ~ trait("calm", 3)
    ~ log("{soul("name")} told you a story about {soul("other")}, and one sentence that now belongs to you.")
+ ["I thank you. But I want to earn my own friends, and not inherit them."]
    For a moment {soul("he")} looks hurt. Then {soul("he")} begins to laugh, and it is an astonished, almost happy laugh. {soul_is("proud"): "Good! I would have said exactly the same," {soul("he")} says.|"Exactly these words," {soul("he")} says. "Exactly this chin. Heavens!"} "Then we will begin again from the beginning," {soul("he")} says. # mood: 0=laugh, you=proud
    {soul("He")} goes back to {soul("his")} table, picks up the cup that has fallen over, and comes to you a second time, as if {soul("he")} had never seen you before. "I am {soul("name")}," {soul("he")} says. "Is this seat free?" "That depends," you say. "Can you play dice?" In the end {soul("he")} has lost four times, and neither of you has said the name {soul("other")} again. # mood: 0=smile, you=smile
    ~ soul_do("respect")
    ~ soul_do("favour")
    ~ trait("free", 5)
    ~ log("Refused what {soul("name")} owed to {soul("other")}, and made a friend of your own.")
- -> END

=== heir_enemy ===
# id: heir_enemy
# title: The Debts of the Dead
# trigger: soul
# cg: ev_city_gate
# kind: people
"Stop." Somebody has stepped out into the middle of the gateway, and the guards suddenly have something to do elsewhere. "Are you the {soul("role")} of {soul("other")}?" It is not a question, really. People stand still. A carter takes his horse by the bridle and leads it backwards. # mood: 0=cold, you=surprise
"Yes," you say, for you will not deny it. "I am {soul("name")}, {soul("sect") == "": a rogue cultivator|of the {soul("sect")}}," says the stranger. "Remember the name." {soul("He")} is {soul("age")} years old and stands at {soul("realm")}. {soul_is("stronger"): That is a whole realm above you, and the air in the gateway becomes so heavy that you can hardly breathe.|{soul_is("weaker"): That is a whole realm below you. {soul("He")} knows it, and {soul("he")} has come all the same.|That is your own realm, and nobody can say how a duel between you would end.}} # mood: 0=threat, you=resolve
You know why {soul("he")} is standing here. {soul("why")} {soul_is("feud"): This is a blood feud, and it did not end when they closed the grave.|You were not there. You have inherited it, as others inherit a house.} # mood: 0=angry, you=think
{
- soul_is("proud"):
    "I trained for years for this day," {soul("he")} says through {soul("his")} teeth, "and then somebody simply dies! Who gave {soul("other")} the right to die before I was ready?" # mood: 0=bitter, you=surprise
- soul_is("humble"):
    "I know that you did not do it," {soul("he")} says, and {soul("his")} voice is trembling. "I tell myself so every night. But where am I to go with it? Nobody else is left." # mood: 0=weep, you=sad
- soul_is("hot"):
    "I spat on that grave!" {soul("he")} shouts. "And do you know what? It did not help! It did not help at all!" # mood: 0=rage, you=angry
- soul_is("cunning"):
    "You have {soul_is("son"):the house|the manuals}, the stones and the famous name," {soul("he")} says with a smile that does not reach {soul("his")} eyes. "I thought that it would only be fair if somebody also brought you the bill." # mood: 0=sneer, you=doubt
- else:
    "The dead do not pay," {soul("he")} says. "I have thought about it for a long time. Then it must be the living." # mood: 0=cold, you=doubt
}
+ ["Then take it from me, if you can." Draw your weapon]
    ~ trait("hot", 3)
    ~ heir_blood = soul_is("feud")
    The crowd scatters, and within three breaths the gateway is empty. "At last," says {soul("name")}, {soul_is("humble"): and tears are still running down {soul("his")} face.|and it sounds almost like thanks.} You have inherited the weapon as well as the enemy. Now it will be seen whether you have earned it. # fight: soul_duel # mood: 0=resolve, you=resolve
    -> heir_enemy_after
+ {soul_can("pay") and (not soul_is("feud") or soul_is("righteous"))} [Pay the debt: {soul("n")} spirit stones, before all these people]
    You hold out the bag with both hands. "I cannot undo what happened," you say, so loudly that they can all hear it. "But I will not carry the name and leave the debt lying." A murmur goes through the crowd. # mood: 0=surprise, you=calm
    {soul_is("cunning"): {soul("name")} weighs the bag in {soul("his")} hand, and then {soul("he")} puts it away, and the smile has disappeared. "I had not thought that you would really do it," {soul("he")} says.|{soul("name")} looks at the bag as if {soul("he")} did not know what it was for. "It was never about spirit stones," {soul("he")} says. Then {soul("he")} takes it after all, with both hands, and {soul("his")} shoulders sink.} "With this it is settled," {soul("he")} says. "I will say so to anybody who asks." {soul("He")} clears the way. You go through the gate, and your knees are weak. # mood: 0=relief, you=relief
    ~ soul_do("pay")
    ~ soul_do("peace")
    ~ trait("righteous", 5)
    ~ log("Paid an old debt of {soul("other")} to {soul("name")}: {soul("n")} spirit stones.")
+ {soul_is("feud") and not soul_is("righteous")} [§lock:a blood feud cannot be bought§Pay the debt before all these people]
+ {not soul_can("pay") and (not soul_is("feud") or soul_is("righteous"))} [§lock:{soul("n")} spirit stones§Pay the debt before all these people]
+ [Kneel down, and bow in the place of {soul("other")}]
    You kneel down on the stones of the gateway, and your forehead touches the dust. "{soul("other")} wronged you," you say, "and never said so. I am saying it now." It is so quiet that one can hear the banner on the tower. # mood: 0=shock, you=shame
    { soul_is("ruthless") or soul_is("feud") and not soul_is("righteous"):
        {soul("His")} whole Qi comes down on your back like a mountain. "Louder," says {soul("name")}. You say it louder, although you can hardly breathe, and there is blood in your mouth. After ten breaths the pressure is gone. "I had thought that it would do me more good," you hear, and steps that go away. It is not forgiven. But today {soul("he")} will not come back. # mood: 0=bitter, you=pain
        ~ injure(20)
        ~ soul_do("respect")
    - else:
        Then two hands take hold of your arms and pull you up. {soul("name")} is pale, and {soul("he")} cannot look at you. "Not you," {soul("he")} says hoarsely. "You should not have to do that. I waited for these words for so long, and now they come from the wrong mouth, and they help all the same." {soul("He")} brushes the dust from your robe, and then {soul("he")} goes. # mood: 0=weep, you=relief
        ~ soul_do("peace")
    }
    ~ trait("humble", 5)
    ~ dao(0.01)
    ~ log("Knelt before {soul("name")} in the place of {soul("other")}.")
+ {attr("charm") >= 24} ["I am not {soul("other")}. Look at me, and tell me what I have done to you." (Charm 24)]
    {soul("name")} opens {soul("his")} mouth, and no word comes out. {soul("He")} looks at you, properly, for the first time since {soul("he")} stepped into your way. You stand still and let {soul("him")} look. "Nothing," {soul("he")} says at last, and it costs {soul("him")} a great effort. # mood: 0=doubt, you=calm
    { soul_is("feud") and not soul_is("righteous"):
        "Nothing yet," {soul("he")} adds. "I will watch you, {soul("role")} of {soul("other")}. If I ever see that one's face in yours, I will be there." Then {soul("he")} steps aside. It is no peace. But from today on {soul("he")} will hate you for what you do, and not for what was done before you. # mood: 0=threat, you=resolve
        ~ soul_do("respect")
    - else:
        "I have hated somebody for so long that I did not notice that nobody was there any more," {soul("he")} says slowly. {soul_is("calm"): {soul("He")} bows, turns around, and leaves by the same gate through which {soul("he")} came.|{soul("He")} sits down on the kerb like somebody who has walked for a very long time. After a while you sit down beside {soul("him")}.} # mood: 0=sad, you=moved
        ~ soul_do("peace")
    }
    ~ trait("honest", 4)
    ~ log("{soul("name")} wanted to settle an old score with {soul("other")}, and you asked what you had to do with it.")
+ {attr("charm") < 24} [§lock:Charm 24§"I am not {soul("other")}. Look at me, and tell me what I have done to you."]
- -> END

=== heir_enemy_after ===
{
- won and heir_blood:
    {soul("name")} is lying on the stones of the gateway, and {soul("his")} weapon has slid under a cart. {soul("He")} tries to get up, and {soul("his")} arms do not carry {soul("him")}. There is no fear in {soul("his")} eyes, only exhaustion. The feud was older than you. Now it is lying at your feet, and it is you who must decide how it ends. # mood: 0=hurt, you=think
    ~ log("Defeated {soul("name")}, who had a blood feud with {soul("other")}.")
- won:
    {soul("name")} is lying on {soul("his")} back and looking up at the arch of the gate. "Just like {soul("other")}," {soul("he")} says, and suddenly {soul("he")} laughs, and it hurts {soul("him")}. "The same step to the left. I practised against that step for years." You hold out your hand to {soul("him")}. For a long time nothing happens. Then {soul("he")} takes it. # mood: 0=pain, you=surprise
    {soul_is("proud"): "This changes nothing about what was," {soul("he")} says, when {soul("he")} is standing. "But with you I am finished."|"I have had my duel," {soul("he")} says, when {soul("he")} is standing. "Now I can go home."} The guards return to their places as if they had never been away. # mood: 0=relief, you=calm
    ~ soul_do("peace")
    ~ log("Defeated {soul("name")}, who had an old score to settle with {soul("other")}.")
- heir_blood:
    When you come to yourself, it is evening, and somebody has dragged you to the side of the gateway. {soul("His")} blade has torn your robe from the shoulder to the belt, and it has not gone deep. "{soul("He")} was standing over you for a long time," says the carter, who is holding a wet cloth in his hand. "Then {soul("he")} said: 'Not like this. Get stronger first.' And {soul("he")} went." You shiver. # mood: 0=cold, you=hurt
    ~ insight(0.04)
    ~ log("{soul("name")} struck you down at the gate, because of a blood feud with {soul("other")}.")
- else:
    You are lying on the stones, and a shadow falls on you. "{soul("other")} would have got up again," says {soul("name")}. You press your hands against the ground, and it takes you three attempts, but then you are standing, swaying, with blood on your lip. {soul("name")} looks at you for a long time. # mood: 0=cold, you=pain
    "Yes," {soul("he")} says at last. "Exactly like that." {soul_is("hot"): All the anger has gone from {soul("his")} voice, and {soul("he")} sounds almost lost without it.|Then {soul("he")} puts {soul("his")} weapon away and bows, very slightly.} "I have got what I wanted. The score is settled." # mood: 0=relief, you=resolve
    ~ soul_do("peace")
    ~ log("Lost against {soul("name")} at the gate, and got up again. The old score with {soul("other")} is settled.")
}
- -> END

=== heir_secret ===
# id: heir_secret
# title: What No Story Tells
# trigger: soul
# cg: ev_open_thief
# kind: people
It is late, and the fire has burned low. You have shared your bread and your wine with a traveller, as one does on the road. Now the traveller, {soul("name")} by name, has been looking at you for a while across the embers. "I have wondered all evening whether I should tell you," {soul("he")} says. "I knew {soul("other")}." # mood: 0=think, you=surprise
{soul_is("stranger"): You put down the cup. You have never told {soul("him")} where you got what you carry, but {soul("he")} must have recognised something of it.|{soul_is("son"): You put down the cup. You are the {soul("role")} of {soul("other")}, and since the funeral you have heard so many stories that you could tell them in your sleep.|You put down the cup. You were the disciple of {soul("other")}, and since the funeral you have heard so many stories that you could tell them in your sleep.}} "Not one of the stories," says {soul("name")}. "They are told everywhere. This is something else. I have never told it to anybody, because I promised not to. But promises to the dead become heavy with the years." # mood: 0=sad, you=think
{
- soul_is("proud"):
    "And you are not to believe that I am telling it to make somebody smaller," {soul("he")} adds sharply. "On the contrary." # mood: 0=proud, you=surprise
- soul_is("humble"):
    "Perhaps I am making a mistake," {soul("he")} adds. "Then please forget it again. If that is possible." # mood: 0=fear, you=doubt
- soul_is("cunning"):
    "I could have sold it," {soul("he")} adds. "Three times I had an offer. It is the only thing in my life that I did not sell." # mood: 0=shame, you=surprise
- else:
    {soul("He")} puts a piece of wood on the fire and waits until it burns. # mood: 0=calm, you=think
}
"One night somebody knocked at my door," {soul("he")} says. "It was {soul("other")}. The next morning there was to be a fight, and everybody on the road was already singing about how fearless {soul("other")} was. And there {soul("other")} stood with a grey face and asked me for a bowl of tea, and could not hold the bowl. I had to hold it. We sat like that until dawn. 'I am afraid,' said {soul("other")}. 'Do not tell anybody.' And when the sun rose, {soul("other")} got up, washed, and went." # mood: 0=moved, you=shock
+ ["Thank you. Then one can be afraid, and go all the same."]
    "That is what I understood that night," says {soul("name")}. {soul_is("hot"): "I had always believed that there was something wrong with me, because my knees shake before every fight!"|"Since then I have thought differently about courage. And about myself."} You both look into the embers. Somewhere an owl calls, and the wood falls together with a sigh. # mood: 0=warm, you=moved
    You think of all the nights on which you lay awake and were ashamed because your heart was beating so loudly. You had thought that the great ones do not know this. Something in your chest that you had been holding tight for years lets go, and your Qi flows through the place as if it had only been waiting for that. # mood: 0=calm, you=relief
    ~ soul_do("respect")
    ~ insight(0.08)
    ~ trait("humble", 4)
    ~ dao(0.02)
    ~ log("Learned from {soul("name")} that {soul("other")} was afraid before every fight, and went all the same.")
+ ["It will stay between the three of us."]
    {soul("name")} breathes out. "Three," {soul("he")} repeats. "Yes. That is a good number for it." {soul("He")} takes the last of the wine and pours it out on the ground beside the fire, slowly, for the one who is missing. # mood: 0=relief, you=resolve
    {soul_is("loyal"): "I was afraid the whole time that I was breaking my word tonight," {soul("he")} says. "Now I believe that I have kept it."|"It was heavy," {soul("he")} says. "Now we are carrying it together, and it is only half as heavy."} When you wake up in the morning, {soul("he")} has already gone. Beside the ashes stands a clean bowl, turned upside down, as one leaves it for somebody who will come again. # mood: 0=smile, you=moved
    ~ soul_do("favour")
    ~ trait("loyal", 5)
    ~ dao(0.02)
    ~ log("{soul("name")} told you something about {soul("other")} that nobody else is to know.")
+ ["Let me tell it. Everybody who is afraid ought to hear it."]
    {soul("name")} shakes {soul("his")} head at once. Then {soul("he")} stops. The fire crackles. {soul_is("free"): "Oh, why not?" {soul("he")} says at last. "The dead have no use for it, and the living do."|"I promised to be silent," {soul("he")} says at last. "You did not promise anything. And I know somebody who would have needed that story when there was still time."} # mood: 0=doubt, you=resolve
    You tell it for the first time in the next village, to a recruit with a grey face who is sitting alone in a stable. You see how the shoulders straighten. By the end of the year every inn tells it differently. But the hands are always shaking, and in the end {soul("other")} always gets up. # mood: 0=think, you=proud
    ~ soul_do("respect")
    ~ trait("free", 4)
    ~ dao(0.01)
    ~ rumour("Before the great fight {soul("other")} was so afraid that somebody else had to hold the bowl. And then {soul("other")} got up and went!")
    ~ log("Told the road what {soul("other")} had hidden: the fear, and the getting up.")
+ ["Why does nobody say such things while there is still time?"]
    It comes out more sharply than you had meant it. "I believed that I was the only one," you say. "All these years. Everybody told me about the victories. Nobody told me about the bowl." {soul_is("stranger"): You never knew {soul("other")}, and yet you feel deceived, as if by a friend.|You would have given all the victories for one such evening with {soul("other")}.} # mood: 0=surprise, you=angry
    {soul("name")} does not defend {soul("himself")}. {soul_is("cunning"): "Because one believes that one can still get something for it," {soul("he")} says. "And one day it is worth nothing any more."|"Because one is ashamed," {soul("he")} says. "And then somebody is dead."} After a while {soul("he")} adds: "Do it better than we did. Tell somebody." You do not answer. But you already know to whom you will go tomorrow. # mood: 0=sad, you=resolve
    ~ soul_do("respect")
    ~ trait("honest", 5)
    ~ dao(0.03)
    ~ log("Learned from {soul("name")} how afraid {soul("other")} had been, and wished that somebody had said it earlier.")
- -> END

// ================================================================ Two parents, one child (played only if Arcs.EVENTS has a row for it)
=== child_other ===
# id: child_other
# title: Two Voices behind a Wall
# trigger: soul
# cg: room_night
# kind: people
"You are never here!" says {soul("other")}. "And you have never asked me why!" you say. It is late, and you have both become louder than you wanted to. It is about a journey, about money, about a sentence from last winter. Your Qi has made the cups on the shelf ring, and {soul("other")} has slammed one hand down on the table. # mood: you=angry
Then the lamp flickers, because somebody has opened the door. {soul("name")} is standing on the threshold with a blanket around {soul("his")} shoulders. {soul("He")} is {soul("age")} years old. You do not know how long {soul("he")} has been standing there. It becomes quiet so suddenly that all three of you hear it. # mood: you=shock
{
- soul_is("hot"):
    "Stop it!" {soul("he")} shouts, as loudly as {soul("he")} can, and now {soul("he")} is weeping. "Stop it, stop it, stop it!" # mood: you=shame
- soul_is("calm"):
    "You can go on," {soul("he")} says. "I only wanted to fetch some water." But there is no cup in {soul("his")} hand. # mood: you=shame
- soul_is("cunning"):
    "I dreamed something bad," {soul("he")} says, and {soul("he")} watches your faces very closely, first the one and then the other. You both know that it is not true. {soul("He")} has found out that you stop when {soul("he")} says that. # mood: you=shame
- soul_is("proud"):
    "The neighbours can hear you," {soul("he")} says with a stony face. {soul("He")} says it like a grown person, and {soul("his")} lower lip is trembling. # mood: you=shame
- else:
    "Is it because of me?" {soul("he")} asks. # mood: you=shock
}
You look at {soul("other")}, and {soul("other")} looks at you. In this one thing you are of the same opinion, perhaps for the first time tonight: this should not have happened. You have stood before enemies who wanted your life, and you did not feel as helpless as you do now. {soul_is("loyal"): {soul("name")} has taken one step into the room, so that {soul("he")} is standing exactly in the middle between you.|{soul("name")} is looking from one of you to the other, and {soul("he")} is waiting.} # mood: you=sad
+ [Kneel down in front of {soul("him")}: "It is not because of you. Not one word of it."]
    You say it twice, because {soul("he")} does not believe it the first time. "Then why?" asks {soul("name")}. You look for an answer that is true and not too large. "Because we are both tired," you say, "and because each of us wanted to be right." Behind you {soul("other")} says quietly: "That is how it is." # mood: you=resolve
    {soul_is("honest"): "That is stupid," says {soul("name")}. "Yes," you both say.|{soul("name")} thinks about it, and then {soul("he")} nods slowly.} {soul("other")} brings some water, and you sit on the floor, all three of you, until {soul("his")} eyes fall shut. The quarrel is not settled. But the next day you both go on with it quietly, and you listen better. # mood: you=moved
    ~ soul_do("kid_love")
    ~ soul_do("kid_honest")
    ~ soul_do("other_respect")
    ~ trait("honest", 4)
    ~ log("{soul("name")} heard you and {soul("other")} quarrel. You explained that it was not because of {soul("him")}.")
+ ["You are right, {soul("other")}. I am never here. Tonight I will stay." Take the child by the hand]
    It is not a victory for anybody. {soul("other")} opens {soul("other_his")} mouth and closes it again, and {soul("other_his")} shoulders sink. You take {soul("name")} by the hand and bring {soul("him")} back to {soul("his")} room, and then you sit down on the threshold with your back against the doorpost, as on a night watch. # mood: you=resolve
    "Will you still be here tomorrow?" {soul_is("proud"): asks a voice in the dark, as if it did not matter much.|asks a small voice in the dark.} "Yes," you say. You are still there the next morning, and on the seventh morning you are still there, too. You put off the journey. The money will turn up somewhere. # mood: you=warm
    ~ wait(7)
    ~ soul_do("kid_love")
    ~ soul_do("kid_loyal")
    ~ soul_do("other_favour")
    ~ trait("humble", 5)
    ~ log("{soul("name")} heard you and {soul("other")} quarrel. You admitted that you are never there, and stayed.")
+ ["Go back to bed, {soul("name")}. This is a matter for grown people."]
    {soul("name")} goes. {soul_is("humble"): "Excuse me," {soul("he")} says, and closes the door behind {soul("him")}, very quietly.|{soul("He")} closes the door behind {soul("him")}, and it does not slam. That would have been easier to bear.} You and {soul("other")} remain standing there, and neither of you still knows which sentence was the last one. "Well done," says {soul("other")} bitterly, and you do not know which of the two of you is meant. # mood: you=bitter
    You both go to bed without having finished. Later you walk past {soul("his")} door, and there is light under it. You raise your hand to knock. You do not know what you should say, and so you let it sink again. After a while the light goes out. # mood: you=shame
    ~ soul_do("kid_cold")
    ~ soul_do("kid_calm")
    ~ trait("proud", 3)
    ~ log("{soul("name")} heard you and {soul("other")} quarrel, and you sent {soul("him")} back to bed.")
+ [Take your cloak without a word, and go out into the night]
    You only want to bring the quarrel to an end, and it seems to you the quickest way. The cold air clears your head. You think of five things that you could have said better. # mood: you=cold
    When you come back, {soul("name")} is sitting on the stairs, wrapped in the blanket, and {soul_is("hot"): {soul("his")} face is quite swollen with weeping|has not slept}. "I thought that you were not coming back," {soul("he")} says. You had been away for less than an hour. You lift {soul("him")} up, blanket and all, and {soul("he")} holds on to your collar and does not let go of it even in sleep. # mood: you=weep
    ~ soul_do("kid_cold")
    ~ soul_do("kid_love")
    ~ trait("free", 4)
    ~ dao(-0.01)
    ~ log("{soul("name")} heard you and {soul("other")} quarrel. You went out, and {soul("name")} waited on the stairs.")
- -> END
