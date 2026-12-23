// DESIGN/40 §2, §7 (L6): love between adults. Trigger "soul", like souls.ink: Arcs and the buttons of a person's page start
// these scenes, and Kin.can_love() has said yes before any of them: both are 18 or older on that day, and they are not related.
// Both want it, and it shows. A no is accepted at once. These scenes hold hands and kiss, and then they end (the nights are in
// nights.ink). The person is somebody else in every life: no fixed name, gender or sect. Mood 0 is this person, 1 the rival.
VAR love_told = false   // love_other: did they believe you?

// ================================================================ It begins: a day, a roof, a gift
=== love_walk ===
# id: love_walk
# title: A Day about Nothing
# trigger: soul
# cg: spring_path
# kind: people
The basket is full before noon. You wanted to look for herbs together, and now they have been found, and you could both go home. But {soul("name")} sits down on a warm stone beside the path, stretches out {soul("his")} legs and makes no move to get up again. # mood: 0=calm, you=surprise
That is strange, for {soul("name")} is no idler. {soul("He")} has fought {soul("his")} way up to {soul("realm")}, and nobody gets there by sitting on stones. {soul("sect") == "": A rogue cultivator has no sect that feeds {soul("him")}, and so every day has to earn its own rice.|In the {soul("sect")} every hour has its duty, and whoever misses one has to explain it to an elder.} In one hour one can lead the Qi nine times through the whole body. Nobody has ever taught you what one does with an hour that is good for nothing. # mood: 0=closed, you=think
{
- soul_is("proud"):
    "I do not usually do this," {soul("he")} says, and {soul("his")} chin goes up a little. "I want you to know that. I do not sit about." {soul("He")} is silent for a while, and then {soul("he")} adds more quietly: "It is not unpleasant." # mood: 0=proud, you=smile
- soul_is("humble"):
    "Am I keeping you?" {soul("he")} asks suddenly. "You surely have more important things to do than to sit here with me." You shake your head, and such open joy appears in {soul("his")} face that you have to look at the basket. # mood: 0=shy, you=shy
- soul_is("cunning"):
    "This morning I thought of three good reasons why we would need the whole day," {soul("he")} says. "They were excellent reasons." {soul("He")} looks at the trees, surprised at {soul("himself")}. "And now I do not want to use any of them." # mood: 0=think, you=smile
- soul_is("hot"):
    "Look up there! That cloud has a beard!" {soul("he")} calls, and {soul("he")} laughs so loudly that a pheasant flies up out of the grass. "That is my old master, when somebody had touched his wine!" # mood: 0=laugh, you=laugh
- else:
    "The last time I did nothing for a whole day, I was lying in bed with a fever," {soul("he")} says, and {soul("he")} smiles. "I like this better." # mood: 0=smile, you=smile
}
So you stay. You eat cold rice cakes from one cloth and talk: about bad inns, about teachers, about the first night that each of you spent alone on the road. When {soul("name")} asks something, {soul("he")} really waits for the answer. The light grows golden. Suddenly you notice that you have not thought of the next layer even once today. Your heart is beating faster, and it has nothing to do with Qi. # mood: 0=warm, you=surprise
+ ["I have not thought about my cultivation since this morning."]
    {soul("name")} turns {soul("his")} head and looks at you. "You too?" {soul("he")} asks. {soul_is("calm"): {soul("He")} says it very quietly, as if somebody could overhear it.|There is relief in {soul("his")} voice, and a little fear.} "I noticed it at noon. I said nothing, because I did not want to remind you of it." # mood: 0=surprise, you=smile
    On the way home you both walk slowly, although it is getting dark. At the fork in the road you stand for a long time and talk about the weather, and neither of you wants to be the first to go. When you lie down to sleep, you are still smiling. # mood: 0=smile, you=warm
    ~ soul_do("warm")
    ~ trait("honest", 4)
    ~ log("Spent a whole day with {soul("name")}, and did not think of the next layer once.")
+ [Ask {soul("him")} about the white scar on the back of {soul("his")} hand]
    {soul("He")} looks at the hand as if {soul("he")} had not seen it for a long time. {soul_is("proud"): "My first duel," {soul("he")} says. "I lost it. Nobody else knows that."|{soul_is("humble"): "I pulled somebody out of a burning house," {soul("he")} says, and {soul("he")} quickly adds: "Anybody would have done it."|"A wolf," {soul("he")} says. "It was my first winter alone. I was hungrier than the wolf was, and that is the only reason why I am sitting here."}} # mood: 0=think, you=think
    Then {soul("he")} asks about your scars. You tell {soul("him")} about one of them, and you do not choose the one with the good story. {soul("name")} does not laugh. "Thank you," {soul("he")} says when you have finished. Nobody has ever thanked you for such a thing, and your chest feels warm the whole way home. # mood: 0=moved, you=moved
    ~ soul_do("warm")
    ~ trait("humble", 3)
    ~ log("{soul("name")} told you where the scar came from, and you told {soul("him")} about one of yours.")
+ ["Whoever reaches the top of that hill last pays for the wine!"]
    You are already running. {soul("name")} cries out in protest, and three breaths later {soul("he")} is beside you. You use no Qi and no movement art, only legs and breath. You run through the grass, over the stones, and right through a stream that you see too late. # mood: 0=surprise, you=joy
    At the top you both fall into the grass and laugh until you have no breath left. {soul_is("proud"): "I was first," {soul("he")} gasps. "By the width of a hand. I insist on it."|"It was a draw," {soul("he")} gasps. "So each of us pays for the other one."} Below you lies the whole valley, and for the length of a sunset you are not a cultivator at all, only somebody who is happy. # mood: 0=laugh, you=laugh
    ~ soul_do("warm")
    ~ trait("free", 4)
    ~ log("Raced {soul("name")} to the top of a hill, without any Qi, and watched the sun go down there.")
+ [Get up: the evening meditation will not wait]
    "You are right," says {soul("name")}. {soul("He")} gets up at once and brushes the grass from {soul("his")} robe. {soul_is("proud"): {soul("He")} does not look at you while {soul("he")} does it, and you see that you have hurt {soul("him")}.|"It was good that we had the morning," {soul("he")} says, and {soul("he")} means it kindly.} You walk home at the pace of people who have something to do. # mood: 0=calm, you=calm
    That evening your Qi runs smoothly. It is a good meditation, as good as a hundred others before it. But when you open your eyes, you remember the light on the path and not a single one of your breaths. A small regret remains in your chest, and it does not dissolve. # mood: 0=sad, you=think
    ~ soul_do("respect")
    ~ insight(0.03)
    ~ trait("calm", 4)
    ~ log("Looked for herbs with {soul("name")}, and went home in good time.")
- -> END

=== love_rain ===
# id: love_rain
# title: A Roof Too Small for Two
# trigger: soul
# cg: ev_realm_abode
# kind: people
The storm comes over the ridge faster than a horse can run. A moment ago there was evening light on the slope, and now everything is grey with rain. You and {soul("name")} run. The only shelter far and wide is a ledge of rock above the sealed door of an old cave abode, and it is hardly wide enough for one person. # mood: 0=surprise, you=surprise
You could both keep the rain off with a shield of Qi. But the thunder is rolling, and you know better. The lightning of such a storm searches for Qi, and every year it finds a few cultivators who did not want to get their robes wet. So you draw in all your Qi, press your backs against the cold stone and stand there shoulder to shoulder, like two mortals. # mood: 0=resolve, you=think
You have walked beside each other often enough. You know how {soul("name")} laughs, what makes {soul("him")} angry, and what {soul("he")} orders at an inn. But you have never stood so close to {soul("him")} that you could feel {soul("him")} breathe. Your left shoulder is wet and your right shoulder is warm, and you notice with alarm that you do not want the rain to stop. # mood: 0=shy, you=shy
{
- soul_is("proud"):
    "This is undignified," says {soul("name")}. Water is running down {soul("his")} nose. {soul("He")} looks straight ahead, and {soul("his")} ears are red. "If you tell anybody about it, I will challenge you to a duel." # mood: 0=shame, you=smile
- soul_is("humble"):
    "Please, come in further," says {soul("name")}, and {soul("he")} tries to make {soul("himself")} narrow. "I do not mind the rain. I do not even feel it." {soul("His")} teeth are chattering. # mood: 0=shy, you=moved
- soul_is("cunning"):
    "Would you believe me if I said that I had not seen the clouds?" asks {soul("name")}. "I saw them an hour ago." {soul("He")} swallows. "I wanted to tell you. And then I did not want to turn back." # mood: 0=shame, you=surprise
- soul_is("hot"):
    {soul("name")} begins to say something, stops, and begins again. "It is loud, this rain!" {soul("he")} shouts at last, although you are standing right beside {soul("him")}, and then {soul("he")} turns red up to the hair. # mood: 0=shy, you=smile
- else:
    "It will last for an hour," says {soul("name")} quietly. A little later {soul("he")} says: "Perhaps two." {soul("He")} does not sound as if {soul("he")} were sorry about it. # mood: 0=smile, you=surprise
}
+ [Change places with {soul("him")}, and take the rain yourself]
    You step around {soul("him")} and stand at the outer edge, where the water pours down from the rock. {soul("name")} looks at your wet shoulder. Then {soul("he")} takes you by the sleeve and pulls you back again, until half of each of you is standing in the rain. {soul_is("proud"): "Nobody gets wet in my place," {soul("he")} says sternly.|"If you freeze, then I want to freeze too," {soul("he")} says.} # mood: 0=resolve, you=surprise
    You stand like that until the thunder has moved on behind the hills. Each of you is soaked on one side and warm on the other. Your sleeves are touching, and neither of you moves away, not even when the last drops have fallen. # mood: 0=warm, you=warm
    ~ soul_do("warmer")
    ~ trait("righteous", 3)
    ~ log("Shared a ledge of rock with {soul("name")} in a thunderstorm, and each of you was half wet.")
+ [Take off your cloak, and hold it over both of you]
    {soul("name")} takes hold of the other end, and now you have a roof that smells of wet wool and of the road. Under it one can hardly see anything, and perhaps that is why it is easier to talk. You tell each other what you are afraid of. {soul_is("hot"): "That one day I will be calm, and that nothing will be left of me then," says {soul("name")}.|{soul_is("calm"): "Everybody believes that I feel nothing," says {soul("name")}. "I am afraid that one day it will be true."|"That I will reach the top," says {soul("name")}, "and that nobody will be there to whom I can tell it."}} # mood: 0=sad, you=moved
    When you lower the cloak at last, there are stars above the ridge. The rain must have stopped long ago. You look at each other, and you both begin to laugh. # mood: 0=joy, you=laugh
    ~ soul_do("warmer")
    ~ trait("loyal", 3)
    ~ log("Stood under one cloak with {soul("name")}, and did not notice that the rain had stopped.")
+ ["I am glad that it is raining."]
    You have said it before you could think. Your heart is pounding louder than the thunder. {soul("name")} turns {soul("his")} head to you. {soul_is("proud"): "So am I," {soul("he")} says stiffly, and one can see how much courage it has cost {soul("him")}.|{soul_is("humble"): "Really?" {soul("he")} whispers. "Because of me?" And when you nod, {soul("he")} says: "I am glad too."|For three breaths {soul("he")} only looks at you. "So am I," {soul("he")} says then.}} # mood: 0=shock, you=shy
    Nothing more is said. But {soul("his")} hand comes to rest on the stone beside yours, and there it waits. You turn yours over and open it, and then your fingers close around each other. You hold on until the rain stops, and for a while after that. # mood: 0=shy, you=warm
    ~ soul_do("warmer")
    ~ trait("honest", 4)
    ~ log("Held the hand of {soul("name")} until the rain stopped, and a little longer.")
+ [Leave the roof to {soul("him")}, and sit down in a hollow in the rain]
    "There is only room for one," you say, and you walk out from under the rock. The cold water runs down your neck, and you are almost glad about it, for out here you can breathe again. {soul("name")} calls something after you, but the thunder swallows it. # mood: 0=shock, you=cold
    When the storm has passed, {soul("he")} comes to you across the wet grass and gives you {soul("his")} dry scarf. "You did not have to do that," {soul("he")} says. {soul_is("cunning"): {soul("He")} smiles, but the smile comes too late.|There is disappointment in {soul("his")} eyes, and {soul("he")} hides it badly.} You walk home one behind the other, because the path is narrow. # mood: 0=sad, you=doubt
    ~ soul_do("respect")
    ~ soul_do("cool")
    ~ trait("free", 3)
    ~ log("Left a dry place to {soul("name")} in a thunderstorm, and ran away from more than the rain.")
- -> END

=== love_gift ===
# id: love_gift
# title: Made by One's Own Hands
# trigger: soul
# cg: room_day
# kind: people
{soul("name")} is holding both hands behind {soul("his")} back, and {soul("he")} has been standing in your doorway for so long that the tea has grown cold. "Close your eyes," {soul("he")} says at last, and then at once: "No. Leave them open. Otherwise I will drop it." # mood: 0=shy, you=surprise
What {soul("he")} lays in your hand is a tassel of dark red silk, to be worn at the belt, with a small piece of green jade in the middle. There is no Qi in it. At the market one can buy a finer one for a single spirit stone. Then you see the knot, and your heart stumbles. It is the knot of one heart, whose thread has neither beginning nor end. Nobody gives it to a mere friend, and everybody who sees it at your belt will know what it means. # mood: 0=shy, you=shock
Nobody has sold {soul("him")} this. The silk is uneven in one place, and there are small red pricks on {soul("his")} fingertips. These hands hold a weapon every day, and they have killed. For your sake they have spent whole nights learning something quite different. # mood: 0=calm, you=moved
{
- soul_is("proud"):
    "It is not perfect," {soul("he")} says almost angrily. "I undid it eleven times. The twelfth is the only one of which I am not ashamed. You do not need to say anything about it." # mood: 0=proud, you=smile
- soul_is("humble"):
    "If you do not like it, then it is only a tassel," {soul("he")} says quickly. "Then we will both simply say that it is only a tassel." # mood: 0=fear, you=moved
- soul_is("cunning"):
    "I had prepared something clever to say," {soul("he")} says. "I practised it the whole way here, and now it is gone." For the first time since you have known {soul("him")}, {soul("he")} stands before you without a plan, and there is fear in {soul("his")} eyes. # mood: 0=fear, you=surprise
- soul_is("hot"):
    "I made it myself!" {soul("he")} says. "With a needle! I broke three of them, and I swore so loudly that the landlord came up to see who was being murdered!" # mood: 0=joy, you=laugh
- else:
    "I wanted to give you something that one cannot buy," {soul("he")} says. {soul("His")} voice is calm. Only {soul("his")} hands no longer know where they belong. # mood: 0=shy, you=warm
}
+ [Tie it to your belt at once, where everybody can see it]
    Your fingers are not quite steady, and you need three attempts. {soul("name")} watches every movement. "Everybody will see it," {soul("he")} says. "Yes," you say. {soul_is("proud"): {soul("He")} turns away quickly and looks at the wall for a while, because {soul("he")} does not want you to see {soul("his")} face.|Then such joy spreads over {soul("his")} face that you forget what else you wanted to say.} # mood: 0=joy, you=proud
    That same evening two people in the street look at your belt, and then at each other, and a third one smiles. By tomorrow all of {soul("place")} will know it. You walk more upright than usual, and you are not ashamed of anything. # mood: 0=warm, you=smile
    ~ soul_do("warmer")
    ~ trait("proud", 3)
    ~ rumour("{name} wears a red tassel at the belt, with the knot of one heart. Everybody is asking who tied it.")
    ~ log("{soul("name")} gave you a tassel with the knot of one heart. You wear it where everybody can see it.")
