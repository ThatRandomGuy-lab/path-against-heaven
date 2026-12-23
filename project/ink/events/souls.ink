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
There is no name under it, but you do not need one. Only one person can have written this: {soul("name")}, {soul("sect") == "": a rogue cultivator|of the {soul("sect")}}, {soul("age")} years old and at {soul("realm")}. {soul_is("stronger"): That is a whole realm above you.|{soul_is("weaker"): That is a whole realm below you, and yet the letter was written.|That is your own realm, and a duel between you could end either way.}} You know the reason, too. {soul("why")} # mood: 0=angry, you=think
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
    ~ trait("hot", 2)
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
"I greet you, {name}," {soul("he")} says without getting up. "I am {soul("name")}, {soul("sect") == "": a rogue cultivator|of the {soul("sect")}}." {soul("He")} is {soul("age")} years old and stands at {soul("realm")}, {soul_is("stronger"): a whole realm above you, and the air around {soul("him")} is as heavy as stone|{soul_is("weaker"): a whole realm below you, and {soul("he")} knows it|the same realm as you}}. {soul("He")} holds out the tablet to you. "Please read it. Read it aloud." # mood: 0=cold, you=doubt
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
    "{soul("other")}," you say, loudly and clearly. Somewhere in the firs a load of snow slides from a branch. {soul("name")} bows {soul("his")} head. "Thank you," {soul("he")} says, and {soul("he")} means it. Then {soul("he")} comes at you, and there is nothing in {soul("his")} eyes but the wish to end it. # fight: soul_duel # mood: 0=resolve, you=resolve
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
    When you wake up, the white ribbon is tied around your own wrist, and the tablet is standing beside your head in the frost. Under the name somebody has cut one more word: "Remember." You are alive, and every breath hurts. You lie there until the sun is high, and you understand that {soul("he")} did not leave you your life out of kindness. # mood: 0=cold, you=hurt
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
Then {soul("he")} lifts {soul("his")} voice. "In three months, on the test ground, before the elders! If I lose, I will pay you {soul("n")} spirit stones, and I will call you Senior {male: Brother|Sister} before everybody. If you lose, you will do the same for me." # mood: 0=proud, you=shock
A murmur runs through the ring. "{soul("n")} spirit stones!" "{surname} will not dare. Nobody has beaten {soul("given")} for years!" "Be quiet! I want to hear the answer!" Your heart beats faster. Whoever refuses now loses face before a hundred people, and whoever accepts may lose a great deal more. # mood: 0=smile, you=resolve
+ ["In three months. And bring the spirit stones with you."]
    The crowd cheers so loudly that people come running from the next courtyard. For the first time {soul("name")} looks at you as one looks at somebody who counts. "I will bring them," {soul("he")} says. "You bring everything that you have." # mood: 0=proud, you=resolve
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
    {soul("name")} is not laughing. {soul_is("cunning"): Relief flashes up in {soul("his")} eyes, so quickly that only you notice it. "How wise of you," {soul("he")} says softly.|{soul("He")} stares at you as if you had robbed {soul("him")}. "I did not want it as a present!" {soul("he")} calls after you. "Do you hear me? Not as a present!"} That evening an old sword master, who never speaks to anybody, greets you first. # mood: 0=bitter, you=calm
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
    ~ trait("calm", 3)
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
    When you can hear again, the crowd is shouting, and it is not your name. There is sand between your teeth. {soul_can("pay"): You take the bag with {soul("n")} spirit stones and carry it across the whole test ground.|You empty your purse into {soul("his")} hands. It is not enough, and everybody sees it.} # mood: 0=proud, you=hurt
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
You have heard about it, as everybody has. {soul("He")} is at {soul("realm")}. {soul("He")} stormed the great wall that stands before the next realm, and the wall threw {soul("him")} back. Of ten who try it, seven fail, and at least one of them dies. Whoever fails too often remains where {soul("he")} is until the end of {soul("his")} life. # mood: 0=sad, you=think
"I know what it means that I come to you, of all people," {soul("he")} says, and every word is an effort. "But you know my mistakes better than my own master does. You have looked for them long enough. Please tell me what I am doing wrong." Then, for the first time since you have known each other, {soul("name")} bows to you. {soul_is("humble"): {soul("His")} forehead almost touches the snow.|{soul("His")} back is stiff, and {soul("his")} ears have turned dark red.} # mood: 0=shame, you=shock
If you stay silent, you will perhaps be rid of your rival for ever. If you help, {soul("he")} may overtake you. # mood: you=think
+ [Tell {soul("him")} everything that you know, until the sun rises]
    "You hold your breath before you strike," you say. "You do it in a fight, and I think that you do it before the wall as well." {soul("He")} opens {soul("his")} mouth to contradict you, and closes it again. You sit down on the steps together. You spare {soul("him")} nothing, and {soul("he")} asks about everything twice. # mood: 0=shock, you=calm
    When the sky turns grey, {soul("his")} Qi flows more quietly than you have ever felt it. "I would not have done this for you," {soul("he")} says at the gate. "I wanted to be honest about it. From today on I would." # mood: 0=moved, you=smile
    ~ soul_do("insight")
    ~ soul_do("favour")
    ~ insight(0.04)
    ~ trait("honest", 5)
    ~ log("Told {soul("name")}, your rival, every mistake that you had ever seen in those fights.")
+ {attr("qi_control") >= 22} [Lay your hand on {soul("his")} back, and lead {soul("his")} Qi around once (Qi Control 22)]
    To let somebody else's Qi into your meridians is to put your life into that person's hand. {soul("He")} knows that. {soul("He")} turns around and sits down with {soul("his")} back to you, and {soul("he")} is shivering, but not from the cold. # mood: 0=fear, you=resolve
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
You sit down. Far below, the lamps of {soul("place")} go out one after another. {soul("name")} is {soul("age")} years old and stands at {soul("realm")}. By day {soul_is("proud"): {soul("he")} speaks only to people whom {soul("he")} thinks worthy of it|{soul_is("humble"): {soul("he")} hardly dares to raise {soul("his")} voice|{soul_is("hot"): one can hear {soul("him")} through three walls|{soul("he")} speaks about training and about the weather, like everybody}}}. Tonight {soul("he")} talks and laughs at first. But with every cup {soul("he")} becomes quieter, and after the fourth one {soul("he")} says something that {soul("he")} has never told you. # mood: 0=calm, you=calm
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
    ~ trait("honest", 3)
    ~ dao(0.02)
    ~ log("Sat with {soul("name")} on the roof until morning, and said a true word.")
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
    ~ log("{soul("name")} said a true word on the roof, and you did not want to hear it.")
- -> END

=== soul_loan ===
# id: soul_loan
# title: The Price of a Pill
# trigger: soul
# cg: room_day
# kind: people
{soul("name")} has been sitting at your table for as long as it takes an incense stick to burn. {soul("He")} has praised your tea twice, and {soul("he")} has not drunk any of it. Something is weighing on {soul("him")}, and you wait until {soul("he")} is ready to say it. # mood: 0=shy, you=calm
"I am full to the brim with Qi," {soul("he")} says at last. "I am {soul("age")} years old and at {soul("realm")}, and I will never be stronger than I am now. When I close my eyes, I see the wall in front of me." What {soul("he")} lacks is the pill. Without it, nearly everybody who tries to enter the next realm dies or is crippled. With it, there is hope. That is why such a pill costs more than a farm. # mood: 0=resolve, you=think
"I have sold my second sword, my winter coat and my mother's ring. I still need {soul("n")} spirit stones." # mood: 0=shame, you=surprise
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
    For twelve days you hunt together, from the first light until you can no longer see your own hands. You sleep in turns under one cloak. On the ninth day a horned beast throws you against a tree, and {soul("name")} stands over you with a broken blade and does not give way. # mood: 0=resolve, you=pain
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
    {soul("He")} breathes out, and {soul("his")} whole back becomes straight. You understand that {soul("he")} has waited for this moment for a whole year. {soul_is("proud"): "If you ever need something," {soul("he")} says, "I will also want to be asked only once."|"Thank you," {soul("he")} says. "For the spirit stones, and also because you counted them."} # mood: 0=relief, you=smile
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
    Suddenly {soul("n")} spirit stones appear from {soul("his")} sleeve, from {soul("his")} boot and from the purses of {soul("his")} three friends. You count them, and then you tear the paper in two. {soul("He")} gasps with relief. "I would have paid," {soul("he")} says, and {soul("he")} cannot look at you. "I would really have paid." # mood: 0=shame, you=cold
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
At the age of {soul("age")}, {soul("he")} has come as far as {soul("realm")}, and {soul("he")} has fought for every step of it. There are very few people to whom {soul("he")} would turn {soul("his")} back in a battle. You are one of them. # mood: 0=calm, you=think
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

