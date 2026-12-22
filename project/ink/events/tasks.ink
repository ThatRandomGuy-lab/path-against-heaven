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
Since dawn you have been searching for frostleaf, a herb with a silver stem and six small leaves that curl away from a warm hand. One basket of it cools the burning meridians of ten disciples whose breakthrough has failed. # mood: you=resolve
You have already found two small patches. Then the wind brings you a cold, clean smell, and your heart beats faster. # mood: you=joy
{twist == 1: You push the branches aside and stop at once. A huge spirit beast is lying asleep on the silver leaves, and the ground trembles with every breath it takes.}
{twist == 2: Somebody has come before you. A servant disciple of about sixteen is digging with both hands, in such a hurry that she tears out the roots as well. Where the roots are gone, nothing will grow for ten years.}
{twist == 3: You draw a cold breath. Frostleaf never grows higher than a knee, but this plant must be a hundred years old, and it reaches up to your chest. Its leaves turn slowly and follow you.}
+ {twist == 1} [Drive the beast off the herbs]
    It opens one yellow eye and springs up with a roar, and a second roar answers from the thicket behind you. # fight: curious_beast # mood: you=shock
    {won:
        The beasts limp away. Half of the patch has been trampled flat, but the other half fills your basket. # mood: you=relief
        ~ temp herb_a = task_done(1)
        {herb_a}
    - else:
        You escape with your life and a bleeding arm. Shame rises in you when you look into the basket, for the hall will not accept so little. # mood: you=shame
        ~ injure(6)
        ~ temp herb_b = task_done(0)
        {herb_b}
    }
+ {twist == 1} [Wait until it wakes up by itself]
    For a night and most of a day you do not move. At last the beast yawns and walks past you, so close that you could touch its fur. The herbs beneath it are unhurt, and its warmth has even opened the buds. # mood: you=relief
    ~ wait(2)
    ~ temp herb_c = task_done(2)
    {herb_c}
+ {twist == 2} ["Leave the roots. It has to grow back."]
    Her face turns red with shame. "Nobody told us that," she stammers. "They only told us to hurry." You show her where to cut, and you share the patch with her. She bows deeply. "The steward with the thin beard puts his thumb on the scale when he weighs the baskets," she whispers in thanks. # mood: you=smile
    ~ dao(0.02)
    ~ temp herb_d = task_done(2)
    {herb_d}
+ {twist == 2} [Claim the patch for your own basket]
    She looks at your robe and at your hands, and fear appears in her eyes. She steps back with her empty basket and watches you fill yours. # mood: you=think
    ~ dao(-0.02)
    ~ temp herb_e = task_done(1)
    {herb_e}
+ {twist == 3 and attr("divine_sense") >= 20} [Listen to it with your divine sense (Divine Sense 20)]
    It is old, and it has only just begun to think, and all its thoughts are about rain. People with knives will come, you tell it. If it wants to live, it must learn to grow low. # mood: you=warm
    The great plant shivers. Then it drops six leaves into your hands, and each of them is as heavy as a coin. # mood: you=awe
    ~ insight(0.08)
    ~ temp herb_f = task_done(2)
    {herb_f}
+ {twist == 3 and attr("divine_sense") < 20} [§lock:Divine Sense 20§Listen to it with your divine sense]
+ {twist == 3} [Take a few of the outer leaves and go]
    Once your knife comes too near to the stem, and all the leaves turn towards you in the same moment. A chill runs down your back. You bow to the plant before you go. # mood: you=fear
    ~ temp herb_g = task_done(1)
    {herb_g}
