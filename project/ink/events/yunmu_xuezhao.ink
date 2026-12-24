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
At sunrise Elder Mo waits for you on the Cloud-Washing Terrace. Two hundred and ninety years old, with a silver beard and a gentle smile. He reports to the Patriarch himself. # mood: 0=smile, you=calm
"Disciple {surname}, the Patriarch asks every morning how his hope is growing," he says warmly. # mood: 0=smile, you=fear
But his eyes measure you like a merchant who is about to buy silk. A chill runs down your back.
"Answer a question, or spar with my attendant. You may choose."
+ [Answer his question]
    "What is the difference," asks Elder Mo, "between a sword that cuts and a sword that is never drawn?" # mood: 0=think, you=think
    + + ["The drawn sword has already chosen its enemy."]
        "The Patriarch will be pleased," he says slowly. "Perhaps too pleased." For one moment there is something like pity in his eyes. # mood: 0=surprise, you=surprise
        Then he puts a jade bottle into your hand. A Layer-Crossing Pill!
        ~ give("layer_pill", 1)
        ~ insight(0.1)
        -> END
    + + {attr("comprehension") >= 22} ["Neither. The difference is in the hand that holds it." (Comprehension 22)]
        The smile freezes on his face. "Who taught you that?" # mood: 0=shock, you=calm
        "Nobody, Elder."
        He draws a cold breath. He gives you a jade bottle, and after a moment a second one. When you leave, he is already writing your answer down.
        ~ give("layer_pill", 1)
        ~ give("qi_gathering", 2)
        ~ insight(0.15)
        -> END
    + + {attr("comprehension") < 22} [§lock:Comprehension 22§"Neither. The difference is in the hand."] -> END
    + + ["The sheathed sword is still being sharpened."]
        "Correct. I have heard it from a hundred disciples," he says, and the interest leaves his eyes. He gives you a single Qi Gathering Pill. # mood: 0=tired, you=relief
        «I should be disappointed. Why am I so relieved?»
        ~ give("qi_gathering", 1)
        -> END
+ {talent("truth_eye")} [Look at what his smile is hiding (Truth-Seeing Eye)]
    Behind the smile you see a book. In it stand your spiritual root, your age, and a price! # mood: 0=smile, you=shock
    Seven names are written above yours. All seven are crossed out.
    Your heart misses a beat. Elder Mo has noticed your look, and his smile does not move at all. "Another day, then," he says kindly, and he gives you a Qi Gathering Pill.
    ~ give("qi_gathering", 1)
    ~ setflag("mo_ledger")
    ~ log("Saw through Elder Mo's smile: the Xuanji Sect has put a price on you, and seven names above yours are crossed out.")
    -> END