// ================================================================ The friend: a door, a farewell, a secret
=== soul_guard ===
# id: soul_guard
# title: Seven Days before a Door
# trigger: soul
# cg: ev_realm_abode
# kind: people
{soul("name")} is standing in front of an open stone door in the mountainside, and for the third time tonight {soul("he")} is checking the formation flags beside it. {soul("He")} is {soul("age")} years old and at {soul("realm")}. Tonight {soul("he")} will go into seclusion to storm the wall that has stopped so many before {soul("him")}. # mood: 0=resolve, you=surprise
You know what that means. For the first seven days a cultivator in there can neither see nor hear nor lift a hand. The Qi has been loosened from its paths, and one loud noise at the wrong moment is enough to make it run backwards. Whoever sits in front of the door holds the life of the one behind it. That is why one asks only a person whom one trusts completely. # mood: 0=calm, you=think
{soul_is("friend"): "I have thought about whom I should ask," {soul("he")} says, "and it did not take me long."|"I have watched you for some time," {soul("he")} says. "You do not chatter, and you do not run away. Those who offered to do it themselves want my place."} {soul_is("proud"): {soul("He")} lifts {soul("his")} chin. "I am not afraid. I would only like to know that it is you who is sitting there."|{soul_is("hot"): Then {soul("he")} laughs, a little too loudly. "If you fall asleep, I will come back as a ghost and pull you by the ears!"|"To be honest, I am afraid," {soul("he")} adds quietly.}} # mood: 0=fear, you=moved
"There are people who would be glad if this door opened too early. If I do not answer on the eighth morning, then do not come in. Burn a stick of incense for me, and go home." {soul("He")} looks up at the stars once more. Then the stone door closes, and behind it a deep hum begins. # mood: 0=closed, you=resolve
+ [Sit down before the door, and do not leave it for seven days]
    On the second day it rains. On the fourth day your water is finished, and you do not go to fetch any. On the fifth night a drunken hunter comes singing up the path, and you are upon him before the second verse and hold his mouth shut until he understands. # mood: 0=closed, you=resolve
    On the eighth morning the door opens by the width of a hand. "The Qi is calm," says a tired voice out of the darkness. "The rest of the way I can go alone. {given}, are you still there?" "I am still there," you say. For a while you hear only breathing. "Thank you," says the voice. # mood: 0=moved, you=relief
    ~ wait(7)
    ~ soul_do("luck")
    ~ soul_do("favour")
    ~ trait("loyal", 5)
    ~ dao(0.01)
    ~ log("Guarded the door of {soul("name")} for seven days before a breakthrough.")
+ {attr("divine_sense") >= 22} [Spread your divine sense over the whole mountainside (Divine Sense 22)]
    You close your eyes, and the mountain grows bright behind your lids: every fox, every beetle, every root. On the fourth night something walks among them on two legs, and it is carrying a bronze gong. # mood: 0=closed, you=closed
    You are standing behind the man before he can lift the hammer. The blood leaves his face. "Somebody paid me!" he stammers. "I was only to strike it once! I never saw a face!" You send him down the mountain without his gong. When the door opens by a hand's width on the eighth morning, you hold the gong up to the gap, and {soul("name")} understands without a word. # mood: 0=shock, you=cold
    ~ wait(7)
    ~ soul_do("luck")
    ~ soul_do("rescue")
    ~ insight(0.04)
    ~ trait("calm", 3)
    ~ log("Caught a man with a gong before the door of {soul("name")}, on the fourth night of seven.")
+ {attr("divine_sense") < 22} [§lock:Divine Sense 22§Spread your divine sense over the whole mountainside]
+ [Guard the door, and listen to the Qi that seeps through the stone]
    Through the cracks of the door comes the breath of somebody who is touching the next realm. Such a thing cannot be bought. You lay your back against the stone and let it flow through you, and you forget the path, the night and your hunger. # mood: 0=closed, you=greedy
    On the sixth day you open your eyes, and there are footprints in front of you. Somebody stood here, perhaps for hours, and then went away again. Cold sweat runs down your back. When the door opens on the eighth morning, {soul("name")} thanks you. You say nothing about the footprints. # mood: 0=tired, you=shame
    ~ wait(7)
    ~ soul_do("respect")
    ~ insight(0.1)
    ~ trait("cunning", 4)
    ~ log("Sat before the door of {soul("name")} for seven days, and listened more than you guarded.")
+ [Call through the stone, before it is too late: "I cannot give you seven days!"]
    The hum breaks off. The door opens again, and {soul("name")} stands there with loosened hair. {soul_is("friend"): "I see," {soul("he")} says. {soul("He")} tries to smile, and it hurts to look at it. "It is good that you say it now, and not on the third day."|"Then I was mistaken in you," {soul("he")} says coldly. "It is good that I learn it tonight, and not on the third day."} # mood: 0=shock, you=shame
    {soul("He")} pulls the formation flags out of the ground, one after another, and rolls them up. A breakthrough that has been put off once does not come more easily the second time. Both of you know it, and neither of you says it. # mood: 0=sad, you=think
    {soul_is("proud") and not soul_is("friend"):
        ~ soul_do("insult")
    }
    ~ trait("free", 4)
    ~ log("{soul("name")} asked you to guard a door for seven days. You did not have seven days.")
- -> END

=== soul_farewell ===
# id: soul_farewell
# title: Under the Plum Tree
# trigger: soul
# cg: plum_wall
# kind: people
The messenger has only one sentence for you. {soul("name")} asks whether you have time today, for tomorrow it may be too late. You find {soul("him")} in a chair under an old plum tree, with a blanket over {soul("his")} knees, and white petals are falling on {soul("his")} white hair. # mood: 0=tired, you=shock
{soul("He")} is {soul("age")} years old. {soul("He")} reached {soul("realm")}, and there {soul("his")} way ended, for the next wall was too high. No pill helps against that. When the years that Heaven has given are used up, the lamp goes out, even for an immortal who has not climbed high enough. You feel how thin {soul("his")} Qi has become, and your throat tightens. # mood: 0=calm, you=sad
{
- soul_is("proud"):
    "Do not look at me like that," {soul("he")} says. "I have had {soul("age")} years, and in all of them I never bowed to anybody who did not deserve it. Not many can say that. Sit down." # mood: 0=proud, you=moved
- soul_is("humble"):
    "So many people have come today," {soul("he")} says in wonder. "One brought me soup. One wept. I would like to know what I did for them. I do not remember anything great." # mood: 0=surprise, you=moved
- soul_is("hot"):
    "Under a tree!" {soul("he")} says, and {soul("he")} laughs until {soul("he")} has to cough. "With a blanket! And I always believed that I would die in a battle! Sit down, sit down. I will not bite you any more." # mood: 0=laugh, you=sad
- soul_is("ruthless"):
    "I have sent many people ahead of me," {soul("he")} says. "I wonder whether they are waiting there. In the last few nights I have thought more about them than about all my victories." # mood: 0=hollow, you=surprise
- else:
    "I have been counting my days," {soul("he")} says. "The good ones, I mean. I thought that they would be the days on which I broke through. But most of them were days on which somebody was sitting beside me." # mood: 0=warm, you=moved
}
{soul("He")} pulls a small bag out from under the blanket. "Here are {soul("n")} spirit stones. {soul("other")} gets my sword, and you get this. I cannot take it with me." A petal falls on {soul("his")} hand, and {soul("he")} leaves it there. "I believe that I still have until the evening. What shall we do with it, {given}?" # mood: 0=smile, you=weep
+ [Stay beside {soul("him")}, and hold {soul("his")} hand until it is dark]
    You talk a little about old times, and then you no longer talk. The light becomes red, and then blue. {soul("His")} hand is dry and very light. "You were a good friend," {soul("he")} says once. "I should have said it more often." "You have said it now," you answer. # mood: 0=warm, you=sad
    When the first star appears, you want to show it to {soul("him")}, and {soul("he")} has already gone. {soul("His")} face is quite peaceful. You remain sitting there and hold {soul("his")} hand until it has grown cold, and the petals fall on both of you. # mood: 0=relief, you=weep
    ~ soul_do("favour")
    ~ soul_do("get")
    ~ setflag("farewell " + soul("name"))
    ~ soul_do("die")
    ~ trait("loyal", 5)
    ~ dao(0.03)
    ~ log("Held the hand of {soul("name")} under a plum tree until the first star appeared.")
+ ["Tell me what you would do differently."]
    {soul("He")} thinks about it for a long time. "I would have rested more before the wall, and less after it," {soul("he")} says. "I threw myself against it with all my strength. But it is no wall, {given}. It is a door, and it opens towards you. One must take a step back." # mood: 0=think, you=surprise
    {soul("He")} speaks until evening, quickly, as if {soul("he")} had to hand everything over in time. In the middle of a sentence about {soul("his")} first master {soul("he")} stops. You wait for the rest of the sentence. It does not come. You close {soul("his")} eyes, and your own are burning. # mood: 0=relief, you=weep
    ~ soul_do("favour")
    ~ soul_do("get")
    ~ setflag("farewell " + soul("name"))
    ~ soul_do("die")
    ~ insight(0.12)
    ~ trait("humble", 3)
    ~ log("{soul("name")} spoke until evening, and died in the middle of a sentence.")
+ ["Give the spirit stones to {soul("other")}. I only want to sit here with you."]
    {soul("His")} eyes become wet. "You were always the most stubborn of them all," {soul("he")} says. {soul("He")} calls the servant and gives him the bag, and {soul("he")} tells him twice for whom it is. # mood: 0=moved, you=warm
    Then you sit side by side and look at the wall, on which the shadow of the tree grows longer. "Will you visit me sometimes?" {soul("he")} asks. "Yes," you say. {soul("He")} nods, content, and puts {soul("his")} head back. When the servant comes with the evening soup, you put your finger to your lips, and he understands, and he sets the bowl down very quietly. # mood: 0=relief, you=weep
    ~ soul_do("favour")
    ~ soul_do("other_favour")
    ~ setflag("farewell " + soul("name"))
    ~ soul_do("die")
    ~ trait("righteous", 5)
    ~ dao(0.03)
    ~ log("Sat with {soul("name")} under the plum tree until the end, and took nothing.")
+ [Take the bag, promise to come again tomorrow, and go]
    You cannot bear it. You say that you will come tomorrow, early, and you say it much too cheerfully. {soul("name")} sees through you at once, and {soul("he")} does not reproach you with it. "Tomorrow, then," {soul("he")} says kindly. "Mind the step at the gate." # mood: 0=warm, you=shame
    At the gate you look back. {soul("He")} has lifted one hand from the blanket, and {soul("he")} keeps it lifted until you can no longer see each other. You walk faster and faster, and in the end you run. # mood: 0=sad, you=weep
    ~ soul_do("get")
    ~ trait("free", 4)
    ~ dao(-0.02)
    ~ log("Promised {soul("name")} to come again tomorrow, and ran.")
