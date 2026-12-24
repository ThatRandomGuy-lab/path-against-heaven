// M1b.2c 2.8: sect life, one per start (DESIGN/15 §6, names in DESIGN/16), and the Wanbao auction 拍卖会.

=== qingxu_credit ===
# id: qingxu_credit
# title: Another Man's Name in the Ledger
# trigger: enter
# location: qingxu_sect
# cond: sect == "Qingxu Sect" and rank == "servant"
# once
# weight: 25
# cg: ev_qingxu_ledger
# kind: story
Two hundred baskets of herbs. You carried every one of them up the mountain on your own back. Fifteen contribution points! # mood: 0=calm, you=think
You open the ledger of the Outer Affairs Hall, and your smile freezes. Beside your harvest stands another name.
Zhao Feng, outer disciple.
"Is something wrong, servant?" Senior Brother Zhao leans in the doorway and peels a spirit tangerine. He stands at {foe("senior_bully")}. # mood: 0=sneer, you=angry
"I supervised you, so the contribution is mine," he says with a lazy smile. "Does a servant want to argue with his senior?"
Forty servants look at the floor. Nobody dares to breathe loudly.
+ [§fate:a sore jaw, and the hall watching§Call him out in front of the whole hall]
    "Give back what you stole!" # mood: 0=shock, you=angry
    The hall gasps. A servant challenges an outer disciple?
    The smile disappears from Zhao's face. "You are courting death! To the training ground, now!" # fight: senior_bully # mood: 0=threat, you=resolve
    {won:
        He lies on his back in the sand and stares at the sky. "Impossible... a servant..." # mood: 0=shock, you=proud
        Behind you forty pairs of eyes are shining. That same evening the steward corrects the ledger without being asked.
        ~ cp(15)
        ~ dao(0.02)
        ~ log("Beat Senior Brother Zhao on the training ground over a stolen harvest.")
    - else:
        Your face is in the sand, and his foot is on your back. # mood: 0=cold, you=shame
        "Trash is trash," he says coldly. "Now you know your place."
        The shame hurts more than your ribs. «Zhao Feng. I will remember this!»
        ~ injure(8)
    }
    -> END
+ {attr("comprehension") >= 20} [§fate:ink is sharper than a sword here§Bring the steward the harvest tallies in your own hand (Comprehension 20)]
    You have written down every basket, every day and every grade. The steward reads your list twice. # mood: 0=fear, you=calm
    "Which herbs came up on the ninth?" he asks Zhao. Sweat appears on Zhao's forehead. "I... they... green ones?"
    Somebody bursts out laughing. The steward crosses out the name. # mood: 0=shame, you=relief
    "You have an excellent hand," he says to you. "It is wasted on baskets."
    ~ cp(15)
    ~ insight(0.03)
    -> END
+ {attr("comprehension") < 20} [§lock:Comprehension 20§Bring the steward the harvest tallies] -> END
+ {talent("truth_eye")} [Look at Senior Brother Zhao properly (Truth-Seeing Eye)]
    Your eye looks through the smile. Beneath it there is fear! # mood: 0=fear, you=think
    His Qi has not moved for three years, and the elders no longer speak to him.
    "Three years at the sixth layer, Senior Brother," you say, so quietly that only he can hear it. The blood leaves his face, and the tangerine falls out of his hand.
    The next morning your name stands in the ledger. # mood: 0=bitter, you=smile
    ~ cp(15)
    -> END
+ [§fate:patience is also cultivation§Lower your head and let it go]
    "This servant would not dare," you say, and you lower your head. Behind you he laughs. # mood: 0=laugh, you=calm
    «Laugh. Fifteen points are one month. My life is long, and my memory is good.»
    That night your heart is as still as a deep lake.
    ~ dao(0.03)
    -> END

=== xuanji_garden ===
# id: xuanji_garden
# title: A Runaway from the Beast Garden
# trigger: enter
# location: xuanji_sect
# cond: sect == "Xuanji Sect"
# weight: 12
# cooldown: 540
# cg: ev_garden_ape
# kind: story
Dong! Dong! Dong! The bell rings three times, and disciples in blue silk run in all directions. # mood: you=surprise
A Stone-arm Spirit Ape leaps over the jade balustrade, with a broken chain on its wrist and a disciple's sleeve between its teeth!
"Take it alive!" screams the garden keeper far below on the stairs. "Elder Mo paid six hundred spirit stones for it! If it dies, I'm a dead man!" # mood: you=surprise
+ [§fate:sore ribs and a grateful keeper§Wrestle it down with your bare hands]
    You step into its way. The jade tiles crack under its feet as it charges! # fight: garden_beast # mood: you=resolve
    {won:
        The ape sits down heavily in the flower bed and lets you take its chain. # mood: you=relief
        "It's alive! It's alive!" The keeper falls on his knees. "Many thanks, {male:Senior Brother|Senior Sister}! You've saved my neck!"
        ~ cp(12)
        ~ money(20)
    - else:
        The ape throws you into the lotus pond and disappears over the far wall. # mood: you=shame
        "Six hundred spirit stones," whispers the keeper, and he begins to weep.
        ~ injure(10)
    }
    -> END
