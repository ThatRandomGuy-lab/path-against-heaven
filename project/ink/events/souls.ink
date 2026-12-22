// DESIGN/36 (L4c): events that grow from the lives of the people of the world. Trigger "soul": Arcs.take picks the event and
// the person; the text asks for both. soul("name") gives a word, soul_is("proud") a nature or a tie, soul_can("pay") what you
// are able to do, and soul_do("favour") is what they remember. Which event comes when is written in scripts/core/arcs.gd.
// The person is somebody else in every life, so there is no fixed name, gender or sect here. soul("why") speaks to "you"
// ("You mocked him."), so it stands in the narration, never in somebody's mouth. None of these scenes is romantic.
VAR soul_blood = false   // was it a blood feud before the fight? Then soul_mercy comes next, and the text must lead to it.

// ================================================================ The feud: a letter, a road, a life, a grave
=== soul_warning ===
# id: soul_warning
# title: A Letter without a Name
# trigger: soul
# cg: room_night
# kind: people
It is long past midnight when you come out of your meditation, and a letter is lying on the floor. Somebody has pushed it under your door. The paper is fine and expensive, but the brush has pressed so hard that it has torn the page in two places. # mood: 0=cold, you=surprise
{
- soul_is("proud"):
    "I could have come in tonight," it says. "I did not, because I do not kill people in their sleep. When I come, it will be in broad daylight, and everybody shall see which of us two is the better one." # mood: 0=proud, you=doubt
- soul_is("humble"):
    "You have surely forgotten me, for I am nobody," it says. "I wanted to forget it too, and I have tried for many nights. Please be careful from now on. I no longer know what I will do." # mood: 0=sad, you=doubt
- soul_is("cunning"):
    "Dear friend," it says. "I know when you rise in the morning, which road you take, and how long your lamp burns at night. It is good to know such things about somebody. Sleep well." # mood: 0=sneer, you=doubt
- soul_is("hot"):
    "Do you think that it is over?" it says, in letters as large as a hand. "It is not over! I see your face whenever I close my eyes! Pray that we never meet on an empty road!" # mood: 0=rage, you=doubt
- else:
    "I have not forgotten," it says. "You went on with your life as if nothing had happened. I train every day, and while I train, I think of you. We will meet again." # mood: 0=cold, you=doubt
}
There is no name under it, but you do not need one. Only one person can have written this: {soul("name")}, {soul("sect") == "": a wandering cultivator|of the {soul("sect")}}, {soul("age")} years old and at {soul("realm")}. {soul_is("stronger"): That is a whole realm above you.|{soul_is("weaker"): That is a whole realm below you, and yet the letter was written.|That is your own realm, and a duel between you could end either way.}} You know the reason, too. {soul("why")} # mood: 0=angry, you=think
A chill runs down your back. {soul_is("feud"): This is no longer a quarrel. It is a blood feud, and most blood feuds end only when one of the two is dead.|It is not a blood feud yet. But a grudge that nobody ends grows by itself, and among cultivators it grows until somebody dies.} The ink is still wet. {soul("He")} cannot be far away. # mood: 0=cold, you=resolve
+ {soul_can("pay") and (not soul_is("feud") or soul_is("righteous"))} [Send {soul("n")} spirit stones, and an honest apology]
    You write one sentence under the letter: "I was wrong, and I am sorry." Then you wrap it around a bag with {soul("n")} spirit stones and send a messenger after {soul("him")}. Your face burns, for it is bitter to bow to somebody who threatens you. # mood: 0=doubt, you=shame
    On the third day the messenger comes back. {soul_is("proud"): "I was told to repeat it word for word," he says. "The spirit stones mean nothing to me. But you bowed first, and that is enough."|"The answer is short," he says. "It is finished. Let us both forget it."} You ask him to say it again, and only then do you notice how badly you have slept. # mood: 0=relief, you=relief
    ~ soul_do("pay")
    ~ soul_do("peace")
    ~ trait("humble", 5)
    ~ log("Ended the quarrel with {soul("name")} with an apology and {soul("n")} spirit stones.")
+ {soul_is("feud") and not soul_is("righteous")} [§lock:a blood feud cannot be bought§Send spirit stones, and an honest apology]
+ {not soul_can("pay") and (not soul_is("feud") or soul_is("righteous"))} [§lock:{soul("n")} spirit stones§Send spirit stones, and an honest apology]
+ [Throw the door open, and call {soul("him")} out into the light]
    "Come out!" you shout into the night. "Whatever you have to say, say it to my face!" # mood: 0=surprise, you=angry
    {
    - soul_is("cunning"):
        Nobody answers. Then you hear soft laughter on the roof, directly above your head, and the hair on your neck stands up. "Not tonight, my friend," says the voice. "Tonight I only wanted to see what you do when you are afraid." When you have climbed up, the roof is empty. # mood: 0=sneer, you=fear
    - else:
        For a long moment nothing moves. Then {soul("name")} steps out of the shadow of the wall, and you look at each other across ten paces. {soul("His")} hand lies on {soul("his")} weapon, and it is shaking with anger. "Not today," {soul("he")} says at last. "But you opened the door. Others would have put out the lamp. I will remember that as well." # mood: 0=bitter, you=resolve
        ~ soul_do("respect")
    }
    ~ trait("hot", 5)
    ~ log("A letter without a name came in the night, and {soul("name")} stood outside.")
+ [Write "I am waiting for you" under it, and nail it to the gate for everybody to see]
    By morning a crowd is standing in front of the letter. "Somebody wants to kill {name}!" "And {male: he|she} invites them to come?" "Then {male: he|she} is either very strong or very foolish." You walk past them with your head held high, although your heart is pounding. # mood: 0=shock, you=proud
    In the evening the letter is gone. In its place a knife is sticking in the wood, driven in up to the hilt. # mood: 0=rage, you=cold
    ~ soul_do("insult")
    ~ trait("proud", 5)
    ~ rumour("{name} has nailed a threat of death to the gate and written an answer under it.")
    ~ log("Answered the threat of {soul("name")} before everybody.")
+ [Burn the letter, and train harder from this night on]
    The flame eats the page from the corner, and the torn characters curl up and turn black. Fear is only a message, you think. It tells you that you are not strong enough yet. You sit down on your mat again and close your eyes. # mood: 0=cold, you=closed
    When the sun rises, your Qi is running through a meridian that has resisted you for weeks. The threat is still there. But now you have something to set against it. # mood: you=resolve
    ~ insight(0.06)
    ~ trait("calm", 5)
    ~ log("A letter without a name came in the night. {soul("name")} has not forgotten.")
- -> END

=== soul_ambush ===
# id: soul_ambush
# title: The Empty Road
# trigger: soul
# cg: ev_ambush_toll
# kind: people
The birds in the forest have stopped singing. You notice it in the middle of the road, and you are already reaching for your weapon when a killing intent falls on you, so cold that it takes your breath away. # mood: 0=threat, you=shock
{soul("name")} comes out from between the trees. {soul("He")} is {soul("age")} years old and stands at {soul("realm")}, and dark rings lie under {soul("his")} eyes. The grass where {soul("he")} was sitting has been pressed flat. {soul("He")} must have waited here for days. # mood: 0=cold, you=doubt
{
- soul_is("proud"):
    "I do not strike from behind," {soul("he")} says loudly, and {soul("he")} points at your weapon. "Draw it. I want you to know who defeats you, and I want you to have no excuse afterwards." # mood: 0=proud, you=think
- soul_is("humble"):
    "I have asked Heaven to take this hatred away from me," {soul("he")} says, and {soul("his")} hands tremble around {soul("his")} weapon. "Heaven has not answered. Please defend yourself. I do not want to do it to somebody who is not looking at me." # mood: 0=sad, you=think
- soul_is("cunning"):
    "What a happy coincidence!" {soul("he")} says with a smile. "I have waited three days for this coincidence. You do not need to look behind you. Nobody else will come along this road today. I have seen to that." # mood: 0=sneer, you=think
- soul_is("ruthless"):
    "Do not beg," {soul("he")} says, and {soul("his")} voice is quite calm. "People always beg, and it only costs time. Two of us have come to this road, and one of us will leave it." # mood: 0=cold, you=think
- soul_is("hot"):
    "At last!" {soul("he")} roars, and tears of rage stand in {soul("his")} eyes. "Do you know how often I have dreamed of this road? Every night! Every single night!" # mood: 0=rage, you=think
- else:
    "I have given you time, and I have given myself time," {soul("he")} says. "I hoped that it would grow smaller. It did not grow smaller. Now my time has run out, and so has yours." # mood: 0=angry, you=think
}
You know why {soul("he")} is here. {soul("why")} {soul_is("feud"): You read in {soul("his")} eyes that {soul("he")} has come to kill.|{soul("He")} does not want your life, you think. {soul("He")} wants to see you lying in the dust.} {soul_is("stronger"): The pressure of a whole realm lies on your shoulders, and your knees want to bend. If it comes to a fight, you will very probably lose.|{soul_is("weaker"): {soul("He")} stands a whole realm below you, and {soul("he")} knows what that means. {soul("He")} has come all the same, and that frightens you more than strength would.|You are of the same realm. If it comes to a fight, everything will depend on a single mistake.}} # mood: 0=threat, you=resolve
+ ["Then let it end here." Draw your weapon]
    ~ soul_blood = soul_is("feud")
    {soul("name")} nods, and for one breath {soul("he")} looks almost relieved. {soul_is("cunning"): "No more words, then," {soul("he")} says, and the smile disappears from {soul("his")} face.|"Good," {soul("he")} says. "No more words."} Then {soul("his")} Qi bursts out, and the dry leaves fly up along the whole road. # fight: soul_duel # mood: 0=resolve, you=resolve
    -> soul_ambush_after