- -> END

=== soul_traitor ===
# id: soul_traitor
# title: What Somebody Paid for You
# trigger: soul
# cg: room_night
# kind: people
The lamp in your room is burning, and you did not light it. {soul("name")} is sitting at your table, very straight, like somebody who has been waiting for hours. In front of {soul("him")} stands a cup of tea that has long been cold, and beside the cup lies a heavy bag. # mood: 0=cold, you=shock
"Close the door," {soul("he")} says. {soul("He")} is {soul("age")} years old and at {soul("realm")}, and you have called {soul("him")} a friend. The smile with which {soul("he")} usually hides everything is missing from {soul("his")} face today. "In this bag are {soul("n")} spirit stones. They were given to me so that I would tell what I know about you: when you cultivate, where you go when nobody sees you, and why the grass around your mat is always withered." # mood: 0=shame, you=fear
Beside your heart the gem gives one single, hard beat. People have killed whole families for a treasure that was a thousand times poorer. # mood: you=terror
"It was {soul("other")} who brought it," {soul("he")} says. "I do not know who stands behind it. I have debts in three towns, {given}, and I have always sold everything that I had. You know me. So I took the bag." {soul_is("ruthless"): {soul("He")} looks at you without blinking. "Tomorrow I must give an answer. I wanted to hear yours first. I think that I owed you that much."|{soul_is("hot"): Suddenly {soul("he")} strikes the table with {soul("his")} fist, and the cup jumps. "And then I could not say a single word! Not one! What have you done to me?"|"And then I opened my mouth, and nothing came out," {soul("he")} says. {soul("He")} sounds as if {soul("he")} were afraid of {soul("himself")}. "That has never happened to me before."}} # mood: 0=bitter, you=think
+ {soul_can("pay")} ["I will pay you the same sum, and you have never seen anything."]
    You put your bag beside the other one. They are equally heavy. {soul("name")} looks from one to the other, and relief and disappointment fight in {soul("his")} face. "That is fair," {soul("he")} says. "I had hoped that you would say something else. I do not know what." # mood: 0=sad, you=cold
    {soul("He")} pushes the bag of {soul("other")} back over the table. "Return this. You will know better than I what to say." At the window {soul("he")} stops with one foot already on the ledge. "I will keep my mouth shut. You have paid, and I have never cheated anybody who paid." # mood: 0=resolve, you=think
    ~ soul_do("pay")
    ~ soul_do("respect")
    ~ trait("cunning", 4)
    ~ log("Somebody had paid {soul("name")} for your secret. You paid the same sum for silence.")
+ {not soul_can("pay")} [§lock:{soul("n")} spirit stones§"I will pay you the same sum, and you have never seen anything."]
+ ["You came to me with it. That is worth more to me than the bag."]
    {soul("name")} gives a short laugh. It breaks off. {soul_is("ruthless"): "You are a fool," {soul("he")} says, but {soul("he")} does not say it cruelly. "I will tell them half of it. The harmless half. More I cannot do for you." The next morning {soul("he")} has left the town.|"Do not say such things to me," {soul("he")} says hoarsely. "I will begin to believe them." {soul("He")} stands up, weighs the bag one last time and goes out into the night with it. In the morning you hear that it was lying before the door of {soul("other")}, with the seal unbroken.} # mood: 0=moved, you=surprise
    {
    - soul_is("ruthless"):
        ~ soul_do("respect")
        ~ rumour("People say that the grass withers where {name} cultivates. Nobody knows why.")
    - else:
        ~ soul_do("favour")
    }
    ~ trait("loyal", 5)
    ~ dao(0.02)
    ~ log("Somebody had paid {soul("name")} for your secret, and {soul("name")} came to you first.")
+ {attr("comprehension") >= 22} [Give {soul("him")} a false secret to sell (Comprehension 22)]
    "Then sell them something," you say, and you sit down opposite {soul("him")}. "Tell them that I eat grey mushrooms from the graveyard at every new moon, and that the grass dies from their dust." {soul("name")} looks at you with open mouth. Then a smile spreads over {soul("his")} face, slowly, and it is a real one. # mood: 0=shock, you=calm
    By midnight the lie has a place, a smell and an old teacher who died of it. "That one is so ugly that they will believe it," {soul("he")} says with deep respect. "You should have learned my trade." A month later somebody is seen digging in the graveyard at new moon. # mood: 0=joy, you=proud
    ~ soul_do("favour")
    ~ trait("cunning", 6)
    ~ rumour("{name} is said to eat grey mushrooms from the graveyard at every new moon. That is why the grass withers, they say.")
    ~ log("Somebody had paid {soul("name")} for your secret. Together you sold them a lie.")
+ {attr("comprehension") < 22} [§lock:Comprehension 22§Give {soul("him")} a false secret to sell]
+ ["Get out. If one word of it leaves this room, I will find you."]
    You let your killing intent rise, only a little, and the flame of the lamp bends away from you. {soul("name")} stands up at once. {soul("He")} has spent {soul("his")} whole life listening for danger, and {soul("he")} recognises it. # mood: 0=fear, you=threat
    "I sat here for three hours," {soul("he")} says at the window. "I could have been over the border long ago." Then {soul("he")} is gone, and so is the bag. You check the shutters twice, and you do not sleep that night, and you do not know whether you were too hard or not hard enough. # mood: 0=bitter, you=doubt
    ~ soul_do("insult")
    ~ trait("ruthless", 4)
    ~ rumour("Somebody is asking questions about {name}, and is said to pay well for the answers.")
    ~ log("Somebody had paid {soul("name")} for your secret. You drove {soul("name")} out with a threat.")
- -> END

// ================================================================ Strangers: the reeds, a door, a Go board
=== soul_wounded ===
# id: soul_wounded
# title: Blood in the Reeds
# trigger: soul
# cg: ev_river_road
# kind: people
A trail of dark drops leads from the road down to the river, and it ends in the reeds. You part the stalks with your hand. In the next moment a blade stops one finger's width before your eyes. # mood: 0=hurt, you=shock
"Not one step closer," somebody gasps. The hand that holds the blade is shaking badly, and the other one is pressed to a deep wound in the side. {soul_is("first"): You have never seen this person before. "{soul("name")}," {soul("he")} says when you ask for a name, and you have to bend down to hear it.|It is {soul("name")}! {soul("He")} needs a moment to recognise you, and then the blade falls into the mud. "You," {soul("he")} says. "Of all people, it is you."} {soul("He")} is {soul("age")} years old and at {soul("realm")}. {soul_is("stronger"): Even wounded as {soul("he")} is, {soul("his")} Qi lies so heavily on the air that the frogs have fallen silent.|It has not helped {soul("him")}.} # mood: 0=pain, you=surprise
{
- soul_is("proud"):
    "I do not need any help," {soul("he")} says. "I am only resting here." Then {soul("his")} eyes fall shut, and {soul("he")} tears them open again with all {soul("his")} strength. # mood: 0=proud, you=doubt
- soul_is("humble"):
    "Please do not trouble yourself," {soul("he")} whispers. "They may come back. If they find you with me, they will hurt you too. Go, quickly." # mood: 0=fear, you=moved
- soul_is("cunning"):
    "My friends will be here at any moment," {soul("he")} says, and {soul("his")} eyes dart over the bank. "Thirty of them! All armed!" It is a lie, and both of you know it. # mood: 0=fear, you=doubt
- soul_is("hot"):
    "If you have come to finish it, then hurry up!" {soul("he")} hisses. "I still have one hand!" But {soul("he")} can no longer lift it. # mood: 0=bitter, you=surprise
- else:
    "I fought, and I lost," {soul("he")} says. "That was three days ago. I thought that somebody would come by sooner." # mood: 0=tired, you=sad
}
Qi is trickling out of {soul("his")} torn meridians. You can feel it like a draught on your skin. A Meridian Healing Pill would close the wound at once. A healer would need many days for it, and first somebody would have to carry {soul("him")} there. If nobody does anything, {soul("he")} will not see the third morning. # mood: 0=hurt, you=think
+ {soul_can("pill")} [Give {soul("him")} your Meridian Healing Pill]
    {soul("He")} stares at the pill in your palm. Half of the cultivators on this continent never hold one in their lives. "What do you want for it?" {soul("he")} asks. {soul_is("cunning"): "Nobody gives such a thing away. Tell me the price first."|"I have nothing that I could give you."} "Swallow it," you say. # mood: 0=shock, you=calm
    The wound closes before your eyes, and the blood returns to {soul("his")} face. {soul("He")} feels for the place again and again and does not find it. Then {soul("he")} sinks to {soul("his")} knees in the mud, and {soul("his")} shoulders begin to shake. "I had already said farewell to everything," {soul("he")} says. "To everything, do you understand?" # mood: 0=weep, you=warm
    ~ soul_do("heal")
    ~ trait("righteous", 5)
    ~ dao(0.03)
    ~ log("Found {soul("name")} dying in the reeds, and gave away a Meridian Healing Pill.")
+ {not soul_can("pill")} [§lock:a Meridian Healing Pill§Give {soul("him")} your healing pill]
+ [Take {soul("him")} on your back, and carry {soul("him")} to the nearest healer]
    {soul("He")} is heavier than {soul("he")} looks, and the way is longer than you remembered. {soul_is("proud"): "Put me down," {soul("he")} orders you every hour. "I can walk." You do not put {soul("him")} down.|Now and then {soul("he")} says something, and you answer, so that {soul("he")} will not fall asleep.} At midnight your legs are trembling, and you count your steps aloud. # mood: 0=pain, you=tired
    At dawn an old healer opens his door in his night robe, sees the blood, and does not ask a single question. He works until noon. Then he comes out and wipes his hands. "One hour later, and you would have carried a dead body," he says. "Go in. Somebody in there wants to know your name." # mood: 0=moved, you=relief
    ~ wait(2)
    ~ soul_do("rescue")
    ~ injure(6)
    ~ trait("loyal", 4)
    ~ dao(0.02)
    ~ log("Carried {soul("name")} through the night to a healer.")
