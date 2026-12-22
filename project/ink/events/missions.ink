// M1b.2c 2.3: Mission Hall events (DESIGN/15 §6, names in DESIGN/16). Played directly by the game
// (trigger "mission"; the director never picks these).

// ================================================================ the escort's last stretch
=== mission_escort ===
# id: mission_escort
# title: The Caravan's Last Stretch
# trigger: mission
# cg: ev_mission_escort
# kind: mission
The sect caravan is in sight of {location == "wanbao_city": the city gates|the end of the road} when the drivers start whispering. Three figures step out from behind the last bend, faces wrapped, blades already drawn. "Leave the carts," one calls, "and you can keep walking."
+ [Stand in front of the carts]
    The carters scramble under the wagons as the raiders come on. # fight: escort_raiders
    {won:
        The last raider runs into the reeds with a hand clamped over his shoulder. The carters crawl out and start counting crates. Nothing is missing.
        ~ temp paid = escort_result(true)
        {paid}
    - else:
        You come to in the ditch. The carts are gone, and so are the raiders.
        ~ temp lost = escort_result(false)
        {lost}
        ~ injure(15)
    }
    -> END
+ [Give up the carts]
    You step aside. The raiders take the carts and the mules, and the carters will tell the Mission Hall everything.
    ~ temp gave = escort_result(false)
    {gave}
    -> END

// ================================================================ the outer-disciple examination 外门考核
=== outer_exam ===
# id: outer_exam
# title: The Outer-Disciple Examination
# trigger: mission
# location: qingxu_sect
# cg: ev_outer_exam
# kind: mission
The Outer Affairs Steward reads your record twice, as if the numbers might change. "A servant disciple with a hundred contribution points and five layers of Qi Condensation. It happens. Not often." He nods to a senior brother waiting by the training ground. "Show us you can hold a sword as well as a broom."
+ [Step onto the training ground]
    The senior brother bows, and then he is not polite at all. # fight: outer_exam
    {won:
        He lowers his sword and laughs, rubbing his wrist. "The broom taught you something." The steward makes a mark in his ledger.
        -> outer_exam_question
    - else:
        You end up flat on the training ground with the senior brother's sword at your throat. "Come back when you can stand up," the steward says, not unkindly.
        ~ injure(10)
        -> END
    }
+ [Not yet] "When you are ready, then," the steward says. -> END

=== outer_exam_question ===
"One last question," the steward says. "Why do you cultivate?"
+ {attr("dao_heart") >= 20} [Answer from your Dao heart (Dao Heart 20)]
    You tell him the truth, plainly. He is quiet for a moment, then takes a small vial from his sleeve. "Keep that heart. Few do."
    ~ give("pure_heart_pill", 1)
    -> outer_exam_pass
+ {attr("dao_heart") < 20} [§lock:Dao Heart 20§Answer from your Dao heart]
+ {attr("comprehension") >= 20} [Answer with a line from the sect's founding sutra (Comprehension 20)]
    You quote the founder's line about water wearing stone, and explain it. The steward raises an eyebrow. "You read the sutras you were copying. Good."
    ~ insight(0.1)
    -> outer_exam_pass
+ {attr("comprehension") < 20} [§lock:Comprehension 20§Answer with a line from the founding sutra]
+ [Say that you do not want to sweep floors forever]
    The steward almost smiles. "An honest answer. It will do."
    -> outer_exam_pass

=== outer_exam_pass ===
~ promote()
"From today you are an outer disciple of the Qingxu Sect." The steward hands you a jade token. The Treasure Pavilion will serve you now, and the Mission Hall will give you real work.
-> END
