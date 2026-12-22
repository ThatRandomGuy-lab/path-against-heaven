// M1b.3 part D (DESIGN/19 §5, §11): sect tasks as real trips, the monthly allowance and promotions.
// Played by the game (trigger "mission") when you reach a task's place. `twist` (1..3) is rolled when you accept,
// so the same task differs next time. task_done(grade): 0 failed, 1 done, 2 done very well; it returns a line.
// The reward is paid when you hand the task in at your own Mission Hall.

// ================================================================ spirit herbs 灵草
=== task_herbs ===
# id: task_herbs
# title: Three Patches of Frostleaf
# trigger: mission
# cg: ev_herb_guardian
# kind: mission
The hall's drawing shows frostleaf: a silver stem and six small leaves that curl away from a warm hand. It took someone a long time to draw, and they had never seen the plant. It takes you half a day to find the first patch.
The second is under a fallen pine. You smell the third before you see it.
{twist == 1: Something is lying on it. Something large, and asleep.}
{twist == 2: Someone is already there. A girl from another hall, sleeves rolled up, is digging as fast as she can, and she is taking the roots as well.}
{twist == 3: It is much too big. Frostleaf grows to the knee. This one reaches your chest, and it turns to follow you as you walk around it.}
+ {twist == 1} [Drive the beast off the herbs]
    It wakes in a very bad mood. # fight: curious_beast
    {won:
        It limps off into the undergrowth. Most of the patch is only a little flattened.
        ~ temp herb_a = task_done(1)
        {herb_a}
    - else:
        You get away with the first two patches and a torn sleeve. It isn't enough.
        ~ injure(6)
        ~ temp herb_b = task_done(0)
        {herb_b}
    }
+ {twist == 1} [Wait until it wakes up by itself]
    You sit with your back against a tree for a night and most of a day. At last it yawns, scratches, and walks away without ever noticing you. The herbs under it are warm and perfectly dry.
    ~ wait(2)
    ~ temp herb_c = task_done(2)
    {herb_c}
+ {twist == 2} ["Leave the roots. It has to grow back."]
    She stops with her knife in the air and goes red to the ears. "Nobody told us that. They only told us to hurry." You show her where to cut. You share the patch, and she tells you which of the hall's stewards weighs the baskets with his thumb on the scale.
    ~ dao(0.02)
    ~ temp herb_d = task_done(2)
    {herb_d}
+ {twist == 2} [Claim the patch for your own basket]
    She looks at your robe, and at your hands, and steps back without a word. You fill your basket. She stands there the whole time.
    ~ dao(-0.02)
    ~ temp herb_e = task_done(1)
    {herb_e}
+ {twist == 3 and attr("divine_sense") >= 20} [Listen to it with your divine sense (Divine Sense 20)]
    It is old, and has just begun to think. Its thoughts are about rain. You tell it, as well as one can tell a plant, that people with baskets are coming, and that it should learn to grow lower. It drops six leaves into your hands, each as heavy as a coin.
    ~ insight(0.08)
    ~ temp herb_f = task_done(2)
    {herb_f}
+ {twist == 3 and attr("divine_sense") < 20} [§lock:Divine Sense 20§Listen to it with your divine sense]
+ {twist == 3} [Take a few of the outer leaves and go]
    It lets you. You have the odd feeling of having been weighed.
    ~ temp herb_g = task_done(1)
    {herb_g}
+ [Turn back with half a basket]
    ~ temp herb_h = task_done(0)
    {herb_h}
- -> END