+ [Let the reeds fall together again, and walk on]
    There is a fight on every road, and somebody loses each of them. If you stop for all of them, you will never arrive anywhere. You tell yourself this, and it is true. Behind you the stalks close with a dry rustle, and nobody calls after you. # mood: 0=shock, you=cold
    {soul_is("friend"): But you felt {soul("his")} eyes on your back. {soul("He")} knew your face, and {soul("he")} waited for you to turn around.|In the evening you wash your boots, and the water turns red. It takes a long time until it is clear again.} # mood: 0=sad, you=shame
    {soul_is("friend"):
        ~ soul_do("betrayal")
    }
    ~ trait("ruthless", 4)
    ~ dao(-0.02)
    ~ log("Found {soul("name")} wounded in the reeds, and walked on.")
+ {dark} [Take {soul("his")} purse. {soul("He")} cannot stop you]
    {soul("He")} understands what you want before you have touched {soul("him")}. {soul("His")} fingers close around the bag, and you open them, one after another. It is very easy. {soul("n")} spirit stones. "I will remember your face," {soul("he")} whispers. "If I live, I will remember it." # mood: 0=fear, you=greedy
    You do not answer. On the road you count the spirit stones once more. You are surprised that your hands are so calm, and that you look behind you so often. # mood: 0=bitter, you=cold
    ~ soul_do("harm")
    ~ soul_do("get")
    ~ infamy(5)
    ~ trait("ruthless", 6)
    ~ dao(-0.04)
    ~ log("Robbed {soul("name")}, who was lying wounded in the reeds.")
- -> END

=== soul_pupil ===
# id: soul_pupil
# title: Kneeling before Your Door
# trigger: soul
# cg: gate_snow
# kind: people
Since yesterday morning somebody has been kneeling before your door. The night was bitterly cold. There is frost on the shoulders and in the hair, and the figure has not moved. A few people have stopped at a distance. "Is that one dead?" "No, the lips are moving." "A day and a night! And {surname} has not even looked out!" # mood: 0=closed, you=surprise
When you step outside, a forehead strikes the frozen ground. "Senior! This junior is called {soul("name")}, {soul("age")} years old, {soul("realm")}!" The voice is hoarse from the cold. "I beg you, take this junior as your disciple!" You stand a whole realm above {soul("him")}, and for somebody like {soul("him")} that is as far as the sky. # mood: 0=fear, you=shock
{
- soul_is("honest"):
    "My spiritual root is poor, and I will not hide it from you," {soul("he")} says. "My last teacher said that he would rather teach a stone. I have thought about it. A stone would not have got up again so often." # mood: 0=resolve, you=surprise
- soul_is("humble"):
    "This junior can carry water, cook and mend robes," {soul("he")} says to the ground. "I do not ask for a place at your side. A corner would be enough, where I can hear when you explain something." # mood: 0=shame, you=moved
- soul_is("hot"):
    "I will not get up until you say yes!" {soul("he")} cries. "You will have to carry me away! And then I will come back!" # mood: 0=resolve, you=surprise
- else:
    "Everybody has told me that I fail," {soul("he")} says. "In {soul("age")} years nobody has ever told me why. I have watched you. I believe that you could tell me." # mood: 0=sad, you=think
}
A master for a day is a parent for life. Whoever takes a disciple answers for the mistakes, the enemies and the hunger of another person. You look at {soul("his")} hands. They are blue from the cold, and they lie quite still. # mood: 0=fear, you=think
+ ["Stand up. No disciple of mine kneels before a closed door."]
    {soul("He")} does not understand at once. Then {soul("his")} mouth opens, and no sound comes out. {soul("He")} tries to stand up, and {soul("his")} legs do not obey, and you have to catch {soul("him")}. "Master," {soul("he")} says into your sleeve. "Master. Master." # mood: 0=weep, you=warm
    You make tea, and {soul("he")} offers you the cup with both hands and kowtows three times, and the tea is spilled over your knees, because {soul("he")} is shaking so much. You drink what is left. With that it is done. The people at the fence have fallen silent, and then an old woman begins to clap. # mood: 0=joy, you=smile
    ~ soul_do("disciple")
    ~ soul_do("favour")
    ~ trait("righteous", 5)
    ~ dao(0.02)
    ~ log("Took {soul("name")} as a disciple.")
+ [Hold a sword out to {soul("him")}. "Stretch out your arm, until I say that it is enough."]
    {soul("He")} takes the sword and stretches out {soul("his")} arm. You go inside and close the door. After an hour the tip begins to tremble. After two hours {soul("he")} is weeping, without a sound. {soul_is("hot"): After three hours {soul("he")} is cursing you, your ancestors and the smith who made the sword.|After three hours {soul("his")} lips are bitten open.} The arm sinks a little, and rises again. # mood: 0=pain, you=calm
    When you come out, it is getting dark. "Why did you not stop?" you ask. "You did not say that it was enough," {soul("he")} says through chattering teeth. You have to loosen {soul("his")} fingers from the sword one by one. "It is enough," you say. "Come in, disciple." # mood: 0=moved, you=smile
    ~ wait(1)
    ~ soul_do("disciple")
    ~ soul_do("respect")
    ~ trait("calm", 5)
    ~ log("Tested {soul("name")} with one sword and one evening, and took a disciple.")
+ [Teach {soul("him")} one single form, and then send {soul("him")} home]
    You show it to {soul("him")} three times in the frozen yard. The third time you say aloud what the feet are doing. {soul("He")} imitates you, falls down, imitates you again. Then something cracks softly in the air before {soul("his")} hand, and {soul("he")} stands there with an open mouth. # mood: 0=shock, you=calm
    "That is all I will teach you," you say. "It is enough for three years, if you do it every day." {soul("He")} bows, and beneath the disappointment in {soul("his")} face there is a joy that {soul("he")} cannot hide. When you look out the next morning, {soul("he")} has gone, and the snow before your gate has been trodden flat in the pattern of the form. # mood: 0=moved, you=smile
    ~ soul_do("insight")
    ~ soul_do("favour")
    ~ trait("calm", 3)
    ~ insight(0.02)
    ~ log("Taught {soul("name")} a single form in the frozen yard.")
+ ["Go home. This road kills most of those who walk it."]
    "I know," says {soul("name")}. "It has killed my whole family already. That is why I have no home to which I could go." {soul("He")} waits for three more breaths, to see whether you will say something else. Then {soul("he")} gets up, and it takes {soul("him")} very long. # mood: 0=sad, you=cold
    {soul_is("humble"): "Forgive me for standing in your way," {soul("he")} says, and {soul("he")} even closes the garden gate behind {soul("him")}.|"Then I will find another door," {soul("he")} says, and there is no hatred in it, only stubbornness.} Two dark spots remain in the frost where {soul("his")} knees were. You see them every time you go out, until the next snow falls. # mood: 0=resolve, you=think
    ~ soul_do("respect")
    ~ trait("honest", 3)
    ~ dao(-0.01)
    ~ rumour("Somebody knelt before the door of {name} for a day and a night, and was sent away.")
    ~ log("{soul("name")} knelt before your door for a day and a night. You sent {soul("name")} away.")
- -> END

=== soul_senior ===
# id: soul_senior
# title: The White Stone
# trigger: soul
# cg: ev_hermit_chess
# kind: people
On a ledge above the path somebody is playing Go alone. A black stone, a white stone, and a long pause after each of them. You want to go past quietly, but with your next step the air becomes as heavy as a mountain, and your knees nearly give way. # mood: 0=calm, you=shock
"There is no hurry," says a calm voice. "The road will still be there tomorrow." You bow at once, and deeply. This is {soul("name")}, {soul("sect") == "": a rogue cultivator|of the {soul("sect")}}, {soul("age")} years old and at {soul("realm")}. That is a whole realm above you. {soul("He")} could crush you with one finger, and nobody would ask {soul("him")} why. "This junior greets Senior," you say, and your heart is pounding. # mood: 0=calm, you=fear
The pressure disappears, and {soul("he")} points to the board. "White is to play. Black has surrounded these seven white stones. Everybody to whom I have shown this has saved them. Nine moves later all of them had lost the game. I have asked forty people." {soul_is("proud"): {soul("He")} looks you up and down. "I do not believe that you will be the first. But I am bored."|{soul_is("humble"): {soul("He")} looks up at you, and {soul("he")} really means what {soul("he")} says. "Perhaps you will see something that I do not see."|{soul("He")} holds the white stone out to you. "Where would you put it?"}} # mood: 0=think, you=surprise
The stone is cool and smooth in your hand. {soul_is("righteous"): "I like to know with whom I am speaking before I teach anybody," {soul("he")} adds.|"I can read in a move what somebody will become," {soul("he")} adds.} One word from somebody at this height can save you years. If you answer badly, {soul("he")} will have forgotten you before you have reached the valley. # mood: 0=calm, you=think
+ {attr("comprehension") >= 22} [Leave the seven stones to die, and play in the empty corner (Comprehension 22)]
    The stone clicks on the wood, far away from the battle. {soul("name")} does not move for twenty breaths. You hear the wind, and the blood in your ears. "Seven stones," {soul("he")} says. "Why do you give them up?" # mood: 0=shock, you=calm
    "Because they are already lost, Senior. Everybody is only trying to save what the seven have cost." {soul("He")} closes {soul("his")} eyes. Then {soul("he")} lays two fingers on your forehead, and suddenly you see your own Qi from above, like a board, and in it a corner that has always been empty. "Remember it," {soul("he")} says. "Your walls are made of the things that you will not give up." # mood: 0=awe, you=awe
    ~ soul_do("respect")
    ~ insight(0.14)
    ~ trait("calm", 4)
    ~ log("Gave up seven white stones on the board of {soul("name")}, and saw an empty corner.")