+ {soul_can("pay") and (not soul_is("feud") or soul_is("righteous"))} [Bow first, and lay {soul("n")} spirit stones on the road]
    You put your weapon on the ground. Then you bow, as deeply as one bows to an elder, and you lay a bag with {soul("n")} spirit stones between the two of you. "I wronged you," you say. "I cannot undo it. This is what I can do." # mood: 0=surprise, you=shame
    For ten breaths only the wind moves. "I was ready to fight you," {soul("he")} says, and {soul("his")} voice is rough. "I was not ready for this." Slowly {soul("he")} lowers {soul("his")} weapon. {soul_is("proud"): "Everybody who asks me will hear that you bowed first. Then it is finished."|"Go. I will not wait for you a second time."} # mood: 0=moved, you=relief
    ~ soul_do("pay")
    ~ soul_do("peace")
    ~ trait("humble", 5)
    ~ log("{soul("name")} waited on an empty road to take revenge. You bowed first, and it ended there.")
+ {soul_is("feud") and not soul_is("righteous")} [§lock:a blood feud cannot be bought§Bow first, and lay spirit stones on the road]
+ {not soul_can("pay") and (not soul_is("feud") or soul_is("righteous"))} [§lock:{soul("n")} spirit stones§Bow first, and lay spirit stones on the road]
+ {attr("charm") >= 22} ["You are right to hate me. Hear me for a hundred breaths, and then strike." (Charm 22)]
    You say aloud what you did, and you do not look for an excuse. You say what it must have cost {soul("him")} to carry it for so long. {soul("name")} listens with a clenched jaw. Nobody has ever spoken to {soul("him")} about it like this, and you can see it in {soul("his")} face. # mood: 0=bitter, you=shame
    {
    - soul_is("feud") and not soul_is("righteous"):
        "I believe you," {soul("he")} says, and {soul("his")} voice breaks. "And it changes nothing. Go. I gave you a hundred breaths, and I keep my word. But when we meet again, do not speak." # mood: 0=weep, you=sad
        ~ soul_do("respect")
    - else:
        "That is all I wanted to hear," {soul("he")} says hoarsely, and the weapon sinks. "Why did you not say it earlier? I have lost so many nights over it." {soul("He")} wipes {soul("his")} face with {soul("his")} sleeve and walks away between the trees. # mood: 0=moved, you=relief
        ~ soul_do("peace")
    }
    ~ trait("honest", 5)
    ~ log("{soul("name")} came for revenge, and listened for a hundred breaths.")
+ {attr("charm") < 22} [§lock:Charm 22§"You are right to hate me. Hear me for a hundred breaths, and then strike."]
+ [Turn around, and run into the forest]
    ~ temp away = chance(0.6)
    {
    - away:
        You throw yourself between the trees, and a blade of Qi cuts through the trunk beside your head. You run until your lungs burn. "Run!" {soul("he")} shouts far behind you. "Run, {name}! I know where you sleep!" You have saved your life. But your face is hot with shame, and nothing is settled. # mood: 0=rage, you=shame
    - else:
        You have taken only three steps when something hits you in the back like a hammer, and you fall on your face. {soul("name")} stands above you and breathes heavily. {soul_is("feud"): "Not like this," {soul("he")} says, trembling. "I will not have it said that I killed you from behind. Heal. Then I will come again."|"Now you know how it is to lie there," {soul("he")} says. "That was all I wanted." {soul("He")} turns {soul("his")} back on you and goes.} # mood: 0=bitter, you=pain
        ~ injure(45)
        {not soul_is("feud"):
            ~ soul_do("peace")
        }
    }
    ~ trait("free", 3)
    ~ dao(-0.02)
    ~ log("{soul("name")} came for revenge on an empty road, and you ran.")
- -> END

=== soul_ambush_after ===
{
- won and soul_blood:
    The first drops of rain fall on the road and on {soul("his")} face. {soul("name")} tries to get up, and {soul("his")} arms no longer carry {soul("him")}. {soul("He")} looks at you, and there is no fear in {soul("his")} eyes, only exhaustion. A blood feud does not end because one of the two is lying on the ground. Now you must decide what becomes of {soul("him")}. # mood: 0=hurt, you=think
    ~ log("Defeated {soul("name")}, who had waited on an empty road to kill you.")
    -> END
- won:
    {soul("name")} lies on {soul("his")} back and stares at the grey sky. {soul("He")} has trained for this day so long, and it is over already. Tears of anger run down into {soul("his")} hair. "Say it," {soul("he")} whispers. "Say that I am worthless." # mood: 0=weep, you=think
    ~ log("Defeated {soul("name")}, who had waited on an empty road for revenge.")
    -> soul_ambush_hand
- soul_blood:
    When you come to yourself, you are lying in the ditch beside the road, and it is night. {soul("His")} blade has missed your heart by the width of one finger. Perhaps {soul("he")} believes that you are dead. Perhaps {soul("his")} hand trembled at the last moment. You crawl to a tree and hold on to it, and you swear to yourself that you will not be so weak again. # mood: 0=cold, you=hurt
    ~ insight(0.04)
    ~ log("{soul("name")} struck you down on an empty road and left you for dead.")
    -> END
- else:
    When you come to yourself, {soul("name")} is sitting on a stone beside you and cleaning {soul("his")} weapon. "I could have killed you," {soul("he")} says without looking up. "But I only wanted you to know how it is to lie there. Now you know it." {soul("He")} stands up, and {soul("his")} face is calm for the first time today. "I am finished with you, {name}." # mood: 0=relief, you=hurt
    ~ soul_do("peace")
    ~ log("{soul("name")} beat you on an empty road, and called the quarrel finished.")
    -> END
}

=== soul_ambush_hand ===
+ ["You are not worthless. I was afraid of you." Hold out your hand]
    {soul("He")} looks at your hand for so long that your arm begins to hurt. Then {soul("he")} takes it. {soul("His")} grip is weak, and {soul("he")} lets go as soon as {soul("he")} stands. "That does not make us friends," {soul("he")} says. But {soul("he")} picks up your cloak from the road, shakes the dust out of it and gives it to you before {soul("he")} leaves. # mood: 0=moved, you=calm
    ~ soul_do("respect")
    ~ trait("righteous", 4)
    ~ dao(0.01)
+ [Take {soul("his")} weapon with you, and leave {soul("him")} lying there]
    You pull the weapon out of the dust and hang it over your shoulder. Behind you {soul("he")} cries out as if you had cut off {soul("his")} hand. In the next village you give it to a smith, and he asks you whose it was. Before evening the whole village knows it. # mood: 0=rage, you=cold
    ~ soul_do("insult")
    ~ trait("proud", 5)
    ~ rumour("{name} beat {soul("name")} on the open road and gave the weapon to a village smith.")
+ [Say nothing, and go on]
    You step past {soul("him")} and go on. There is nothing that you could say now which {soul("he")} would believe. When you turn around at the bend of the road, {soul("he")} is still lying there, and {soul("he")} has put one arm over {soul("his")} eyes. You feel no joy. Only your heart is still beating too fast. # mood: 0=sad, you=tired
    ~ trait("calm", 4)
- -> END