+ [Turn back with half a basket]
    The basket on your back is much too light, and you are ashamed of it with every step. # mood: you=shame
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
Before sunrise you fill two wooden buckets at the spring and lift the pole onto your shoulders. This is living water, and without it the sect cannot refine a single healing pill. But if a bucket touches the ground even once, its Qi runs back into the earth. The road to the hall is long and steep. # mood: you=resolve
{twist == 1: Halfway back an old farmer is lying beside the road, next to a broken bucket. His lips are cracked with thirst, and he lifts one trembling hand towards you.}
{twist == 2: On the steepest part of the road a mist comes down, so thick that you cannot see your feet or the edge beside them. Then the water in the buckets begins to hum.}
{twist == 3: Where the road is narrowest, two outer disciples of about twenty are sitting on a wall. "Look, a water carrier!" says the taller one with a grin. "Is it heavy?" And he stretches his foot across the path.}
+ {twist == 1} [Give the farmer as much as he can drink]
    He drinks half a bucket, and the life returns to his grey face. "I had forgotten what colour the hills are," he says, and tears run down his cheeks. "Benefactor, I will burn incense for you on every day that I have left." You walk on, and you know that the steward will ask about that bucket. # mood: you=warm
    ~ dao(0.04)
    ~ log("Gave a dying farmer half a bucket of living water.")
    ~ temp water_a = task_done(1)
    {water_a}
+ {twist == 1} [Tell him you will send somebody, and keep walking]
    Behind you the hand sinks back into the dust. Both buckets arrive full, and you do send somebody back. But when he returns in the evening, you do not dare to ask what he found. # mood: you=fear
    ~ dao(-0.02)
    ~ temp water_b = task_done(2)
    {water_b}
+ {twist == 2 and attr("qi_control") >= 20} [Walk by the hum of the water (Qi Control 20)]
    You let your Qi settle until it sings the same note, and the pole stops swaying. For a whole hour you follow that note upwards through the white mist. When you step out into the sunlight, not a single drop is missing, and joy fills your chest. Water and Qi obey the same law, and today you have felt it. # mood: you=joy
    ~ insight(0.08)
    ~ temp water_c = task_done(2)
    {water_c}
+ {twist == 2 and attr("qi_control") < 20} [§lock:Qi Control 20§Walk by the hum of the water]
+ {twist == 2} [Feel your way with one foot at a time]
    Twice a stone breaks away under you, and you never hear it land. Cold sweat runs down your back. It takes you the whole day, but the buckets are nearly full. # mood: you=fear
    ~ wait(1)
    ~ temp water_d = task_done(1)
    {water_d}
+ {twist == 3 and attr("body") >= 20} [Step over the foot without slowing down (Body 20)]
    The water does not even ripple. The grin disappears from the tall one's face. "Those buckets weigh more than I do!" whispers the other, and nobody laughs behind your back. # mood: you=proud
    ~ temp water_e = task_done(2)
    {water_e}
+ {twist == 3 and attr("body") < 20} [§lock:Body 20§Step over the foot without slowing down]
+ {twist == 3} ["If you are so bored, then carry it yourself."]
    "You think I can't?" he shouts, and he takes the pole from your shoulders. He curses the whole way up, and he spills a good deal, but at the top his eyes are shining. "That was the best morning I've had in a month," he admits. # mood: you=smile
    ~ temp water_f = task_done(1)
    {water_f}
+ [Put the buckets down. This is not worth it]
    The Qi runs back into the earth. For ten breaths small blue flowers open all around your feet, and then they wither. # mood: you=sad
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
Three days ago a sutra disappeared from the Scripture Pavilion. It is only a book for beginners, but a sect that cannot protect its own books loses its face. You ask your way through the whole town, and by evening you know where to look. # mood: you=think
{twist == 1: The pawnbroker has it, a thin man of fifty with restless fingers. He knows exactly what it is, and he has already written a price on the wrapping paper.}
{twist == 2: A young father has it. On his doorstep he reads a passage about breathing to a small child. The child coughs after every line, and each time fear passes over his face.}
{twist == 3: The thief is on the road out of town, with a heavy sack on his back. He sees your robe, and the blood leaves his face. Then he runs.}
+ {twist == 1 and stones >= 15} [Pay him his price (15 spirit stones)]
    ~ money(-15)
    He counts the spirit stones twice and bites into one of them. "This humble one found it in the street, Immortal, I swear it by my mother's grave!" He even writes you a receipt for one old blanket. # mood: you=doubt
    ~ temp sutra_a = task_done(1)
    {sutra_a}