+ {attr("comprehension") < 22} [§lock:Comprehension 22§Leave the seven stones to die, and play in the empty corner]
+ ["I do not know, Senior. I would have tried to save them too."]
    {soul("He")} looks at you in surprise, and then {soul("he")} takes the stone out of your hand again. "You are the forty-first," {soul("he")} says. "Three of them told me that the board was wrong. Twelve asked me what the prize was. Nobody has said that sentence to me before." # mood: 0=surprise, you=shame
    Then {soul("he")} shows you the move, and what comes after it, and what comes after that. You understand perhaps half. When the sun goes down, {soul("he")} pushes the bowl of white stones over to you. "Keep it, and play it again every month," {soul("he")} says. "When you know why I am right, come and tell me why I am wrong." # mood: 0=smile, you=moved
    ~ soul_do("respect")
    ~ insight(0.07)
    ~ trait("honest", 5)
    ~ log("Told {soul("name")} that you did not know the answer, and was given a bowl of white stones.")
+ [Sweep all the stones off the board with your sleeve]
    The stones jump over the rock and fall into the depths. You hear them falling for three breaths. "Now White has not lost," you say, and your voice hardly trembles. # mood: 0=shock, you=resolve
    {
    - soul_is("calm") and not soul_is("proud"):
        {soul("name")} looks at the empty board. Then {soul("he")} begins to laugh, first softly and then so loudly that the birds fly up from the pine. "Since spring!" {soul("he")} cries. "Since spring I have been sitting here!" {soul("He")} gives you a blow on the back, and something in your meridians that was stuck for months comes free. # mood: 0=laugh, you=pain
        ~ soul_do("favour")
        ~ insight(0.09)
    - else:
        The mountain falls on you. You lie with your cheek on the rock and cannot breathe. "I spent half a year on that board," says {soul("name")} very quietly. "You will bring them back to me. All of them." It takes you two days to find the stones at the foot of the cliff, and you cannot find three of them. # mood: 0=cold, you=pain
        ~ soul_do("insult")
        ~ wait(2)
        ~ injure(8)
    }
    ~ trait("hot", 5)
    ~ log("Swept the Go stones of {soul("name")} off a cliff.")
+ ["I did not come for a game, Senior. I am standing before a wall, and I cannot get any further."]
    {soul("He")} lays the stone back into the bowl. "That is a rude answer," {soul("he")} says. "And an honest one." # mood: 0=doubt, you=resolve
    {
    - soul_is("righteous") or soul_is("humble"):
        {soul("He")} lets you sit down and show {soul("him")} your breathing. {soul("He")} corrects it with a single word, "Later," and touches the place below your ribs. You breathe later. Heat rushes up your spine, and you cry out. "Seven stones," {soul("he")} says, when you want to thank {soul("him")}. "Think about them too, on the way home." # mood: 0=warm, you=awe
        ~ soul_do("respect")
        ~ insight(0.08)
    - else:
        "Everybody stands before a wall," {soul("he")} says. "I show you a door, and you ask me for a door." {soul("He")} turns back to the board. When you look up again, the ledge is empty, and only the seven white stones are lying there. You put them into your sleeve. # mood: 0=cold, you=think
        ~ insight(0.02)
    }
    ~ trait("proud", 3)
    ~ log("Asked {soul("name")} for a word about the wall before you.")
- -> END

// ================================================================ Your name in the world: a lie, a pilgrim
=== soul_blamed ===
# id: soul_blamed
# title: The Wrong Face
# trigger: soul
# cg: ev_city_gate
# kind: people
You have hardly been seen in {soul("place")} when people begin to step back from you. A mother pulls her child behind her. A man spits on the ground. You do not understand it, until somebody blocks your way. # mood: 0=angry, you=surprise
"So you really dare to come here," says {soul("name")}, {soul("sect") == "": a rogue cultivator|of the {soul("sect")}}. {soul("He")} is {soul("age")} years old and stands at {soul("realm")}, {soul_is("stronger"): a whole realm above you, and {soul("he")} lets you feel it|{soul_is("weaker"): a whole realm below you, and still {soul("he")} does not step aside|the same realm as you}}. Within ten breaths a ring of people has formed around you. "Everybody here knows what happened," {soul("he")} says. "'{soul("rumour")}' That is how it is told. Do you want to deny it?" # mood: 0=angry, you=shock
You stand there with an open mouth. It is not true! You had nothing to do with it, and you have not hurt {soul("other")}. Somebody has told it wrongly on the road, and the next one has told it further, and now it has your face. "That is the one!" "Look at those cold eyes!" "Somebody call the guards!" # mood: 0=cold, you=shock
{
- soul_is("righteous"):
    "I am not here for myself," says {soul("name")}. "But if such a thing is done and nobody asks about it, then it will be done again. So I ask. In front of everybody." # mood: 0=resolve, you=think
- soul_is("hot"):
    "Open your mouth!" shouts {soul("name")}, and a vein stands out on {soul("his")} forehead. "Open it, or I will open it for you!" # mood: 0=rage, you=fear
- soul_is("calm"):
    "I will listen to you," says {soul("name")}. "I have time. But choose your words well, for so far everything speaks against you." # mood: 0=doubt, you=think
- else:
    "Well?" says {soul("name")}, and {soul("his")} hand goes to {soul("his")} weapon. "I am waiting. All of us are waiting." # mood: 0=threat, you=think
}
+ {attr("charm") >= 22} ["Who has seen it? Let that person step forward." (Charm 22)]
    Nobody steps forward. "The carter told me!" "And I heard it from my cousin!" "And your cousin?" you ask, quite kindly. You go from one to the next, and nobody has seen anything. In the end a small man is standing in the middle of the ring with a red face. "It could have been somebody similar," he mumbles. # mood: 0=surprise, you=calm
    {soul("name")} looks at the ground. "I accused you before everybody," {soul("he")} says, and then {soul("he")} bows, also before everybody. {soul_is("proud"): It is not a deep bow, but for {soul("him")} it is one.|"I ask you to forgive me. I should have asked that question first."} The ring breaks up faster than it was formed. # mood: 0=shame, you=relief
    ~ soul_do("respect")
    ~ trait("calm", 4)
    ~ rumour("The story about {name} was a lie. Somebody asked for a witness, and there was none.")
    ~ soul_do("clear")
    ~ log("Was accused before a crowd by {soul("name")} of something that you had not done, and asked for a witness.")
+ {attr("charm") < 22} [§lock:Charm 22§"Who has seen it? Let that person step forward."]
+ [Lift your hand, and swear before Heaven that it is a lie]
    "If I have done it, may my Dao heart break at the next tribulation!" you call out, and the talking stops at once. No cultivator says such a thing lightly. Everybody looks up at the sky, and {soul("name")} looks up too. A cloud moves over the sun, and moves on again. # mood: 0=shock, you=resolve
    "I believe you," says {soul("name")} after a long silence. {soul("He")} has turned a little pale. "Then somebody is walking about who did it, and who is very glad that it is told of you. {soul_is("hot"): I will find that one! And then I will not shout first!"|I will ask further. This time I will ask better."} # mood: 0=resolve, you=calm
    ~ soul_do("respect")
    ~ trait("honest", 5)
    ~ dao(0.02)
    ~ soul_do("clear")
    ~ log("Swore before Heaven and a whole crowd that a story about you was a lie.")
+ ["Then come with me, and let us find the one who did it."]
    {soul("name")} thinks that it is a trick, and {soul("he")} does not let you out of {soul("his")} sight for five days. You sleep in the same stable. You ask in every inn along the road, and each time the story becomes a little smaller and a little different. # mood: 0=doubt, you=resolve
    On the fifth day a ferryman remembers a robe like yours, and a voice that was not like yours at all. The trail ends at an empty hut, where the ashes are three weeks old. {soul("name")} looks at them in silence. "I would have struck down the wrong one," {soul("he")} says, and {soul("his")} voice is not quite steady. # mood: 0=shame, you=think
    ~ wait(5)
    ~ soul_do("favour")
    ~ trait("loyal", 4)
    ~ dao(0.01)
    ~ soul_do("clear")
    ~ log("Followed a false story back along the road for five days, together with {soul("name")}.")
+ ["Believe what you like." Push your way through the crowd]
    You take the first one by the shoulder and push him aside, and the others make way by themselves. Something hard hits you between the shoulders. A stone. You do not turn around. # mood: 0=shock, you=cold
    "Did you see it?" somebody calls behind you. "No answer! An innocent person would have answered!" You have not explained yourself to anybody, and you walk with your head held high. But from the next village on, the story has a second part, and it is worse than the first one. # mood: 0=angry, you=bitter
    ~ soul_do("insult")
    ~ infamy(1)
    ~ trait("proud", 5)
    ~ rumour("{name} was accused before a crowd, and gave no answer, and pushed an old man aside.")
    ~ log("Was accused of something that you had not done, and gave no answer.")
- -> END