// ================================================================ spring water 灵泉水
=== task_water ===
# id: task_water
# title: Two Buckets of Living Water
# trigger: mission
# cg: ev_open_beast
# kind: mission
The water must be drawn before sunrise and must not touch the ground until it reaches the hall. Two wooden buckets, one pole, and a road that somebody once laid out as a joke.
{twist == 1: Halfway back, you find an old farmer lying beside the road with cracked lips. His own bucket is empty, and it is broken as well.}
{twist == 2: On the steepest stretch the mist comes down so thick that you can't see your own feet. The water in the buckets begins to hum.}
{twist == 3: At the narrow place, two disciples of your own sect sit on the wall, swinging their legs. "Heavy?" one asks, and puts out a foot.}
+ {twist == 1} [Give the farmer as much as he can drink]
    He drinks half a bucket of living water, sits up, and looks around as if somebody had lit a lamp. "I had forgotten what colour the hills are," he says. The steward is going to ask about that bucket.
    ~ dao(0.04)
    ~ log("Gave a dying farmer half a bucket of living water.")
    ~ temp water_a = task_done(1)
    {water_a}
+ {twist == 1} [Tell him you will send somebody, and keep walking]
    The buckets arrive full. You do send somebody. You never ask what they found.
    ~ dao(-0.02)
    ~ temp water_b = task_done(2)
    {water_b}
+ {twist == 2 and attr("qi_control") >= 20} [Walk by the hum of the water (Qi Control 20)]
    You let your Qi settle until it hums the same note. The pole stops swaying. For a whole hour you do not so much walk as pour yourself uphill, and when you come out above the mist, not one drop is missing.
    ~ insight(0.08)
    ~ temp water_c = task_done(2)
    {water_c}
+ {twist == 2 and attr("qi_control") < 20} [§lock:Qi Control 20§Walk by the hum of the water]
+ {twist == 2} [Feel your way with one foot at a time]
    It takes all day, and your shoulders are raw at the end of it, but the buckets are nearly full.
    ~ wait(1)
    ~ temp water_d = task_done(1)
    {water_d}
+ {twist == 3 and attr("body") >= 20} [Step over the foot without slowing down (Body 20)]
    You go over it, buckets and all, as if it were a root in the path. The one with the foot looks at it as though it had let him down. The other starts to laugh, and then hurriedly turns it into a cough.
    ~ temp water_e = task_done(2)
    {water_e}
+ {twist == 3 and attr("body") < 20} [§lock:Body 20§Step over the foot without slowing down]
+ {twist == 3} ["You carry it, then, if you're bored."]
    To everyone's surprise, one of them does. He spills a good deal and complains the whole way, and at the top he says it was the most interesting morning he has had in a month.
    ~ temp water_f = task_done(1)
    {water_f}
+ [Put the buckets down. This is not worth it]
    The water sinks into the road. For a moment, small blue flowers open all around your feet.
    ~ temp water_g = task_done(0)
    {water_g}
- -> END

// ================================================================ the lost sutra 失落的经卷
=== task_sutra ===
# id: task_sutra
# title: The Sutra That Walked Away
# trigger: mission
# cg: ev_tavern_gossip
# kind: mission
A sutra is missing from the Scripture Pavilion. It is not a valuable one, which is why they are sending you. The last person seen near the shelf bought a cup of wine in this town, and paid for it with a story.
You ask at the tavern, the pawnshop and the well. By evening you know where to look.
{twist == 1: The pawnbroker has it. He knows exactly what it is, and he has already written a price on the paper it is wrapped in.}
{twist == 2: A young father has it. He sits on his doorstep, reading a passage about breathing to a child who coughs after every line.}
{twist == 3: The thief is on the road out of town, and he starts to run as soon as he sees your robe.}
+ {twist == 1 and stones >= 15} [Pay him his price (15 spirit stones)]
    ~ money(-15)
    He counts them twice and gives you the sutra, and a receipt that says TURNIPS.
    ~ temp sutra_a = task_done(1)
    {sutra_a}
+ {twist == 1 and stones < 15} [§lock:15 spirit stones§Pay him his price]
+ {twist == 1 and attr("charm") >= 20} ["Shall I tell the hall whose shop I found it in?" (Charm 20)]
    You say it kindly, and that seems to frighten him more. The sutra appears on the counter, with a packet of good tea on top of it.
    ~ temp sutra_b = task_done(2)
    {sutra_b}
+ {twist == 1 and attr("charm") < 20} [§lock:Charm 20§"Shall I tell the hall whose shop I found it in?"]
+ {twist == 2} [Copy out the breathing passage for him, and take the sutra]
    He can't stop bowing. It is a passage for beginners; every sect gives it to its children. You write it out twice, large and clear, because of the lamp they have.
    ~ wait(1)
    ~ dao(0.03)
    ~ log("Copied a breathing passage for a sick child, and brought a stolen sutra home.")
    ~ temp sutra_c = task_done(2)
    {sutra_c}
+ {twist == 2} [Take it out of his hands]
    "It belongs to the {sect}," you say. "Of course," he says. "Of course it does." The child has stopped coughing, so as to listen.
    ~ dao(-0.03)
    ~ temp sutra_d = task_done(1)
    {sutra_d}
+ {twist == 3} [Run him down]
    He is fast, but he is carrying a year's worth of stolen things. When he can't run any longer, he turns round with a knife. # fight: thief
    {won:
        The sutra is at the bottom of his sack, under four candlesticks and a live duck. You let the duck go.
        ~ temp sutra_e = task_done(1)
        {sutra_e}
    - else:
        You wake up in a ditch. The duck is standing on you. The sutra is gone.
        ~ injure(6)
        ~ temp sutra_f = task_done(0)
        {sutra_f}
    }
+ [Tell the hall the trail went cold]
    ~ temp sutra_g = task_done(0)
    {sutra_g}
- -> END

// ================================================================ the formation flag 阵旗
=== task_flag ===
# id: task_flag
# title: The Flag on the Ridge
# trigger: mission
# cg: ev_hermit_chess
# kind: mission
Nine flags mark the edge of the sect's outer formation, and the ninth has stopped answering. You find it on a bare ridge, in the wind.
{twist == 1: The flag is whole. The stone socket under it has cracked, and Qi is leaking out of the ground with a thin whistle.}
{twist == 2: The flag is lying in the grass. Somebody has cut the pole cleanly and left the knife stuck in the stump, like a signature.}
{twist == 3: The flag is fine, and so is the socket. A magpie has built a nest in the middle of the formation lines. There are three eggs in it.}
+ {twist == 1 and attr("comprehension") >= 20} [Redraw the lines around the crack (Comprehension 20)]
    You scratch a new channel into the rock, one stroke longer than the manual allows. The whistle drops to a hum, and then to nothing. Far off, eight flags lift together.
    ~ insight(0.08)
    ~ temp flag_a = task_done(2)
    {flag_a}
+ {twist == 1 and attr("comprehension") < 20} [§lock:Comprehension 20§Redraw the lines around the crack]
+ {twist == 1} [Pack the crack with clay and spirit sand, as the manual says]
    It isn't beautiful, but it holds. The manual was written by someone who had also been cold on a ridge.
    ~ wait(1)
    ~ temp flag_b = task_done(1)
    {flag_b}
+ {twist == 2} [Wait for the owner of the knife]
    They come back at dusk to see whether anybody has noticed, and somebody has. # fight: bandits
    {won:
        They were paid to cut it, they tell you, by a man who never took his hood off. You put up a new pole and take the knife along as evidence.
        ~ rumour("Someone is paying bandits to cut down sect formation flags. The man never takes his hood off.")
        ~ temp flag_c = task_done(2)
        {flag_c}
    - else:
        They leave you beside the flag. This time they take the knife with them.
        ~ injure(8)
        ~ temp flag_d = task_done(0)
        {flag_d}
    }
+ {twist == 2} [Put up a new pole and go home before dark]
    The flag answers at once. You leave the knife where it is and don't look back until the ridge is out of sight.
    ~ temp flag_e = task_done(1)
    {flag_e}
+ {twist == 3} [Move the formation line instead of the nest]
    You spend an afternoon teaching a hundred-year-old formation to go round three eggs. The magpie supervises. When the flag wakes up, she doesn't even turn her head.
    ~ wait(1)
    ~ dao(0.03)
    ~ temp flag_f = task_done(2)
    {flag_f}
+ {twist == 3} [Carry the nest carefully to the next tree]
    She follows you the whole way, swearing. The flag wakes up as soon as the line is clear.
    ~ temp flag_g = task_done(1)
    {flag_g}
+ [Leave it. Eight flags are nearly nine]
    ~ temp flag_h = task_done(0)
    {flag_h}
- -> END

// ================================================================ the sealed letter 密信
=== task_letter ===
# id: task_letter
# title: Sealed, for the Hand of Another
# trigger: mission
# cg: ev_pickpocket
# kind: mission
The letter is sealed in dark wax, and there is a name on it, and nothing more. The person it is for lives behind a green gate at the end of a lane.
{twist == 1: The gate is open. An old woman reads the letter standing up, then sits down on the step as if her knees had been cut. "He's alive," she says. "Forty years. He's alive."}
{twist == 2: In the lane, a well-dressed man falls into step beside you. "Ten spirit stones," he says pleasantly, "just to look at the seal. I won't even touch it."}
{twist == 3: There is a white cloth over the gate, and incense in the yard. The person whose name is on the letter was buried this morning.}
+ {twist == 1} [Sit with her until she has written the answer]
    It takes her until the evening. She throws away five beginnings. The one she gives you has a single line on it, and she makes you promise to carry it on the inside of your robe.
    ~ dao(0.03)
    ~ temp letter_a = task_done(2)
    {letter_a}
+ {twist == 1} [Bow, and leave her to it]
    ~ temp letter_b = task_done(1)
    {letter_b}
+ {twist == 2} [Take his stones and let him look]
    ~ money(10)
    He looks for a long time, and you see his lips move as he learns the seal by heart. Then he thanks you, which is the worst part. The letter is delivered an hour later, unopened.
    ~ setflag("seal_sold")
    ~ dao(-0.03)
    ~ temp letter_c = task_done(1)
    {letter_c}
+ {twist == 2} ["You can look at it from over there. In the ditch."]
    He smiles as if you had said something else entirely, tips his hat, and is gone at the next corner. The woman behind the green gate checks the seal before she checks your face. "Somebody asked you about this," she says. "Good. Now I know that they know."
    ~ temp letter_d = task_done(2)
    {letter_d}
+ {twist == 3} [Burn it unopened at the grave]
    The paper goes up all at once, like something that has been waiting. The family doesn't ask what was in it. The hall will.
    ~ dao(0.03)
    ~ temp letter_e = task_done(1)
    {letter_e}
+ {twist == 3} [Bring it back to the hall with the news]
    You carry it home exactly as you got it. The steward turns it over twice, and for once he has nothing to say about the time you took.
    ~ temp letter_f = task_done(2)
    {letter_f}
- -> END

// ================================================================ the allowance 月例
=== allowance_bully ===
# id: allowance_bully
# title: The Collector at the Hall Door
# trigger: mission
# cg: ev_qingxu_ledger
# kind: mission
Your allowance is still warm from the steward's hand when a broad shoulder closes the doorway. He is an outer disciple, a year or two ahead of you, and he has done this so often that he sounds bored.
"New ones pay a third," he says. "For protection." Behind him, two servant disciples study the floorboards. They have paid already.
+ {stones >= 3} [Pay him]
    ~ money(-3)
    "See? Easy." He doesn't even count it. He'll be here next month as well.
    ~ setflag("paid_bully")
+ {stones < 3} [§lock:3 spirit stones§Pay him]
+ ["Protection from whom?"]
    One of the servant disciples makes a very small noise. It might be a laugh. The broad shoulder comes off the door frame. # fight: senior_bully
    {won:
        He sits down on the hall steps rather suddenly. Nobody helps him up. The two servant disciples walk past him on their way out, and one of them nods to you.
        ~ setflag("beat_bully")
        ~ dao(0.02)
        ~ log("Refused to pay the collector at the hall door, and put him on the steps.")
    - else:
        He takes his third, and then another third for the trouble.
        ~ injure(4)
        ~ money(-5)
    }
+ {attr("charm") >= 20} [Turn round and ask the steward, loudly, whether this is a hall rule (Charm 20)]
    The whole hall goes quiet. The steward puts down his brush with great care. "It is not," he says, "and I should like to hear how long it has been one." By the evening, the broad shoulder is sweeping the nine hundred steps.
    ~ setflag("beat_bully")
    ~ cp(5)
+ {attr("charm") < 20} [§lock:Charm 20§Turn round and ask the steward, loudly, whether this is a hall rule]
- -> END

// ================================================================ promotions 晋升
=== inner_exam ===
# id: inner_exam
# title: The Inner Gate
# trigger: mission
# cg: ev_outer_exam
# kind: mission
There is a second gate halfway up the mountain. Outer disciples polish it, and very few of them go through it.
The elder on duty has your record on his knees. "Three hundred contribution. Nine layers." He closes it. "Everybody who sits here can fight, {surname}. So tell me something else first. Two disciples are drowning, and you can reach one. One is your friend. The other is worth more to the sect. Whom do you pull out?"
+ ["My friend. Then I go back in for the other."]
    "And if you drown?" "Then you will have three to pull out, Elder." He looks out of the window for a while. You think he may be hiding a smile.
+ ["The one the sect needs. I'd never forgive myself, and I'd do it."]
    He nods slowly. "Most people only say the first half of that."
+ ["Whoever is nearer. There is no time for your question in the water."]
    He laughs so suddenly that he drops the record.
- "Good. Now show me the part that everybody can do."
An inner disciple is waiting on the other side of the gate, and has already drawn a sword. # fight: inner_gate
{won:
    The sword goes back into its sheath. "Mind the third step," the inner disciple says, holding the gate open for you. "It's loose. Nobody ever tells the new ones."
    ~ temp rose = rank_up()
    {rose}
- else:
    "Not yet," the elder says, and helps you to your feet himself. "The gate isn't going anywhere."
    ~ injure(8)
}
-> END

=== core_ceremony ===
# id: core_ceremony
# title: A Name on the Jade
# trigger: mission
# cg: ev_sect_summons
# kind: mission
They ring the bell once for each core disciple the sect has ever had, and it takes a while. A Foundation of your own, a record of work as long as an arm, and now a slip of white jade with nothing on it yet.
"From today you speak for the {sect} when you leave the mountain," says the elder with the carving knife. "What you do in the world, we will have done. Is there anything you want to tell us before I cut the name?"
{shown > root_tier: The jade is cool in your hand. They still have the wrong root written in their book.}
+ ["Only that I will remember who I swept floors with."]
    There is a rustle at the back of the hall, where the servant disciples are standing. Somebody there has started to cry, and is being shushed.
    ~ dao(0.03)
+ ["That you chose well."]
    Several elders cough. One of them, very old, bangs her stick on the floor in delight.
+ [Say nothing, and bow]
    "The quiet ones," the elder murmurs, "are the ones we worry about." But he is already carving.
- ~ temp named = rank_up()
{named}
~ log("Your name was carved in jade as a core disciple of the " + sect + ".")
-> END

// ================================================================ joining late 
=== late_join ===
# id: late_join
# title: Too Old for the Square
# trigger: mission
# cg: ev_road_cultivator
# kind: mission
The steward of the {location == "qingxu_sect": Qingxu|{location == "xuanji_sect": Xuanji|Xuesha}} Mission Hall has your three finished tasks lying in front of him in a row, like fish on a stall.
"You're too old for the examination," he says. "The rule says twenty. The rule says nothing about somebody who has already done the work." He pushes a robe across the table. The sleeves have been mended before. "Outer disciple. Nobody will carry your bags."
+ [Put on the robe]
    ~ temp late = late_enter()
    It fits badly, and you keep it on.
    {late}
+ ["I only came for the pay."]
    "Pity," he says, and counts it out.
- -> END