=== soul_mercy ===
# id: soul_mercy
# title: A Life in Your Hand
# trigger: soul
# cg: marsh_bridge
# kind: people
The fight is over. {soul("name")} is lying on {soul("his")} back in the wet grass, and {soul("his")} weapon has fallen into the water, too far away. The tip of your blade rests at {soul("his")} throat. It moves a little whenever {soul("he")} breathes. # mood: 0=hurt, you=resolve
{soul("He")} is {soul("age")} years old, and {soul("he")} has fought {soul("his")} way up to {soul("realm")}, step by step. All of that now depends on your right hand. Between the two of you there is a blood feud. As long as {soul("he")} lives, you will look over your shoulder on every lonely road, and you will listen for footsteps every night. # mood: 0=pain, you=think
{
- soul_is("proud"):
    "What are you waiting for?" {soul("he")} says through {soul("his")} teeth. "Do it. I can bear to be defeated. But do not dare to look at me with pity!" # mood: 0=bitter, you=surprise
- soul_is("humble"):
    "Somebody lights a lamp for me in the evening and waits," {soul("he")} whispers, and tears run from the corners of {soul("his")} eyes. "Please let them know that I am not coming. You do not have to say how it happened." # mood: 0=weep, you=sad
- soul_is("cunning"):
    "Wait!" {soul("he")} says quickly, and {soul("he")} tries to smile. "What is a dead enemy worth? Nothing! But a living one who owes you everything is worth a fortune. Think about it, {name}. You are clever. Please think!" # mood: 0=fear, you=doubt
- soul_is("ruthless"):
    "In your place I would not hesitate," {soul("he")} says. "It would already be over. The strong eat the weak. It has always been so." Then {soul("he")} closes {soul("his")} eyes and waits. # mood: 0=closed, you=surprise
- soul_is("hot"):
    "Kill me!" {soul("he")} screams. "If you let me live, I will come again! And again! I cannot stop, do you understand? I cannot stop!" And {soul("he")} begins to weep with rage. # mood: 0=weep, you=shock
- else:
    "So this is how it ends," {soul("he")} says quietly, and {soul("he")} looks past you at the evening sky. "I always thought that I would be more afraid." # mood: 0=tired, you=sad
}
There is nobody here but the two of you. If you do it, nobody will see it. But everybody has friends, and sooner or later the friends of the dead begin to ask questions. # mood: 0=fear, you=think
+ [End it with one thrust]
    You say nothing. One thrust, and it is over in a breath. {soul("name")}'s eyes grow wide, and then they grow still, and {soul("his")} hand opens in the grass. # mood: 0=shock, you=cold
    You are safe from {soul("him")} now. You dig a grave with your own hands, because it does not seem right to leave {soul("him")} lying here, and you put a stone on it. Your hands are quite calm while you work. Only on the way home do they begin to tremble, and they do not stop for a long time. # mood: 0=closed, you=tired
    ~ soul_do("kill")
    ~ trait("ruthless", 6)
    ~ dao(-0.03)
    ~ insight(0.04)
    ~ log("Killed {soul("name")} after the fight, and so ended a blood feud.")
+ [Take the blade from {soul("his")} throat, and step back]
    "Go home," you say. # mood: 0=shock, you=calm
    {
    - soul_is("righteous") or soul_is("honest") or soul_is("humble"):
        {soul("He")} stares at you and does not understand. "Why?" {soul("he")} asks. "Because one of us has to be the first who stops," you say. For a long time only the wind moves in the grass. Then {soul("name")} gets up on {soul("his")} knees, and {soul("he")} bows until {soul("his")} forehead touches the earth. "Then I will be the second," {soul("he")} says. # mood: 0=moved, you=relief
        ~ soul_do("peace")
    - else:
        "You will regret this," {soul("he")} calls after you, and {soul("his")} voice is hoarse with hatred. "Do you hear me? You will regret it!" You do not answer. But when you look back from the bridge, {soul("he")} has not picked up {soul("his")} weapon. {soul("He")} is sitting in the grass and looking at {soul("his")} hands. # mood: 0=bitter, you=calm
        ~ soul_do("respect")
    }
    ~ trait("righteous", 5)
    ~ dao(0.02)
    ~ log("Held the life of {soul("name")} in one hand, and let it go.")
+ {soul_can("pill")} [Kneel down, and put a Meridian Healing Pill between {soul("his")} lips]
    {soul("He")} thinks that it is poison, and {soul("he")} tries to spit it out. Then the warmth runs through {soul("his")} meridians, and {soul("his")} wounded arm moves. {soul("His")} eyes grow wide. An outer disciple saves for a whole year to buy such a pill. # mood: 0=shock, you=calm
    "I came to kill you," {soul("he")} says, and then {soul("he")} cannot go on, because {soul("he")} is weeping. {soul_is("proud"): It takes {soul("him")} a long time to say the next words, for {soul("he")} has never said them before. "I was wrong about you, {name}."|"This life was over. You have given it back to me. I will not use it against you, {name}. I swear it."} # mood: 0=weep, you=warm
    ~ soul_do("heal")
    ~ trait("righteous", 6)
    ~ dao(0.03)
    ~ log("Healed {soul("name")}, who had come to kill you.")
+ {not soul_can("pill")} [§lock:a Meridian Healing Pill§Kneel down, and heal {soul("him")}]
+ {attr("dao_heart") >= 22} [Let {soul("him")} swear before Heaven that it ends today (Dao Heart 22)]
    "Swear it," you say. "Not to me. To Heaven." Your voice is so calm that {soul("he")} understands: you will accept both answers. Heaven hears the oath of a cultivator. Whoever breaks it meets it again in the lightning of the next tribulation. # mood: 0=fear, you=power
    {soul("name")} lifts two fingers to the sky and swears, word by word, and then you swear the same. There is not a single cloud. Yet far away it thunders once, and both of you turn pale. # mood: 0=awe, you=awe
    ~ soul_do("peace")
    ~ trait("calm", 5)
    ~ log("Ended the blood feud with {soul("name")} by an oath before Heaven.")
+ {attr("dao_heart") < 22} [§lock:Dao Heart 22§Let {soul("him")} swear before Heaven that it ends today]
- -> END

=== soul_avenger ===
# id: soul_avenger
# title: A Name Cut in Wood
# trigger: soul
# cg: frost_ground
# kind: people
A sword is standing in the ground in the middle of your path, and a white ribbon of mourning is tied around its hilt. Behind it somebody is kneeling, with a small wooden tablet in both hands. There is frost on {soul("his")} hair. {soul("He")} must have been here since long before dawn. # mood: 0=sad, you=surprise
"I greet you, {name}," {soul("he")} says without getting up. "I am {soul("name")}, {soul("sect") == "": a wandering cultivator|of the {soul("sect")}}." {soul("He")} is {soul("age")} years old and stands at {soul("realm")}, {soul_is("stronger"): a whole realm above you, and the air around {soul("him")} is as heavy as stone|{soul_is("weaker"): a whole realm below you, and {soul("he")} knows it|the same realm as you}}. {soul("He")} holds out the tablet to you. "Please read it. Read it aloud." # mood: 0=cold, you=doubt
There is only a name on it. Somebody who is no carpenter has cut it deep into the wood: {soul("other")}. The blood leaves your face. You see that last moment again, and you remember how quiet it was afterwards. # mood: 0=sad, you=shock
{
- soul_is("hot"):
    "Say it!" {soul("he")} screams, and {soul("he")} springs to {soul("his")} feet. "You were able to kill! Then you are able to say a name!" # mood: 0=rage, you=fear
- soul_is("calm"):
    "When we were poor, we shared one bowl of rice a day," {soul("he")} says. {soul("His")} voice is very quiet, and it does not tremble at all. "I have thought for a long time about what I should do with you. I am still thinking." # mood: 0=cold, you=fear
- soul_is("humble"):
    "{soul("other")} was the only one who ever asked me how I was," {soul("he")} says, and tears drop on {soul("his")} hands. "I am not brave. My legs have been shaking the whole way here. But nobody else has come, so I have come." # mood: 0=weep, you=shame
- else:
    "{soul("other")} was my friend," {soul("he")} says. "We wanted to see the next realm together. I am told that yours was the last face that my friend saw. So I wanted to see it too." # mood: 0=bitter, you=shame
}
Then {soul("he")} pulls the sword out of the frozen ground. "A cultivator's revenge is not late after ten years," {soul("he")} says. "But I did not want to let my friend wait for so long." # mood: 0=threat, you=resolve
+ [Say the name aloud, and draw your weapon]
    ~ trait("honest", 3)
    ~ soul_blood = soul_is("feud")
    "{soul("other")}," you say, loudly and clearly. Two crows fly up from the firs. {soul("name")} bows {soul("his")} head. "Thank you," {soul("he")} says, and {soul("he")} means it. Then {soul("he")} comes at you, and there is nothing in {soul("his")} eyes but the wish to end it. # fight: soul_duel # mood: 0=resolve, you=resolve
    -> soul_avenger_after
+ [Kneel down before the tablet, and bow three times]
    You lay your weapon aside, set the tablet on a stone, and touch the frozen ground with your forehead. Once. Twice. Three times. Your neck is bare. You hear how the blade is lifted, and how it remains in the air. # mood: 0=shock, you=closed
    {
    - soul_is("righteous") or soul_is("calm") or soul_is("humble"):
        Then it comes down, and it cuts deep into your shoulder, and not into your neck. "That was for {soul("other")}," says {soul("name")}, and {soul("his")} voice is breaking. "You bowed. I had not expected that you would bow. The rest I leave to Heaven." {soul("He")} takes the tablet in {soul("his")} arms and carries it away. # mood: 0=weep, you=pain
        ~ soul_do("peace")
    - else:
        Then it comes down, and it cuts deep into your shoulder. "I cannot kill somebody who is kneeling," {soul("he")} says, trembling with hatred. "Get up one day, {name}! I will wait until you are standing!" # mood: 0=rage, you=pain
        ~ soul_do("respect")
    }
    ~ injure(45)
    ~ trait("humble", 5)
    ~ dao(0.02)
    ~ log("Bowed three times before the tablet of {soul("other")}, and {soul("name")} held the sword.")