=== soul_thanks ===
# id: soul_thanks
# title: Thirty Days on Foot
# trigger: soul
# cg: ev_ferry_toll
# kind: people
Somebody has been asking for you at the bridge since early morning. You hear it from three people before you arrive there. "Is that {male: him|her}?" "No, I was told that {surname} has a different walk." And there you see a person with torn shoes and a grey face, who bows to every passer-by and asks each of them the same question. # mood: 0=tired, you=surprise
Then {soul("his")} eyes fall on you, and {soul("his")} whole face lights up. "{name}? Is it really you?" {soul("He")} beats the dust from {soul("his")} sleeves and cups {soul("his")} fists. "I am {soul("name")}, {soul("sect") == "": a rogue cultivator|of the {soul("sect")}}." {soul("He")} is {soul("age")} years old and stands at {soul("realm")}. {soul_is("stronger"): That is a whole realm above you, and yet it is {soul("he")} who bows first, and the people on the bridge stop walking.|{soul_is("weaker"): {soul("He")} bows so deeply before you that people turn around.|{soul("He")} is as strong as you are, and yet {soul("he")} bows like somebody who stands before a master.}} # mood: 0=joy, you=shock
"In my home they tell a story about you," {soul("he")} says. "'{soul("rumour")}' When I heard it, I was sitting on my packed bundle. I wanted to give up this road, for I had seen nothing on it but people who take. Then I thought: if this one story is true, I will stay. So I went to see. It was thirty days on foot." # mood: 0=moved, you=surprise
{soul_is("cunning"): "I have invented such stories myself, and I have sold them," {soul("he")} adds, and {soul("he")} turns a little red. "That is why I wanted to look you in the eyes."|{soul_is("proud"): "I do not run after anybody," {soul("he")} adds. "I want you to know that this is the first time."|"Now I am standing before you, and I have forgotten everything that I wanted to say," {soul("he")} adds.}} {soul("He")} holds a small bag out to you. "These are {soul("n")} spirit stones. Please take them, for the next one who needs help." Warmth rises in your chest, and with it a doubt. You did not know that anybody was watching. # mood: 0=shy, you=moved
+ [Take the bag, and promise to use it for the next one]
    You take it with both hands, as one takes something fragile, and you say aloud what you will do with it. The people on the bridge hear it, and so does a beggar, and {soul("name")} looks from him to you. You open the bag at once and put the first spirit stone into the old man's bowl. # mood: 0=surprise, you=warm
    {soul("name")} laughs, and tears run down {soul("his")} dusty cheeks. "It is true," {soul("he")} says to nobody in particular. "I would have walked for sixty days." # mood: 0=weep, you=smile
    ~ soul_do("get")
    ~ soul_do("respect")
    ~ trait("righteous", 4)
    ~ dao(0.02)
    ~ log("{soul("name")} had walked for thirty days to see whether a story about you was true.")
+ ["It was less than they tell. Let me say how it really was."]
    You sit down with {soul("him")} on the wall of the bridge and tell it from the beginning. You tell {soul("him")} that you were afraid, and that you hesitated, and that somebody else might have done it better. You take away from the story everything that the road has added to it. # mood: 0=surprise, you=calm
    You expect that {soul("he")} will be disappointed. But {soul("his")} eyes are shining. "Afraid," {soul("he")} repeats, as if it were the name of a treasure. "You were afraid, and you did it all the same. Do you know what that means? Then I can do it too." # mood: 0=awe, you=moved
    ~ soul_do("favour")
    ~ trait("honest", 5)
    ~ dao(0.01)
    ~ log("{soul("name")} had walked for thirty days to see you, and you told how it really was.")
+ [Give the bag back, and show {soul("him")} the short way to the next kitchen]
    "You have walked for thirty days," you say. "The next one who needs help is you." {soul("name")} wants to protest, and then {soul("he")} looks down at {soul("his")} shoes, through which one can see {soul("his")} toes, and says nothing more. # mood: 0=shy, you=smile
    You eat together until evening. {soul("He")} tells you about the road, about the people who gave {soul("him")} water, and about a pass on which the Qi flows in the wrong direction at noon. You ask about that pass three times. When you part, {soul("he")} has new shoes, and you have something to think about. # mood: 0=joy, you=think
    ~ soul_do("favour")
    ~ insight(0.05)
    ~ trait("humble", 4)
    ~ log("{soul("name")} had walked for thirty days to see you. You bought new shoes.")
+ ["Yes, that was me. Sit down, and I will tell you the rest!"]
    Before you have finished your first sentence, twenty people are standing around you. You notice how good it feels. The enemies in your story grow taller, and the night grows darker, and the children hold their breath. # mood: 0=awe, you=proud
    {soul_is("cunning"): Only {soul("name")} tilts {soul("his")} head at one place, and you see that {soul("he")} has understood exactly where the truth stops. {soul("He")} does not say anything. {soul("He")} only smiles a little sadly.|{soul("name")} hangs on your lips and nods at every word.} In the evening the story leaves the bridge in twenty directions, and none of them knows the way back. # mood: 0=smile, you=doubt
    ~ soul_do("respect")
    ~ trait("proud", 5)
    ~ rumour("{name} has fought against nine enemies in one night, with a broken sword and without a lamp. Somebody at the bridge heard it told in person.")
    ~ log("Told a crowd on a bridge how great you are.")
- -> END

=== soul_quarrel ===
# id: soul_quarrel
# title: Between Two Blades
# trigger: soul
# cg: ev_tavern_gossip
# kind: people
A table flies through the room and bursts against the wall. All talk dies. People jump up, overturn their benches and press themselves to the sides, and suddenly the middle of the room is empty. Only two people are standing there, and both have a hand on their weapon. # mood: 0=angry, 1=cold, you=surprise
"That is {soul("name")}!" "{soul("realm")}! Whoever strikes that one must be mad!" "And the other one is {soul("other")}. They have hated each other for years." "Why?" somebody whispers. "{soul("why")}" {soul("name")} is breathing heavily, and {soul("other")} does not seem to breathe at all. # mood: 0=bitter, 1=calm, you=think
{
- soul_is("hot"):
    "Say it again!" roars {soul("name")}. "Say it here! You had such a big mouth then, when nobody could hear it!" # mood: 0=rage, 1=sneer
- soul_is("proud"):
    "I have waited until there were enough witnesses," says {soul("name")}, and {soul("his")} voice is shaking. "I want to hear it from you once more. Slowly. So that everybody understands it." # mood: 0=proud, 1=cold
- soul_is("humble"):
    "I have been silent every time," says {soul("name")}, and tears of anger stand in {soul("his")} eyes. "Every single time. I cannot do it any more. Please say it again. Then I will know what I have to do." # mood: 0=bitter, 1=surprise
- else:
    "You owe me something," says {soul("name")}. "Not money. You know what. I want to have it today." # mood: 0=resolve, 1=cold
}
"Why should I repeat it?" asks {soul("other")}. "Everybody in this room remembers it." A cold draught goes through the room, although all the windows are closed. Two killing intents have met. If those two fight in here, the roof will come down on fifty people. The innkeeper is wringing his hands. Then he sees you. Then everybody sees you, for you are the only one who has not stepped back. # mood: 0=threat, 1=threat, you=resolve
+ [Step between the two blades, and stay there]
    You feel both of them on your skin, from the left and from the right, and blood runs warm down your arm before anybody has moved. "Now both of you will have to go through me," you say. "I have done nothing to either of you. Which of you will begin?" # mood: 0=shock, 1=shock, you=pain
    Nobody begins. You count forty breaths. Then {soul("name")} lets go of {soul("his")} weapon as if it had burned {soul("him")}. "Not today," {soul("he")} says. {soul("other")} nods to you, very slightly, and leaves by the back door. They have not made peace. But fifty people breathe out, and the innkeeper has to sit down. # mood: 0=shame, 1=calm, you=relief
    ~ soul_do("respect")
    ~ soul_do("other_respect")
    ~ injure(8)
    ~ trait("righteous", 5)
    ~ dao(0.02)
    ~ log("Stood between {soul("name")} and {soul("other")} until both let go of their weapons.")
+ ["{soul("name")} is right. {soul("other")}, you owe an apology."]
    {soul("other")} turns around slowly. "And who has asked you?" "Nobody," you say. "But I am saying it all the same, and fifty people have heard it." A murmur of agreement goes around the walls, quiet at first. # mood: 0=surprise, 1=cold, you=resolve
    {soul("other")} looks at you as if to learn your face by heart. Then a chair is pushed aside, and the door falls shut. There was no apology. But {soul("name")} is standing there with wet eyes. "You are the first one who has ever said it aloud," {soul("he")} says. {soul_is("proud"): "I will not forget that you stood on my side."|"Thank you. Now I think that I can go home."} # mood: 0=moved, 1=angry, you=calm
    ~ soul_do("favour")
    ~ soul_do("other_insult")
    ~ trait("honest", 4)
    ~ log("Took the side of {soul("name")} against {soul("other")} before a full room.")
+ ["Enough, {soul("name")}. How long do you want to carry this around with you?"]
    {soul_is("hot"): "Until I die!" {soul("he")} shouts.|{soul("His")} eyes grow wide. "You too?" {soul("he")} asks.} "There was one word, on one day," you say. "And since then you have given it all your other days." It is very quiet in the room. Somebody at the wall nods, and stops nodding at once. # mood: 0=shock, 1=surprise, you=calm
    {soul("name")} takes {soul("his")} cloak from the hook, misses the sleeve twice and goes out into the rain. {soul("other")} lays a coin on the table and pushes it towards you. "Drink something," you hear. "You have saved me the trouble." You are not sure that you like this thanks. # mood: 0=bitter, 1=smile, you=doubt
    ~ soul_do("insult")
    ~ soul_do("other_favour")
    ~ trait("calm", 4)
    ~ log("Told {soul("name")} before everybody to let an old quarrel with {soul("other")} rest.")
