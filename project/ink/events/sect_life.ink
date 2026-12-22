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
The Outer Affairs ledger hangs on the wall of the servants' hall, and beside the month's herb harvest — the harvest you hauled up the mountain, basket by basket — is written a name that is not yours: Zhao Feng, outer disciple.
Senior Brother Zhao is leaning in the doorway, peeling a spirit tangerine. "Servants don't earn contribution for chores they were ordered to do," he says pleasantly. "I supervised. Supervision is contribution."
+ [§fate:a sore jaw, and the hall watching§Call him out in front of everyone]
    The servants' hall goes very quiet. Zhao puts down his tangerine. "On the training ground, then." # fight: senior_bully
    {won:
        He lands on his back in the sand, and the servants who gathered to watch are suddenly very busy. That evening the steward rewrites the ledger without being asked.
        ~ cp(15)
        ~ dao(0.02)
        ~ log("Beat Senior Brother Zhao on the training ground over a stolen harvest.")
    - else:
        You end up face-down in the sand with his foot between your shoulders. "Learn your place," he says, not unkindly, which is worse.
        ~ injure(8)
    }
    -> END
+ {attr("comprehension") >= 20} [§fate:ink is sharper than a sword here§Bring the steward the harvest tallies in your own hand (Comprehension 20)]
    You kept count — every basket, every day, the weather, the herb grades. The steward reads your tallies twice, then reads Zhao's name, then crosses it out.
    "Neat hand," he says. "Wasted on baskets."
    ~ cp(15)
    ~ insight(0.03)
    -> END
+ {attr("comprehension") < 20} [§lock:Comprehension 20§Bring the steward the harvest tallies] -> END
+ {talent("truth_eye")} [Look at Senior Brother Zhao properly (Truth-Seeing Eye)]
    Under the easy smile is a man three years stuck at the same layer, who has been stealing servants' harvests because the elders have stopped looking at him. You say so, quietly. He drops the tangerine and does not pick it up.
    The next day your name is in the ledger, and his is not anywhere.
    ~ cp(15)
    -> END
+ [§fate:patience is also cultivation§Let it go]
    You go back to the herb garden. The harvest will still be there next month; so will Zhao.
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
A bell clangs from the terraces below, three short strokes: something has escaped from the Beast Garden. A moment later a Stone-arm Spirit Ape comes over the jade balustrade with a broken chain on one wrist and a junior disciple's sleeve in its teeth.
The garden keeper is shouting from far down the stairs. "Alive! Elder Mo paid for that one! Alive!"
+ [§fate:sore ribs and a grateful keeper§Wrestle it down]
    You meet it on the terrace. # fight: garden_beast
    {won:
        The ape sits down heavily in the flowerbed and lets you take its chain. The keeper arrives out of breath and nearly weeps.
        ~ cp(12)
        ~ money(20)
    - else:
        The ape throws you into the lotus pond and goes over the far wall. It is the keeper who weeps.
        ~ injure(10)
    }
    -> END
+ {attr("charm") >= 22 or talent("dragon_bone")} [§fate:the beast remembers kindness§Calm it ({talent("dragon_bone"): True Dragon Bone|Charm 22})]
    {talent("dragon_bone"): The ape catches your scent, stops, and drops the sleeve. It comes to you with its head low, like a dog that knows it has been bad.|You crouch, slow, and talk to it the way the keepers do, nonsense in a low voice. The ape stops, sniffs your hand, and lets you take its chain.}
    The keeper bows to you three times. "Elder Mo will hear of this."
    ~ cp(15)
    ~ money(20)
    -> END
+ {attr("charm") < 22 and not talent("dragon_bone")} [§lock:Charm 22§Calm it] -> END
+ [Leave it to the keepers]
    You step aside. It takes six disciples and a net formation to bring it down, and one of them breaks an arm.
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
Elder Hong of the Xuesha Sect keeps a basin of black iron outside his hall, and every inner disciple fills it once a year. He is waiting beside it today, fingers laced over his belly.
"The ancestors are thirsty, Disciple {surname}. A bowl from your own wrist. Or —" his eyes go to the cells below the hall "— a substitute, if you have one. The sect is not particular about whose blood. Only that it is generous."
+ [§fate:weak for a week, and the elder pleased§Fill the basin from your own wrist]
    The knife is ceremonial and very sharp. When it is done you can barely stand, and Elder Hong pats your cheek.
    ~ injure(15)
    ~ cp(20)
    -> END
+ {dark and captives() > 0} [§fate:the ancestors drink deep, and so does your karma§Hand over one of your captives]
    ~ give_captive()
    The elder's attendants take your captive down the steps. You do not watch, and you hear it anyway.
    ~ cp(30)
    ~ infamy(3)
    -> END
