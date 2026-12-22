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
At sunrise Elder Mo is waiting for you on the Cloud-Washing Terrace. He is two hundred and ninety years old, he has a silver beard and a gentle smile, and he reports to the Patriarch himself. # mood: 0=smile, you=calm
"Disciple {surname}, the Patriarch asks every morning how his hope is growing," he says warmly. But his eyes measure you like a merchant who is about to buy silk, and a chill runs down your back. "Answer a question, or spar with my attendant. You may choose." # mood: 0=smile, you=fear
+ [Answer his question]
    "What is the difference," asks Elder Mo, "between a sword that cuts and a sword that is never drawn?" # mood: 0=think, you=think
    + + ["The drawn sword has already chosen its enemy."]
        "The Patriarch will be pleased, perhaps too pleased," he says slowly. For one moment there is something like pity in his eyes. Then he puts a jade bottle into your hand, and a Layer-Crossing Pill lies in it. # mood: 0=surprise, you=surprise
        ~ give("layer_pill", 1)
        ~ insight(0.1)
        -> END
    + + {attr("comprehension") >= 22} ["Neither. The difference is in the hand that holds it." (Comprehension 22)]
        The smile freezes on his face. "Who taught you that?" he asks sharply. Nobody did, and when he sees it, he draws a cold breath. He gives you a jade bottle, and after a moment a second one. When you leave, he is already writing your answer down. # mood: 0=shock, you=calm
        ~ give("layer_pill", 1)
        ~ give("qi_gathering", 2)
        ~ insight(0.15)
        -> END
    + + {attr("comprehension") < 22} [§lock:Comprehension 22§"Neither. The difference is in the hand."] -> END
    + + ["The sheathed sword is still being sharpened."]
        "That is correct, and I have heard it from a hundred disciples," he says, and the interest leaves his eyes. He gives you a single Qi Gathering Pill. You should be disappointed, but what you feel is relief. # mood: 0=tired, you=relief
        ~ give("qi_gathering", 1)
        -> END
+ {talent("truth_eye")} [Look at what his smile is hiding (Truth-Seeing Eye)]
    Behind the smile you see a book, and in it stand your spiritual root, your age and a price. Seven names are written above yours, and all seven are crossed out. Your heart misses a beat. Elder Mo has noticed your look, and his smile does not move at all. "Another day, then," he says kindly, and he gives you a Qi Gathering Pill. # mood: 0=smile, you=shock
    ~ give("qi_gathering", 1)
    ~ setflag("mo_ledger")
    ~ log("Saw through Elder Mo's smile: the Xuanji Sect has put a price on you, and seven names above yours are crossed out.")
    -> END