+ [Tell {soul("him")} how {soul("other")} died, and leave nothing out]
    You tell it from the beginning. You do not make yourself better than you were, and you do not make {soul("other")} worse. It takes as long as an incense stick burns. {soul_is("hot"): Twice {soul("he")} lifts the sword, and twice {soul("he")} lets it sink again.|{soul("name")} does not interrupt you a single time.} # mood: 0=bitter, you=sad
    "I have asked five people, and they told me five stories," {soul("he")} says at the end. "Yours is the only one in which you are guilty. That is why I believe it." {soul("He")} unties the white ribbon from the sword and knots it around your wrist. "Wear it for one year. When the year is over, I will know what I want from you." # mood: 0=sad, you=surprise
    ~ soul_do("respect")
    ~ trait("honest", 6)
    ~ log("Told {soul("name")} the truth about the death of {soul("other")}, and wore a white ribbon for a year.")
+ ["I have crossed swords with many people. I do not know this name."]
    ~ soul_do("insult")
    ~ trait("ruthless", 5)
    ~ soul_blood = soul_is("feud")
    "You do not know it," {soul("he")} repeats slowly. The grief disappears from {soul("his")} face, and only hatred remains. "Then I will teach it to you, {name}. You will remember it until your last breath, and that will not be long." # fight: soul_duel # mood: 0=rage, you=cold
    -> soul_avenger_after
- -> END

=== soul_avenger_after ===
{
- won and soul_blood:
    The wooden tablet has fallen into the frost between the two of you. {soul("name")} stretches out {soul("his")} hand for it, and {soul("he")} cannot reach it. {soul("He")} does not beg for {soul("his")} life. {soul("He")} only says the name of {soul("his")} friend, again and again, very softly. You stand above {soul("him")} with your blade in your hand. Now you must decide what becomes of {soul("him")}. # mood: 0=weep, you=think
    ~ log("Defeated {soul("name")}, who had come to avenge {soul("other")}.")
- won:
    You pick up the wooden tablet, wipe the frost from it and put it into {soul("his")} hand. {soul("His")} fingers close around it. "I was too weak," {soul("he")} says to the name in the wood, and tears run down {soul("his")} face. "Forgive me. I was too weak." You lay your cloak over {soul("his")} shoulders before you go. One grave is enough. # mood: 0=weep, you=sad
    ~ soul_do("respect")
    ~ trait("righteous", 3)
    ~ log("Defeated {soul("name")}, who had come to avenge {soul("other")}, and let it be enough.")
- else:
    When you wake up, the white ribbon is tied around your own wrist, and the tablet is standing beside your head in the frost. Under the name somebody has cut one more word: "Remember." You are alive. Every breath hurts. You lie there for a long time, and you understand that {soul("he")} did not leave you your life out of kindness. # mood: 0=cold, you=hurt
    ~ soul_do("peace")
    ~ dao(0.01)
    ~ log("{soul("name")} avenged {soul("other")} on you, and left you alive so that you would remember.")
}
-> END

// ================================================================ The rival: a bet, a day, a wall
=== soul_rival_bet ===
# id: soul_rival_bet
# title: Three Months
# trigger: soul
# cg: ev_outer_exam
# kind: people
The morning training is over, but nobody goes home. A ring of people has formed under the golden trees, more than a hundred of them, and all of them are looking at you. # mood: 0=proud, you=surprise
In the middle of the ring stands {soul("name")}. {soul("He")} is {soul("age")} years old and at {soul("realm")}. For a long time {soul("he")} has counted as the strongest of those who stand at your height in the {sect}, and nobody ever doubted it. Then people began to speak your name. # mood: 0=cold, you=think
{
- soul_is("hot"):
    "Every day I have to hear about you!" {soul("he")} shouts, and {soul("his")} face is red with anger. "{name} this, and {name} that! In the morning, at noon, and in my sleep! I have had enough of it! Let us settle it!" # mood: 0=rage, you=surprise
- soul_is("cunning"):
    "Dear {given}," {soul("he")} says with a friendly smile, and just loudly enough for everybody. "People compare the two of us all the time. I find that unfair to you. Should we not help them, so that nobody has to guess any longer?" # mood: 0=sneer, you=doubt
- else:
    "People put your name beside mine," {soul("he")} says. "I have worked half my life for my place, and I do not like to share it. I tell you this openly and to your face. You have earned that much." # mood: 0=resolve, you=think
}
"In three months, on the test ground, before the elders! If I lose, I will pay you {soul("n")} spirit stones, and I will call you Senior {male: Brother|Sister} before everybody. If you lose, you will do the same for me." # mood: 0=proud, you=shock
A murmur runs through the ring. "{soul("n")} spirit stones!" "{surname} will not dare. Nobody has beaten {soul("given")} for years!" "Be quiet! I want to hear the answer!" Your heart beats faster. Whoever refuses now loses face before a hundred people, and whoever accepts may lose a great deal more. # mood: 0=smile, you=resolve
+ ["In three months. And bring the spirit stones with you."]
    The crowd cheers so loudly that the birds fly up from the roofs. For the first time {soul("name")} looks at you as one looks at somebody who counts. "I will bring them," {soul("he")} says. "You bring everything that you have." # mood: 0=proud, you=resolve
    Before evening the bet is written on the wall of the training ground, with both your names under it. You pass it every morning, and every night you train for an hour longer than before. # mood: 0=resolve, you=power
    ~ soul_do("rival")
    ~ trait("proud", 4)
    ~ insight(0.04)
    ~ log("Accepted the bet of {soul("name")}: a duel in three months, for {soul("n")} spirit stones.")
+ {attr("qi_control") >= 22} [Answer with a falling leaf (Qi Control 22)]
    You say nothing, and you lift one finger. A golden leaf that is just falling from the tree stops in the air. Then it splits along its middle, and two halves of exactly the same size sink to the ground. Nobody in the ring makes a sound. "Qi as thin as a hair," somebody whispers at last. # mood: 0=shock, you=calm
    The smile is gone from {soul("name")}'s face. {soul("He")} looks at the two halves, and then {soul("he")} cups {soul("his")} fists before you. "Three months," {soul("he")} repeats, and now {soul("he")} is in deadly earnest. # mood: 0=resolve, you=proud
    ~ soul_do("respect")
    ~ soul_do("rival")
    ~ trait("calm", 4)
    ~ log("Accepted the bet of {soul("name")} with one split leaf: a duel in three months, for {soul("n")} spirit stones.")
+ {attr("qi_control") < 22} [§lock:Qi Control 22§Answer with a falling leaf]
+ ["You are better than I am. We do not need a bet for that."]
    Laughter breaks out around you. "A coward!" "I told you so!" Your ears burn, but you bow, and you mean what you have said. # mood: 0=shock, you=shame
    {soul("name")} is not laughing. {soul_is("cunning"): Relief flashes up in {soul("his")} eyes, so quickly that only you notice it. "How wise of you," {soul("he")} says softly.|{soul("He")} stares at you, and {soul("he")} looks almost robbed. "I did not want it as a present!" {soul("he")} calls after you. "Do you hear? Not as a present!"} That evening an old sword master, who never speaks to anybody, greets you first. # mood: 0=bitter, you=calm
    ~ soul_do("respect")
    ~ trait("humble", 5)
    ~ dao(0.02)
    ~ log("Refused the bet of {soul("name")} before a hundred people, and bowed.")
+ ["Why wait for three months? Because you are afraid today?"]
    The whole ring roars with laughter. {soul("name")} turns pale, and then {soul("he")} turns dark red. {soul("His")} hand flies to {soul("his")} weapon, and two friends have to hold {soul("him")} by the arms. # mood: 0=rage, you=sneer
    "Three months," {soul("he")} says between {soul("his")} teeth. "I wanted a fair duel. Now I want to see you crawl." By evening everybody in the sect is repeating your words, and nobody dares to repeat them in front of {soul("him")}. # mood: 0=threat, you=proud
    ~ soul_do("insult")
    ~ soul_do("rival")
    ~ trait("proud", 5)
    ~ rumour("{name} has mocked {soul("name")} before a hundred people, and in three months they will meet on the test ground.")
    ~ log("Mocked {soul("name")}, and accepted a duel in three months for {soul("n")} spirit stones.")
- -> END