+ [Spar with the attendant]
    A young woman in water-blue robes steps forward and cups her fists. She stands at {foe("elder_test")}. # mood: 0=calm, you=resolve
    Water Qi already flows around her palms. # fight: elder_test # mood: 0=calm, you=resolve
    {won:
        Clap. Clap. Clap. "Truly a talent of Heaven!" says Elder Mo, and he gives you a Layer-Crossing Pill. "The Patriarch has chosen well." # mood: 0=joy, you=doubt
        «Chosen? For what?» You do not dare to ask.
        ~ give("layer_pill", 1)
        ~ log("Defeated Elder Mo's attendant on the Cloud-Washing Terrace. He says that the Patriarch has chosen well.")
    - else:
        "You are still young," says Elder Mo gently, and he helps you to your feet. His hand is ice cold. # mood: 0=smile, you=hurt
        "The Patriarch is very patient. He will wait for you."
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
On the summit of Hermit's Peak, high above the sea of clouds, a white-haired man in a patched robe plays Go against himself. # mood: 0=calm, you=doubt
You send out your senses. Nothing! No cultivation at all.
«Either he is a mortal, or he is so far above me that I cannot even see it.»
"A guest at last!" he cries, and his whole face lights up. "Sit down and play with me, little friend! If you win, the cave under this peak is yours, and its Qi is excellent! If you lose, you sweep my terrace for a month." # mood: 0=joy, you=surprise
+ [§fate:a month of sweeping, or a cave§Sit and play]
    The game lasts the whole day. The hermit plays like water and flows into every space that you leave open. Sweat drips from your forehead. # mood: 0=calm, you=think
    ~ temp odds = 0.35
    {attr("comprehension") >= 22:
        ~ odds = 0.6
        But you soon understand his style. «He is patient, and he loves his corners too much!» # mood: 0=think, you=resolve
    }
    ~ temp win = chance(odds + ladder * 0.02)
    {win:
        In the last hour you put down one stone. A dead group comes back to life! # mood: 0=laugh, you=smile
        He stares at the board. Then he laughs until he has to cough. "How wonderful it is to lose! Take the cave! The key lies under the third root of the pine."
        You open the door under the peak, and cool, heavy Qi streams towards you. Many elders do not live in a place like this! # mood: 0=smile, you=joy
        ~ gain_cave("hermits_peak", 1.5)
        ~ log("Won a cave abode on Hermit's Peak from a hermit at Go.")
    - else:
        Your great dragon dies in the corner. For a month you sweep his terrace every morning. # mood: 0=smile, you=sad
        On the last day he tells you one single sentence about breathing. You bow until your forehead touches the stone. This sentence is worth more than the cave!
        ~ wait(30)
        ~ insight(0.12)
        ~ dao(0.03)
    }
    -> END
+ {talent("truth_eye")} [Look at the hermit properly (Truth-Seeing Eye)]
    His patched robe is woven from cloud. Behind his wrinkles you see a power as deep as the sea! # mood: 0=laugh, you=awe
    You fall to your knees. "This junior had eyes, but could not see Mount Tai!"
    The old immortal laughs and sweeps the stones from the board. "At last somebody looks properly! Then we will not play. Sit, and I will teach you." He speaks until the stars come out.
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
People with empty eyes walk past you without a sound. This is Puppet Village. # mood: 0=calm, you=doubt
In the square a man in a mask of red lacquer sits behind a table full of glass jars. In each jar something small and pale is moving.
"A living cultivator!" he cries, and he spreads his arms. "How rare that is in Xuezhao! I buy blood, Fellow Daoist, fresh from the wrist. Sixty spirit stones for a bowl!" # mood: 0=joy, you=surprise
«Sixty! Four months' allowance of an outer disciple!»
"Or would you like to buy? The eye of a puppet can see through walls."
+ [§fate:your blood will walk again somewhere§Sell him a bowl of your blood]
    The knife is clean, and it is over quickly. Your lips become cold while the bowl fills. # mood: 0=greedy, you=cold
    Behind the man a puppet slowly turns its head. It looks at you, and it moves its wrist exactly as you do!
    You leave with sixty spirit stones. Something of you stays behind.
    ~ money(60)
    ~ injure(20)
    ~ dao(-0.03)
    -> END
+ {stones >= 40} [Buy a puppet's eye (a Binding Talisman, 40 spirit stones)]
    ~ money(-40)
    ~ give("tal_bind", 1)
    He wraps a glass eye in a paper talisman covered with red script. "Throw it at your enemy, and it will hold him," he says. # mood: 0=smile, you=doubt
    "It cannot bear to be alone, you see. It never lets go again."
    -> END
+ {stones < 40} [§lock:You need 40 spirit stones§Buy a puppet's eye (a Binding Talisman, 40 spirit stones)] -> END
+ {talent("ethereal")} [Listen to what is in the jars (Ethereal Soul Body)]
    Human souls! All of them are whispering the same word. It is the true name of the man behind the mask. # mood: 0=terror, you=resolve
    You say it aloud, and he screams. Crack! Crack! One after another the jars burst.
    Small lights rise into the evening air. When he runs, they follow him.
    ~ dao(0.05)
    ~ log("Spoke the true name of a puppet master in Puppet Village. His jars broke, and the souls went free.")
    -> END
+ {talent("truth_eye") and not talent("ethereal")} [Read what is carved inside his mask (Truth-Seeing Eye)]
    Under the red lacquer the mask is made of bone, and the true name of its owner is cut into the inside! # mood: 0=terror, you=resolve
    You read it aloud, and he screams. Crack! Crack! One after another the jars burst.
    Small lights rise into the evening air. When he runs, they follow him.
    ~ dao(0.05)
    ~ log("Spoke the true name of a puppet master in Puppet Village. His jars broke, and the souls went free.")
    -> END
+ [§fate:a human voice, and then thanks§Smash his jars]
    The first jar breaks, and something in it cries out with a human voice! # mood: 0=cold, you=surprise
    "You should not have done that." All the friendliness has left him. Two villagers with empty eyes step out of the crowd and draw their knives. # fight: puppets # mood: 0=cold, you=resolve
    {won:
        The puppets collapse and do not move again. The man in the mask has fled. # mood: 0=fear, you=warm
        All around the square the villagers blink like people who are waking up. An old woman looks at her own hands and begins to weep. "Thank you, Immortal! Thank you!"
        ~ dao(0.04)
        ~ log("Broke the jars of a puppet master in Puppet Village and cut down his puppets.")
    - else:
        You wake up in a ditch outside the village. Your pouch is lighter, and your arm lies in a sling that you did not tie. # mood: 0=calm, you=pain
        Somebody in that village still has a heart.
        ~ money(-20)
    }
    -> END
+ [Walk on]
    "Everybody comes back to me one day, Fellow Daoist!" he calls after you. # mood: 0=laugh, you=cold
    -> END