+ [Spar with the attendant]
    His attendant, a young woman in water-blue robes, steps forward and cups her fists. Water Qi already flows around her palms. # fight: elder_test # mood: 0=calm, you=resolve
    {won:
        Elder Mo claps his hands three times. "Truly a talent of Heaven! The Patriarch has chosen well," he says, and he gives you a Layer-Crossing Pill. You want to ask what you have been chosen for, and you do not dare. # mood: 0=joy, you=doubt
        ~ give("layer_pill", 1)
        ~ log("Defeated Elder Mo's attendant on the Cloud-Washing Terrace. He says that the Patriarch has chosen well.")
    - else:
        "You are still young," says Elder Mo gently, and he helps you to your feet. His hand is ice cold. "The Patriarch is very patient, and he will wait for you." # mood: 0=smile, you=hurt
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
On the summit of Hermit's Peak, high above the sea of clouds, an old pine bends over a stone Go board. A white-haired hermit in a patched robe is playing against himself. You can feel no cultivation in him at all. Either he is a mortal, or he is far above you. # mood: 0=calm, you=doubt
"A guest at last!" he cries, and his whole face lights up with joy. "Sit down and play with me, little friend! If you win, the cave under this peak is yours, and its Qi is excellent. If you lose, you will sweep my terrace for a month." # mood: 0=joy, you=surprise
+ [§fate:a month of sweeping, or a cave§Sit and play]
    The game lasts the whole day. The hermit plays like water, and he flows into every space that you leave open. Sweat drips from your forehead. # mood: 0=calm, you=think
    ~ temp odds = 0.35
    {attr("comprehension") >= 22:
        ~ odds = 0.6
        But you soon understand his style. He is patient, and he loves his corners too much. # mood: 0=think, you=resolve
    }
    ~ temp win = chance(odds + ladder * 0.02)
    {win:
        In the last hour you find a living group where he believed that everything was dead. He stares at the board, and then he laughs until he has to cough. "How wonderful it is to lose! Take the cave, for the key lies under the third root of the pine." # mood: 0=laugh, you=smile
        When you open the door under the peak, cool and heavy Qi streams towards you. Many elders do not live in a place like this. # mood: 0=smile, you=joy
        ~ gain_cave("hermits_peak", 1.5)
        ~ log("Won a cave abode on Hermit's Peak from a hermit at Go.")
    - else:
        Your great dragon dies in the corner. For a month you sweep his terrace every morning, and on the last day he tells you one single sentence about breathing. You bow to him until your forehead touches the stone, for this sentence is worth more than the cave. # mood: 0=smile, you=sad
        ~ wait(30)
        ~ insight(0.12)
        ~ dao(0.03)
    }
    -> END
+ {talent("truth_eye")} [Look at the hermit properly (Truth-Seeing Eye)]
    His patched robe is woven from cloud, and behind his wrinkles you see a power as deep as the sea. You fall to your knees. "This junior had eyes, but could not see Mount Tai!" The old immortal laughs and sweeps the stones from the board. "At last somebody looks properly! Then we will not play. Sit, and I will teach you." He speaks until the stars come out. # mood: 0=laugh, you=awe
    ~ insight(0.2)
    ~ dao(0.03)
    -> END
+ [Decline politely]
    "As you wish," he says, and the joy leaves his face. He picks up a black stone and goes on playing against himself. # mood: 0=sad, you=calm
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
In the square of Puppet Village people with empty eyes walk past you without a sound. A man in a mask of red lacquer is sitting behind a table full of glass jars, and in each jar something small and pale is moving. # mood: 0=calm, you=doubt
"A living cultivator!" he cries, and he spreads his arms. "How rare that is in Xuezhao! I buy blood, Fellow Daoist, fresh from the wrist, sixty spirit stones for a bowl. Or would you like to buy? The eye of a puppet can see through walls." Sixty spirit stones are four months' allowance for an outer disciple. # mood: 0=joy, you=surprise
+ [§fate:your blood will walk again somewhere§Sell him a bowl of your blood]
    The knife is clean, and it is over quickly. Your lips become cold while the bowl fills. Behind the man a puppet slowly turns its head, looks at you and moves its wrist exactly as you do. You leave with sixty spirit stones and with the feeling that something of you has stayed behind. # mood: 0=greedy, you=cold
    ~ money(60)
    ~ injure(20)
    ~ dao(-0.03)
    -> END
+ {stones >= 40} [Buy a puppet's eye (a Binding Talisman, 40 spirit stones)]
    ~ money(-40)
    ~ give("tal_bind", 1)
    He wraps a glass eye in a paper talisman covered with red script. "Throw it at your enemy, and it will hold him," he says. "It cannot bear to be alone, you see. It never lets go again." # mood: 0=smile, you=doubt
    -> END
+ {stones < 40} [§lock:You need 40 spirit stones§Buy a puppet's eye (a Binding Talisman, 40 spirit stones)] -> END
+ {talent("ethereal")} [Listen to what is in the jars (Ethereal Soul Body)]
    The things in the jars are human souls, and all of them are whispering the same word. It is the true name of the man behind the mask. You say it aloud, and he screams. One after another the jars burst. Small lights rise into the evening air, and when he runs, they follow him. # mood: 0=terror, you=resolve
    ~ dao(0.05)
    ~ log("Spoke the true name of a puppet master in Puppet Village. His jars broke, and the souls went free.")
    -> END
+ {talent("truth_eye") and not talent("ethereal")} [Read what is carved inside his mask (Truth-Seeing Eye)]
    Under the red lacquer the mask is made of bone, and the true name of its owner is cut into the inside. You read it aloud, and he screams. One after another the jars burst. Small lights rise into the evening air, and when he runs, they follow him. # mood: 0=terror, you=resolve
    ~ dao(0.05)
    ~ log("Spoke the true name of a puppet master in Puppet Village. His jars broke, and the souls went free.")
    -> END
+ [§fate:a human voice, and then thanks§Smash his jars]
    The first jar breaks, and something in it cries out with a human voice. "You should not have done that," says the man, and all the friendliness has left him. Two villagers with empty eyes step out of the crowd and draw their knives. # fight: puppets # mood: 0=cold, you=surprise
    {won:
        The puppets collapse and do not move again, and the man in the mask has fled. All around the square the villagers blink like people who are waking up. An old woman looks at her own hands and begins to weep. "Thank you, Immortal," she whispers again and again. # mood: 0=fear, you=warm
        ~ dao(0.04)
        ~ log("Broke the jars of a puppet master in Puppet Village and cut down his puppets.")
    - else:
        You wake up in a ditch outside the village. Your pouch is lighter, and your arm lies in a sling that you did not tie. Somebody in that village still has a heart. # mood: 0=calm, you=pain
        ~ money(-20)
    }
    -> END
+ [Walk on]
    "Everybody comes back to me one day, Fellow Daoist!" he calls after you. # mood: 0=laugh, you=cold
    -> END