+ {twist == 1 and stones < 15} [§lock:15 spirit stones§Pay him his price]
+ {twist == 1 and attr("charm") >= 20} ["Shall I tell the hall whose shop I found it in?" (Charm 20)]
    You say it with a smile, and the pawnbroker turns as white as paper. "Mercy, Immortal! I was only keeping it safe for you!" he cries. He pushes the sutra across the counter, together with a packet of his best tea. # mood: you=smile
    ~ temp sutra_b = task_done(2)
    {sutra_b}
+ {twist == 1 and attr("charm") < 20} [§lock:Charm 20§"Shall I tell the hall whose shop I found it in?"]
+ {twist == 2} [Copy out the breathing passage for him, and take the sutra]
    You copy the passage twice in large, clear letters, because his lamp is weak. Every sect gives these lines to its youngest children. This man had to buy them from a thief. He falls to his knees and cannot stop bowing. "Immortal, may I know your honoured name? My child will speak it in every prayer!" # mood: you=moved
    ~ wait(1)
    ~ dao(0.03)
    ~ log("Copied a breathing passage for a sick child, and brought a stolen sutra home.")
    ~ temp sutra_c = task_done(2)
    {sutra_c}
+ {twist == 2} [Take it out of his hands]
    "It belongs to the {sect}," you say. "Of course," he answers quietly, and he lowers his head so that you will not see his eyes. "Of course it does." The child holds back its cough, because it is afraid of you. # mood: you=cold
    ~ dao(-0.03)
    ~ temp sutra_d = task_done(1)
    {sutra_d}
+ {twist == 3} [Run him down]
    At the edge of the wood he turns around with a knife in his hand and despair in his eyes. "I won't go back! They'll cut off my hands!" he screams. # fight: thief # mood: you=shock
    {won:
        The knife falls into the grass, and he covers his head with both arms. You take the sutra out of his sack, and you let him keep his hands. # mood: you=calm
        ~ temp sutra_e = task_done(1)
        {sutra_e}
    - else:
        You wake up in a ditch with a ringing head. The road is empty, the sutra is gone, and shame burns in your chest. # mood: you=shame
        ~ injure(6)
        ~ temp sutra_f = task_done(0)
        {sutra_f}
    }
+ [Tell the hall the trail went cold]
    All the way home you practise the words, and each time they sound a little more like a lie. # mood: you=doubt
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
Nine flags guard the outer formation of the sect, so that no enemy can come near unseen. Last night the ninth flag stopped answering. You find it on a bare ridge where the wind never rests. # mood: you=think
{twist == 1: The flag is whole, but the stone socket under it has cracked from top to bottom. Qi is leaking out of the ground with a high whistle.}
{twist == 2: Somebody has cut through the pole with a single stroke, and he has left his knife in the stump as a challenge.}
{twist == 3: Nothing is broken. But a magpie has built her nest in the middle of the formation lines. She spreads her wings over three eggs, and her small body trembles with fear.}
+ {twist == 1 and attr("comprehension") >= 20} [Redraw the lines around the crack (Comprehension 20)]
    You scratch a new channel into the rock, one stroke longer than the manual allows. If you are wrong, the socket will burst in your face. # mood: you=resolve
    The whistle sinks to a hum, and then it is gone. Far away eight flags rise in the same moment to greet the ninth, and your heart pounds with pride. # mood: you=proud
    ~ insight(0.08)
    ~ temp flag_a = task_done(2)
    {flag_a}