=== soul_rival_day ===
# id: soul_rival_day
# title: The Day of the Bet
# trigger: soul
# cg: ev_elder_test
# kind: people
Three months have passed, and people are standing on every step around the test ground. Even two elders have come who have not left their caves for years. On a flat stone between them lies a bag with {soul("n")} spirit stones. {soul_can("pay"): You put yours beside it.|The place beside it is empty. You do not have so much money, and your palms are wet. If you lose, everybody will see it.} # mood: 0=calm, you=think
{soul("name")} is waiting in the middle, in a freshly washed robe. People say that {soul("he")} has not taken a single day of rest. {soul("He")} stands at {soul("realm")} now, {soul_is("stronger"): a whole realm above you, and a groan went through the crowd when it became known|{soul_is("weaker"): a whole realm below you, and still {soul("he")} has come, although nobody would have blamed {soul("him")} for staying away|and that is the same realm as yours}}. # mood: 0=resolve, you=surprise
{
- soul_is("hot"):
    "At last!" {soul("he")} cries, and {soul("he")} cannot stand still. "I have counted the days! Ninety! I have counted every one of them!" # mood: 0=joy, you=resolve
- soul_is("cunning"):
    "You train in the evening, and you favour your right side," {soul("he")} says softly, so that only you can hear it. "I have watched you eleven times. You should close your shutters." # mood: 0=sneer, you=shock
- soul_is("honest"):
    "I did not sleep last night," {soul("he")} says quietly. "I wanted you to know that. If you are afraid too, then at least there are two of us." # mood: 0=shy, you=surprise
- else:
    "Whoever loses today, loses before everybody," {soul("he")} says, and {soul("he")} cups {soul("his")} fists. "Do not hold back. If I win, I want to be able to believe it." # mood: 0=resolve, you=resolve
}
"Ten spirit stones on {soul("given")}!" somebody shouts. "Ten on {surname}! I want to be rich tonight!" Then one of the elders opens his eyes, and every voice on the test ground falls silent at once. A bronze gong is struck. Your heart beats in your throat. # mood: 0=resolve, you=resolve
+ [Cup your fists, and fight by the rules]
    You bow to each other, exactly as deeply as the rules demand. The sand between you begins to tremble before one of you has moved a foot. Then both of you move at the same moment, and the people on the lowest step throw themselves to the ground. # fight: soul_spar # mood: 0=resolve, you=resolve
    -> soul_rival_day_after
+ [Fight in earnest, so that nobody will ever ask for a second duel]
    ~ trait("ruthless", 4)
    You do not bow. You let your killing intent rise, cold and naked, and a cry goes through the rows. One elder half gets up from his seat. "So that is how you want it," says {soul("name")}, and {soul("he")} turns pale. But {soul("he")} does not step back. # fight: soul_duel # mood: 0=fear, you=threat
    -> soul_rival_day_after
+ {attr("comprehension") >= 22} ["Forget the bet. Show me your best move, and I will show you mine." (Comprehension 22)]
    You have thought about {soul("his")} art for three months, and you know where it breaks. You tell {soul("him")}, before everybody. {soul("name")} stares at you. Then {soul("he")} laughs aloud and tells you where yours breaks. # mood: 0=shock, you=smile
    The two of you go through both arts on the sand until the sun sets, and nobody leaves. When you finish, the two old elders are standing. Nobody can remember when that last happened. Your spirit stones go back into your own bags, and nobody asks who has won. # mood: 0=joy, you=joy
    ~ soul_do("respect")
    ~ soul_do("insight")
    ~ insight(0.1)
    ~ trait("calm", 4)
    ~ rumour("On the test ground {name} and {soul("name")} were to fight for {soul("n")} spirit stones. They taught each other until sunset instead.")
    ~ log("Did not fight {soul("name")} on the day of the bet. You taught each other until sunset.")
+ {attr("comprehension") < 22} [§lock:Comprehension 22§"Forget the bet. Show me your best move, and I will show you mine."]
+ [Admit before everybody that you are not ready, and pay]
    The whistling begins before you have finished speaking. {soul_can("pay"): You push your bag with {soul("n")} spirit stones across the stone.|You empty your purse on the stone, and everybody can see that it is not enough.} "Senior {soul("he") == "he": Brother|Sister} {soul("name")}," you say aloud, because that was the bet, and you keep it. # mood: 0=shock, you=shame
    {soul_is("proud"): {soul("He")} has won, and {soul("he")} does not know what to do with {soul("his")} hands. "I trained for ninety days," {soul("he")} says with a bitter face. "For this?"|"That took more courage than fighting," {soul("he")} says, so quietly that nobody else hears it.} # mood: 0=bitter, you=tired
    ~ soul_do("pay")
    ~ trait("honest", 4)
    ~ dao(0.02)
    ~ log("Lost the bet against {soul("name")} without a fight, and paid.")
- -> END

=== soul_rival_day_after ===
{won:
    For three breaths there is not a sound on the test ground. Then the crowd roars. "{surname} has won!" "Impossible!" "I said so! I said so from the beginning!" One of the old elders nods to you, a single time. # mood: 0=shock, you=joy
    {soul("name")} takes the bag with {soul("n")} spirit stones and carries it to you with both hands, and everybody can see what each step costs {soul("him")}. "Senior {male: Brother|Sister} {surname}," {soul("he")} says, loudly enough for the last row. {soul_is("cunning"): Only {soul("his")} eyes say something else.|"I have never trained as I have trained in these three months," {soul("he")} adds, more quietly. "I have to thank you for that. And I will come again."} # mood: 0=bitter, you=proud
    ~ soul_do("get")
    ~ rumour("{name} has beaten {soul("name")} on the test ground, before the elders, and has won {soul("n")} spirit stones.")
    ~ log("Won the bet against {soul("name")}, and {soul("n")} spirit stones with it.")
- else:
    The crowd is shouting, and it is not your name. You get up on your knees with sand between your teeth. {soul_can("pay"): You take the bag with {soul("n")} spirit stones and carry it across the whole test ground.|You empty your purse into {soul("his")} hands. It is not enough, and everybody sees it.} # mood: 0=proud, you=hurt
    "Senior {soul("he") == "he": Brother|Sister} {soul("name")}," you say, and your face burns. {soul_is("hot"): {soul("He")} gives you a blow on the shoulder that nearly throws you down again. "What a fight!" {soul("he")} cries. "Next year again! Promise me!"|{soul("He")} bows to you, and it is not mockery. "For a moment I thought that I had lost," {soul("he")} says quietly.} You will remember this day, and you will train for the next one. # mood: 0=smile, you=resolve
    ~ soul_do("pay")
    ~ trait("humble", 3)
    ~ dao(0.01)
    ~ log("Lost the bet against {soul("name")} on the test ground.")
}
-> END

=== soul_rival_wall ===
# id: soul_rival_wall
# title: The One Who Did Not Knock
# trigger: soul
# cg: gate_night
# kind: people
Somebody has been standing outside your gate for an hour. You felt it while you were cultivating: a Qi that you know well, restless and uneven, which came up to the gate and stopped there. {soul("He")} does not knock, and {soul("he")} does not leave. In the end you take a lamp and go out into the cold. # mood: 0=tired, you=doubt
It is {soul("name")}, your rival. {soul("He")} has become thin, and under {soul("his")} robe you can see the edge of a bandage. {soul_is("proud"): "I was only passing by," {soul("he")} says at once. Nobody passes by here in the middle of the night.|"Forgive the late hour," {soul("he")} says, and {soul("he")} does not know where to look.} # mood: 0=shame, you=surprise
You have heard about it, as everybody has. {soul("He")} stood before the great wall that ends {soul("realm")}, and the wall threw {soul("him")} back. Of ten who try it, seven fail, and at least one of them dies. Whoever fails too often remains where {soul("he")} is until the end of {soul("his")} life. # mood: 0=sad, you=think
"I know what it means that I come to you, of all people," {soul("he")} says, and every word is an effort. "But you know my mistakes better than my own master does. You have looked for them long enough. Please tell me what I am doing wrong." Then, for the first time since you have known each other, {soul("name")} bows to you. {soul_is("humble"): {soul("His")} forehead almost touches the snow.|{soul("His")} back is stiff, and {soul("his")} ears have turned dark red.} # mood: 0=shame, you=shock
If you stay silent, you will perhaps be rid of your rival for ever. If you help, {soul("he")} may overtake you. # mood: you=think
+ [Tell {soul("him")} everything that you know, until the sun rises]
    "You hold your breath before you strike," you say. "You do it in a fight, and I think that you do it before the wall as well." {soul("He")} opens {soul("his")} mouth to contradict you, and closes it again. You sit down on the steps together. You spare {soul("him")} nothing, and {soul("he")} asks about everything twice. # mood: 0=shock, you=calm
    When the sky turns grey, {soul("his")} Qi flows more quietly than you have ever felt it. "I would not have done this for you," {soul("he")} says at the gate. "I wanted to be honest about it. From today on I would." # mood: 0=moved, you=smile
    ~ soul_do("insight")
    ~ soul_do("favour")
    ~ insight(0.04)
    ~ trait("honest", 5)
    ~ log("Told a rival at your gate everything about the mistakes that you had seen in {soul("him")}.")
+ {attr("qi_control") >= 22} [Lay your hand on {soul("his")} back, and lead {soul("his")} Qi around once (Qi Control 22)]
    Whoever lets a stranger's Qi into the own meridians puts the own life into that stranger's hand. {soul("He")} knows that. {soul("He")} turns around and sits down with {soul("his")} back to you, and {soul("he")} is shivering, but not from the cold. # mood: 0=fear, you=resolve
    You lead {soul("his")} Qi once around the whole circle, slowly, past every scar that the wall has left. It hurts you as much as it hurts {soul("him")}. At the last gate {soul("he")} gives a cry. "There!" {soul("he")} says, and tears run down {soul("his")} face. "It opens there! I have always pushed at the wrong place!" # mood: 0=awe, you=pain
    ~ soul_do("luck")
    ~ soul_do("favour")
    ~ injure(6)
    ~ trait("loyal", 5)
    ~ dao(0.02)
    ~ log("Led the Qi of {soul("name")}, your rival, around the whole circle once.")