+ ["Then settle it. But outside, by the rules, and I will be the witness."]
    Both of them look at you, and then at each other, and both of them nod. The whole tavern goes out behind them with lanterns. You draw a line in the dust and say the rules aloud: no poison, no helpers, and whoever crosses the line has lost. # mood: 0=resolve, 1=resolve, you=calm
    ~ soul_do("duel")
    Then you drop a cup. It has not yet broken on the ground when both of them move. It takes less than thirty breaths, and the wind of their blows puts out the lanterns. When they burn again, one is standing, and the other is lying in the dust. "{soul("winner")} has won," you say aloud, and nobody contradicts you. # mood: 0=tired, 1=tired, you=resolve
    ~ trait("calm", 3)
    ~ log("Was the witness when {soul("name")} and {soul("other")} settled their old quarrel.")
- -> END

// ================================================================ The end of one road, and a new realm on another
=== soul_funeral ===
# id: soul_funeral
# title: Three Sticks of Incense
# trigger: soul
# cg: ev_old_grave
# kind: people
The stone is new, and the earth in front of it is still dark. {soul("name")}, it says. {soul("age")} years. Below that the stone is empty, because nobody knew what one should write there. {flag("farewell " + soul("name")): You were there when it ended. You had thought that it would be easier because of that.|You heard of it three days ago, on the road, from somebody who told it like any other piece of news. You asked him to say the name again.} # mood: you=sad
{soul("He")} had come as far as {soul("realm")}. {soul_is("proud"): {soul("He")} never bowed to anybody without a reason. Now everybody who comes here bows to {soul("him")}.|{soul_is("humble"): {soul("He")} always believed that nobody would notice if {soul("he")} were missing. More than sixty people have been here since the morning.|{soul_is("hot"): It is so quiet here. Wherever {soul("he")} was, it was never quiet. That is what you cannot understand, more than the stone.|You still know exactly how {soul("his")} voice sounded when {soul("he")} was happy. You wonder how long you will know it.}}} # mood: you=think
{soul("other")} has been standing at the grave since dawn, with three sticks of incense in one hand, and has not lit them. "How did it happen?" you ask at last. {soul("how") == "old age": "It was time," says {soul("other")}. "Only time. No enemy, no sword, no mistake. There is nobody with whom I could be angry."|"It was {soul("how")}," says {soul("other")}. "I have said this sentence so often today that I no longer hear it."} # mood: you=sad
Rain begins to fall, very lightly. {soul("other")} holds the incense out to you. "You were a friend too. Please do it. Every time I try to light it, my hands begin to shake." # mood: you=moved
+ [Light the incense, and bow three times]
    You shelter the flame with your sleeve until all three sticks are glowing. You bow for the years that {soul("he")} had. You bow for the years that {soul("he")} did not have. You bow for the evenings on which you could have visited {soul("him")}, and did not. # mood: you=closed
    The smoke does not rise, because of the rain. It creeps over the dark earth and stays there. "It looks as if somebody was lying down to sleep," says {soul("other")}. You stand there side by side until the sticks have burned down, and something in your chest that was hard becomes soft. # mood: you=weep
    ~ soul_do("other_respect")
    ~ trait("calm", 3)
    ~ dao(0.03)
    ~ log("Burned incense at the grave of {soul("name")}.")
+ ["Was there anything that {soul("he")} still wanted to do?"]
    {soul("other")} has to think about it. Then a smile appears on that tired face, the first one today. "There was a sapling. {soul("He")} bought it last year, and wanted to plant it beside the lake where {soul("he")} learned to swim. {soul_is("hot"): But {soul("he")} was always in a hurry, and every day it was going to be tomorrow."|It is still standing in its pot."} # mood: you=surprise
    You carry the pot for a whole day, up a path that hardly exists any more. You dig the hole with your hands. It is a very small tree, with four leaves. When you come down from the mountain, you turn around once more, and you can still see it, because you know where it is. # mood: you=moved
    ~ wait(2)
    ~ soul_do("other_favour")
    ~ trait("loyal", 5)
    ~ dao(0.03)
    ~ log("Planted a sapling that {soul("name")} had bought and could no longer plant.")
+ ["I will not let it end like this for me!" Clench your fists]
    You did not want to say it here, and not so loudly. But it has been said, and the crows fly up from the bare tree. {soul("how") == "old age": That is what waits at the end of the road for everybody who does not climb high enough: a chair, a blanket, a stone.|One day was enough. In the morning {soul("he")} was still tying {soul("his")} shoes.} Fear closes around your heart, and then it turns into something else. # mood: you=fear
    "Then climb," says {soul("other")}, and there is no reproach in it. "Climb for the two of us as well." That night you do not lie down. Your Qi roars through your meridians until the sun rises, and you do not feel the cold. # mood: you=power
    ~ soul_do("other_respect")
    ~ insight(0.1)
    ~ trait("hot", 4)
    ~ log("Swore at the grave of {soul("name")} to climb higher than death.")
+ [Say nothing, and hold your cloak over {soul("other")} until evening]
    There is nothing to say that would help. You take off your cloak and hold it over both of you. After an hour your arms are burning, and you change sides. {soul("other")} does not thank you, and perhaps does not even notice it. # mood: you=calm
    When it grows dark, {soul("other")} begins to talk, about small things: {soul_is("proud"): how {soul("name")} once had to apologise to a cook, and practised it for a whole night|{soul_is("cunning"): how {soul("name")} once lied so well that even the abbot of a monastery wept|a lost bet, a night in the rain, a song with the wrong words}}. You did not know any of it. You laugh once, both of you, and you are startled by it. On the way down you are still sad, but you are no longer alone with it. # mood: you=warm
    ~ soul_do("other_favour")
    ~ trait("loyal", 4)
    ~ dao(0.01)
    ~ log("Stood in the rain with {soul("other")} at the grave of {soul("name")}.")
- -> END

=== soul_feast ===
# id: soul_feast
# title: A Toast to the New Realm
# trigger: soul
# cg: jade_hall
# kind: people
Red lanterns are hanging from the gate to the great hall, and the music can be heard as far as the road. {soul("name")} has broken through! At the age of {soul("age")}, {soul("he")} has reached {soul("realm")}, and tonight everybody who has a name is sitting at {soul("his")} tables. # mood: 0=joy, you=surprise
Most of those who storm that wall never come back whole. That is why the guests look at {soul("him")} as if {soul("he")} had returned from the dead. {soul_is("proud"): {soul("He")} is sitting on the high seat, and every new guest has to walk through the whole hall to reach {soul("him")}.|{soul_is("humble"): {soul("He")} is running from table to table and pouring the tea with {soul("his")} own hands. "Please eat!" {soul("he")} says everywhere. "Is it enough? Please eat!"|{soul("He")} is laughing with everybody, and yet {soul("he")} touches {soul("his")} own chest again and again, as if to make sure.}} {soul_is("stronger"): Now {soul("he")} stands a whole realm above you.|{soul_is("weaker"): You have already left that realm behind, and you have not forgotten what it costs.|Now {soul("he")} stands where you stand.}} # mood: 0=proud, you=think
Presents are piled up on a long table: swords, pills, silk, and a crane in a golden cage. "A year ago nobody knew {soul("him")}!" "Now two sects are courting {soul("him")}." "Luck," mutters a man who has himself failed twice. "Nothing but luck." You feel it too. There is joy in your chest, and beneath it, small and cold, there is envy. # mood: 0=smile, you=doubt
Then {soul("name")} sees you. {soul("He")} lifts one hand, and the music stops. "{name}!" {soul("he")} calls. {soul_is("cunning"): {soul("He")} winks at {soul("his")} neighbours. "Now we will hear something interesting. Will you not say a few words?"|"I have been waiting for you all evening! Will you not say a few words?"} Three hundred heads turn to you. # mood: 0=smile, you=shock
+ {soul_can("pay")} [Lay {soul("n")} spirit stones on the table, and wish {soul("him")} a thousand years]
    You walk through the whole hall, lay the bag among the presents and lift your cup. "I have seen {soul("name")} fall down, and I have seen {soul("name")} get up again," you say. "May there be a thousand years for getting up!" The hall roars its approval, and three hundred cups are lifted. # mood: 0=surprise, you=smile
    {soul_is("humble"): {soul("name")} tries to pour for you, and pours beside the cup, because {soul("his")} eyes are full of tears.|{soul("name")} comes down from {soul("his")} seat and drinks with you standing, as one drinks only with equals.} "The others have wished me luck," {soul("he")} says quietly. "You were the only one who mentioned the falling down." # mood: 0=moved, you=warm
    ~ soul_do("pay")
    ~ soul_do("favour")
    ~ trait("righteous", 3)
    ~ log("Wished {soul("name")} a thousand years at the feast for the new realm.")
+ {not soul_can("pay")} [§lock:{soul("n")} spirit stones§Lay a present on the table, and wish {soul("him")} a thousand years]
+ ["I envy you. And I am glad. Both are true."]
    A gasp goes through the hall. One does not say such things. The man who has failed twice looks into his cup. For three breaths nobody knows whether this was an insult. # mood: 0=shock, you=calm
    Then {soul("name")} begins to laugh, and it is pure relief. "Fifty people have told me tonight how glad they are," {soul("he")} says. "And I saw it in their eyes all the same! Sit down beside me. With you I do not have to guess." Your envy has not gone. But since you have said it aloud, it has become quite small. # mood: 0=laugh, you=relief
    ~ soul_do("favour")
    ~ trait("honest", 5)
    ~ dao(0.02)
    ~ log("Told {soul("name")} the truth at a feast, before three hundred guests.")