+ {twist == 1 and attr("comprehension") < 20} [§lock:Comprehension 20§Redraw the lines around the crack]
+ {twist == 1} [Pack the crack with clay and spirit sand, as the manual says]
    It takes a day and a night, and your fingers become stiff with cold. The result is not beautiful, but when you plant the flag again, it holds. # mood: you=tired
    ~ wait(1)
    ~ temp flag_b = task_done(1)
    {flag_b}
+ {twist == 2} [Wait for the owner of the knife]
    At dusk three figures climb the ridge to look at their work. "Somebody is still here!" one of them hisses, and three blades leave their sheaths. # fight: bandits # mood: you=surprise
    {won:
        "We were only paid for it!" cries their leader in terror. "A man in a hood gave us fifty spirit stones, and he never let us see his face!" A chill runs down your back. Who pays so much for one flag, if he does not plan to walk through the gap himself one day? # mood: you=fear
        ~ rumour("Somebody is paying bandits to cut down the formation flags of the sects. He never shows his face.")
        ~ temp flag_c = task_done(2)
        {flag_c}
    - else:
        They leave you lying beside the flag, and this time they take the knife with them. "Tell your hall to send somebody better!" one of them shouts. # mood: you=hurt
        ~ injure(8)
        ~ temp flag_d = task_done(0)
        {flag_d}
    }
+ {twist == 2} [Put up a new pole and go home before dark]
    The flag answers at once. You do not touch the knife. The whole time you feel somebody's eyes on your back, and you do not turn around once. # mood: you=doubt
    ~ temp flag_e = task_done(1)
    {flag_e}
+ {twist == 3} [Move the formation line instead of the nest]
    For a day and a night you teach an old formation to flow around three small eggs. When the flag wakes up at last, the bird folds her wings and closes her eyes, and a deep peace fills your chest. # mood: you=relief
    ~ wait(1)
    ~ dao(0.03)
    ~ temp flag_f = task_done(2)
    {flag_f}
+ {twist == 3} [Carry the nest carefully to the next tree]
    The magpie circles around your head and screams in terror, but not one egg breaks. As soon as the lines are free, the flag opens in the wind. # mood: you=surprise
    ~ temp flag_g = task_done(1)
    {flag_g}
+ [Leave it. Eight flags must be enough]
    If something comes through this gap one day, somebody will ask who was here last. # mood: you=think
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
The letter is sealed with dark wax, and there is only a name on it. You must put it into the right hand, and into no other. A messenger who breaks a seal is driven out of the sect. In the afternoon you reach a quiet lane, and at the end of it a green gate. # mood: 0=calm, you=think
{twist == 1: A woman of a little over thirty reads the letter standing. Then her knees give way, and she sinks down onto the step. "He is alive," she whispers, and tears run down her face. "Eleven years! They told me that he was dead, and he is alive!"}
{twist == 2: Suddenly a well-dressed man is walking beside you. "Ten spirit stones," he says softly, "and I only want to look at the seal. I will not even touch it." He smiles, but his eyes are cold.}
{twist == 3: A white cloth hangs over the gate, and people in mourning clothes turn their pale faces towards you. The one whose name is on the letter was buried this morning.}
+ {twist == 1} [Sit with her until she has written the answer]
    Five times she begins to write, and five times she tears the paper to pieces. The sixth letter has only a single line. "Promise me that he will have it!" she begs. You give her your word, and for the first time she smiles. # mood: 0=sad, you=calm
    ~ dao(0.03)
    ~ temp letter_a = task_done(2)
    {letter_a}
+ {twist == 1} [Bow, and leave her to her joy]
    At the end of the lane you can still hear her, laughing and weeping at the same time. # mood: 0=weep, you=warm
    ~ temp letter_b = task_done(1)
    {letter_b}