+ {attr("qi_control") < 22} [§lock:Qi Control 22§Lay your hand on {soul("his")} back, and lead {soul("his")} Qi around once]
+ ["I will not help you. But I will not laugh at you either."]
    {soul("He")} stands there for a while with {soul("his")} head lowered. Then {soul("he")} nods slowly. "That is more than most of them did," {soul("he")} says. "They sent me healing tea, and I heard them laughing on the stairs." # mood: 0=sad, you=calm
    {soul("He")} bows once more, not so deeply as before, and walks down the path. At the bend {soul("he")} stops. "I will find it by myself, then!" {soul("he")} calls up to you, and for the first time tonight you recognise {soul("his")} voice. # mood: 0=resolve, you=smile
    ~ soul_do("respect")
    ~ trait("honest", 3)
    ~ log("{soul("name")} asked for help at your gate. You refused, and you did not laugh.")
+ ["Bow lower. It is dark, and I could not quite see it."]
    {soul("name")} does not move. The lamp shines on {soul("his")} face, and you see how something in it dies. "I deserve that," {soul("he")} says at last, and {soul("his")} voice has no colour. "I would have deserved it if I had said it to you." # mood: 0=shock, you=sneer
    Then {soul("he")} straightens {soul("his")} back. "I will break through that wall, {name}, or I will die at it. If I live, I will come back. And you will bow, and there will be enough light." # mood: 0=threat, you=cold
    ~ soul_do("insult")
    ~ trait("ruthless", 5)
    ~ dao(-0.02)
    ~ log("{soul("name")} bowed before you and asked for help, and you laughed.")
- -> END

// ================================================================ The friend: wine, a loan, a debt, an oath
=== soul_drink ===
# id: soul_drink
# title: Wine on the Roof
# trigger: soul
# cg: roof_night
# kind: people
Something knocks on the roof tiles above your bed. When you climb up with a weapon in your hand, {soul("name")} is sitting there with two jars of wine and moves aside to make room for you. "Put that away," {soul("he")} says. "The sky is clear, and I do not want to drink alone." # mood: 0=smile, you=surprise
You sit down. Far below, the lamps of {soul("place")} go out one after another. {soul("name")} is {soul("age")} years old and stands at {soul("realm")}. By day {soul_is("proud"): {soul("he")} speaks only to people whom {soul("he")} thinks worthy of it|{soul_is("humble"): {soul("he")} hardly dares to raise {soul("his")} voice|{soul_is("hot"): one can hear {soul("him")} through three walls|{soul("he")} speaks about training and about the weather, like everybody}}}. But with every cup {soul("he")} becomes quieter, and after the fourth one {soul("he")} says something that {soul("he")} has never told you. # mood: 0=calm, you=calm
{
- soul_is("proud"):
    "Do you know why I hold my head so high? Because I am afraid. If I lower it one single time, everybody will see how frightened I am of being ordinary." # mood: 0=sad, you=surprise
- soul_is("humble"):
    "People think that I am modest. When I was young, I was the best of us, and I let everybody feel it. Then a friend wanted to prove himself to me, and he went into the forest alone. Since then I would rather be small." # mood: 0=sad, you=sad
- soul_is("ruthless"):
    "I have killed, and I do not regret all of them. But one had already put down his sword. It fell on a stone. Whenever it is very quiet, I hear it fall." # mood: 0=hollow, you=shock
- soul_is("cunning"):
    "I lie to everybody, every day. It is so easy, and people are so glad to believe it. You are the only one to whom I have not lied yet, and I do not know why. It frightens me." # mood: 0=shame, you=surprise
- soul_is("free"):
    "Everybody thinks that I love the open road. I am only afraid of the day when somebody needs me, and I am not good enough. So I always leave before that day comes." # mood: 0=sad, you=surprise
- else:
    "Six of us left our village to become immortals. I was the slowest one. I am the only one who is still alive. Some nights I say their names, so that at least somebody still says them." # mood: 0=sad, you=sad
}
{soul("He")} fills your cup. "Now you," {soul("he")} says. "One true word for another. What is it that you never tell anybody?" Beside your heart the gem beats once, slowly. # mood: 0=warm, you=think
+ ["I dream of a life that was not mine, and of three people who weep."]
    You did not want to say it. Now it is out, and it hangs in the cold air. {soul("name")} does not laugh. # mood: 0=surprise, you=sad
    {soul_is("cunning"): For a moment something sharp appears in {soul("his")} eyes, and you see how {soul("he")} pushes it away by force. "Do not tell that to anybody else," {soul("he")} says. "Not even to me, when I am sober."|"Do they weep because of you, or for you?" {soul("he")} asks after a while. You have never thought of that question before. "I do not know," you say. "Then find out," says {soul("name")}, and {soul("he")} lays half of {soul("his")} cloak around your shoulders.} # mood: 0=warm, you=moved
    ~ soul_do("favour")
    ~ trait("honest", 5)
    ~ setflag("told_the_dream")
    ~ log("Told {soul("name")} on a roof about the dream of three people who weep.")
+ ["I am afraid that everything I do will not be enough."]
    "Enough for what?" {soul("he")} asks. You think about it for a long time, and you find no answer. That surprises you. You have carried this fear with you for years, and you have never asked it what it wants. # mood: 0=surprise, you=think
    {soul("name")} knocks {soul("his")} cup against yours. "Then there are two of us," {soul("he")} says. "I feel better now. Is that bad?" You both laugh, and it is lighter in your chest than it has been for a long time. # mood: 0=laugh, you=laugh
    ~ soul_do("favour")
    ~ dao(0.03)
    ~ log("Drank with {soul("name")} on the roof until morning, and said a true word.")
+ ["Tell me yours to the end first. We have the whole night."]
    {soul("He")} looks at you to see whether you are only being polite. You are not. So {soul("he")} tells you all of it, from the beginning, with every name and every year. You do not give {soul("him")} advice, and you do not tell {soul("him")} that it was not {soul("his")} fault. You only listen. # mood: 0=moved, you=calm
    When the sky grows pale, {soul("he")} has finished, and the second jar is still full. "I have never told it to the end before," {soul("he")} says. There was much in it about pain, and also much about the way of Qi, and you will think about both. # mood: 0=relief, you=warm
    ~ soul_do("favour")
    ~ trait("calm", 4)
    ~ insight(0.05)
    ~ log("Listened to {soul("name")} on a roof for a whole night.")
+ ["You are drunk. Tomorrow you will be ashamed of this."]
    The warmth goes out of {soul("his")} face. "Yes," {soul("he")} says after a pause. "Probably." {soul("He")} closes the second jar very carefully, although it takes {soul("him")} three attempts, and stands up. # mood: 0=shame, you=calm
    {soul_is("proud"): "I will not trouble you with it again," {soul("he")} says, and it sounds like the closing of a door.|"Forget it, please," {soul("he")} says.} When you meet the next time, {soul("he")} greets you politely. {soul("He")} talks about the weather, and {soul("he")} does not look at you while {soul("he")} talks. # mood: 0=cold, you=think
    {soul_is("proud"):
        ~ soul_do("insult")
    }
    ~ trait("cunning", 3)
    ~ log("{soul("name")} said a true word on the roof, and you sent {soul("him")} to bed.")
- -> END

=== soul_loan ===
# id: soul_loan
# title: The Price of a Pill
# trigger: soul
# cg: room_day
# kind: people
{soul("name")} has been sitting at your table for as long as it takes an incense stick to burn. {soul("He")} has praised your tea twice, and {soul("he")} has not drunk any of it. Something is weighing on {soul("him")}, and you wait until {soul("he")} is ready to say it. # mood: 0=shy, you=calm
"I am full to the brim with Qi," {soul("he")} says at last. "I am {soul("age")} years old and at {soul("realm")}, and I will never be stronger than I am now. When I close my eyes, I see the wall in front of me." What {soul("he")} lacks is the pill. Without it, nearly everybody who tries to enter the next realm dies or is crippled. With it, there is hope. That is why such a pill costs more than a farm. # mood: 0=resolve, you=think
"I have sold my second sword, my winter coat and the ring of my mother. I still need {soul("n")} spirit stones." # mood: 0=shame, you=surprise
{
- soul_is("proud"):
    {soul("He")} says it to the table and not to you. "I have never asked anybody for anything in my life. I have practised this sentence for three days. Now I have said it, and I will not say it a second time." # mood: 0=shame, you=think
- soul_is("humble"):
    {soul("He")} slides down from the chair and wants to kneel, and you only just catch {soul("his")} arm. "I know that I am not worth so much," {soul("he")} whispers. "I would understand it if you laughed." # mood: 0=weep, you=shock
- soul_is("cunning"):
    "Look at it as a merchant would," {soul("he")} says with {soul("his")} usual smile. "A friend who stands one realm higher is worth ten times as much." But {soul("his")} fingers are turning the cup around and around, and then the smile breaks. "Please," {soul("he")} says. # mood: 0=fear, you=doubt
- else:
    "I have thought about it for three nights," {soul("he")} says. "You are the only one whom I can ask without being ashamed. I will pay it back in one year. If I am alive." # mood: 0=sad, you=think
}
You believe that {soul("he")} means it. But you also know that people have lost both in this way, the money and the friend. # mood: you=think
+ {soul_can("pay")} [Count out {soul("n")} spirit stones, and do not ask for a paper]
    You put the bag into {soul("his")} hands. {soul("He")} looks around for a brush, because {soul("he")} wants to sign for it. "Leave it," you say. "You told me when you will pay it back. That is enough for me." # mood: 0=shock, you=warm
    {soul("name")} presses the bag against {soul("his")} chest with both arms and cannot speak. {soul_is("proud"): At the door {soul("he")} turns around once more. "Nobody has ever trusted me with my own word before," {soul("he")} says roughly.|At the door {soul("he")} bows so deeply that {soul("his")} hair touches the threshold.} You watch {soul("him")} go, and you hope with all your heart that you will see {soul("him")} again. # mood: 0=weep, you=think
    ~ soul_do("pay")
    ~ soul_do("favour")
    ~ trait("loyal", 5)
    ~ log("Lent {soul("name")} {soul("n")} spirit stones for a breakthrough pill, on nothing but a word.")