+ ["What was behind the wall? Tell us. All of us want to know it."]
    The hall becomes completely quiet. Everybody has wanted to ask this, and nobody has dared to. {soul("name")} puts down {soul("his")} cup. {soul_is("cunning"): "What will you give me for it?" {soul("he")} asks, and then {soul("he")} shakes {soul("his")} head at {soul("himself")}. "No. Not tonight."|{soul("He")} looks at {soul("his")} hands for a while.} # mood: 0=think, you=resolve
    "It was not strength," {soul("he")} says. "I had none left. I had already given up. Then I noticed that something in me was still pushing, and I only stopped holding it back." Most of them nod politely. A shiver runs down your back, because you know the place of which {soul("he")} is speaking. # mood: 0=awe, you=awe
    ~ soul_do("respect")
    ~ insight(0.08)
    ~ trait("humble", 3)
    ~ log("Asked {soul("name")} before three hundred guests what was behind the wall.")
+ ["Luck, nothing but luck. Let us see how long it lasts!"]
    Every smile in the hall freezes. The flute player slowly lowers his flute. The man who said the same thing a moment ago moves his chair away from yours. # mood: 0=shock, you=sneer
    {soul_is("proud"): The cup in {soul("name")}'s hand turns to dust, and the wine runs over {soul("his")} fingers. "Show this guest to the gate," {soul("he")} says. "And remember the face."|"I had put aside a place for you," says {soul("name")}, very quietly. "Beside mine." Then {soul("he")} gives a sign, and the music begins again, much too loudly.} You go through the whole hall alone, and nobody makes way for you, and nobody looks at you. # mood: 0=cold, you=bitter
    ~ soul_do("insult")
    ~ trait("proud", 5)
    ~ dao(-0.01)
    ~ rumour("{name} has insulted {soul("name")} at the feast for the new realm, before three hundred guests.")
    ~ log("Insulted {soul("name")} at the feast for the new realm.")
- -> END

// ================================================================ The two ways of a sect (DESIGN/37 §2)
=== soul_factions ===
# id: soul_factions
# title: Two Cups of Tea
# trigger: soul
# cg: great_hall
# kind: people
Two servants are standing before your door, and neither of them wants to speak first. "{soul("name")} asks you to tea," says one at last. "{soul("other")} asks you to tea," says the other. "At the same hour," they both add, and look at the floor. # mood: 0=calm, 1=calm, you=surprise
Everybody on the mountain knows what this means. For months the elders of the {soul("sect")} have only spoken to each other through their disciples. {soul("name")} wants to keep the sect as the founders left it: old rules, clean hands, slow steps. {soul("other")} says that slow steps lead into the grave, and that the other sects are already laughing. Soon there will be a vote, and today they are counting heads. Yours, too. # mood: 0=proud, 1=smile, you=think
So you walk into the great hall at the hour of the tea, and there they both sit, twenty paces apart, each with a steaming cup and an empty seat beside it. The hall is full of people who pretend to be busy. # mood: 0=calm, 1=cold, you=resolve
{
- soul_is("calm"):
    "Sit down where you like," says {soul("name")}. "A seat is only a seat." But {soul("his")} hand is lying beside the cup, and it does not move at all. # mood: 0=calm, 1=sneer
- soul_is("loyal"):
    "I taught half of the people in this hall to hold a sword," says {soul("name")}, not very loudly. "I have never asked any of them for anything. Today I am asking." # mood: 0=moved, 1=doubt
- else:
    "Well?" says {soul("name")}. "The tea is getting cold, and I am too old to pretend that this is about tea." # mood: 0=smile, 1=cold
}
+ [Sit down beside {soul("name")}: the old way]
    The bench creaks, and in the silence it sounds like a falling tree. {soul("name")} pours you a cup with {soul("his")} own hands, and an elder does not do that for everybody. "I will not forget who sat here," {soul("he")} says quietly. # mood: 0=moved, 1=cold, you=resolve
    At the other end of the hall {soul("other")} pours the second cup slowly out onto the floor. Nobody there is angry. That is almost worse. By evening three people who used to greet you are looking past you. # mood: 0=calm, 1=threat, you=think
    ~ soul_do("voice_old")
    ~ soul_do("favour")
    ~ soul_do("other_insult")
    ~ trait("loyal", 4)
    ~ log("Took your seat beside {soul("name")}, for the old way of the {soul("sect")}.")
+ [Sit down beside {soul("other")}: the new way]
    You walk past the first cup, and somewhere a brush falls to the ground. {soul("other")} does not look surprised, but pushes the seat towards you with one foot. "Good," you hear. "Somebody here still wants to live to see the next hundred years." # mood: 0=shock, 1=smile, you=resolve
    {soul("name")} looks at the empty seat for a long time. Then {soul("he")} drinks {soul("his")} tea to the last drop, puts down the cup without a sound and goes. {soul("His")} back is very straight. You had not thought that it would hurt you to see it. # mood: 0=bitter, 1=proud, you=doubt
    ~ soul_do("voice_new")
    ~ soul_do("insult")
    ~ soul_do("other_favour")
    ~ trait("free", 4)
    ~ log("Took your seat beside {soul("other")}, for a new way of the {soul("sect")}.")
+ [Stay standing in the middle, and drink from neither cup]
    "I have learned from both of you," you say. "Whoever leads the sect tomorrow will need the other one the day after. I will not sit down." A murmur goes through the hall. One of the older disciples nods, and then quickly looks at a scroll. # mood: 0=surprise, 1=surprise, you=resolve
    "How convenient," says {soul("other")}. "How rare," says {soul("name")}. They have said it at the same time, and for one breath they look at each other, and it is as if they were about to laugh. Then the moment is over. # mood: 0=think, 1=think, you=calm
    ~ soul_do("respect")
    ~ trait("calm", 5)
    ~ dao(0.02)
    ~ log("Refused both cups in the quarrel of the elders of the {soul("sect")}.")
+ {attr("charm") >= 26} [Take both cups, and set them on one table (Charm 26)]
    You take the first cup, and you take the second. Nobody breathes. You carry them to the middle of the hall, set them on one small table, bring a third for yourself and sit down on the bare floor. "My legs are tired," you say, "and I only have one mouth. Would the two of you please come here?" # mood: 0=shock, 1=shock, you=smile
    It takes a very long time. Then {soul("name")} gets up, and then, with a sigh, {soul("other")} does. They do not agree about anything that day. But they shout at each other over one table, and not through forty disciples, and in the evening the cook swears that he has heard them laughing. # mood: 0=smile, 1=smile, you=relief
    ~ soul_do("favour")
    ~ soul_do("other_favour")
    ~ soul_do("calm_sect")
    ~ trait("humble", 3)
    ~ dao(0.03)
    ~ log("Brought the two quarrelling elders of the {soul("sect")} to one table.")
+ {attr("charm") < 26} [§lock:Charm 26§Take both cups, and set them on one table]
- -> END

=== soul_seat ===
# id: soul_seat
# title: The New Master of the Hall
# trigger: soul
# cg: great_hall
# kind: people
The bell of the {soul("sect")} has been ringing since dawn, and now it falls silent. Hundreds are kneeling in the court. At the top of the stairs stands {soul("name")}, in a robe that is still stiff from the chest, and looks down on all the bent backs. {soul("He")} is {soul("age")} years old, at {soul("realm")}, and since this morning the word of this one person is law on the mountain. # mood: 0=resolve, you=think
One after the other the names are called, and one after the other people climb the stairs, bow and receive a sentence. For some it is a gift. For some it is not. "{name}!" You get up. The stairs seem longer than usual. # mood: 0=cold, you=resolve
{
- soul_is("mine"):
    {soul("name")} waits until you stand before {soul("him")}. "When it was still dangerous, you sat down beside me," {soul("he")} says, so loudly that the last row hears it. "Others came later. Many others. I have counted them, too." A few people in the court suddenly find the ground very interesting. # mood: 0=smile, you=moved
    ~ soul_do("seat_gift")
- soul_is("against"):
    {soul("name")} lets you stand there. Ten breaths. Twenty. "You sat at the other table," {soul("he")} says at last. "I could make you sweep the stairs for the next ten years." Not a sound from the court. "But then I would only have a sweeper, and no longer somebody who dares to sit at the other table." # mood: 0=threat, you=fear
    ~ soul_do("respect")
- else:
    "You are one of those whom I do not know well enough," says {soul("name")}. {soul("His")} eyes are tired, but they are awake. "I am told that you were seen at no table at all. That can be wisdom, or it can be cowardice. I will find out which of them it is." # mood: 0=think, you=calm
}
+ ["I serve the sect, whoever leads it."]
    {soul("name")} nods slowly. "That is an answer that one can hear in two ways," {soul("he")} says. "I will hear it in the better one." You bow, and go down the stairs, and only at the bottom do you notice that your back is wet. # mood: 0=smile, you=relief
    ~ soul_do("respect")
    ~ trait("loyal", 4)
    ~ log("Swore loyalty to {soul("name")}, the new head of the {soul("sect")}.")
+ ["Then lead us well. We will be watching, too."]
    Somebody behind you draws in a sharp breath. {soul("name")} raises an eyebrow. {soul_is("proud"): "You are bold," {soul("he")} says coldly. "Take care that you are also useful."|And then, for the first time on this long morning, {soul("he")} laughs. "Do that," {soul("he")} says. "I will need people who watch. Those who only bow, I already have."} # mood: 0=surprise, you=proud
    {soul_is("proud"):
        ~ soul_do("insult")
    - else:
        ~ soul_do("favour")
    }
    ~ trait("honest", 5)
    ~ log("Told {soul("name")}, the new head of the {soul("sect")}, that you would be watching.")
+ [Bow, and say nothing]
    You bow, neither deeper nor less deep than the rule demands. {soul("name")} looks at the top of your head for a moment. "Careful," {soul("he")} murmurs, and it is not clear whether this is praise or a warning. Then the next name is called. # mood: 0=doubt, you=cold
    ~ trait("calm", 3)
    ~ log("Bowed to {soul("name")}, the new head of the {soul("sect")}, and said nothing.")
- -> END