+ {twist == 2} [Take his spirit stones and let him look]
    ~ money(10)
    His lips move, for he is learning every line of the seal by heart. "You have done me a great service," he says. Only when he has gone do you understand that he can now make a second seal just like it. You deliver the letter unopened. The woman thanks you warmly, and you cannot look her in the eyes. # mood: 0=warm, you=shame
    ~ setflag("seal_sold")
    ~ dao(-0.03)
    ~ temp letter_c = task_done(1)
    {letter_c}
+ {twist == 2} ["One more step, and you can look at it from the ditch."]
    For one moment there is naked killing intent in his eyes. Then he bows and disappears around the next corner. When you tell the woman behind the green gate about him, she turns pale. "So they know where I live," she says. "You may have saved my life. By tonight this house will be empty." # mood: 0=fear, you=resolve
    ~ temp letter_d = task_done(2)
    {letter_d}
+ {twist == 3} [Burn it unopened at the grave]
    The paper burns with one tall, bright flame. The family bows to you, and nobody asks what was written in it. The hall will certainly ask. # mood: 0=moved, you=calm
    ~ dao(0.03)
    ~ temp letter_e = task_done(1)
    {letter_e}
+ {twist == 3} [Bring it back to the hall with the news]
    You bow three times before the tablet of the dead. The hall has many fast messengers, but only a few who can carry a secret home again without opening it. # mood: 0=calm, you=sad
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
You have just received your monthly allowance when somebody steps into the doorway of the Mission Hall and blocks the light. He is an outer disciple of twenty-two, as broad as the door itself, and people lower their eyes before him. # mood: 0=proud, you=surprise
"New ones pay a third," he says, and he holds out his palm without looking at you. "For protection." Behind him stand two servant disciples with pale faces. They have already paid, and they will go hungry this month. # mood: 0=sneer, you=cold
+ {stones >= 3} [Pay him]
    ~ money(-3)
    "You are smarter than you look," he says loudly, so that everybody can hear it. Your face burns with shame. Next month he will be standing here again. # mood: 0=laugh, you=shame
    ~ setflag("paid_bully")
+ {stones < 3} [§lock:3 spirit stones§Pay him]
+ ["Protection from whom?"]
    The hall holds its breath. Slowly the big man turns his head and looks at you for the first time. "From me," he says, and he cracks his knuckles. "You are courting death!" # fight: senior_bully # mood: 0=rage, you=resolve
    {won:
        He sits on the steps and stares at his own hands in disbelief. "He could not even touch {male:him|her}!" somebody whispers. The two servant disciples walk past him with straight backs, and both of them bow to you. # mood: 0=shock, you=calm
        ~ setflag("beat_bully")
        ~ dao(0.02)
        ~ log("Refused to pay the collector at the hall door, and beat him in front of everybody.")
    - else:
        You hit the floor hard. He takes his third, and then another third for his trouble. "Next month you will have it ready," he says coldly. # mood: 0=cold, you=pain
        ~ injure(4)
        ~ money(-5)
    }
+ {attr("charm") >= 20} [Turn round and ask the steward, loudly, whether this is a hall rule (Charm 20)]
    The hall falls silent, and the steward's face turns dark. "It is not," he says. "I would like to know why nobody has dared to tell me." Sweat appears on the big man's forehead. When the sun goes down, he is on his knees, scrubbing the nine hundred steps of the sect. # mood: 0=fear, you=smile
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
Halfway up the mountain stands a second gate. Outer disciples polish it every morning, and nine of ten will never walk through it. The elder who guards it is so strong that you cannot feel his cultivation at all. # mood: 0=calm, you=awe
"Three hundred contribution, and the ninth layer," he reads from your record. "But everybody who kneels here can fight, Disciple {surname}. So answer me one question first. Two disciples are drowning, and you can reach only one. One is your friend, and the other is worth more to the sect. Whom do you pull out?" # mood: 0=doubt, you=think
+ ["My friend. Then I go back in for the other."]
    "And if you drown?" he asks sharply. "Then you will have three to pull out, Elder." He says nothing, but his eyes are warmer than before. # mood: 0=warm, you=calm