+ {soul_can("pay")} [Lend {soul("n")} spirit stones, and let {soul("him")} sign for them with a drop of blood]
    "Of course," {soul("he")} says at once, and {soul("he")} cuts {soul("his")} thumb. The drop sinks into the paper and glows for a moment. Whoever breaks a contract of blood feels it in the meridians, for as long as the paper exists. # mood: 0=surprise, you=calm
    {soul("He")} counts the spirit stones, bows and hides them under {soul("his")} robe. {soul_is("honest"): "It is better so," {soul("he")} says. "Now I do not have to hope that you trust me. You can be sure."|Only at the door does {soul("he")} hesitate for a moment, as if {soul("he")} wanted to say something. Then {soul("he")} only says, "In one year."} # mood: 0=resolve, you=think
    ~ soul_do("pay")
    ~ soul_do("respect")
    ~ setflag("blood_note " + soul("name"))
    ~ trait("calm", 4)
    ~ log("Lent {soul("name")} {soul("n")} spirit stones against a drop of blood.")
+ {not soul_can("pay")} [§lock:{soul("n")} spirit stones§Lend {soul("him")} the money]
+ ["I cannot give it to you. But I can help you to earn it."]
    For twelve days you hunt together, from the first light until you can no longer see the arrow on the string. You sleep in turns under one cloak. On the ninth day a boar throws you against a tree, and {soul("name")} stands over you with a broken spear and does not give way. # mood: 0=resolve, you=pain
    At the end {soul("he")} has most of what {soul("he")} needs, and you have two cracked ribs. "I came to borrow money," {soul("he")} says on the way home, and {soul("he")} shakes {soul("his")} head. "I do not know what this is that I got." # mood: 0=moved, you=smile
    ~ wait(12)
    ~ soul_do("favour")
    ~ injure(10)
    ~ trait("loyal", 4)
    ~ log("Hunted with {soul("name")} for twelve days, to earn the price of a pill.")
+ ["No. Money has ended better friendships than ours."]
    {soul("He")} closes {soul("his")} eyes for a moment. {soul_is("honest") or soul_is("calm"): Then {soul("he")} nods. "You say it to my face," {soul("he")} says. "The others said that they would think about it, and then they were never at home."|"I see," {soul("he")} says, and {soul("he")} stands up too quickly, and the cup falls over. "Forget that I asked."} # mood: 0=sad, you=calm
    You wipe the tea from the table when {soul("he")} has gone. The chair is still warm. If {soul("he")} tries it without the pill, you think, then you will hear of it. # mood: 0=cold, you=sad
    {
    - soul_is("proud"):
        ~ soul_do("insult")
    - soul_is("honest") or soul_is("calm"):
        ~ soul_do("respect")
    }
    ~ trait("honest", 4)
    ~ log("{soul("name")} asked you for {soul("n")} spirit stones for a pill. You refused.")
- -> END

=== soul_debt ===
# id: soul_debt
# title: One Year Later
# trigger: soul
# cg: ev_city_market
# kind: people
A year has passed since you lent {soul("name")} {soul("n")} spirit stones for a pill. "In one year," {soul("he")} said then. You have not spoken about it since, and neither has {soul("he")}. Today you see {soul("him")} on the other side of the street, in the middle of the crowd. {soul("He")} stands at {soul("realm")} now. # mood: 0=calm, you=think
{
- soul_is("cunning") or (soul_is("free") and not soul_is("honest")):
    -> soul_debt_bad
- else:
    -> soul_debt_good
}

=== soul_debt_good ===
{soul("He")} is wearing the same old robe as a year ago, and it has been mended at both elbows. With one hand {soul("he")} is pressing a small bag against {soul("his")} chest. When {soul("he")} sees you, {soul("his")} face becomes serious, and {soul("he")} comes straight towards you through the crowd. # mood: 0=resolve, you=surprise
"{soul("n")} spirit stones," {soul("he")} says, and {soul("he")} holds the bag out to you with both hands. "Please count them." {soul_is("proud"): {soul("He")} lifts {soul("his")} chin. "I do not want anybody to be able to say that I owe something to anybody."|{soul_is("humble"): "I am sorry that it took me so long," {soul("he")} adds, although the year ends only today.|"I said one year. It is one year today."}} # mood: 0=proud, you=moved
Then you see {soul("his")} hands. The skin is cracked and full of new scars, and one nail is missing. So that is how {soul("he")} has earned it: in the mines, or as a carrier, at night, when nobody from the sects could see it. The bag is worn and full to the last corner. You understand that it is everything {soul("he")} has. # mood: 0=tired, you=shock
+ [Take the bag, and count the spirit stones in front of {soul("him")}]
    You count them on the edge of a well, one by one, and {soul("he")} counts silently with you. {soul("His")} lips move. "{soul("n")}," you say at the end. "It is right." # mood: 0=resolve, you=calm
    {soul("He")} breathes out, and {soul("his")} whole back becomes straight. People pay their debts for many reasons. {soul("name")} paid this one so that {soul("he")} could stand before you like this. {soul_is("proud"): "If you ever need something," {soul("he")} says, "I will also want to be asked only once."|"Thank you," {soul("he")} says. "For the money. And that you counted it."} # mood: 0=relief, you=smile
    ~ soul_do("get")
    ~ soul_do("respect")
    ~ trait("honest", 3)
    ~ log("{soul("name")} paid back {soul("n")} spirit stones, to the day.")
+ [Take the bag, and take {soul("him")} to the best kitchen in the street]
    "And now you will eat," you say. {soul("He")} wants to refuse, but {soul("his")} stomach answers first, so loudly that two women turn around. {soul("name")} turns red up to the ears, and then you both have to laugh. # mood: 0=shame, you=laugh
    {soul("He")} eats three bowls, and between the second and the third {soul("he")} tells you about the year. {soul("He")} does not complain. "It was the best money that I have ever had," {soul("he")} says. "Every single morning I knew why I was getting up." # mood: 0=joy, you=warm
    ~ soul_do("get")
    ~ soul_do("favour")
    ~ trait("loyal", 4)
    ~ log("{soul("name")} paid back {soul("n")} spirit stones, and you ate three bowls together.")
+ ["Keep it. You need it more than I do."]
    {
    - soul_is("proud"):
        {soul("His")} face turns white. "What do you think I am?" {soul("he")} says, very quietly. "A beggar?" {soul("He")} pushes the bag against your chest and lets go of it. It falls to the ground between you, and neither of you picks it up. In the end {soul("he")} takes it and walks away without a greeting. # mood: 0=angry, you=shock
        ~ soul_do("insult")
    - else:
        {soul("He")} does not understand at first. Then {soul("his")} lips begin to tremble. "I have thought about this moment for a year," {soul("he")} says. "I have imagined everything. But not this." {soul("He")} holds the bag as if it were alive. Tomorrow, {soul("he")} says, {soul("he")} will buy medicine for {soul("his")} old master, and a coat. And {soul("he")} will tell them both whom they have to thank for it. # mood: 0=weep, you=warm
        ~ soul_do("favour")
    }
    ~ trait("righteous", 5)
    ~ dao(0.02)
    ~ log("{soul("name")} brought back {soul("n")} spirit stones, and you did not take them.")
- -> END