+ {talent("fiend_eye")} [Meet the elder's eyes with your Fiend Eye]
    For a moment two red gazes hold. Then Elder Hong laughs and slaps his belly. "The ancestors are satisfied just looking at you. Keep your blood. Take this." A Marrow-Setting Pill, from his own sleeve.
    ~ give("marrow_pill", 1)
    ~ cp(10)
    -> END
+ {attr("dao_heart") >= 22} [§fate:a hard look, and a door that stays open§Refuse him to his face (Dao Heart 22)]
    "No." You say it plainly and hold his gaze. Elder Hong considers you for a long moment, then shrugs. "A disciple with a spine. Rare, here. It will cost you, one day." He waves you away.
    ~ dao(0.04)
    ~ cp(-10)
    -> END
+ {attr("dao_heart") < 22} [§lock:Dao Heart 22§Refuse him to his face] -> END

=== wanderer_grave ===
# id: wanderer_grave
# title: The Grave Behind the Hut
# trigger: enter
# location: qinghe_outskirts
# cond: start == "wanderer"
# once
# weight: 30
# cg: ev_old_grave
# kind: fortune
Three days of rain have washed half the hill behind your hut into the ditch, and with it the top of a grave nobody remembered. A tilted stone, a few characters still legible: Gu, rogue cultivator, who asked nothing of heaven.
Under the stone the earth has fallen in, and something wrapped in oiled silk shows through the mud.
+ [§fate:an old man's thanks, in a dream§Rebury him properly, silk and all]
    You dig a new grave higher up the hill, out of the rain's way, and lay the bundle on his chest. That night you dream of an old man in a straw hat who shows you, very patiently, how he used to hold his hands.
    ~ manual("spirit")
    ~ dao(0.04)
    ~ log("Reburied Old Gu, a rogue cultivator, behind your hut. He taught you an art in a dream.")
    -> END
+ {talent("ethereal")} [Ask him what he wants (Ethereal Soul Body)]
    His shade is sitting on his own stone, watching the rain. "To be left alone," he says, "and for somebody to use what I learned." He tells you where to dig, and what to read first.
    ~ manual("spirit")
    ~ insight(0.1)
    -> END
+ {attr("comprehension") >= 22} [Read the rest of the epitaph (Comprehension 22)]
    The worn characters on the back are not an epitaph; they are a cultivation note, cut in an old style. It takes you a week of evenings to read it through.
    ~ wait(7)
    ~ insight(0.18)
    -> END
+ {attr("comprehension") < 22} [§lock:Comprehension 22§Read the rest of the epitaph] -> END
+ [§fate:the dead do not like thieves§Take the bundle and keep the silk]
    You pull the bundle out of the mud. The air goes cold, and the rain stops falling on you alone. # fight: grave_shade
    {won:
        The shade comes apart like wet paper. Inside the silk is a manual, a few old stones, and a smell of grave earth that never quite washes off.
        ~ manual("spirit")
        ~ money(30)
        ~ dao(-0.04)
    - else:
        You wake in the ditch at dawn. The bundle is back in the grave, and the stone has been set straight.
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
Once a year the Wanbao Pavilion opens its upper hall for the Myriad Treasures Auction 万宝拍卖会. Silk screens, jade tokens, a hundred cultivators pretending not to look at each other. You get a token at the door because you look like you might have money.
Tonight's lots: a Foundation Pill in a gold-sealed box; an Enlightenment Tea from a Yunmu hermit; and a lacquered box "of unknown contents, recovered from a secret realm," sold sealed.
+ {stones >= 260} [§fate:the price you would pay anyway§Bid on the Foundation Pill (260 spirit stones)]
    ~ money(-260)
    ~ give("foundation_pill", 1)
    Two Xuanji disciples bid against you up to 250 and then stop, sulking. The gold seal is real.
    -> END
+ {stones < 260} [§lock:You need 260 spirit stones§Bid on the Foundation Pill (260 spirit stones)] -> END
+ {stones >= 200} [Bid on the Enlightenment Tea (200 spirit stones)]
    ~ money(-200)
    ~ give("enlightenment_tea", 1)
    Nobody else wants it as much as you do. The auctioneer looks faintly disappointed.
    -> END
+ {stones >= 150} [§fate:luck decides; the eye decides better§Bid on the sealed box (150 spirit stones)]
    ~ money(-150)
    {talent("truth_eye") or talent("heaven_eye") or chance(0.4 + 0.01 * attr("fortune")):
        Inside, on faded silk: a Soul-Nourishing Jade the size of a quail's egg, and a second one under it. The auctioneer's smile slips.
        ~ give("soul_jade", 2)
    - else:
        Inside, on faded silk: a very old, very ordinary spoon.
        ~ dao(0.01)
    }
    -> END
+ [Just watch]
    You learn more from watching who bids against whom than from anything on the stage. The Xuesha table bids on nothing and watches everyone.
    ~ rumour("At the Myriad Treasures Auction the Xuesha table bought nothing and watched everyone.")
    -> END