+ ["The one the sect needs. I would never forgive myself, and I would still do it."]
    He nods slowly, and an old pain passes over his face. "Most disciples tell me only the first half of that," he says. "You have understood what it costs." # mood: 0=sad, you=think
+ ["Whoever is nearer. There is no time for your question in the water."]
    He laughs so loudly that the record slides from his knees. "I have asked this for sixty years," he says. "Only people who have been in deep water give me that answer." # mood: 0=laugh, you=smile
- He lifts one hand, and the bronze gate opens with a sound like thunder. "Good. Now show me whether your fists can keep what your mouth has promised." # mood: 0=proud, you=resolve
On the other side an inner disciple is waiting with a drawn blade, and the air is heavy with his Qi. # fight: inner_gate # mood: 0=calm, you=surprise
{won:
    The inner disciple cups his fists. "I held nothing back, and I have lost," he says with respect. "Welcome. On this side of the gate nobody will ask you where you came from." # mood: 0=smile, you=relief
    ~ temp rose = rank_up()
    {rose}
- else:
    Disappointment is bitter in your mouth. Then the elder himself pulls you to your feet. "Not yet," he says. "I needed three attempts myself. The gate will still be here in thirty days." # mood: 0=warm, you=sad
    ~ injure(8)
}
-> END

=== core_ceremony ===
# id: core_ceremony
# title: A Name on the Jade
# trigger: mission
# cg: ev_sect_summons
# kind: mission
The great bell of the {sect} rings once for every core disciple since the founding, and it rings for a long time. Then the whole hall turns to look at you. On a red cushion lies a slip of white jade, and there is nothing on it yet. # mood: you=awe
"From today you speak for the {sect} when you leave this mountain," says the elder with the carving knife. "Your honour is our honour, and your shame is our shame. Do you wish to say anything before I cut the name?" # mood: you=think
{veiled: Your heart pounds. The wrong spiritual root is written beside your name in their book. If they ever find out, they will break this jade in front of everybody.}
+ ["Only that I will not forget the people I swept floors with."]
    In the last row, where the servants are standing, somebody begins to sob. "{male:He|She} still remembers us!" whispers an old voice. The elder waits until it is quiet again. # mood: you=moved
    ~ dao(0.03)
+ ["That you have chosen well."]
    "What arrogance!" hisses one of the elders. But the oldest of them, a white-haired woman, strikes the floor with her staff in delight. "A core disciple must have pride!" # mood: you=proud
+ [Say nothing, and bow]
    "The silent ones," says the elder quietly, "give us the most to fear, and sometimes the most to be proud of." The knife is already moving across the jade. # mood: you=calm
- ~ temp named = rank_up()
{named}
~ log("Your name was carved in jade as a core disciple of the " + sect + ".")
When you walk out of the hall, the disciples on the steps bow to you row after row. # mood: you=relief
-> END

// ================================================================ joining late 
=== late_join ===
# id: late_join
# title: Too Old for the Square
# trigger: mission
# cg: ev_road_cultivator
# kind: mission
The steward of the {location == "qingxu_sect": Qingxu|{location == "xuanji_sect": Xuanji|Xuesha}} Mission Hall has laid three reports side by side on his table. They are the three tasks that you have finished for him. # mood: you=think
"You are too old for the examination. The rule says twenty," he says bluntly. "It says nothing about somebody who has already done the work." He pushes a robe across the table, and its sleeves have been mended before. "You will be an outer disciple, without a ceremony and without a gift." # mood: you=calm
+ [Put on the robe]
    ~ temp late = late_enter()
    It is too tight across the shoulders, but your fingers tremble when you tie the belt. For years you have looked up at this mountain from the road below. # mood: you=moved
    {late}
+ ["I only came for the pay."]
    "A pity," he says with honest regret, and he counts out your spirit stones. The robe stays on the table. # mood: you=calm
- -> END
