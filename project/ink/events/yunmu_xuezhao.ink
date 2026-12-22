// Yunmu Mountains (云幕山) and Xuezhao Marsh (血沼).

=== elder_test ===
# id: elder_test
# title: The Elder's Test
# trigger: enter
# location: xuanji_sect
# cond: sect == "Xuanji Sect"
# once
# weight: 30
# cg: ev_elder_test
# kind: story
Elder Mo of the Xuanji Sect is waiting for you on the Cloud-Washing Terrace, hands folded inside his sleeves, smiling the way the Xuanji elders always smile.
"Core Disciple {surname}. The Patriarch asks how his hope is growing." His eyes measure you like a merchant measuring silk. "Show me. Answer a question, or spar with my attendant. Your choice."
+ [Answer his question]
    "What is the difference," Elder Mo asks, "between a sword that cuts and a sword that is never drawn?"
    + + ["The drawn sword has already chosen its enemy."]
        He is quiet for a long moment, then nods slowly. "The Patriarch will be pleased. Perhaps too pleased." He gives you a jade bottle. Inside is a Layer-Crossing Pill.
        ~ give("layer_pill", 1)
        ~ insight(0.1)
        -> END
    + + {attr("comprehension") >= 22} ["Neither. The difference is in the hand that holds it." (Comprehension 22)]
        Elder Mo's smile goes still for a heartbeat. "Who taught you that?" No one did, and he can see it. He gives you a jade bottle and, after a moment, a second.
        ~ give("layer_pill", 1)
        ~ give("qi_gathering", 2)
        ~ insight(0.15)
        -> END
    + + {attr("comprehension") < 22} [§lock:Comprehension 22§"Neither. The difference is in the hand."] -> END
    + + ["The sheathed sword is still being sharpened."]
        "A disciple's answer." His smile does not change. "Correct, and useless. Here." A single Qi Gathering Pill.
        ~ give("qi_gathering", 1)
        -> END
+ {talent("truth_eye")} [Look at what his smile is hiding (Truth-Seeing Eye)]
    Behind the smile there is a ledger: your root, your age, a price, and a name you do not know written beside your own. Elder Mo sees you seeing it, and his smile does not move at all. "Another day, then," he says, and gives you a Qi Gathering Pill as if nothing had happened.
    ~ give("qi_gathering", 1)
    ~ setflag("mo_ledger")
    ~ log("Saw through Elder Mo's smile: the Xuanji Sect is pricing you.")
    -> END
+ [Spar with the attendant]
    His attendant steps forward, a young woman in water-blue robes. Her palms already shine with water Qi. # fight: elder_test
    {won:
        Elder Mo claps three times. "Heaven-grade, truly. Here, a gift from the Patriarch." A Layer-Crossing Pill, and a look you do not like.
        ~ give("layer_pill", 1)
        ~ log("Passed Elder Mo's test on the Cloud-Washing Terrace by defeating his attendant.")
    - else:
        "Still young," Elder Mo says gently, and the gentleness is the worst part. "We will be patient. The Patriarch is very patient."
    }
    -> END

=== hermit_chess ===
# id: hermit_chess
# title: The Hermit's Game of Go
# trigger: enter
# location: hermits_peak
# once
# weight: 30
# cg: ev_hermit_chess
# kind: fortune
At the summit an old pine leans over a stone Go board. A hermit in a patched grey robe sits on one side, playing against no one. The black and white stones are worn smooth as river pebbles.
"A guest," he says without looking up. "Sit. If you win, the cave under this peak is yours. It has good Qi and bad neighbours. If you lose, you sweep my terrace for a month."
+ [§fate:a month of sweeping, or a cave§Sit and play]
    The game is long. The hermit plays like water, filling every space you leave open.
    ~ temp odds = 0.35
    {attr("comprehension") >= 22:
        ~ odds = 0.6
        You read his shape early: he is patient, but he is old, and old players love their corners.
    }
    ~ temp win = chance(odds + ladder * 0.02)
    {win:
        In the final hour you find a living group where he thought there was none. He stares at the board, then laughs until he coughs.
        "Take it, take it. The key is under the third root." The cave below the peak breathes cool, dense Qi.
        ~ gain_cave("hermits_peak", 1.5)
        ~ log("Won a cave abode on Hermit's Peak from a hermit at Go.")
    - else:
        Your great dragon dies in the corner. You sweep his terrace for a month, and on the last day he tells you a single sentence about breath that you will remember for years.
        ~ wait(30)
        ~ insight(0.12)
        ~ dao(0.03)
    }
    -> END