+ {attr("charm") >= 22 or talent("dragon_bone")} [§fate:the beast remembers kindness§Calm it ({talent("dragon_bone"): True Dragon Bone|Charm 22})]
    {talent("dragon_bone"): The ape smells the dragon in your bones, and its whole body stiffens. Then it lies down at your feet, while the whole terrace stares at you.|You kneel down slowly and speak to it in a low voice. It roars into your face, and your heart pounds, but you do not move. At last it sniffs at your fingers and lets you take the chain.}
    "Did you see that?" "Without a weapon!" The keeper bows to you three times. "Elder Mo will hear of this, I swear it!" # mood: you=smile
    ~ cp(15)
    ~ money(20)
    -> END
+ {attr("charm") < 22 and not talent("dragon_bone")} [§lock:Charm 22§Calm it] -> END
+ [Leave it to the keepers]
    Six disciples and a net formation are needed to bring the ape down, and one of them breaks his arm. # mood: you=calm
    When they carry him past you, he glares at you. "You just stood there!"
    -> END

=== xuesha_tithe ===
# id: xuesha_tithe
# title: The Blood Tithe
# trigger: enter
# location: xuesha_sect
# cond: sect == "Xuesha Sect"
# weight: 14
# cooldown: 360
# cg: ev_blood_tithe
# kind: dark
Once a year every disciple of the Xuesha Sect gives blood to the ancestors. Today it is your turn. # mood: 0=smile, you=calm
Beside a basin of black iron waits Elder Hong, with a round belly and a friendly face. Core Formation! He could crush you with his little finger.
"The ancestors are thirsty, Disciple {surname}." There is a fresh bandage around his own wrist, for he always gives first. # mood: 0=smile, you=doubt
"One bowl from you. Or from somebody else, if you have one." His eyes go to the cells below the hall. "The sect does not ask whose blood it is. It only asks that there is enough."
+ [§fate:weak for a week, and the elder pleased§Fill the basin from your own wrist]
    The knife is cold and very sharp. When the bowl is full, your knees give way. Elder Hong catches you with one hand. # mood: 0=joy, you=pain
    "Good blood!" he says with a broad smile. "The ancestors know your name now."
    ~ injure(15)
    ~ cp(20)
    -> END
+ {dark and captives() > 0} [§fate:the ancestors drink deep, and so does your karma§Hand over one of your captives]
    ~ give_captive()
    Two attendants lead your captive down the steps. You turn your back, but you cannot close your ears. # mood: 0=calm, you=sad
    When it is quiet again, Elder Hong draws a line in his book. "The ancestors thank you," he says. He does not smile.
    ~ cp(30)
    ~ infamy(3)
    -> END