+ [Hide it inside your robe, over your heart]
    "Not at the belt," you say. "There it would belong to everybody who looks at it." You push it into the fold of your robe on the left side. {soul_is("proud"): For a moment {soul("he")} looks hurt. Then {soul("he")} understands, and {soul("his")} face becomes quite soft.|{soul("name")} looks at the place and swallows.} "It is well kept there," {soul("he")} says hoarsely. # mood: 0=moved, you=shy
    For the rest of the day you feel the small piece of jade whenever you breathe in. At first it is cool. Then it is as warm as you are, and in the evening, when you sit down to meditate, your Qi has never been so quiet. # mood: 0=warm, you=closed
    ~ soul_do("warm")
    ~ trait("calm", 4)
    ~ dao(0.02)
    ~ log("{soul("name")} gave you a tassel with the knot of one heart. You wear it where nobody can see it.")
+ ["Show me how one ties it. I want to make one for you, too."]
    For three evenings you sit side by side at the lamp, and {soul("name")} shows you: over, under, and back again. Your first knot comes undone by itself. The second one holds, but you have tied your own sleeve into it. {soul("name")} laughs until {soul("he")} has tears in {soul("his")} eyes, and you have never seen {soul("him")} laugh like that. # mood: 0=laugh, you=shame
    On the third evening one is finished, and it is crooked. {soul("name")} ties it to {soul("his")} belt without a word. {soul_is("proud"): The next day somebody asks with a grin what that is supposed to be. "The most beautiful one far and wide," says {soul("name")}, and nobody asks again.|Then {soul("he")} lays {soul("his")} hand on it, and {soul("he")} does not take it away all evening.} # mood: 0=moved, you=joy
    ~ wait(3)
    ~ soul_do("warmer")
    ~ trait("humble", 4)
    ~ log("Learned from {soul("name")} how to tie the knot of one heart, and gave {soul("him")} one in return.")
+ ["It is beautiful. But I cannot wear it yet, and I do not want to deceive you."]
    You lay it back in {soul("his")} hand and close {soul("his")} fingers around it. It is hard to look at {soul("him")} while you do it. {soul("name")} nods several times. "Not yet," {soul("he")} repeats. {soul_is("hot"): Then {soul("he")} strikes {soul("himself")} on the chest with {soul("his")} fist. "It hurts!" {soul("he")} says. "But I would rather have this than a lie."|"I am glad that you say it. Somebody else would have thanked me and put it into a drawer."} # mood: 0=sad, you=shame
    {soul("He")} puts the tassel away as carefully as {soul("he")} brought it. At the door {soul("he")} turns around once more. "Silk keeps for a long time," {soul("he")} says, and then {soul("he")} goes. # mood: 0=calm, you=think
    ~ soul_do("respect")
    ~ soul_do("cool")
    ~ trait("honest", 5)
    ~ log("{soul("name")} wanted to give you a tassel with the knot of one heart. You could not accept it yet.")
- -> END

// ================================================================ The word: said first, said yourself, not yet, and no
=== love_asks ===
# id: love_asks
# title: Before the Courage Is Gone
# trigger: soul
# cg: ev_city_wall_night
# kind: people
The moon stands high above the wall. {soul("name")} has asked you to come up here, and since then {soul("he")} has not said a word for as long as it takes an incense stick to burn. That is not like {soul("him")} at all. You see {soul("him")} open {soul("his")} mouth and close it again, and {soul("his")} hands become fists. # mood: 0=resolve, you=surprise
{soul("He")} stands at {soul("realm")}. {soul("He")} has faced people who wanted to kill {soul("him")}, and {soul("his")} hand did not tremble then. Now it is trembling. All at once you know what is coming, and the blood begins to rush in your ears. # mood: 0=fear, you=shock
{
- soul_is("hot"):
    "I love you!" {soul("he")} bursts out, so loudly that somewhere below a dog begins to bark. "There! Now it is said! I have carried it around for weeks. I cannot meditate, I cannot sleep, and I shout at people who have done nothing to me! I love you, {given}!" # mood: 0=resolve, you=shock
- soul_is("proud"):
    "I will say it only once," {soul("he")} says, and {soul("he")} looks straight ahead into the night. "I have never asked anybody for anything. I always believed that whoever asks has already lost. I love you, {given}. If that is a defeat, then I have lost, and I do not regret it." # mood: 0=proud, you=shock
- else:
    "I wanted to say it beautifully, and I have found nothing beautiful," {soul("he")} says. "So I will say it as it is. I love you, {given}. I would like to walk my road with you, and not only for a day now and then." # mood: 0=shy, you=shock
}
Among cultivators this is no small word. Whoever loves has something that can be taken away, and every enemy knows it. {soul("name")} does not come closer, and {soul("he")} does not reach for your hand. "You owe me nothing," {soul("he")} says. "If it is no, then say no. I would rather hear a true no than a yes that you give me out of pity." Then {soul("he")} is silent, and one can see what the silence costs {soul("him")}. # mood: 0=fear, you=moved
+ ["Yes. I love you, too. I only did not have your courage."]
    {soul("name")} stares at you. "Say that again," {soul("he")} says hoarsely. You say it again, and the second time it is already easier. {soul_is("proud"): {soul("He")} turns {soul("his")} face away, because nobody may see {soul("him")} weep, and then {soul("he")} turns it back to you and lets you see it.|{soul("He")} laughs and weeps at the same time, and wipes {soul("his")} eyes with {soul("his")} sleeve.} # mood: 0=weep, you=joy
    "May I?" {soul("he")} asks, and you nod. Then you kiss each other, high above the sleeping roofs, and for a while there are no realms and no enemies. You sit on the wall and talk until the sky turns grey in the east. Your hands have not let go of each other once. # mood: 0=joy, you=warm
    ~ soul_do("lover")
    ~ soul_do("warm")
    ~ trait("honest", 4)
    ~ log("{soul("name")} was the first to say it, on the wall at night. You said yes.")
+ [Say nothing, and take {soul("his")} hand]
    {soul("name")} looks down at the two hands as if {soul("he")} had to make sure whose they are. "Is that a yes?" {soul("he")} asks. {soul_is("honest"): "Please say it. I am not good at guessing, and I do not want to be wrong about this."|"Please say it. If I am wrong about this, I will not get over it."} "It is a yes," you say. Your own voice sounds strange to you. # mood: 0=surprise, you=shy
    Then {soul("he")} breathes out, long and trembling, and lays {soul("his")} forehead against yours. You stay like that while the watchman below calls the third hour, and then the fourth. When you kiss at last, you do not know which of you began. # mood: 0=relief, you=warm
    ~ soul_do("lover")
    ~ soul_do("warm")
    ~ trait("calm", 4)
    ~ log("{soul("name")} was the first to say it, on the wall at night. You took {soul("his")} hand.")
+ ["Give me time. That is not a no."]
    The fists open slowly. "Time," {soul("he")} repeats. {soul_is("hot"): "How much? A day? Two?" Then {soul("he")} shakes {soul("his")} head at {soul("himself")}. "No. Forget that I asked. Take as much as you need."|"I have waited for breakthroughs that were worth less to me," {soul("he")} says, and {soul("he")} even manages to smile.} # mood: 0=sad, you=think
    You walk back along the wall side by side. It is not as it was before, and you both feel it with every step. But {soul("he")} has said it, and you have heard it, and {soul("he")} is still walking beside you. At the stairs {soul("he")} lets you go first. # mood: 0=calm, you=moved
    ~ soul_do("respect")
    ~ trait("calm", 4)
    ~ log("{soul("name")} told you what {soul("he")} feels for you. You asked for time.")
+ ["No. You deserve the truth: I do not feel what you feel."]
    It is quiet on the wall. {soul("name")} nods, once, and then once more. The pain is written plainly on {soul("his")} face, and {soul("he")} does not try to turn it into anger. "Thank you for not letting me wait," {soul("he")} says. # mood: 0=sad, you=sad
    {soul_is("proud"): {soul("He")} straightens {soul("his")} robe and bows, as one bows after a duel that was fair. Then {soul("he")} walks away along the wall with a straight back.|"I will need a few weeks before I can laugh with you again," {soul("he")} adds. "Please do not think that I am angry." Then {soul("he")} goes down the stairs.} You stay behind alone. It was right to say it, and your chest is heavy all the same. # mood: 0=closed, you=think
    ~ soul_do("refused")
    ~ soul_do("respect")
    ~ trait("honest", 5)
    ~ log("{soul("name")} told you what {soul("he")} feels for you. You told {soul("him")} the truth, and it was no.")
- -> END

=== love_word ===
# id: love_word
# title: The Word You Have Carried
# trigger: soul
# cg: plum_wall
# kind: people
You decided it this morning: today you will say it. Since then you have not been able to meditate for a single hour, because your thoughts run ahead to the evening again and again. You have asked {soul("name")} to come to the old plum tree by the wall when the moon rises. # mood: 0=calm, you=resolve
There are good reasons to be silent. A cultivator who loves somebody can be struck in two places. You both have enemies, and heavenly tribulations lie ahead of you both that nobody can bear for another. But those who were silent have lost people, too. They only never told them what they were to them. # mood: 0=calm, you=think
Then you hear steps, and you would know them among a hundred others. {soul_is("proud"): {soul("name")} never hurries for anybody. Tonight {soul("he")} is walking faster than usual.|{soul_is("hot"): {soul("name")} always runs. Tonight {soul("he")} is walking quite slowly.|{soul("name")} is coming down the path, and {soul("he")} is looking for you with {soul("his")} eyes long before {soul("he")} can see you.}} Your heart begins to pound. You have stood in front of blades and beasts, and you were less afraid than you are now of a few short words. # mood: 0=surprise, you=fear
{
- soul_is("humble"):
    "Have I done something wrong?" {soul("he")} asks when {soul("he")} sees your face. # mood: 0=fear, you=surprise
- soul_is("cunning"):
    "You look like somebody who wants to confess a murder," {soul("he")} says. But the smile trembles at one corner, and {soul("he")} does not take {soul("his")} eyes off you. # mood: 0=smile, you=shy
- soul_is("proud"):
    "You wrote that it was important," {soul("he")} says. "I hope for your sake that it is." But {soul("his")} voice is not quite steady. # mood: 0=proud, you=shy
- soul_is("hot"):
    "What is it? Is somebody hurt? Has something happened?" {soul("he")} asks, all in one breath. # mood: 0=fear, you=shy
- else:
    "Here I am," {soul("he")} says, and nothing more. {soul("He")} looks at you and waits. # mood: 0=calm, you=shy
}
White petals are falling on both of you. Now, you think. Now, or you will never say it. # mood: 0=think, you=resolve
+ ["I love you." Say it plainly, and look into {soul("his")} eyes]
    Three words, and the whole night seems to hold its breath. {soul("name")} does not move. Then {soul("his")} eyes fill with tears, and {soul("he")} laughs. {soul_is("hot"): "And for that you frighten me half to death?" {soul("he")} cries. "I love you, too! I have loved you for months!"|{soul_is("proud"): "At last," {soul("he")} says. "I would have waited for one more week. Then I would have had to swallow my pride and say it myself."|"I love you, too," {soul("he")} says. "I was not sure whether I would ever be allowed to say it."}} # mood: 0=joy, you=shock
    You kiss each other under the plum tree, and the petals go on falling. When you look up again, the moon has moved on by the width of a whole roof. # mood: 0=warm, you=joy
    ~ soul_do("lover")
    ~ soul_do("warm")
    ~ trait("honest", 5)
    ~ log("Told {soul("name")} under the plum tree what you feel. {soul("He")} feels it, too.")
+ [Pull out the sheet of paper on which you have practised it all night]
    The paper trembles so much that you can hardly read your own writing. You begin, you lose the line, and in the middle of the second sentence your voice fails you. {soul("name")} takes a step towards you. "Give it to me," {soul("he")} says softly. # mood: 0=surprise, you=shame
    {soul("He")} reads it to the end, slowly, and then {soul("he")} reads it again. {soul_is("cunning"): "I have received many fine letters in my life," {soul("he")} says, "and I never believed one of them. This one I believe."|"Nobody has ever written anything like this for me," {soul("he")} says with wet eyes.} {soul("He")} folds the sheet and puts it into {soul("his")} robe. "Yes," {soul("he")} says. "To all of it. Yes." And then you hold each other for a long time. # mood: 0=weep, you=relief
    ~ soul_do("lover")
    ~ soul_do("warm")
    ~ trait("humble", 5)
    ~ log("Could not read your own words to {soul("name")} under the plum tree. {soul("He")} read them {soul("himself")}, and said yes.")
+ [Bow, as deeply as custom demands, and ask to court {soul("him")} before everybody]
    You cup your fists and bow until your back aches. "I am {name}," you say, "and I ask {soul("name")} for permission to come to {soul("his")} door by daylight, so that everybody knows why I come." It is the old form, and hardly anybody uses it any more. # mood: 0=shock, you=resolve
    {soul("name")} returns the bow, just as deeply, and neither of you wants to be the first to get up. {soul_is("humble"): "Before everybody?" {soul("he")} whispers. "You are not ashamed of me?" "I would like to shout it from the wall," you say.|"Permission is granted," {soul("he")} says, and you can hear that {soul("he")} is smiling.} When you do get up, you bump your heads together, and the first kiss is half a laugh. # mood: 0=laugh, you=laugh
    ~ soul_do("lover")
    ~ soul_do("warm")
    ~ trait("righteous", 4)
    ~ log("Asked {soul("name")} for permission to court {soul("him")} before everybody, in the old form. {soul("He")} granted it.")