+ {talent("truth_eye")} [Look at the hermit properly (Truth-Seeing Eye)]
    The patched robe is a cloud; the old man is an old immortal, and he has been waiting a long time for someone to notice. He laughs and sweeps the stones off the board. "Sit, then, and I will teach instead of play." He talks until dark.
    ~ insight(0.2)
    ~ dao(0.03)
    -> END
+ [Decline politely]
    "Wise," he says. "Most who sit lose more than a month." He goes back to playing against no one.
    -> END

=== puppet_offer ===
# id: puppet_offer
# title: The Puppet Master's Offer
# trigger: enter
# location: puppet_village
# weight: 10
# cooldown: 360
# cg: ev_puppet_offer
# kind: dark
In the square of Puppet Village a man in a red-lacquered mask sits behind a table of glass jars. Each jar holds something that moves a little.
"A living cultivator!" He spreads his hands. "Rare as honesty in Xuezhao. I buy blood, Fellow Daoist. Fresh, from the wrist, sixty spirit stones a bowl. Or perhaps you would like to buy? A puppet's eye sees through walls."
+ [§fate:your blood will walk again somewhere§Sell him a bowl of your blood]
    The knife is very clean. That is the only comforting thing about it. You leave with sixty spirit stones and a wrist that aches like old shame.
    ~ money(60)
    ~ injure(20)
    ~ dao(-0.03)
    -> END
+ {stones >= 40} [Buy a puppet's eye (a Binding Talisman, 40 spirit stones)]
    ~ money(-40)
    ~ give("tal_bind", 1)
    He wraps a glass eye in a paper talisman covered in red script. "Throw it at an enemy," he says. "It will hold them. It will hold them very tightly."
    -> END
+ {stones < 40} [§lock:You need 40 spirit stones§Buy a puppet's eye (a Binding Talisman, 40 spirit stones)] -> END
+ {talent("ethereal")} [Listen to what is in the jars (Ethereal Soul Body)]
    The things in the jars are souls, and they are whispering, all of them, the same word: the name of the man behind the mask. You say it aloud. The jars crack by themselves, one after another, and the man in the mask runs.
    ~ dao(0.05)
    ~ log("Spoke the puppet master's true name in Puppet Village. His jars broke and the souls went free.")
    -> END
+ {talent("truth_eye") and not talent("ethereal")} [Read what is carved inside his mask (Truth-Seeing Eye)]
    Under the lacquer the mask is carved bone, and the name of its maker is cut inside it. You say the name aloud. The jars crack by themselves, one after another, and the man in the mask runs.
    ~ dao(0.05)
    ~ log("Spoke the puppet master's true name in Puppet Village. His jars broke and the souls went free.")
    -> END
+ [§fate:a child's voice, and then thanks§Smash his jars]
    The first jar breaks, and something inside it screams in a child's voice. The mask turns toward you. Two villagers with empty eyes rise from the crowd and draw knives. # fight: puppets
    {won:
        The puppets fall like dropped coats. The man in the mask is gone, and so is his table. The villagers blink, as if waking.
        ~ dao(0.04)
        ~ log("Broke a puppet master's jars in Puppet Village and cut down his puppets.")
    - else:
        You wake in a ditch outside the village with your pouch lighter and your arm in a sling you did not tie.
        ~ money(-20)
    }
    -> END
+ [Walk on]
    "Another time!" he calls after you. "Everyone comes back to me eventually!"
    -> END