+ {talent("fiend_eye")} [Meet the elder's eyes with your Fiend Eye]
    Your eye begins to glow, and the air smells of iron. The attendants step back. # mood: 0=laugh, you=surprise
    Then Elder Hong slaps his belly and roars with laughter. "The ancestors are satisfied when they only look at you! Keep your blood, and take this!"
    A Marrow-Setting Pill. More than two hundred spirit stones!
    ~ give("marrow_pill", 1)
    ~ cp(10)
    -> END
+ {attr("dao_heart") >= 22} [§fate:a hard look, and a door that stays open§Refuse him to his face (Dao Heart 22)]
    "No, Elder." # mood: 0=surprise, you=resolve
    The pressure of Core Formation falls on your shoulders like a mountain. One breath. Five breaths. You do not lower your eyes. After ten breaths the weight is gone.
    "A disciple with a spine," says Elder Hong slowly. "That is rare here. One day it will cost you dearly."
    ~ dao(0.04)
    ~ cp(-10)
    -> END
+ {attr("dao_heart") < 22} [§lock:Dao Heart 22§Refuse him to his face] -> END

=== wanderer_grave ===
# id: wanderer_grave
# title: The Grave Above the Ferry
# trigger: enter
# location: willow_ferry
# cond: sect == ""
# once
# weight: 30
# cg: ev_old_grave
# kind: fortune
Three days of rain have washed away half of the hill above Willow Ferry. In the mud lies a gravestone that nobody remembers. # mood: you=sad
You wipe it clean. "Gu, rogue cultivator. He asked nothing of Heaven."
«No sect, no family. Like me.»
Then you see something under the stone, wrapped in oiled silk. Your heart jumps. # mood: you=surprise
There are people who would kill for such a bundle!
+ [§fate:an old man's thanks, in a dream§Rebury him properly, silk and all]
    You dig until dark, higher up on the hill where the rain cannot reach him, and you lay the bundle on his chest. # mood: you=calm
    That night an old man in a straw hat stands in your dream. # mood: you=awe
    "Look closely, junior. I will show it only once." When you wake, you know an art that you have never learned!
    ~ manual("spirit")
    ~ dao(0.04)
    ~ log("Reburied Old Gu, a rogue cultivator, above Willow Ferry. He taught you an art in a dream.")
    -> END
+ {talent("ethereal")} [Ask him what he wants (Ethereal Soul Body)]
    His shade is sitting on his own gravestone and looking at the rain. # mood: you=surprise
    "I want to be left alone," he says in a voice like dry leaves. "And I want somebody to use what I learned. It took me ninety years!" He tells you where to dig and what to read first.
    ~ manual("spirit")
    ~ insight(0.1)
    -> END
+ {attr("comprehension") >= 22} [Read the rest of the epitaph (Comprehension 22)]
    The worn signs on the back are not an epitaph. The old man cut the insight of his whole life into his own gravestone! # mood: you=moved
    And nobody has ever turned it around. After seven evenings you understand the last line.
    ~ wait(7)
    ~ insight(0.18)
    -> END
+ {attr("comprehension") < 22} [§lock:Comprehension 22§Read the rest of the epitaph] -> END
+ [§fate:the dead do not like thieves§Take the bundle and keep the silk]
    You pull the bundle out of the mud. The air turns as cold as ice, and around you the rain stops in the air. # mood: you=shock
    "Thief!" says a hollow voice behind your back. # fight: grave_shade # mood: you=resolve
    {won:
        The shade breaks apart like wet paper, and its last cry sounds more sad than angry. # mood: you=sad
        In the silk lie a manual and thirty spirit stones. But for many days you cannot wash the smell of the grave from your hands.
        ~ manual("spirit")
        ~ money(30)
        ~ dao(-0.04)
    - else:
        At dawn you wake in the ditch. The bundle is back in the grave, and somebody has set the stone upright again. # mood: you=surprise
        ~ injure(12)
    }
    -> END

=== wanbao_auction ===
# id: wanbao_auction
# title: The Myriad Treasures Auction
# trigger: enter
# location: wanbao_city
# weight: 10
# cooldown: 360
# cg: ev_auction
# kind: place
Once a year the Wanbao Pavilion opens its upper hall for the Myriad Treasures Auction. A hundred cultivators sit behind silk screens, and each of them wonders how much the others carry. # mood: you=think
"Honoured guests!" cries the fat auctioneer. "A Foundation Pill!" # mood: you=surprise
The hall falls silent. Without this pill nearly nobody leaves Qi Condensation!
"After it an Enlightenment Tea from a hermit of the Yunmu Mountains! And then a sealed box from a secret realm! Not even I know what is in it!"
+ {stones >= 260} [§fate:the price you would pay anyway§Bid on the Foundation Pill (260 spirit stones)]
    ~ money(-260)
    ~ give("foundation_pill", 1)
    "Two hundred and fifty!" calls a disciple of the Xuanji Sect, and he looks around proudly. "Who dares to bid against me?" # mood: you=joy
    "Two hundred and sixty," you say.
    His face turns red, then purple. He sits down. A small box with a golden seal is laid in your hands, and your heart pounds.
    -> END
+ {stones < 260} [§lock:You need 260 spirit stones§Bid on the Foundation Pill (260 spirit stones)] -> END
+ {stones >= 200} [Bid on the Enlightenment Tea (200 spirit stones)]
    ~ money(-200)
    ~ give("enlightenment_tea", 1)
    Two hundred! More than a servant disciple earns in three years. Nobody dares to bid against you. # mood: you=proud
    "And I had dreamed of three hundred!" cries the auctioneer in despair.
    -> END
+ {stones >= 150} [§fate:luck decides; the eye decides better§Bid on the sealed box (150 spirit stones)]
    ~ money(-150)
    {talent("truth_eye") or talent("heaven_eye") or chance(0.4 + 0.01 * attr("fortune")):
        On faded silk lies a Soul-Nourishing Jade as large as a quail's egg. Beneath it lies a second one! # mood: you=shock
        The whole hall draws a cold breath. "For a hundred and fifty..." The auctioneer has to hold on to his table.
        ~ give("soul_jade", 2)
    - else:
        On faded silk lies an old wooden spoon. # mood: you=shame
        A hundred cultivators roar with laughter. "A treasure! A divine spoon!" Your ears burn, but you bow to the auctioneer and leave with your head held high.
        ~ dao(0.01)
    }
    -> END
+ [Buy nothing, and watch the others]
    At the table of the Xuesha Sect three people in red sit the whole evening without lifting a hand. They look closely at every guest who buys a treasure. # mood: you=fear
    A chill runs down your back. «They have not come for the goods. They have come for the buyers!»
    ~ rumour("At the Myriad Treasures Auction the Xuesha table bought nothing and looked closely at everybody who did.")
    -> END