+ [Hold out your open hand to {soul("him")}, and find no words at all]
    All the words that you had prepared are gone. So you only hold out your hand, open, and you hope that it says enough. {soul("name")} looks at the hand, and then into your face, and {soul("his")} breath catches. {soul_is("calm"): {soul("He")} has never needed many words, and {soul("he")} does not need them now.|"Do you mean it?" {soul("he")} asks quietly, and you nod.} # mood: 0=awe, you=fear
    Then {soul("his")} fingers close around yours, warm and firm. "Yes," {soul("he")} says. "I have hoped for this hand for a long time." You stand under the tree and hold on to each other. In the end you do find the words, one after the other, and {soul("he")} answers each of them. # mood: 0=warm, you=joy
    ~ soul_do("lover")
    ~ soul_do("warm")
    ~ trait("calm", 5)
    ~ log("Held out your hand to {soul("name")} under the plum tree. {soul("He")} took it, and does not want to let go.")
- -> END

=== love_wait ===
# id: love_wait
# title: Not Yet
# trigger: soul
# cg: ev_river_road
# kind: people
You have said it. It is early morning, the mist is lying on the river, and the words are out, and no art in the world can call them back. {soul("name")} has stopped in the middle of a step. "Oh," {soul("he")} says. # mood: 0=shock, you=fear
You see joy in {soul("his")} face, and confusion, and behind both of them there is fear. You had prepared yourself for a yes, and in the worst nights for a no. You had not prepared yourself for this. {soul("name")} looks at the water for a long time before {soul("he")} answers, and you count your own heartbeats. # mood: 0=think, you=fear
{
- soul_is("proud"):
    "You have taken me by surprise, and I do not like that," {soul("he")} says. Then {soul("he")} breathes in deeply. "I will not give you half an answer, {given}. And I do not have a whole one yet." # mood: 0=doubt, you=think
- soul_is("humble"):
    "Are you sure that you mean me?" {soul("he")} asks quietly. "I would have to believe it first. That is not your fault. It is only that nobody has ever said it to me, and I need some time for it." # mood: 0=shy, you=moved
- soul_is("cunning"):
    "If I say yes now, then tomorrow I will ask myself what you want from me," {soul("he")} says, and {soul("he")} is ashamed of it. "That is how I have lived so far. I would like to stop it first, and then answer you." # mood: 0=shame, you=surprise
- soul_is("loyal"):
    "When I say yes, then it is for ever," {soul("he")} says. "I cannot do it in any other way. That is why I must not say it one day too early." # mood: 0=resolve, you=moved
- else:
    "I would rather be with you than with anybody else," {soul("he")} says slowly. "Whether that is the same as what you mean, I do not know yet. I do not want to say anything today that I would have to take back." # mood: 0=think, you=think
}
It is not a yes, and it is not a no. It is an honest answer, and it hurts all the same. A heron flies up out of the reeds, and you both look after it, because that is easier than looking at each other. "Are you angry with me?" asks {soul("name")}. # mood: 0=fear, you=sad
+ ["No. Take as much time as you need. I will still be here."]
    The tension leaves {soul("his")} shoulders. You had not noticed how tightly {soul("he")} was holding {soul("himself")}. "Thank you," {soul("he")} says. {soul_is("cunning"): "Anybody else would have tried to bargain now," {soul("he")} adds in wonder.|"I was afraid that I would lose you with that answer," {soul("he")} adds.} # mood: 0=relief, you=warm
    You walk on along the river, as you had planned. For a while neither of you speaks. Then {soul("name")} begins to tell you about a dream, and it is almost as it always was, and yet {soul("he")} looks at you from the side now and then when {soul("he")} thinks that you do not notice it. # mood: 0=shy, you=calm
    ~ soul_do("warm")
    ~ trait("calm", 5)
    ~ log("Told {soul("name")} what you feel. {soul("He")} asked for time, and you gave it to {soul("him")}.")
+ ["Good! Then I can practise until I say it better!"]
    For one breath {soul("name")} only stares at you. Then {soul("he")} begins to laugh, and the fear is gone from {soul("his")} face. "Better?" {soul("he")} says. "You turned as white as paper and shouted at a heron!" You had not noticed that you had shouted. # mood: 0=laugh, you=shame
    "Next month I will do it in verse," you promise. "And with a flute." {soul_is("proud"): "If it rhymes, I will push you into the river," {soul("he")} says, and {soul("he")} takes your arm.|"Please not with a flute," {soul("he")} says, and {soul("he")} takes your arm.} It is still not a yes. But {soul("his")} hand stays there the whole way home, and your heart has become much lighter. # mood: 0=smile, you=smile
    ~ soul_do("warm")
    ~ trait("free", 4)
    ~ log("Told {soul("name")} what you feel, and frightened a heron. {soul("He")} is still thinking about it.")
+ ["I am not angry. But I had hoped for something else, and I must be alone now."]
    You do not hide that it hurts, and you do not make a reproach of it. {soul("name")} opens {soul("his")} mouth as if to hold you back. Then {soul("he")} closes it again. "I understand," {soul("he")} says. # mood: 0=sad, you=sad
    You walk back alone through the wet grass. When you look back once, {soul("he")} is still standing at the water with {soul("his")} arms wrapped around {soul("himself")}. {soul_is("hot"): {soul("He")} calls out something, but the river is too loud.|You both lift a hand.} At home you sit down on your mat, and it is evening before your breath becomes quiet. # mood: 0=sad, you=closed
    ~ soul_do("cool")
    ~ trait("honest", 4)
    ~ log("Told {soul("name")} what you feel. {soul("He")} was not sure, and you walked home alone.")
+ ["What are you afraid of? You do not have to tell me."]
    {soul("name")} does tell you, haltingly, and with {soul("his")} eyes on the river. {soul_is("proud"): Once {soul("he")} trusted somebody, and that person told it as a funny story at every table.|{soul_is("loyal"): Once {soul("he")} promised somebody to wait, and {soul("he")} waited, and nobody came back.|Once there was somebody, and it ended in the middle of an ordinary day, and {soul("he")} had noticed nothing.}} You listen, and you do not say that you would be different. # mood: 0=sad, you=moved
    "It is not your burden," {soul("he")} says at the end. "No," you say, "but I can walk beside you while you carry it." {soul("He")} says nothing to that. Only on the way back {soul("he")} takes your hand for a moment, presses it hard, and lets it go again. # mood: 0=moved, you=warm
    ~ soul_do("warm")
    ~ soul_do("respect")
    ~ trait("humble", 4)
    ~ log("Told {soul("name")} what you feel, and learned what {soul("he")} is afraid of.")
- -> END

=== love_no ===
# id: love_no
# title: An Honest No
# trigger: soul
# cg: frost_ground
# kind: people
It is so cold that you can see your own words in the air. You have said what you feel, all of it, without looking for a back door. Now it is quiet between the firs, and {soul("name")} does not lower {soul("his")} eyes. You see the answer in them before {soul("he")} opens {soul("his")} mouth, and the cold reaches your heart. # mood: 0=sad, you=fear
{soul_is("alone"): "I walk my road alone, {given}," {soul("he")} says. "That is no wound, and nobody has broken my heart. I have always known it. There is a place in other people where such a thing grows. In me the Dao is in that place, and I am happy with it."|"I cannot give you what you are asking for," {soul("he")} says. "I have searched myself for it, honestly, because I would have liked to find it for you. But my heart is not where you are looking for it. The answer is no, {given}, and it would be wrong to let you hope."} # mood: 0=calm, you=shock
{
- soul_is("proud"):
    "I do not pity you," {soul("he")} adds. "I respect you far too much for that. What you have just done takes more courage than a duel." # mood: 0=calm, you=sad
- soul_is("humble"):
    Tears stand in {soul("his")} eyes. "Please do not believe that something is wrong with you," {soul("he")} says. "Nothing is wrong with you. Nothing at all." # mood: 0=weep, you=moved
- soul_is("hot"):
    "I would rather have cut off my own hand than say that to you!" {soul("he")} says, and {soul("he")} kicks at the frozen ground. # mood: 0=bitter, you=sad
- else:
    "I would like to keep you as a friend," {soul("he")} says. "But you must decide whether you can bear that. I will accept both." # mood: 0=moved, you=sad
}
You feel grief, and also a little shame, although you have done nothing of which you would have to be ashamed. Nobody has wronged you. A heart is not a gate that one can storm, and whoever tries it loses the friend as well. {soul("He")} has given you a clear answer, and it stands. What you do with it now is your own affair. # mood: 0=sad, you=think
+ [Bow, and thank {soul("him")} for the truth]
    "Thank you," you say, and you bow. It is hard to get up again, but you do it, and you look at {soul("him")}. "You could have let me wait for years. Many would have done that." {soul("name")} returns the bow in silence, and {soul("his")} face shows both relief and sorrow. # mood: 0=relief, you=resolve
    You go back through the snow, each on your own path. It hurts, and it goes on hurting for many days. But there is no poison in the wound. One morning you notice that you have meditated for a whole hour without thinking of it. # mood: 0=calm, you=calm
    ~ soul_do("refused")
    ~ soul_do("respect")
    ~ trait("righteous", 4)
    ~ dao(0.02)
    ~ log("Told {soul("name")} what you feel. The answer was no, and you thanked {soul("him")} for the truth.")
+ ["Then stay my friend. I only need a few weeks first."]
    "As long as you want," says {soul("name")}. {soul_is("hot"): "And if somebody makes a joke about it, send that person to me!"|"I will not come before you call me. And I will come when you do."} You nod, because you do not trust your voice, and then you walk away quickly between the firs. # mood: 0=moved, you=sad
    It takes longer than a few weeks. But then you sit together at an inn again, and at first you are both much too polite. Then somebody at the next table falls off his bench, and you both laugh at the same moment. You know then that you have not lost everything. # mood: 0=smile, you=relief
    ~ soul_do("refused")
    ~ soul_do("favour")
    ~ trait("loyal", 4)
    ~ dao(0.01)
    ~ log("Told {soul("name")} what you feel. The answer was no. You have kept your friend.")
+ [Go up into the mountains, and put all the pain into your training]
    You say only: "I have understood you." Then you go, and you do not stop at the last houses. You go on upwards until the trees grow small. There you draw your weapon, and you do not put it down again until you can no longer lift your arm. # mood: 0=sad, you=bitter
    On the third evening you have no tears left and no anger either. The Qi of the mountain flows into you, cold and clear, and it meets no resistance, for you have nothing left with which you could resist it. You have not forgotten anything. But you are stronger when you come down again. # mood: 0=calm, you=power
    ~ wait(3)
    ~ soul_do("refused")
    ~ insight(0.08)
    ~ trait("hot", 4)
    ~ log("{soul("name")} does not love you. You spent three days in the mountains, and came back stronger.")
+ [Turn around without a word, and leave {soul("him")} standing there]
    You cannot say anything. If you opened your mouth now, something would come out that you could never take back. So you turn around and go. "{given}," {soul("name")} says behind you, once and quite softly. Then {soul("he")} lets you go, for {soul("he")} respects that, too. # mood: 0=sad, you=bitter
    For weeks you take the other road whenever you see {soul("him")} from afar. {soul_is("proud"): {soul("He")} does not come after you, for that would be against {soul("his")} nature and also against yours.|Once {soul("he")} lifts a hand, and you pretend not to see it.} It is not noble. But nobody was shouted at, and nobody was asked twice, and the wound has time to close. # mood: 0=sad, you=closed
    ~ soul_do("refused")
    ~ soul_do("cool")
    ~ trait("proud", 4)
    ~ log("Told {soul("name")} what you feel. The answer was no, and you went without a word.")
- -> END

// ================================================================ Lovers: an elder, a wedding, a lamp far away
=== love_family ===
# id: love_family
# title: What Your Hands Say
# trigger: soul
# cg: jade_hall
# kind: people
The invitation was written on white paper: tea, at noon, with an elder of the {soul("sect")}. {soul("name")} walks beside you through the hall, and for the third time {soul("he")} straightens your collar. "She was the one who took me into the sect," {soul("he")} says in a low voice. "She has buried two husbands and four disciples. There is nobody else whose judgement I fear." # mood: 0=fear, you=surprise
An old woman is sitting at the end of the hall, and she does not get up. {realm < 3: She holds back her power, and still the air is so heavy that every step costs you strength.|You do not need to fear her power, and she knows it. All the same your mouth is dry, as it was before your first fight.} "So this is the one," she says. {sect == "": "A rogue cultivator. No house, no master, nobody who vouches for you."|{xuesha: "A red robe in my hall. Forty years ago I would have drawn my sword at the door."|"{sect}. We have buried people because of your sect, and you have buried some because of ours."}} # mood: 0=fear, you=resolve
She pushes the tea aside. "Everybody who ever wanted something from this house had beautiful words," she says. "I am tired of words. Show me your hands." # mood: 0=shock, you=surprise
{
- soul_is("hot"):
    {soul("name")} jumps up. "Elder, is that really necessary?" "Sit down," says the old woman, without looking at {soul("him")}, and {soul("he")} sits down. # mood: 0=angry, you=think
- soul_is("proud"):
    {soul("name")} lifts {soul("his")} chin. "Whatever you find in them, Elder," {soul("he")} says, "I have already seen it, and I am still sitting here." # mood: 0=proud, you=moved
- soul_is("humble"):
    {soul("name")} looks at the floor. Under the edge of the table {soul("his")} foot touches yours, and it stays there. # mood: 0=fear, you=warm
- else:
    {soul("name")} says nothing. But you see that {soul("he")} has stopped breathing. # mood: 0=fear, you=think
}
You look at your hands. There is the callus from your weapon, an old burn, a nail that has never grown straight again. And there is blood on them that nobody can see any more. She will see it. That is why she is asking. # mood: 0=calm, you=fear
+ [Lay both hands open before her, and hide nothing]
    Her fingers are dry and strong. She goes over every callus as if she were reading a book. "You have killed," she says. "Yes." "Do you sleep well?" "Not always," you say, and it is the truth. # mood: 0=fear, you=resolve
    "Good," says the old woman. "Beware of those who sleep well." She closes your hands and pushes the tea back to you. "Come at the New Year. Both of you." {soul_is("proud"): {soul("name")} inclines {soul("his")} head as if {soul("he")} had expected nothing else, and outside, behind the first corner, {soul("he")} has to hold on to the wall.|Outside, behind the first corner, {soul("name")} throws both arms around you.} # mood: 0=relief, you=relief
    ~ soul_do("warm")
    ~ soul_do("respect")
    ~ trait("honest", 5)
    ~ dao(0.01)
    ~ log("Laid your hands open before an elder of the {soul("sect")}, for the sake of {soul("name")}.")
