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
    You have stood before tribulation clouds, and that was shorter than this night. You are walking up and down in front of the door, eleven paces to one side and eleven to the other, and behind the door is {soul("other")}. "Can I do something?" you ask when the midwife comes out for hot water. "Yes," she says. "Do not stand in the way." # mood: you=fear
- else:
    You have stood before tribulation clouds, and that was shorter than this night. You are walking up and down in front of the door, eleven paces to one side and eleven to the other. {soul("other")} is dead. It should have been the two of you who waited for this morning, and now you are waiting alone. # mood: you=fear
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
    You take the brush, and you write it into the old family book, below your own name: {soul("name")}. Your hand is not as steady as it should be, and the last stroke has become a little crooked. You do not correct it. It was such a night. # mood: you=smile
    {soul_is("both"): {soul("other")} looks over your arm at the page. "Now there are three of us," you hear.|Above it stands the name of {soul("other")}. The ink of the one is black, and the ink of the other is still shining.} There are many pages in this book on which names were crossed out too early. You look at the wet ink until it has dried, and you swear to yourself that whoever wants to cross out this name must first cross out yours. # mood: you=resolve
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
For three weeks you have been practising in secret. "{male:Father|Mother}," you say slowly, and you point at yourself, and {soul("name")} looks at you with great interest and says nothing. {soul_is("both"): You know that {soul("other")} is practising, too, whenever you are out of the house. A jug of wine is at stake.|The neighbour's wife claims that all children say it on their first birthday. She has bet a jug of wine on it.} # mood: you=smile
Today is the first birthday, and the room is full of people. As custom demands, the things are lying in a circle on the red cloth: a brush, an abacus, a wooden sword, a spirit stone and a small bronze bell. Whatever a child takes hold of first shows the road that lies before it. "The brush!" call some. "The spirit stone!" call others. "A clever child takes the money!" # mood: you=proud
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
    You practise the whole afternoon, before the eyes of all the guests. "{male:Father|Mother}." {soul("name")} repeats {soul("his")} own word. "{male:Father|Mother}." {soul("He")} repeats it louder. {soul_is("hot"): At the end you are shouting it at each other, and an old uncle leaves the house with a headache.|At the end the guests are saying it, too, in chorus, but not the one that you mean.} You have lost the bet, and everybody has seen it. # mood: you=shame
    In the evening you carry {soul("him")} to bed, tired and defeated. You are already at the door, with the lamp in your hand, when somebody behind you in the dark says quite calmly: "{male:Father|Mother}." You stand there and do not move. You do not tell anybody about it until the next morning, so that it belongs to you alone for one whole night. # mood: you=weep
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
    ~ log("On the first birthday {soul("name")} took hold of the wooden sword. You helped a little.")
+ [Smile, leave the guests to celebrate, and go back to your meditation]
    There will be many more words, you think. The bar is almost full, and your Qi has been restless since the morning. You close the door behind you, and the voices become quiet. It is a good meditation. Something moves that has not moved for weeks. # mood: you=closed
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
It has grown late on the way home. {soul("name")} is five years old, and {soul("he")} walked bravely as far as the last village. Since then {soul("he")} has been riding on your back, with both arms around your neck. The moon is hanging above the fields, large and yellow. # mood: you=calm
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
Beside it stands {soul("name")}, eight years old, with wet shoes. {soul("He")} is holding something behind {soul("his")} back, and it is a little too long to be hidden there: the wooden sword that you carved yourself. # mood: you=angry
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
At eight you could not have done that. You are not sure whether you could have done it at sixteen. Nobody has shown it to {soul("name")}, either. {soul("He")} must have watched you from the window, morning after morning, and you never noticed it. # mood: you=shock
+ ["Show me. The same stroke, once more, exactly as before."]
    {soul("name")} stares at you. Then {soul("he")} wipes {soul("his")} nose, takes three steps back and jumps. It is crooked, it is much too wild, and {soul("he")} lands on {soul("his")} behind in the plum wine. But for the length of one heartbeat everything was right up there. "The left foot," you say hoarsely. "Turn it out before you jump." # mood: you=awe
    You practise until the lamps are lit, and the house smells of wine for a whole week. {soul_is("humble"): "Was it good?" asks {soul("name")} in the evening, already half asleep. "Yes," you say. "It was very good."|"Again tomorrow?" asks {soul("name")} in the evening, already half asleep. "Again tomorrow," you say.} You put a new jar on the shelf. This time it is empty. # mood: you=proud
    ~ soul_do("kid_skill")
    ~ soul_do("kid_love")
    ~ trait("free", 4)
    ~ log("{soul("name")} struck a jar from the top shelf with a wooden sword. You asked to see it again.")
+ [Fetch the glue, and put the jar together again with {soul("him")}, piece by piece]
    It takes four evenings. At first {soul("name")} wants to be finished quickly, and nothing holds. On the second evening {soul("he")} learns to wait until the glue takes hold. {soul_is("hot"): It is the first time that you have seen {soul("him")} sit still for an hour, and {soul("he")} is as surprised about it as you are.|{soul("He")} sorts the shards by the curve of their edges, and {soul("he")} is better at it than you are.} You do not talk much. It is good to sit like this. # mood: you=calm
    One piece remains missing, right in the middle. "Now one can see that it was broken," says {soul("name")}, disappointed. "Yes," you say. "And one can also see that somebody sat down and mended it." You put it back on the shelf. It will never hold wine again, and you would not exchange it for ten others. # mood: you=warm
    ~ wait(4)
    ~ soul_do("kid_calm")
    ~ soul_do("kid_love")
    ~ trait("calm", 5)
    ~ log("{soul("name")} broke a jar with a wooden sword. It took you both four evenings to mend it.")
+ ["A sword is not a toy. It stays with me until the next new moon."]
    You hold out your hand. {soul("name")} looks at it, and then {soul("he")} gives you the wooden sword, with the hilt first, as you do it yourself. {soul_is("proud"): {soul("He")} does not weep before {soul("he")} has left the room.|{soul("His")} lips are trembling.} "Whoever carries one must know at every moment what stands behind the target," you say. "Today it was a jar. Do you understand what I mean?" # mood: you=resolve
    {soul("He")} has understood it. For twenty days you see {soul("him")} in the yard in the morning, without a sword, doing the stroke with {soul("his")} empty hand, slowly, and before every stroke {soul("he")} looks around. At the new moon you give the sword back to {soul("him")}. {soul("He")} bows as one bows to a master. Then {soul("he")} laughs, and {soul("he")} is eight years old again. # mood: you=proud
    ~ soul_do("kid_righteous")
    ~ soul_do("kid_skill")
    ~ trait("righteous", 5)
    ~ log("Took the wooden sword away from {soul("name")} until the new moon. {soul("He")} understood why.")
+ ["Do you know what that was worth? Out of my sight!" Shout]
    {soul("name")} flinches and runs. You hear the door, and the steps on the stairs, and then nothing more. You kneel in the wine and gather up the shards, and with every piece your anger grows smaller, until only the shards are left. # mood: you=rage
    In the evening {soul("he")} does not come down to eat. {soul_is("humble"): On the table lies all that {soul("he")} owns: four copper coins, a blue marble and a dried beetle. "For the jar," says a sheet of paper.|You find the wooden sword in the yard. It has been broken in two, and the break is not smooth at all.} You sit in front of it for a long time. Then you go up the stairs and knock, and nobody answers. # mood: you=shame
    ~ soul_do("kid_cold")
    ~ trait("hot", 5)
    ~ dao(-0.01)
    ~ log("{soul("name")} broke a jar with a wooden sword, and you shouted. You would like to have that hour back.")
- -> END