=== soul_debt_bad ===
{soul("He")} is wearing a new robe of blue silk, and a piece of green jade hangs from {soul("his")} belt. {soul("He")} is laughing with three friends. Then {soul("he")} sees you, and the laughter stops. For a moment {soul("he")} looks for a way into the crowd. There is none, and so {soul("he")} comes to you with open arms. # mood: 0=fear, you=doubt
"My dear {given}!" {soul("he")} cries. "Of course I have thought of it. Every single day! But the times are bad, and everything has become so expensive. Next year, certainly! {soul_is("proud"): You will not insult an old friend because of such a small sum, will you?|You do not need it so urgently, do you?}" # mood: 0=smile, you=cold
You look at the jade on {soul("his")} belt. It alone is worth half of the sum. Anger rises in you, and it is hot in your throat. You gave {soul("him")} {soul("n")} spirit stones when nobody else gave {soul("him")} anything. A few people have already stopped to listen. # mood: 0=doubt, you=angry
+ {flag("blood_note " + soul("name"))} [Take the paper with the drop of blood out of your sleeve]
    You do not say anything. You only hold the paper in the light, and the old drop begins to glow. {soul("name")}'s hand flies to {soul("his")} stomach, and {soul("his")} face twists with pain. So {soul("he")} has felt it for days already. # mood: 0=pain, you=calm
    {soul("n")} spirit stones suddenly appear from {soul("his")} sleeve, from {soul("his")} boot and from the purses of {soul("his")} three friends. You count them, and then you tear the paper in two. {soul("He")} gasps with relief. "I would have paid," {soul("he")} says, and {soul("he")} cannot look at you. "I would really have paid." # mood: 0=shame, you=cold
    ~ soul_do("get")
    ~ trait("calm", 4)
    ~ log("{soul("name")} did not want to pay back {soul("n")} spirit stones. The drop of blood remembered it.")
+ [Say aloud, before the whole street, what {soul("he")} owes you]
    "A year ago you wept in my room for a pill!" you say, and your voice carries to the end of the street. "I gave you {soul("n")} spirit stones! Where are they?" The street falls silent. "Is that not the one with the jade?" "Shame!" somebody calls from a window. # mood: 0=shock, you=angry
    {soul("name")} tears the jade from {soul("his")} belt and throws it at your feet, and then {soul("his")} purse, and then {soul("his")} rings. "There!" {soul("he")} hisses, white to the lips. "Now you have it all. And you no longer have a friend." # mood: 0=rage, you=cold
    ~ soul_do("get")
    ~ soul_do("insult")
    ~ trait("hot", 5)
    ~ log("Demanded {soul("n")} spirit stones back from {soul("name")} before the whole street, and got them.")
+ {attr("charm") >= 22} ["I did not come for the money. What has become of you?" (Charm 22)]
    {soul("He")} wants to laugh, and the laugh fails. You wait. The three friends look at each other and suddenly have something else to do. "I was so afraid when I took that pill," {soul("name")} says at last, without {soul("his")} smile. "Afterwards I wanted to have everything at once. I did not want to be anybody who has debts." # mood: 0=shame, you=calm
    In the evening somebody knocks at your door. It is {soul("name")}, in the old robe, without the jade. {soul("He")} has {soul("n")} spirit stones in a sack, and {soul("he")} stays until midnight. # mood: 0=sad, you=smile
    ~ soul_do("get")
    ~ soul_do("respect")
    ~ trait("calm", 4)
    ~ log("{soul("name")} had forgotten a debt of {soul("n")} spirit stones, and then remembered it.")
+ {attr("charm") < 22} [§lock:Charm 22§"I did not come for the money. What has become of you?"]
+ ["Keep it. I only wanted to know what your word is worth."]
    You say it quite calmly, and you go on. Behind you nobody speaks. You have lost {soul("n")} spirit stones, and you feel every single one of them. But the anger is gone before you reach the corner, and that is worth something too. # mood: 0=shock, you=calm
    When you turn around once more, the three friends have moved a little away from {soul("him")}. From this day on nobody in that street will lend {soul("name")} a single copper coin. # mood: 0=shame, you=cold
    ~ soul_do("insult")
    ~ trait("proud", 4)
    ~ dao(0.02)
    ~ rumour("{soul("name")} did not pay back {soul("n")} spirit stones to {name}, who only laughed and went away.")
    ~ log("{soul("name")} did not pay back {soul("n")} spirit stones. You let it go.")
- -> END

=== soul_sworn ===
# id: soul_sworn
# title: Three Bows
# trigger: soul
# cg: ev_realm_shrine
# kind: people
{soul("name")} has asked you to come to a small shrine at sunrise, and {soul("he")} did not say why. When you arrive, three sticks of incense are already burning, and a bowl of clear wine is standing on the altar. {soul("He")} has washed, and {soul("he")} is wearing {soul("his")} best robe. You have never seen {soul("him")} so nervous. # mood: 0=shy, you=surprise
{soul("He")} is {soul("age")} years old and stands at {soul("realm")}. In all these years {soul("he")} has turned {soul("his")} back in a fight to very few people, and you are one of them. # mood: 0=calm, you=think
{
- soul_is("proud"):
    "I have looked for somebody whom I could call my equal without lying," {soul("he")} says. "I have looked for a long time. I had given up, and then I met you." # mood: 0=proud, you=moved
- soul_is("humble"):
    "I have no family any more," {soul("he")} says, and {soul("he")} looks at {soul("his")} hands. "If you do not want to, I will understand it. I only wanted to have asked somebody once in my life." # mood: 0=shy, you=moved
- soul_is("cunning"):
    "I know what you are thinking," {soul("he")} says. "You are asking yourself what I want to gain by it. I have asked myself the same question for three days. There is nothing. I could not believe it myself." # mood: 0=shame, you=surprise
- soul_is("hot"):
    "I am no good at speeches!" {soul("he")} says, much too loudly for such a quiet place. "I would die for you! So let us say it before Heaven, and then it is said!" # mood: 0=resolve, you=moved
- else:
    "Nobody can choose the family into which one is born," {soul("he")} says. "But this family one can choose. I have chosen. Now I would like to know whether you choose me too." # mood: 0=warm, you=moved
}
Your heart beats faster, for an oath between sworn siblings is more than a word between friends. Heaven hears it. From that moment on, the enemies of the one are also the enemies of the other. Whoever breaks it carries a crack in the Dao heart, and it will open at the next tribulation. {soul("name")} pricks {soul("his")} thumb, and a drop falls into the bowl. Then {soul("he")} holds the knife out to you, with the handle first. # mood: 0=resolve, you=think
+ [Prick your thumb, and bow three times beside {soul("him")}]
    You bow to Heaven. You bow to the earth and to those who lie in it. Then you turn and bow to each other, so deeply that your foreheads almost touch. "We were not born under one roof," {soul("he")} says, and you say it with {soul("him")}. "From today on there is one roof." # mood: 0=closed, you=closed
    When you lift your heads, the smoke of the three sticks has become one single thread. It rises straight up into the sky, although the wind is moving the bamboo. Neither of you dares to speak. "{given}," {soul("he")} says at last, and {soul("his")} voice breaks. "Now I have somebody." # mood: 0=weep, you=awe
    ~ soul_do("sworn")
    ~ trait("loyal", 6)
    ~ dao(0.03)
    ~ log("Swore an oath with {soul("name")} before Heaven. From this day on you are sworn siblings.")
+ ["First hear what you are binding yourself to."]
    You tell {soul("him")} what you tell nobody: that you wake up at night with your hand on your chest, that somebody in a grey robe is looking for something, and that whoever stands beside you may one day stand in the way of something terrible. {soul("name")} listens without a word. # mood: 0=shock, you=sad
    {soul_is("cunning"): "That is a very bad bargain," {soul("he")} says slowly. Then {soul("he")} begins to smile, and this time the smile reaches {soul("his")} eyes. "I will take it."|"Is that all?" {soul("he")} asks. {soul("His")} face has turned pale, but {soul("he")} does not lower the knife. "I thought that you wanted to say no."} You bow three times, and the oath is heavier than before, because both of you know what it weighs. # mood: 0=resolve, you=moved
    ~ soul_do("favour")
    ~ soul_do("sworn")
    ~ trait("honest", 6)
    ~ dao(0.03)
    ~ log("Told {soul("name")} the truth about your enemies, and then swore an oath with {soul("him")} before Heaven.")
+ ["Not today. One should not swear such an oath in haste."]
    The hand with the knife sinks slowly. "I have thought about it for a year," {soul("he")} says. "Then give me a year too," you answer. "If I say yes, I want to be able to keep it for a thousand." # mood: 0=sad, you=calm
    {soul_is("hot"): {soul("He")} kicks a stone into the bamboo. Then {soul("he")} scratches {soul("his")} head and laughs a little. "You are right, and I hate it," {soul("he")} says.|{soul("He")} is silent for a while, and then {soul("he")} nods. "That is a better answer than a quick yes," {soul("he")} says.} You drink the wine together, and the incense burns down beside you. # mood: 0=smile, you=smile
    ~ soul_do("respect")
    ~ trait("calm", 5)
    ~ log("{soul("name")} offered you an oath before Heaven. You asked for time.")
+ ["I do not swear anything to anybody. I walk my road alone."]
    {soul("He")} looks at you, and {soul("he")} goes on holding out the knife for a moment, because {soul("his")} hand has not yet understood it. Then {soul("he")} takes the bowl from the altar and pours the wine on the ground, slowly, to the last drop. # mood: 0=shock, you=cold
    "Then forgive the disturbance," {soul("he")} says, and {soul("he")} bows as one bows to a stranger. You remain behind alone with the three sticks of incense. They burn for a long time. # mood: 0=sad, you=think
    ~ soul_do("insult")
    ~ trait("free", 6)
    ~ log("{soul("name")} offered you an oath before Heaven, and you refused it.")
- -> END