+ [Take the pot, and pour the tea for her with both hands]
    You kneel down and pour as one pours for the elders of one's own family: with both hands, not too full, the handle turned towards her. The old woman watches the hands and not the tea. Not one drop falls beside the cup. # mood: 0=surprise, you=calm
    She drinks. She takes her time. "They are strong, and they can also be careful," she says. "One of the two is not enough." Then she looks at {soul("name")}, and for the first time her eyes are soft. "You may keep this one." {soul_is("hot"): "I would have done it anyway!" says {soul("name")}, and the old woman laughs.|{soul("name")} bows so deeply that nobody can see {soul("his")} face.} # mood: 0=joy, you=smile
    ~ soul_do("warm")
    ~ soul_do("respect")
    ~ trait("humble", 5)
    ~ log("Poured tea for an elder of the {soul("sect")}, and she gave you and {soul("name")} her blessing.")
+ ["Ask {soul("name")} about my hands. Nobody knows them better."]
    It is bold, and somebody at the wall draws in a sharp breath. The old woman raises her eyebrows. "Well?" she says. {soul("name")} turns red. Then {soul("he")} sits up straight. # mood: 0=shame, you=proud
    {soul_is("cunning"): "They have never taken anything from me without asking," {soul("he")} says. "You know how I count, Elder. I have counted."|{soul_is("calm"): "They are warm," {soul("he")} says simply. "Mine were always cold."|"When I was in need, they were there," {soul("he")} says. "I did not even have to call."}} The hall is very quiet. "Then I have no further questions," says the old woman, and she calls for fresh tea, and for the good cups. # mood: 0=moved, you=moved
    ~ soul_do("warmer")
    ~ trait("proud", 4)
    ~ log("Let {soul("name")} answer for you before an elder of the {soul("sect")}.")
+ {attr("dao_heart") >= 24} [Say nothing, and hold her gaze until the tea is cold (Dao Heart 24)]
    Her eyes go through you, cold and patient. She searches for greed and fear, and for the wish to use somebody. You let her search. You do not push back, and you do not look away. The steam above the cups grows thin and disappears. # mood: 0=fear, you=calm
    When she lowers her eyes at last, it is as if a mountain had been lifted from your shoulders, and something in your own heart has become clearer. "Clean enough," she says. {soul_is("humble"): {soul("name")} is weeping without a sound.|{soul("name")} has bitten {soul("his")} lip, and only now does {soul("he")} notice it.} "Take good care of each other. I have become too old for more funerals." # mood: 0=relief, you=power
    ~ soul_do("warm")
    ~ insight(0.05)
    ~ trait("calm", 5)
    ~ dao(0.02)
    ~ log("Held the gaze of an elder of the {soul("sect")} until the tea was cold. She found nothing to forbid.")
+ {attr("dao_heart") < 24} [§lock:Dao Heart 24§Say nothing, and hold her gaze until the tea is cold]
- -> END

=== love_wedding ===
# id: love_wedding
# title: One Cup, One Red String
# trigger: soul
# cg: ev_red_silk
# kind: people
Red paper is hanging from the eaves, and the maple in the yard is so red that nobody would have needed the paper. Only a few people have come. No matchmaker has bargained, and no bride-price has been paid. When cultivators marry, only two people are asked, and Heaven. # mood: 0=shy, you=moved
{soul("name")} is wearing red. You have seen {soul("him")} in dust, in rain and in anger, but you have never seen {soul("him")} like this. {soul_is("proud"): "Do not stare," {soul("he")} whispers. "Everybody is looking." "Everybody is looking at you," you whisper back, and for once {soul("he")} finds no answer.|{soul_is("humble"): "I still think that somebody will come and say that it was a mistake," {soul("he")} whispers. "Nobody is coming," you whisper back.|{soul_is("hot"): "I have been ready since before dawn!" {soul("he")} whispers, much too loudly, and the first row smiles.|{soul_is("cunning"): "For half a year I have looked for the catch in this," {soul("he")} whispers. "There is none. I would like to begin before I find one."|{soul("He")} says nothing. But {soul("his")} eyes are wet, and {soul("he")} does not hide it.}}}} # mood: 0=joy, you=warm
Everybody here knows what is at stake. Heaven hears this oath, and it holds for centuries if the two live that long. Whoever breaks it carries a crack in the Dao heart into the next tribulation. That is why the old man who leads the ceremony must first ask: "Do you come of your own free will?" "Of my own free will," says {soul("name")}, loudly and clearly. You say it, too, and your voice almost fails you. # mood: 0=resolve, you=resolve
You bow to Heaven and earth. You bow to those who gave you life and those who taught you, the living and the dead. Then you turn and bow to each other, and both of you remain down for one breath too long. You drink from one cup, half and half. The old man ties a red string around both your wrists. "And now say what you promise," he says. "Not what is written in the books. Say your own words." # mood: 0=moved, you=think
+ ["Whatever Heaven sends, I will not let you stand under it alone."]
    A tribulation strikes only the one for whom it is meant, and nobody can bear it for another. Everybody in the yard knows that. "Then I will stand beside the circle," you say, "as close as the lightning allows, until you come out of it." {soul("name")} presses your hand so hard that it hurts. # mood: 0=weep, you=resolve
    "And I will come out of it," {soul("he")} says. "Every time. Because you are standing there." {soul_is("loyal"): {soul("He")} says it like somebody who has never broken a promise.|Somewhere in the last row an old warrior is sobbing.} Then {soul("he")} kisses you, and the lanterns are lit, and from this evening on you are Dao companions. # mood: 0=resolve, you=joy
    ~ soul_do("spouse")
    ~ trait("loyal", 6)
    ~ dao(0.03)
    ~ log("Bowed three times with {soul("name")}. You promised that {soul("he")} will never stand alone under Heaven.")
+ ["There shall never be a lie between us. Not even a kind one."]
    A murmur goes through the rows, for the married people know how hard that is. {soul("name")} looks at you for a long time. {soul_is("cunning"): "You are asking a fish to live on dry land," {soul("he")} says. Then {soul("he")} takes a deep breath. "For you I will learn it. That was the first true word."|"Then I will begin at once," {soul("he")} says. "I am so happy that I am afraid. I have never been so afraid of losing something."} # mood: 0=moved, you=resolve
    "I am afraid, too," you say. Everybody hears it, and nobody laughs. Then you kiss each other, and the old man coughs, and the first jug is opened. Late in the evening somebody says that he has been to a hundred weddings, and that this was the first one at which he believed every word. # mood: 0=joy, you=joy
    ~ soul_do("spouse")
    ~ trait("honest", 6)
    ~ dao(0.03)
    ~ log("Bowed three times with {soul("name")}. You promised each other that there will be no lie between you.")
+ ["I do not promise you a thousand years. I promise you every morning that I am given."]
    It becomes very quiet, for all who are sitting here have buried somebody who had promised a thousand years. "Every morning," {soul("name")} repeats. {soul_is("hot"): "Even when I have shouted at you the evening before?" "Then above all," you say.|{soul_is("proud"): "I am not at my best in the morning," {soul("he")} says stiffly, and here and there somebody laughs.|"Then I will be awake early," {soul("he")} says, and tears run down {soul("his")} cheeks.}} # mood: 0=weep, you=warm
    "I promise you the evenings," {soul("he")} says. "Then the day belongs to us from both sides." You kiss each other, and the red string between your wrists swings in the wind. When the guests have gone, the two of you are still sitting on the steps, and neither of you is in a hurry. Dao companions have time. # mood: 0=joy, you=joy
    ~ soul_do("spouse")
    ~ trait("humble", 5)
    ~ dao(0.03)
    ~ log("Bowed three times with {soul("name")}. You promised {soul("him")} every morning that you are given.")
+ ["Whoever wants to harm you must first get past me."]
    You did not say it loudly, but the cups on the tables ring, for your Qi has said it with you. Several guests put their hands on their chests. Nobody here doubts that you mean it. # mood: 0=awe, you=power
    {soul("name")} lifts {soul("his")} chin. "And whoever wants to harm you must first get past me," {soul("he")} answers. {soul_is("calm"): {soul("His")} voice is as quiet as always, and that is why a cold shiver runs down everybody's back.|"I pity the fool who tries it with both of us!"} "So nobody gets past anybody," says the old man dryly, "and I may finally drink." Laughter breaks out, and in the middle of it you kiss each other. # mood: 0=proud, you=laugh
    ~ soul_do("spouse")
    ~ trait("proud", 5)
    ~ dao(0.02)
    ~ log("Bowed three times with {soul("name")}. Whoever wants to harm one of you must get past the other.")
- -> END

=== love_far ===
# id: love_far
# title: The Second Lamp
# trigger: soul
# cg: room_night
# kind: people
There are two lamps on your table, and you only ever light one of them. The other one belongs to {soul("name")}, and dust is lying on it. {soul("He")} has been far away for more than three hundred days. This evening a courier has brought a letter, and the paper is worn thin at the folds. # mood: 0=sad, you=surprise
{
- soul_is("proud"):
    "I am well," it says. "There is no reason to worry about me. I have won two duels, and the food here is terrible. I am only writing because there was still some ink left." At the very bottom, much smaller, there is one more line: "I am counting the days. Do not tell anybody." # mood: 0=proud, you=smile
- soul_is("humble"):
    "I do not want to disturb you," it says. "You surely have a great deal to do. If you have found somebody in the meantime who is nearer to you, I would understand it." The next line is crossed out, and below it stands: "No. I would not understand it. Please wait for me." # mood: 0=shy, you=moved
- soul_is("cunning"):
    "I have already written you three letters and burned all three," it says. "They were very witty. This one is not witty. I miss you. That is the whole letter." # mood: 0=shame, you=moved
- soul_is("hot"):
    "When will you come?" it says in letters as large as a thumb. "Or shall I come? I cannot stand it! Yesterday I climbed the highest mountain here and shouted your name. Did you hear it?" # mood: 0=resolve, you=smile
- else:
    "The plums were ripe here, and I picked two of them," it says. "I had already sat down when I noticed that I had picked two. I ate the second one for you. It was very sweet." # mood: 0=warm, you=moved
}
You read it three times. Then you hold the paper against the light, in case something else is written there. The longing sits in your chest like a stone, and it does not become lighter when you breathe out. # mood: 0=sad, you=sad
A year is nothing, the elders say, for somebody who can live for centuries. But you have seen how such things end. Nobody does anything wrong. The letters become shorter, and then they become rarer, and one day two people stand before each other and have to think about what they should say. That is what you are afraid of, more than of any rival. # mood: 0=calm, you=fear
+ [Fetch paper, and write until the oil is used up]
    You write about everything: the new crack in the wall, the quarrel of the neighbours, the breath technique that does not want to succeed. You write how quiet it is in the evening. You write one sentence that makes you blush, and you leave it in. # mood: 0=warm, you=shy
    When the lamp goes out, it is almost morning, and there are eleven pages. The courier weighs the bundle in his hand and wants double the price. {soul_is("proud"): You know that {soul("name")} will say it was far too long, and that {soul("he")} will read it every evening.|You see before you how {soul("name")} opens it, and for the first time in weeks your chest feels light.} # mood: 0=smile, you=smile
    ~ soul_do("warmer")
    ~ trait("loyal", 4)
    ~ log("Wrote eleven pages to {soul("name")} in one night, and left nothing out.")
+ [Wipe the dust from the second lamp, and light it]
    You write only a few lines: "Every evening at the hour of the dog I will light your lamp. Light one for me at the same hour. Then we will be sitting at one table." You send the letter off that same night. # mood: 0=moved, you=resolve
    From then on two lamps burn in your room. You do not know when the letter arrives, or whether it arrives at all. But on the twenty-third evening, just as you put the flame to the wick, your heart becomes so warm that you have to sit down. You look at the empty seat across from you, and you smile at it. # mood: 0=warm, you=moved
    ~ soul_do("warmer")
    ~ trait("calm", 4)
    ~ dao(0.01)
    ~ log("Every evening you light a second lamp, for {soul("name")}, who is far away.")
+ ["I am angry that you are not here." Write that, and send it off]
    You press so hard that the brush splays. You write that you are proud of {soul("him")}, and that you could smash the furniture. Both are true. Then you give the letter to the courier before you can think better of it, and you lie awake for three nights. # mood: 0=surprise, you=angry
    The answer comes sooner than you had hoped, and it is short. {soul_is("proud"): "Good," it says. "I had begun to fear that only I was angry."|{soul_is("humble"): "I did not know that anybody could be so angry because of me," it says. "I have read it ten times. Thank you."|"So am I!" it says. "At myself, at the road, at every li of it. Stay angry until I am there."}} You laugh until your eyes are wet. # mood: 0=laugh, you=laugh
    ~ soul_do("warm")
    ~ trait("honest", 5)
    ~ log("Wrote to {soul("name")} that you are angry about every day without {soul("him")}. It did you both good.")
+ [Put the letter in the drawer with the others, and go to train]
    Longing does not make anybody stronger, you tell yourself. You go out into the yard and train until your arms are heavy, and your Qi obeys you well tonight. When you come back in, it is so late that it is no longer worth lighting a lamp. # mood: 0=sad, you=cold
    You want to answer tomorrow. Tomorrow a messenger comes, and the day after that there is something else. When you open the drawer again, half a month has passed, and you no longer know how you wanted to begin. Shame rises in you, and you push the drawer shut. # mood: 0=sad, you=shame
    ~ soul_do("cool")
    ~ insight(0.06)
    ~ trait("free", 3)
    ~ log("{soul("name")} wrote to you from far away. The letter is lying in a drawer.")
- -> END

// ================================================================ What threatens it: a rumour, a rival, a wound, a word too many
=== love_other ===
# id: love_other
# title: Is It True?
# trigger: soul
# cg: ev_tavern_gossip
# kind: people
{soul("name")} is already sitting at the table by the window when you come in, and {soul("he")} does not get up. Two cups are standing there, and both are still full. "Three days ago two merchants were telling a story at the next table," {soul("he")} says. "They laughed a great deal. They did not know who I was. It was a story about you and {soul("other")}." {soul("His")} voice is calm. But {soul("his")} fingers are white around the cup. # mood: 0=cold, you=shock
{soul_is("spouse"): You have bowed three times with this person before Heaven and shared one cup.|You are lovers. No oath binds you, but you have never spoken about it either, and you knew very well why you did not.} The blood shoots into your face. It is true. You love {soul("other")}, and you love the person who is sitting in front of you. You have known for a long time that this hour would come. # mood: 0=sad, you=shame
{
- soul_is("shares"):
    "I did not come to forbid you anything," {soul("he")} says. "My heart has never been a cage, neither for me nor for others. But I had to learn it from strangers, over their wine, and that is what hurts. So now I am asking you, {given}. Is it true?" # mood: 0=sad, you=shame
- soul_is("loyal"):
    "For me there was only ever one," {soul("he")} says, and now {soul("his")} voice breaks. "I do not say that as a reproach. It is simply how I am. Is it true, {given}?" # mood: 0=weep, you=shame
- soul_is("hot"):
    {soul("He")} strikes the table so hard that both cups fall over. "Is it true?" {soul("he")} shouts, and the whole room falls silent. "Say no! If you say no, I will believe you!" # mood: 0=rage, you=fear
- soul_is("proud"):
    "I sat there and paid for my tea, and nobody noticed anything," {soul("he")} says. "You have made me into somebody about whom people laugh. I want to hear it from you. Is it true?" # mood: 0=bitter, you=shame
- soul_is("cunning"):
    "I have already asked in two other places," {soul("he")} says. "I know what I know. Now I only want to see whether you will lie to me. Is it true?" # mood: 0=doubt, you=fear
- else:
    "I could have asked others," {soul("he")} says. "I did not want to. I want to hear it from you, whatever it is. Is it true?" # mood: 0=sad, you=shame
}
The tea is steaming between you. Whatever you say now, three people will have to live with it. # mood: 0=fear, you=think
+ ["Yes, it is true. I love you both, and I should have told you myself."]
    { soul_is("shares"):
        {soul("name")} closes {soul("his")} eyes, and {soul("his")} shoulders sink. "There it is," {soul("he")} says. "Was that so difficult?" "Yes," you say, and {soul("he")} almost smiles. "I am not afraid of {soul("other")}," {soul("he")} says. "I am afraid of being the last to know. Promise me that this was the last time." You promise it, and you mean it. # mood: 0=relief, you=relief
        "Then invite {soul("other")} to tea," {soul("he")} says after a while. "All three of us, at one table, and nobody whispers." It will not be easy, and you both know that. But {soul("he")} drinks from the cup, and {soul("he")} pushes the other one across to you. # mood: 0=smile, you=moved
        ~ soul_do("warm")
    - else:
        {soul("name")} nods slowly, several times, as if {soul("he")} had to count something. "Thank you for not lying to me," {soul("he")} says. {soul_is("hot"): The anger has gone from {soul("his")} face, and only pain is left there.|{soul("He")} tries to lift the cup, and puts it down again.} "I do not know whether I can live with it. I cannot tell you that tonight, and you must not ask me." # mood: 0=sad, you=shame
        {soul("He")} puts on {soul("his")} cloak, and at the door {soul("he")} stops for a moment without turning around. Then {soul("he")} is gone. You remain sitting before two full cups. You have told the truth, and you have told it much too late. # mood: 0=closed, you=sad
        ~ soul_do("cold")
    }
    ~ soul_do("told")
    ~ trait("honest", 6)
    ~ dao(0.01)
    ~ log("{soul("name")} asked you about {soul("other")}, and you told the truth.")
+ ["No. People talk when they are bored." Lie to {soul("him")}]
    ~ love_told = not soul_is("cunning") and chance(0.6)
    { love_told:
        {soul("name")} looks into your eyes for a long time. Then {soul("he")} breathes out, and {soul("his")} whole face becomes soft with relief. "I knew it," {soul("he")} says. "Forgive me. I should not have listened to such people at all." {soul("He")} takes your hand across the table, and {soul("his")} hand is warm. # mood: 0=relief, you=shame
        You smile, and you feel sick. {soul("He")} tells you about {soul("his")} day, and you nod in the right places. From now on you will have to remember what you have said here, every word of it, and a lie that is believed is heavier than one that is found out. # mood: 0=warm, you=hollow
        ~ soul_do("cool")
    - else:
        {soul("name")} does not answer. Then {soul("he")} lays something on the table: a hairpin, and you know it, for {soul("other")} was wearing it when you last saw each other. "It was brought to me yesterday, so that I might give it back to you," {soul("he")} says very quietly. "I wanted to give you the chance to tell me yourself." # mood: 0=cold, you=shock
        {soul("He")} gets up. "I could perhaps have forgiven you for {soul("other")}," {soul("he")} says. "I do not know how I am to forgive you for this." The whole room is looking at you as the door closes, and your face burns. # mood: 0=bitter, you=shame
        ~ soul_do("cold")
        ~ soul_do("betrayal")
    }
    ~ soul_do("told")
    ~ trait("cunning", 6)
    ~ dao(-0.03)
    ~ log("{soul("name")} asked you about {soul("other")}, and you lied.")
+ ["It was true. I will end it with {soul("other")} today, and I will say it to {soul("other_his")} face."]
    {soul_is("shares"): "I have not asked that of you," says {soul("name")}, startled. "I know," you say. "But my heart does not have room for two. I have noticed that now."|{soul("name")} says nothing. But {soul("he")} has begun to weep without a sound.} You go at once. # mood: 0=shock, you=resolve
    There is no good way to say such a thing. {soul("other")} listens to you to the end. "So you have only become honest today," {soul("other_he")} says, and then {soul("other_he")} asks you to go. When you come back, it is dark, and {soul("name")} is still sitting at the window. {soul("He")} sees in your face how it was, and {soul("he")} moves {soul("his")} chair a little closer to yours. # mood: 0=moved, you=sad
    ~ soul_do("warm")
    ~ soul_do("told")
    ~ soul_do("other_part")
    ~ trait("loyal", 5)
    ~ log("{soul("name")} asked you about {soul("other")}. You told the truth, and ended it with {soul("other")} the same day.")
+ ["It is true, and my heart has chosen. I am sorry. I have to let you go."]
    The words are out, and you see how they strike {soul("him")}. {soul_is("proud") or soul_is("hot"): "You have to let me go?" says {soul("name")}, and {soul("he")} gets up so suddenly that the chair falls over. "You let me go long ago! You only did not have the courage to tell me!"|"I thought so when I saw the merchants laughing," says {soul("name")}. {soul("He")} sits there quite still. "I had only hoped to be wrong."} # mood: 0=shock, you=shame
    {soul_is("proud") or soul_is("hot"): {soul("He")} throws a coin on the table for the tea, for {soul("he")} does not want to owe you anything, not even that.|"Do not say anything more," {soul("he")} asks. "Let me keep the good days as they were." {soul("He")} lays {soul("his")} hand on your shoulder for one breath as {soul("he")} passes you.} Then you are alone, and for a long time you cannot get up. # mood: 0=sad, you=weep
    ~ soul_do("told")
    { soul_is("proud") or soul_is("hot"):
        ~ soul_do("part")
    - else:
        ~ soul_do("part_friends")
    }
    ~ trait("honest", 3)
    ~ dao(-0.01)
    ~ log("{soul("name")} asked you about {soul("other")}. You told the truth, and it was the end for the two of you.")
- -> END

=== love_rival ===
# id: love_rival
# title: The Other Suitor
# trigger: soul
# cg: ev_city_market
# kind: people
First it was a poem. Then it was a sword from the far east, and yesterday it was a crane of white jade. Somebody is sending presents to {soul("name")}, and the name on the ribbon is always the same: {soul("other")}. Today you finally see {soul("other_him")}. {soul("other_He")} is standing in the middle of the market in front of {soul("name")}, in {soul("other_his")} best robe, and people have stopped to listen. # mood: 0=surprise, 1=proud, you=surprise
"I say it openly, for I am no thief," says {soul("other")}, and {soul("other_he")} looks past {soul("name")} directly at you. "I love {soul("name")}. {soul_is("lover"): I know that there is somebody already. But I see no red string on any wrist.|I know that I am not the only one who comes to this door. But nobody has been chosen yet.} As long as that is so, I will ask." "Is that the other one?" somebody whispers behind you. "Now there will be blood!" "Which of the two would you take?" # mood: 0=shock, 1=resolve, you=doubt
Jealousy shoots up into your throat, hot and bitter. You had not known that it could be so strong. What if {soul("other_he")} can give {soul("name")} more than you can? What if you have waited too long with something? # mood: 0=doubt, 1=calm, you=fear
{
- soul_is("proud"):
    "Am I a horse, that you two are standing here and bidding for me?" asks {soul("name")}, and it becomes very quiet at the nearest stalls. # mood: 0=cold, 1=shame, you=shame
- soul_is("humble"):
    "Please, not here," says {soul("name")}. {soul("His")} face is burning, and {soul("he")} is holding the jade crane as if {soul("he")} wanted to give it back and did not know how. # mood: 0=shame, 1=doubt, you=moved
- soul_is("cunning"):
    "The crane has a crack under the left wing," says {soul("name")} in a friendly voice. "I did not want to mention it. But if we are speaking so openly today, then let us speak openly." # mood: 0=sneer, 1=shame, you=surprise
- soul_is("hot"):
    "Are you two out of your minds?" cries {soul("name")}. "Everybody is looking!" But {soul("he")} is trembling, and you cannot tell whether it is with anger. # mood: 0=angry, 1=surprise, you=doubt
- else:
    "Everybody here is telling me what they want," says {soul("name")} quietly. "Nobody has asked me yet." And you are both silent, because it is true. # mood: 0=sad, 1=shame, you=shame
}
+ ["Then the two of us will settle it. By the rules, until one of us is on the ground."]
    {soul("other")} bows at once, as if {soul("other_he")} had only been waiting for this, and the crowd draws back to the walls. "If you two fight, then you fight for yourselves," says {soul("name")}, very clearly. "Not for me. I am no prize, and nobody will win me here." Neither of you has listened properly. # mood: 0=angry, 1=resolve, you=resolve
    ~ trait("hot", 4)
    ~ soul_do("rival_foe")
    You step into the free space, and across from you a weapon leaves its sheath. # fight: soul_duel # mood: 0=angry, 1=threat, you=resolve
    -> love_rival_after
+ ["It is not for the two of us to decide. {soul("name")}, what do you want?"]
    It costs you something to say it, for you are afraid of the answer. {soul("name")} turns to you, and in front of all these people {soul("his")} face becomes soft. "You are the first one today who has asked," {soul("he")} says. Then {soul("he")} gives the crane back to {soul("other")}, with both hands and with a bow. "It is beautiful," {soul("he")} says. "But I would not have been happy with it." # mood: 0=moved, 1=sad, you=fear
    {soul_is("lover"): "I have already chosen," {soul("he")} says, and {soul("he")} takes your arm.|"I would like to finish our walk," {soul("he")} says to you, and {soul("he")} turns red.} {soul("other")} has turned pale. But {soul("other_he")} bows to both of you, and {soul("other_he")} does it properly, and you feel respect for {soul("other_him")}. # mood: 0=warm, 1=sad, you=joy
    ~ soul_do("warmer")
    ~ soul_do("other_respect")
    ~ trait("righteous", 4)
    ~ log("{soul("other")} courted {soul("name")} before the whole market. You asked {soul("name")} what {soul("he")} wanted.")
+ [Invite {soul("other")} to a jug of wine, as one who loves the same person]
    {soul("other")} thinks that it is a trap. All the same {soul("other_he")} comes with you. After the second cup {soul("other_he")} tells you how {soul("other_he")} met {soul("name")}, and after the fourth you notice that you like {soul("other_him")}, and that annoys you. "If I lose," {soul("other_he")} says, "then I would like to lose to somebody like you." # mood: 0=surprise, 1=smile, you=smile
    When you both come out of the inn, {soul("name")} is leaning against the wall with crossed arms. "Have you finished?" {soul("he")} asks. {soul_is("calm"): "Then I can tell you what I decided hours ago."|"It would have been easier to ask me!"} And {soul("he")} takes you by the sleeve, and not {soul("other")}. # mood: 0=smile, 1=sad, you=relief
    ~ soul_do("warm")
    ~ soul_do("other_favour")
    ~ trait("calm", 4)
    ~ log("Drank a jug of wine with {soul("other")}, who also loves {soul("name")}.")
+ ["If you are happier with {soul("other")}, I will not stand in your way." Step back]
    You mean it nobly. You see at once that it does not arrive nobly. "You are giving me away?" says {soul("name")}. {soul_is("proud") or soul_is("hot"): {soul("His")} eyes are flashing with anger. "I do not belong to you! You cannot give me to anybody!"|Something goes out in {soul("his")} face. "I would have liked it better if you had been a little angry," {soul("he")} says.} # mood: 0=hurt, 1=surprise, you=shock
    {soul("other")} looks from one of you to the other and is wise enough to be silent. {soul("name")} puts the crane on the edge of the fountain and leaves both of you standing there. The crowd breaks up. You remain with the bitter feeling that you have lost a fight that you did not even begin. # mood: 0=sad, 1=doubt, you=shame
    ~ soul_do("cool")
    ~ trait("humble", 4)
    ~ log("{soul("other")} courted {soul("name")} before the whole market, and you stepped back. It was the wrong step.")
- -> END

=== love_rival_after ===
{
- won:
    {soul("other")} is sitting in the dust and holding {soul("other_his")} arm, and there is no anger in {soul("other_his")} eyes, only disappointment. The crowd cheers. You look around for {soul("name")}. {soul("He")} is standing at the edge, and {soul("he")} is not cheering. # mood: 0=cold, 1=hurt, you=proud
    { soul_is("hot"):
        "That was the most stupid thing I have ever seen!" {soul("he")} shouts at you, and {soul("he")} pulls your sleeve up to look at the cut. {soul("His")} hands are shaking. "Do you know that I could not breathe?" {soul("He")} binds the wound much too tightly, and {soul("he")} does not let go of your hand afterwards. # mood: 0=angry, 1=sad, you=smile
        ~ soul_do("warm")
    - else:
        "Congratulations," {soul("he")} says. "You have defeated somebody who once wrote me a poem." {soul("He")} kneels down beside {soul("other")} and looks at the arm, and only then does {soul("he")} come to you. "I would have chosen you this morning," {soul("he")} says quietly. "Without all this. Think about that." # mood: 0=sad, 1=surprise, you=shame
        ~ soul_do("cool")
    }
    ~ insight(0.03)
    ~ log("Defeated {soul("other")} in a duel in the market. {soul("name")} was no prize, and told you so.")
- else:
    You are lying on your back, and the sky is turning above the roofs. Somewhere people are cheering, but not for you. Then a face comes between you and the sky, and it is not the face of {soul("other")}. # mood: 0=fear, 1=proud, you=hurt
    "Can you hear me?" asks {soul("name")}. {soul_is("proud"): "Good. Then hear that you are an idiot."|"Do not get up yet. Please."} {soul("He")} has laid your head on {soul("his")} cloak. {soul("other")} is standing there with the weapon in {soul("other_his")} hand and has won, and nobody is looking at {soul("other_him")}. You see that {soul("other_he")} understands it at the same moment as you. "I wish you both well," {soul("other_he")} says at last, and {soul("other_he")} goes. # mood: 0=moved, 1=sad, you=moved
    ~ soul_do("warm")
    ~ trait("humble", 3)
    ~ log("Lost a duel against {soul("other")} in the market. {soul("name")} knelt down beside you, and not beside {soul("other")}.")
}
- -> END

=== love_danger ===
# id: love_danger
# title: The Bowl of Medicine
# trigger: soul
# cg: room_night
# kind: people
{ soul_is("hurt"):
    -> love_danger_them
- else:
    -> love_danger_you
}

=== love_danger_them ===
You ran the whole way. When you push the door open, {soul("name")} is lying on the bed, and {soul("his")} face is as white as the wall behind it. The physician is washing his hands. "The meridians around the heart are torn," he says in a low voice. "If the fever breaks tonight, {soul("he")} will live. If it does not break, you should be here." # mood: 0=pain, you=shock
You have seen wounds before. You have had some yourself, and you laughed about them afterwards. This is different. Your knees become weak, and you have to hold on to the doorpost. You think of everything that you wanted to say to {soul("him")} one day, when there would be more time. # mood: 0=closed, you=fear
{
- soul_is("proud"):
    "Do not look at me like that," whispers {soul("name")}. "I have had worse." It is a lie. {soul("His")} hand wanders over the blanket and searches, until you take it. # mood: 0=pain, you=moved
- soul_is("humble"):
    "I am sorry," whispers {soul("name")}. "You surely had something important to do today." # mood: 0=hurt, you=weep
- soul_is("hot"):
    {soul("name")} tries to sit up. "My weapon. Where is it? I must..." Then the pain throws {soul("him")} back into the pillows, and {soul("he")} groans through {soul("his")} teeth. # mood: 0=pain, you=fear
- soul_is("cunning"):
    {soul("name")} looks at you through half-closed eyes. "You are smiling too much," {soul("he")} whispers. "So it is bad." # mood: 0=hurt, you=shock
- else:
    {soul("name")} opens {soul("his")} eyes. "You are here," {soul("he")} says, and {soul("he")} closes them again, as if that were enough. # mood: 0=relief, you=moved
}
On the table stands a bowl, black and steaming. "Every two hours, warm, and to the last drop," says the physician. "It is bitter, and {soul("he")} will not want it. Somebody has to stay awake." "I will stay awake," you say, before he has finished. # mood: 0=hurt, you=resolve
+ {soul_can("pill")} [Break the wax of your Meridian Healing Pill, and lay it on {soul("his")} tongue]
    The physician stares at the pill. "Do you know what that is worth?" he asks. "Do you know what {soul("he")} is worth?" you ask back, and he is silent. For three breaths nothing happens. Then you feel the warmth run through the cold hand in yours, from the fingertips up to the heart. # mood: 0=pain, you=resolve
    Colour comes back into {soul("his")} face. "That was the good one," {soul("name")} murmurs. "You were saving it for yourself." "Be quiet," you say, and your voice breaks. {soul_is("proud"): "I will pay it back to you," {soul("he")} whispers. "By growing old with me," you say.|{soul("He")} is quiet, and {soul("he")} sleeps with your hand in {soul("his")} own, and {soul("his")} breath is deep and regular.} # mood: 0=relief, you=relief
    ~ soul_do("heal")
    ~ soul_do("warmer")
    ~ trait("loyal", 5)
    ~ log("{soul("name")} was near death. You gave {soul("him")} your Meridian Healing Pill, and {soul("he")} lived.")
+ {not soul_can("pill")} [§lock:a Meridian Healing Pill§Break the wax of the pill, and lay it on {soul("his")} tongue]
+ [Stay awake, and give {soul("him")} the medicine every two hours until morning]
    At midnight {soul("he")} pushes the bowl away. At the second hour {soul("he")} calls you by the name of somebody who has been dead for a long time. At the fourth hour you hold {soul("his")} head and count the swallows aloud, and {soul("he")} drinks because you are counting. You talk to {soul("him")} the whole time. # mood: 0=pain, you=tired
    Shortly before sunrise the sweat breaks out on {soul("his")} forehead, and the fever goes. {soul_is("hot"): "You talk a great deal," {soul("he")} whispers. "Go on."|"You are still here," {soul("he")} whispers. It is not a question.} You put the bowl on the floor and lay your forehead on the edge of the bed, and then you weep, because now you are allowed to. # mood: 0=relief, you=weep
    ~ wait(1)
    ~ soul_do("warmer")
    ~ soul_do("favour")
    ~ trait("loyal", 5)
    ~ log("Sat beside the bed of {soul("name")} with a bowl of medicine until the fever broke.")
+ [Lay your palms on {soul("his")} back, and lead your own Qi into the torn meridians]
    "That is madness," says the physician. "If you lose the rhythm once, I will have two of you lying here." You have already closed your eyes. It is as if you were walking through a house after an earthquake, with a small lamp, from room to room. It costs strength, and you give it. # mood: 0=pain, you=closed
    When you take your hands away, it is day, and there is blood on your lips. {soul("name")} is breathing. {soul_is("calm"): "I felt you," {soul("he")} says quietly. "The whole time. You were very careful."|"You fool," {soul("he")} says weakly, and {soul("he")} lifts {soul("his")} hand and wipes the blood from your chin.} Neither of you will be able to fight for some time. You do not mind that at all. # mood: 0=moved, you=hurt
    ~ injure(20)
    ~ soul_do("warmer")
    ~ soul_do("rescue")
    ~ insight(0.04)
    ~ trait("righteous", 5)
    ~ log("Led your own Qi through the torn meridians of {soul("name")} for a whole night.")
+ ["Who did this to you? Tell me the name!"]
    You do not recognise your own voice. The cups on the table begin to tremble, and the physician backs away to the wall. "No name," says {soul("name")} with an effort. "Not tonight." "Tell me!" "If you go now," {soul("he")} says, "then I will be lying here alone." # mood: 0=fear, you=rage
    It strikes you harder than a blow. You stand there with clenched fists, and the anger has nowhere to go. {soul_is("ruthless"): "I will do it myself when I am well again," {soul("he")} adds. "You may watch."|"Please," {soul("he")} adds.} You sit down. You take the bowl. But your thoughts are out there on some road, and {soul("he")} notices it every time {soul("he")} looks at you. # mood: 0=sad, you=bitter
    ~ soul_do("warm")
    ~ trait("hot", 5)
    ~ dao(-0.01)
    ~ log("{soul("name")} was near death, and refused to tell you who had done it.")
- -> END

=== love_danger_you ===
You wake up because two people are quarrelling in whispers. "Every two hours, I said." "I know what you said! I have not slept because of what you said!" You know the second voice. You want to say something, and a pain in your chest takes away your breath. Then you remember the fight, and how the ground came towards you. # mood: 0=angry, you=pain
The physician goes out. {soul("name")} is sitting beside your bed with a steaming bowl in both hands. {soul("His")} robe is creased, and there are dark shadows under {soul("his")} eyes. {soul("He")} must have been sitting there for days. When {soul("he")} sees that your eyes are open, the bowl begins to tremble so much that the black medicine runs over {soul("his")} fingers. # mood: 0=shock, you=surprise
{
- soul_is("proud"):
    "You look terrible," {soul("he")} says angrily, and then {soul("his")} voice breaks. "Do you have any idea what you look like?" # mood: 0=bitter, you=shame
- soul_is("humble"):
    "I did not know whether you wanted me here," {soul("he")} says. "I simply stayed. Nobody sent me away." # mood: 0=shy, you=moved
- soul_is("hot"):
    "If you ever do that again, I will kill you myself!" {soul("he")} shouts. Then {soul("he")} presses {soul("his")} sleeve against {soul("his")} eyes, and {soul("his")} shoulders shake. # mood: 0=weep, you=shame
- soul_is("cunning"):
    "I told the physician that you are the heir of a very rich clan," {soul("he")} whispers. "He is making a great effort. Please do not contradict me." {soul("He")} smiles, and at the same time tears run down {soul("his")} face. # mood: 0=weep, you=smile
- else:
    "You are awake," {soul("he")} says. Then for a while {soul("he")} says nothing more, because {soul("his")} voice does not obey {soul("him")}. # mood: 0=moved, you=moved
}
You have looked death in the face, and it did not frighten you very much. The face that you are seeing now frightens you far more. You had not known that somebody could be so afraid for you. "Drink," says {soul("name")}, and {soul("he")} holds the bowl to your lips. "All of it." # mood: 0=resolve, you=moved
+ ["I was afraid. Not of dying. I was afraid of not seeing you again."]
    {soul("name")} puts the bowl down very slowly. You have never said such a thing to {soul("him")}, not like this, without a smile and without a way back. {soul_is("calm"): {soul("He")} takes your hand and holds it against {soul("his")} cheek, and that is all, and it is more than enough.|"Then do not go where I cannot see you," {soul("he")} says, and {soul("he")} lays {soul("his")} forehead on your hand.} # mood: 0=weep, you=weep
    The rain is running down the window. You feel how {soul("his")} breath slowly becomes calm, and yours becomes calm with it. "You still have to drink it," {soul("he")} says at last into the blanket. You laugh, and it hurts terribly, and you drink. # mood: 0=smile, you=laugh
    ~ soul_do("warmer")
    ~ trait("honest", 5)
    ~ log("Woke up badly wounded, and told {soul("name")} what you had been afraid of.")
+ [Drink the whole bowl, and fall asleep while {soul("he")} keeps watch]
    It is the bitterest thing that you have ever tasted. You drink it to the last drop, because {soul("he")} is watching you as if {soul("his")} own life were in the bowl. "Good," {soul("he")} says, and {soul("he")} wipes your mouth. Nobody has done that for you for a very long time, and you find that you are not ashamed of it. # mood: 0=relief, you=shy
    You have never slept well when somebody else was in the room. A cultivator does not do that. Now you close your eyes, and you hear {soul("him")} turn a page, and you sink. {soul_is("loyal"): Whenever you wake up, on that day and in that night, {soul("he")} is sitting there.|When you wake up again, {soul("he")} has fallen asleep, too, with one hand on your blanket.} # mood: 0=warm, you=relief
    ~ soul_do("warm")
    ~ trait("humble", 5)
    ~ dao(0.02)
    ~ log("Lay badly wounded, and slept while {soul("name")} kept watch.")
+ ["I have to get up. My enemies will not wait until I am healthy again."]
    You throw back the blanket. "Lie down!" says {soul("name")}. You put your feet on the floor, and you even manage three steps. Then something tears under the bandage, and the floor comes towards you. {soul("He")} catches you before you strike it. # mood: 0=shock, you=pain
    {soul_is("hot"): "Then go!" {soul("he")} shouts, with your blood on {soul("his")} hands. "Go out there and die! But do not ask me to watch it!"|{soul("He")} lifts you back onto the bed without a word. {soul("His")} mouth is a thin line. "I am not enough of a reason for you to stay lying down," {soul("he")} says then. "Good. Now I know it."} You want to contradict {soul("him")}, and you do not have the breath for it. # mood: 0=bitter, you=shame
    ~ injure(80)
    ~ soul_do("cool")
    ~ trait("proud", 4)
    ~ log("Wanted to get up too early, against the word of {soul("name")}, and tore the wound open.")
+ ["How long have you been awake? Sleep now. I will keep watch over you."]
    "You?" {soul("he")} says. "You cannot even hold a spoon." But {soul("he")} is swaying on the chair. You move your hand to the edge of the bed, with the palm upwards. {soul("He")} lays {soul("his")} head on it, only for a moment, as {soul("he")} says, and in the next breath {soul("he")} is asleep. # mood: 0=tired, you=warm
    You lie there quite still. After an hour you can no longer feel your arm, and you do not move it. You look at the tired face, at the small scar on the temple and the line of worry beside the mouth, and you think that this is what you came back for. # mood: 0=closed, you=moved
    ~ soul_do("warmer")
    ~ trait("righteous", 4)
    ~ log("Lay badly wounded, and kept watch over the sleep of {soul("name")}.")
- -> END

=== love_quarrel ===
# id: love_quarrel
# title: A Broken Bowl
# trigger: soul
# cg: room_day
# kind: people
The bowl strikes the floor and breaks into five pieces. Nobody has thrown it. It was standing between you, and you both hit the table at the same moment. Now you stare at the shards. It was the blue bowl from the market, the first thing that the two of you ever bought together. # mood: 0=shock, you=shock
It began with something small: you came back two days later than you had said, and you had sent no word. But it has long since stopped being about the two days. # mood: 0=angry, you=bitter
{
- soul_is("hot"):
    "You never say anything!" shouts {soul("name")}. "I always have to guess! I would rather have ten quarrels a day than this silence of yours!" # mood: 0=rage, you=angry
- soul_is("proud"):
    "For two evenings I sat here with a lamp and waited," says {soul("name")}. "Like a servant. I do not wait for anybody, {given}. I did it for you, and you did not even notice it." # mood: 0=cold, you=shame
- soul_is("humble"):
    "I always say that it does not matter," says {soul("name")}, and {soul("his")} voice trembles. "I say it every time. It does matter. I am important, too." # mood: 0=weep, you=shock
- soul_is("cunning"):
    "Do you want to know what I did in those two days?" asks {soul("name")}. "I prepared myself for the message that you are dead. I am good at preparing myself. I hate it." # mood: 0=bitter, you=shame
- soul_is("calm"):
    "I do not want to shout," says {soul("name")} quietly. "But you decide everything alone, the big things and the small ones, and I hear of it afterwards. I am not a guest in your life." # mood: 0=cold, you=angry
- else:
    "It was only one line that you would have had to write," says {soul("name")}. "One single line. Was I not worth one line to you?" # mood: 0=sad, you=shame
}
You feel anger, because half of it is unjust, and shame, because the other half is true. You two are made of different stuff. What is self-evident for the one, the other must first learn, and today neither of you wants to learn anything. A sentence is already lying on your tongue. It is sharp, and it would hit its mark. # mood: 0=angry, you=think
+ [Kneel down, and begin to gather up the shards]
    For a while one hears only the clinking. Then {soul("name")} kneels down, too. You both reach for the same piece, and {soul("he")} cuts {soul("his")} finger on it. "Show me," you say. "It is nothing," {soul("he")} says, but {soul("he")} lets you have the hand, and you hold it until it no longer bleeds. # mood: 0=sad, you=sad
    The next day you carry the pieces to the bowl-mender. He bores tiny holes and joins the edges with nine copper staples. {soul_is("proud"): "It is uglier than before," says {soul("name")} on the way home. After a while {soul("he")} adds: "And stronger."|"Now it is really ours," says {soul("name")} on the way home, and {soul("he")} carries it in both hands.} From that day on you send word when you are late. # mood: 0=smile, you=warm
    ~ soul_do("warm")
    ~ trait("humble", 5)
    ~ log("Broke a blue bowl in a quarrel with {soul("name")}, and had it mended with nine copper staples.")
+ ["You are right. I should have sent word. I did not think of you, and that is the truth."]
    It is hard to say, because you say it without a "but". {soul("name")} had already opened {soul("his")} mouth for the next sentence. Now {soul("he")} closes it again. The anger still stands in the room, but it no longer knows on whom it should fall. # mood: 0=surprise, you=shame
    {soul_is("hot"): "I was not finished!" {soul("he")} says helplessly. Then {soul("he")} begins to laugh against {soul("his")} will, and {soul("he")} wipes {soul("his")} eyes. "Now I do not know any more what else I wanted to shout."|"I said more than I meant," {soul("he")} says at last. "I was afraid. That is all that is behind it."} You sit down on the floor beside each other, among the shards, and you talk until it grows dark. # mood: 0=moved, you=relief
    ~ soul_do("warm")
    ~ trait("honest", 5)
    ~ dao(0.01)
    ~ log("Quarrelled with {soul("name")} over two days without a word, and admitted that you were wrong.")
+ ["And you? When did you last ask me how I am?" Shout back]
    Then everything comes out, from both sides, things from this week and things from last winter. The neighbours close their windows. You hear yourself say the sharp sentence, and you see how it strikes, and for one breath you are glad about it. Then you are not glad any more. # mood: 0=rage, you=rage
    In the end neither of you has any voice left. {soul_is("calm"): "So now we have shouted," says {soul("name")} hoarsely. "Do you feel better? I do not."|"At least now I know what you think," says {soul("name")} hoarsely.} You eat in silence, out of two different bowls. Late at night {soul("he")} lays a second blanket over you, and says nothing about it. # mood: 0=tired, you=shame
    ~ soul_do("cool")
    ~ trait("hot", 5)
    ~ log("Quarrelled with {soul("name")} until neither of you had any voice left.")
+ [Take your cloak, go out, and let the door slam behind you]
    The cold air does you good for exactly a hundred paces. You go through the streets with long steps, and in your head you win the quarrel three times. At the fourth time you no longer know for what. # mood: 0=shock, you=angry
    When you come back, it is long past midnight. The shards have been swept up. The lamp is out, and on the table there is a bowl of cold soup with a plate on top of it. {soul_is("proud"): {soul("name")} is lying with {soul("his")} face to the wall. You can hear that {soul("he")} is not asleep, and {soul("he")} can hear that you know it.|{soul("name")} is asleep in the chair, in {soul("his")} cloak. {soul("He")} wanted to go and look for you.} # mood: 0=sad, you=shame
    ~ soul_do("cold")
    ~ trait("free", 4)
    ~ log("Quarrelled with {soul("name")}, and slammed the door.")
- -> END

=== love_part ===
# id: love_part
# title: The Bridge at Dusk
# trigger: soul
# cg: marsh_bridge
# kind: people
You have both come, and you both know why. For weeks you have spoken about the weather, about the road and about the price of rice, and you have both avoided the one sentence that matters. Now you are standing in the middle of an old bridge, where nobody can overhear you. The water beneath you is dark, and the light is going. # mood: 0=sad, you=sad
{soul_is("spouse"): Once you bowed three times together before Heaven. Heaven does not forget such an oath, and whoever unties the red string will feel it in the next tribulation. Both of you know that, and you have come all the same.|You remember exactly how it began. It is strange how clearly one remembers the beginning, and that nobody can say on which day it became less.} # mood: 0=calm, you=think
{
- soul_is("proud"):
    "I will not beg," says {soul("name")}. "And I do not want you to stay because you are sorry for me. That would be the only thing that I could not forgive you." # mood: 0=proud, you=sad
- soul_is("humble"):
    "I have thought about what I did wrong," says {soul("name")}. "I have found so many things that in the end I stopped counting." # mood: 0=weep, you=sad
- soul_is("hot"):
    "Say something!" says {soul("name")}. "Or I will say it! No, I cannot say it. I have shouted at you so often, and now I cannot manage one sentence." # mood: 0=bitter, you=sad
- soul_is("cunning"):
    "I had prepared several good reasons," says {soul("name")}. "For staying and for going. They are all equally good. That is how I knew." # mood: 0=hollow, you=sad
- else:
    "When I came home in the evening, I used to look for your light," says {soul("name")}. "Lately I have noticed that I am relieved when it is dark. I am ashamed of that." # mood: 0=shame, you=sad
}
You feel grief, and beneath it, very quietly, something like relief. Nobody has died here. And yet something will be buried on this bridge if one of you says the sentence. {soul("name")} looks at you and waits. # mood: 0=sad, you=resolve
+ ["Let us part while we can still be friends."]
    "Friends," says {soul("name")}, and {soul("he")} tries out the word as one tries whether ice will bear one's weight. Then {soul("he")} nods. You divide things among yourselves, quite calmly: {soul("he")} gets the good kettle, and you get the map with both your notes on it. At the end there is nothing left to divide. # mood: 0=sad, you=calm
    {soul("He")} puts {soul("his")} arms around you, and for a long time you hold each other tightly. {soul_is("hot"): "Take care of yourself, or I will come and shout at you!" {soul("he")} says into your shoulder.|"If you are ever in need, send word to me," {soul("he")} says. "I mean it."} Then you go down from the bridge, each on your own side. # mood: 0=moved, you=weep
    ~ soul_do("part_friends")
    ~ soul_do("respect")
    ~ trait("calm", 5)
    ~ dao(0.01)
    ~ log("Parted from {soul("name")} on a bridge at dusk, as friends.")
+ ["I loved you. That was true, and I do not take it back."]
    {soul("name")}'s face twitches. "That was the sentence that I was most afraid of," {soul("he")} says, "for now I cannot be angry with you." Below you a fish leaps, and the rings run outwards until they touch both banks. # mood: 0=weep, you=moved
    {soul_is("proud"): "It was true on my side as well," {soul("he")} says. "I will say that to anybody who asks. I will not let it be said that it was a mistake."|"I do not take it back either," {soul("he")} says. "Not one day of it."} You want to give back to {soul("him")} what {soul("he")} once gave to you. {soul("He")} closes your fingers around it and shakes {soul("his")} head. Then {soul("he")} goes. You remain standing there until the stars are in the water. # mood: 0=sad, you=weep
    ~ soul_do("part_friends")
    ~ trait("honest", 5)
    ~ dao(0.02)
    ~ log("Parted from {soul("name")} on a bridge at dusk. It was true, and neither of you takes it back.")
+ ["You let it die! I was the only one who still tried!"]
    You see {soul("him")} flinch, and it is too late. "You?" says {soul("name")}. "You tried?" And then you both say what one can only say when nothing is left to be saved. A ferryman under the bridge pushes off again and rows on. # mood: 0=angry, you=rage
    {soul_is("cunning"): "Thank you," {soul("he")} says at last, ice-cold. "You have just made it very easy for me."|"I had wanted to remember you differently," {soul("he")} says at last, and {soul("his")} voice is trembling with anger.} {soul("He")} tears a cord from {soul("his")} neck, with a small thing on it that you once gave to {soul("him")}, and throws it into the water. You look after it. When you look up, you are alone on the bridge, and you are still breathing as after a fight. # mood: 0=cold, you=bitter
    ~ soul_do("part")
    ~ trait("hot", 5)
    ~ dao(-0.02)
    ~ log("Parted from {soul("name")} on a bridge at dusk, in anger.")
+ ["And if we both try once more? Only until the first snow. But only if you want it, too."]
    {soul("name")} is silent for a very long time. You have said it, and now you do not press {soul("him")}. "I do not know whether anything is left," {soul("he")} says then. {soul("He")} lays both hands on the railing, beside yours. "But I would like to find out. Until the first snow." # mood: 0=think, you=fear
    You do not kiss each other, and you promise nothing more. {soul_is("proud"): "And you will tell me beforehand when you are going to be late," {soul("he")} says. "Yes," you say.|"Tell me something," {soul("he")} says. "Not about the weather."} You go down from the bridge on the same side. It is not much. But this morning it was less. # mood: 0=shy, you=moved
    ~ soul_do("warmer")
    ~ trait("loyal", 5)
    ~ log("Stood with {soul("name")} on a bridge at dusk, and you both decided to try it once more.")
- -> END

// ================================================================ Time: white hair, an empty side of the bed, a wish
=== love_old ===
# id: love_old
# title: Hair Turns White Alone
# trigger: soul
# cg: village_dusk
# kind: people
{ soul_is("old"):
    -> love_old_them
- else:
    -> love_old_you
}

=== love_old_them ===
{soul("name")} is sitting in front of the house in the evening sun and combing {soul("his")} hair, and you stop at the gate, because the light is falling right through it. It is white. You saw {soul("him")} yesterday, and the day before, and every day you saw a little of it. Today you see all of it. # mood: 0=calm, you=shock
{soul("He")} is {soul("age")} years old, and {soul("he")} stands at {soul("realm")}. In that realm Heaven lends a body only a certain number of years, and {soul("he")} has used up most of them. Your own lamp is still more than half full. Nobody is to blame for it. One of you found the way sooner, or the gate was wider for one of you. But you will walk on, and {soul("he")} will not be able to come with you all the way. # mood: 0=smile, you=sad
{
- soul_is("proud"):
    "Do not stand there like a mourner," says {soul("name")} without turning around. "I am old, not deaf. I heard you stop." # mood: 0=proud, you=shame
- soul_is("humble"):
    "You are looking at my hair," says {soul("name")} with a smile. "I am slowing you down. If you wanted to walk on without me, I would understand it." And you see that {soul("he")} has practised this sentence. # mood: 0=sad, you=shock
- soul_is("hot"):
    "My back!" says {soul("name")}. "Do you know that I once carried an ox over a river? Today I could not lift the kettle! I am so angry that I could smash it, if I could lift it!" # mood: 0=bitter, you=moved
- else:
    "Sit down with me," says {soul("name")}. "The sun will still be here for a little while." # mood: 0=warm, you=moved
}
Grief closes your throat. You know what the elders advise in such a case: go into seclusion in good time, and come out when it is over. The Dao is long, they say. You have always found that sentence cold. Now it makes you angry. # mood: 0=calm, you=bitter
+ ["There are pills that give back twenty years. I will find one for you. I swear it."]
    "And then?" asks {soul("name")}. "Then I will find the next one," you say. {soul("He")} turns around. {soul("His")} eyes have become no older, not by a single day. {soul_is("calm"): "I am not afraid, {given}," {soul("he")} says. "But if it helps you to look for it, then look for it."|"You would do that," {soul("he")} says, and it sounds like a complaint and like happiness at the same time.} # mood: 0=surprise, you=resolve
    "But do not look for so long that I am sitting here alone in the meantime. Promise me that." You promise it. That night you write down every name of every alchemist about whom you have ever heard, while {soul("he")} is asleep, and your brush does not rest until morning. # mood: 0=moved, you=resolve
    ~ soul_do("warmer")
    ~ trait("loyal", 5)
    ~ log("Swore to {soul("name")}, whose hair is white, to find a pill that gives back the years.")
+ [Take the comb out of {soul("his")} hand, and go on combing]
    You stand behind {soul("him")} and draw the comb through the white hair, slowly, down to the ends. It is very soft. {soul("name")} closes {soul("his")} eyes. "You are pulling," {soul("he")} says. "I am not pulling," you say. "No," {soul("he")} says. "You are not." # mood: 0=closed, you=moved
    A single long hair remains in the comb. You wind it around your finger, and you do not throw it away. {soul_is("proud"): "If you become sentimental now, I will go in," {soul("he")} says, and {soul("he")} stays sitting there.|"I used to be afraid that you would see me like this," {soul("he")} says. "And now it is quite pleasant."} The sun goes down. You go on combing for a long time after there is nothing left to comb. # mood: 0=relief, you=weep
    ~ soul_do("warmer")
    ~ trait("calm", 5)
    ~ dao(0.02)
    ~ log("Combed the white hair of {soul("name")} in the evening sun.")
+ ["Then we will not wait any longer. Where have you always wanted to go?"]
    {soul("name")} has to think, but not for long. {soul_is("hot"): "To the sea!" {soul("he")} says. "I have boasted about it for my whole life, and I have never been there!"|"To the sea," {soul("he")} says. "I always thought that there was still time for it."} The very next morning you are sitting on a cart, wrapped in blankets, with two cushions for {soul("his")} back. # mood: 0=joy, you=joy
    On the ninth day you smell it before you see it. {soul("He")} walks into the water up to {soul("his")} knees, and {soul("he")} laughs so much that the gulls fly up. You stand beside {soul("him")} and hold {soul("him")} by the arm. The next layer can wait, you think. It has never been so easy for you to think that. # mood: 0=laugh, you=warm
    ~ wait(20)
    ~ soul_do("warmer")
    ~ trait("free", 5)
    ~ dao(0.02)
    ~ log("Went to the sea with {soul("name")}, who had wanted to see it for a whole life.")
+ [Go into the house without a word, sit down on your mat, and climb]
    You cannot bear to look at it. If you are strong enough, you tell yourself, then one day you will be able to stop it. So you sit down and close your eyes, and the fear drives your Qi through the meridians as no pill has ever done. # mood: 0=sad, you=fear
    When you come out again, it is night. The comb is lying on the empty chair. {soul_is("proud"): "You ran away," says {soul("name")} out of the dark, without anger. "I noticed it."|"I waited for you for a while," says {soul("name")} out of the dark. "Then it became too cold for me."} You have won a little strength, and you have lost an evening. There are not so many of them left. # mood: 0=tired, you=shame
    ~ soul_do("cool")
    ~ insight(0.08)
    ~ trait("hot", 3)
    ~ log("Saw how white the hair of {soul("name")} has become, and could not bear it.")
- -> END

=== love_old_you ===
You see it in the water of the well, when you bend down to draw up the bucket. Your hair is white. Of course you knew it. But for a moment you did not recognise the face down there, and you greeted it politely, as one greets a stranger. # mood: 0=calm, you=shock
You are {age} years old. In your realm Heaven lends a body only a certain number of years, and you have used up most of them. If you do not break through in time, then your lamp will go out, like all the others. {soul("name")} comes across the yard, takes the bucket from you as if it weighed nothing, and does not mention it. {soul("His")} lamp is still more than half full. You have both known for a long time what that means, and you have never spoken about it. # mood: 0=sad, you=sad
{
- soul_is("proud"):
    "What is it?" asks {soul("name")}. "Do you see something in there that is more beautiful than I am?" But {soul("his")} voice is a little too light. # mood: 0=proud, you=smile
- soul_is("humble"):
    "The path up from the well is steep," says {soul("name")}. "I like carrying it. You do not need to thank me every time." # mood: 0=shy, you=moved
- soul_is("hot"):
    "Stop looking in there!" says {soul("name")}, much too violently, and the water slops over the edge of the bucket. "I do not want to hear it! Not today!" # mood: 0=angry, you=surprise
- else:
    {soul("name")} follows your gaze down into the water, and there {soul("he")} sees both your faces side by side. For a while neither of you says anything. # mood: 0=sad, you=sad
}
You are afraid, and you admit it to yourself. You are not so much afraid of the dark. You are afraid for the one who will then come across this yard alone. # mood: 0=sad, you=fear
+ ["Look for somebody who can walk beside you for longer. I will not be angry with you."]
    {soul("name")} sets the bucket down so hard that half of the water spills out. "Never say that again," {soul("he")} says. {soul("His")} face has turned quite pale. {soul_is("loyal"): "I did not promise you anything for as long as it is easy."|"Do you believe that I can count, and that I did not count before I chose you?"} # mood: 0=angry, you=shame
    You wanted to be generous, and you have hurt {soul("him")}. It takes until evening before {soul("he")} speaks to you again. "I am not staying out of pity," {soul("he")} says then, with {soul("his")} back to you. "I am staying because I like being here. Do not take that away from me." You promise it. You sit very close to each other that night. # mood: 0=moved, you=moved
    ~ soul_do("respect")
    ~ soul_do("cool")
    ~ trait("humble", 4)
    ~ log("Told {soul("name")} to look for somebody who can walk for longer. {soul("He")} did not want to hear it.")
+ ["Then let us not count. What are we eating today?"]
    {soul("name")} looks at you, and then {soul("his")} shoulders sink, and {soul("he")} begins to laugh, with wet eyes. "Dumplings," {soul("he")} says. "I burned the first pot." "Then the second one will be good," you say. You take one handle of the bucket, and {soul("he")} takes the other. # mood: 0=laugh, you=smile
    It is an evening like many others. The dumplings are too salty. Somebody next door is playing the flute badly. {soul_is("calm"): {soul("name")} sits beside you and says little, as always, and you have never heard so clearly how much it is.|{soul("name")} tells you a story that you already know, and you laugh at the right place.} You think that Heaven may count as it likes. This evening it cannot take away from you any more. # mood: 0=warm, you=warm
    ~ soul_do("warmer")
    ~ trait("calm", 5)
    ~ dao(0.02)
    ~ log("Saw your white hair in the well, and ate dumplings with {soul("name")}.")
+ ["I have not finished yet. I will break through this wall, and then I will go on annoying you."]
    You had only wanted to comfort {soul("him")}. But while you are saying it, you notice that it is true. Something in your chest that had grown tired sits up. Others have broken through at your age. Not many, but there were some. # mood: 0=surprise, you=resolve
    {soul_is("hot"): "Then why are you still standing here?" shouts {soul("name")}, beaming. "Go in! I will guard the door! I will bite anybody who knocks!"|"I will guard the door," says {soul("name")} at once. "For as long as it takes." {soul("He")} is trying not to hope too much, and one can see how badly {soul("he")} succeeds.} That night the Qi runs through your old meridians like water through a riverbed that has been dry for a long time. # mood: 0=joy, you=power
    ~ soul_do("warm")
    ~ insight(0.1)
    ~ trait("proud", 4)
    ~ log("Saw your white hair in the well, and swore to {soul("name")} to break through once more.")
+ [Ask {soul("him")} to comb your hair]
    You sit down in front of the house, and {soul("he")} stands behind you. {soul("He")} draws the comb through your white hair as carefully as if it were made of silver thread. "It suits you," {soul("he")} says. "You are a bad liar," you say. {soul_is("cunning"): "I am an excellent liar," says {soul("name")}. "That is how you can tell that this is not one."|"Yes," says {soul("name")}. "That is why you can believe me."} # mood: 0=warm, you=closed
    Something drops onto your neck, warm and wet, and then a second time. You do not turn around. You only reach up and take {soul("his")} hand, and so you stay until the sun is gone. You have both spoken about it now, without a single word. # mood: 0=weep, you=moved
    ~ soul_do("warmer")
    ~ trait("honest", 4)
    ~ dao(0.02)
    ~ log("{soul("name")} combed your white hair in front of the house.")
- -> END

=== love_death ===
# id: love_death
# title: After the Guests Have Gone
# trigger: soul
# cg: room_day
# kind: people
The last guests have gone. They have washed the dishes and swept the floor, and they have said everything that one says. Now it is morning, and it is so quiet in the room that you can hear the dust settle. {soul("name")}'s cloak is still hanging on the hook beside the door. # mood: you=hollow
{
- soul("how") == "old age":
    There was no enemy and no mistake. The years that Heaven had given were used up, and one night the lamp went out. You are a cultivator, and you had known for a long time that it would come. You had thought that knowing it would help. # mood: you=sad
- soul("how") == "your hand":
    Everybody who was here knew how it had happened, and nobody said it aloud. It was your hand. You have asked yourself every night whether there was another way, and you will go on asking. Today you do not find an answer either. # mood: you=shame
- else:
    Again and again you have had to say how it happened: {soul("how")}. By the evening it was only a row of words. The last thing that the two of you said to each other was: "Until later." You are still waiting for this later. # mood: you=sad
}
{soul_is("spouse"): You bowed three times together, and you drank from one cup. The red string is lying in the small box beside the bed.|You had not yet bowed before Heaven together. You had always thought that there was still time for that.} {soul_is("hot"): It was never quiet where {soul("name")} was. That is what you cannot understand: that it can be so quiet.|{soul_is("proud"): {soul("name")} would not want you to sit here like this. "Stand up straight," {soul("he")} would say. You try it, and you cannot do it.|{soul_is("humble"): {soul("name")} always asked whether {soul("he")} was in the way. Now the whole room is nothing but room, and you would give all your cultivation for somebody to be in your way.|You know exactly where {soul("name")} would be sitting at this hour, and what {soul("he")} would be holding in {soul("his")} hands.}}} # mood: you=weep
Without thinking you have put two cups on the table. You notice it only when you want to pour the tea. You sit down in front of them, and grief comes over you with such force that you have to hold on to the edge of the table. # mood: you=weep
+ [Leave everything as it is, and light a lamp at the window in the evening]
    You put the second cup back in its place, and the cloak stays on its hook. In the evening you light the lamp at the window, as you did when {soul("he")} was late. The neighbours see it, and nobody says anything to you about it. # mood: you=sad
    You know that nobody will come. You are not mad, and you do not expect anything. But there is a difference between a dark window and a bright one, and on the first evening of the new year you notice that you can look into the flame without weeping. {soul("He")} was here, you think. Nobody can make that undone, not even Heaven. # mood: you=calm
    ~ trait("loyal", 6)
    ~ dao(0.03)
    ~ log("{soul("name")} is dead. Every evening you light a lamp at the window.")
+ [Give away everything that others can use, and keep one single thing]
    It takes three days. The books go to somebody who can hardly read yet and wants to learn it. The cloak goes to the old gatekeeper, who is always cold. Whoever comes receives something, and with each thing you tell a story, and in the end you have told more about {soul("name")} than in all the years before. # mood: you=sad
    You keep {soul_is("proud"): the comb, for nobody else ever saw {soul("name")} with loose hair|{soul_is("cunning"): a letter that begins with the words: "If you are reading this, then I was right again"|the cup}}. It weighs more than your weapon. When you see the gatekeeper go by in winter in the old cloak, it hurts, and at the same time it makes you warm. # mood: you=moved
    ~ wait(3)
    ~ trait("righteous", 5)
    ~ dao(0.03)
    ~ log("{soul("name")} is dead. You gave everything away and kept one single thing.")
+ [Bolt the door, and weep until there is nothing left to weep]
    You had held yourself upright for all those people. Now you no longer have to. You sit on the floor with your back against the bed and weep as you have not wept since you were small, loudly and without any dignity. It grows dark, and light, and dark again. # mood: you=weep
    On the seventh day you hear a blackbird. You had not noticed that you can hear again. You wash your face, open the window, and eat something. Your Dao heart has not broken. It has a crack, and you feel that this crack will hold. # mood: you=relief
    ~ wait(7)
    ~ trait("honest", 4)
    ~ dao(0.05)
    ~ log("{soul("name")} is dead. You wept for seven days, and then you opened the window.")
+ ["Then I will climb until death can no longer take anybody from me."]
    You say it into the empty room, and your voice sounds like that of a stranger. Then you sit down on the mat, between the two cups, and you do not get up any more. You do not feel hunger. You do not feel anything. There is only the Qi, and it runs through you like a river in flood. # mood: you=power
    Your friends knock, and after some days they no longer knock. When you open your eyes at last, both cups are covered with dust, and you are stronger than ever before. You get up and look around for somebody to whom you could tell it. # mood: you=hollow
    ~ wait(20)
    ~ insight(0.12)
    ~ trait("ruthless", 4)
    ~ dao(-0.02)
    ~ log("{soul("name")} is dead. You swore to climb until death can no longer take anybody from you.")
- -> END

=== love_wish ===
# id: love_wish
# title: A Wish Said Aloud
# trigger: soul
# cg: roof_night
# kind: people
You are sitting on the roof, as on so many evenings. Below you somebody is singing a child to sleep, badly and with great patience. You notice that your {soul("spouse")} has stopped talking. {soul("name")} is listening, and there is an expression on {soul("his")} face that you do not know yet. # mood: 0=think, you=calm
{
- soul_is("proud"):
    "I want to tell you something, and I do not want you to laugh," {soul("he")} says. "I would like a child. With you. I have thought it through, and I find no mistake in it." # mood: 0=proud, you=surprise
- soul_is("humble"):
    "It is only a thought," {soul("he")} says quickly. "You can forget it again at once. I would like a child, {given}. But only if you would like it, too. Otherwise I have not said anything." # mood: 0=shy, you=surprise
- soul_is("cunning"):
    "I have been trying for a month to lead you to it, so that you would think it was your own idea," {soul("he")} says. "It does not work. So I will say it: I would like a child." # mood: 0=shame, you=surprise
- soul_is("hot"):
    "I would like a child!" {soul("he")} says, and {soul("he")} takes hold of your arm. "There, now it is out! A small person who shouts and falls out of trees! With you! What do you say?" # mood: 0=joy, you=shock
- else:
    "I would like a child," {soul("he")} says. {soul("He")} says it simply, as one says something that one has known for a long time. "With you. I wanted you to know it." # mood: 0=warm, you=surprise
}
Your heart begins to beat faster. For people like you it is not a small wish. The more Qi a body holds, the more seldom a child comes, and often years go by. {male: "It is my body that will carry it," {soul("he")} says. "For a year I will not be able to fight, and hardly to cultivate. I know that. I want it all the same."|"It is your body that would carry it," {soul("he")} says. "For a year you could not fight, and hardly cultivate. So your word weighs more than mine. I know that."} # mood: 0=resolve, you=think
And a child would be the first thing in your life that every enemy could take from you with one hand. You have both seen what becomes of families in this world. {soul("name")} knows it as well as you do. {soul("He")} does not press you. {soul("He")} only looks at you, and {soul("he")} has laid {soul("his")} hand on the tiles between you, open. # mood: 0=fear, you=fear
+ ["Yes. I would like that, too."]
    For three breaths {soul("he")} does not move. Then {soul("he")} makes a sound that is neither laughing nor weeping, and {soul("he")} throws both arms around you, so that a tile comes loose and slides down into the yard. "Yes?" {soul("he")} asks into your neck. "Yes," you say. # mood: 0=joy, you=joy
    {soul_is("calm"): {soul("name")}, who is always so calm, cannot sleep the whole night.|You stay sitting up there until the stars grow pale.} You quarrel about names. You quarrel about whether it will learn the sword first or reading. Perhaps it will take years. But when you climb down, you are both walking a little more carefully than before, as if something had already begun. # mood: 0=laugh, you=warm
    ~ soul_do("wish_yes")
    ~ soul_do("warm")
    ~ trait("loyal", 4)
    ~ log("{soul("name")} would like to have a child with you, and you would like it, too.")
+ ["I am afraid of it. And I want it. Both."]
    You tell {soul("him")} what you are afraid of: that somebody could come in the night, that you will not come back from a journey one day, that you do not know how one does it, because nobody showed it to you well. {soul("name")} listens to everything. {soul_is("hot"): "I am scared to death," {soul("he")} says then. "What did you think?"|"I am afraid of the same things," {soul("he")} says then.} # mood: 0=moved, you=fear
    "Then the child will have two parents who watch over it because they are afraid," {soul("he")} says, "and not two who are asleep because they are sure." You have to laugh, and you take the open hand from the tiles and hold it tightly. "Yes," you say. "Then yes." # mood: 0=joy, you=relief
    ~ soul_do("wish_yes")
    ~ soul_do("warmer")
    ~ trait("honest", 5)
    ~ log("Told {soul("name")} everything that you are afraid of, and then said yes to a child.")
+ ["Not now. Ask me again when there is less blood on the road."]
    {soul("He")} closes {soul("his")} eyes for a moment. Then {soul("he")} nods. {soul_is("proud"): "I will not ask a second time," {soul("he")} says. "You will come to me when you are ready. I trust you to do that."|"Good," {soul("he")} says. "Not now is not never."} There is disappointment in {soul("his")} face, and {soul("he")} does not hide it, and {soul("he")} does not make a weapon of it either. # mood: 0=sad, you=think
    You stay sitting beside each other. Below you the singing has stopped, and the child is asleep. "It was a bad song," you say. "It was a terrible song," says {soul("name")}, and {soul("he")} leans against you. The wish is still there, between you both, and it is not in a hurry. # mood: 0=smile, you=calm
    ~ soul_do("respect")
    ~ trait("calm", 4)
    ~ log("{soul("name")} would like to have a child. You asked {soul("him")} for time.")
+ ["No. I do not want to be a {male:father|mother}. Not later, either."]
    It would be easier to say "perhaps". But about this one must not deceive anybody, and so you say it clearly. "Is it because of me?" asks {soul("name")}. "No," you say. "It is because of me. I have known it for as long as I can remember." # mood: 0=shock, you=resolve
    {soul("He")} turns {soul("his")} face to the moon, and you see that {soul("he")} is weeping, and you let {soul("him")} weep. {soul_is("free"): "Then it will be the two of us," {soul("he")} says at last. "And the whole wide world. There are worse lives."|"I will need some time to say goodbye to it," {soul("he")} says at last. "But it is good that you have told me. I married you, and not a child."} You sit very close to each other until it grows cold. # mood: 0=weep, you=moved
    ~ soul_do("wish_no")
    ~ soul_do("respect")
    ~ trait("honest", 5)
    ~ log("{soul("name")} would like to have a child. You told {soul("him")} that you will never want one.")
- -> END
