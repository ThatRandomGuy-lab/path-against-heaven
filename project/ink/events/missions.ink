// M1b.2c 2.3: Mission Hall events (DESIGN/15 §6, names in DESIGN/16). Played directly by the game
// (trigger "mission"; the director never picks these).

// ================================================================ the escort's last stretch
=== mission_escort ===
# id: mission_escort
# title: The Caravan's Last Stretch
# trigger: mission
# cg: ev_mission_escort
# kind: mission
{location == "wanbao_city": The city gates are already in sight|The end of the road is already in sight}. Then three men with covered faces step out from behind the last bend. # mood: 0=threat, 1=threat, you=surprise
Their blades are drawn, and the strongest stands at {foe("escort_raiders")}.
"Leave the carts, and you can keep walking!" calls their leader. # mood: 0=sneer, 1=threat, you=think
The drivers look at you with fear in their eyes. «If I lose this caravan, the Mission Hall writes it beside my name!»
+ [Stand in front of the carts]
    The drivers crawl under the carts. You stand alone in the middle of the road. # mood: 0=sneer, 1=threat, you=resolve
    "One against three? You are courting death!" # fight: escort_raiders # mood: 0=threat, 1=threat, you=resolve
    {won:
        The last raider flees into the reeds with his hand pressed to his shoulder. # mood: 0=terror, 1=shock, you=calm
        "{male:He|She} beat all three of them alone!" cries a driver. They count the crates with trembling hands. Nothing is missing!
        ~ temp paid = escort_result(true)
        {paid}
    - else:
        You wake up in the ditch. The raiders are gone, and so are the carts. The drivers do not dare to look at you. # mood: 0=calm, 1=calm, you=hurt
        ~ temp lost = escort_result(false)
        {lost}
        ~ injure(15)
    }
    -> END
+ [Give up the carts]
    You step aside, and the raiders take the carts and the mules. # mood: 0=joy, 1=sneer, you=bitter
    "And that calls itself a cultivator!" An old driver spits into the dust. He will tell the Mission Hall everything.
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
"A servant disciple with a hundred contribution points and five layers of Qi Condensation," reads the Outer Affairs Steward. He looks up. "In twenty years I have seen that four times." # mood: 0=calm, you=calm
Fifty outer disciples have gathered around the training ground. "I bet three spirit stones that {male:he|she} does not last ten breaths!" "Only three? I bet five!"
A calm senior brother of twenty-four steps forward to test you. He stands at {foe("outer_exam")}. # mood: 0=calm, you=resolve
«If I win, nobody will ever order me to carry water again!»
+ [Step onto the training ground]
    The senior brother bows politely. # mood: 0=resolve, you=surprise
    Then his sword comes at you like lightning, and there is nothing polite in it! # fight: outer_exam # mood: 0=resolve, you=resolve
    {won:
        He lowers his sword, rubs his wrist and laughs. "Was it the broom that taught you this?" # mood: 0=laugh, you=smile
        Around the training ground it has become very quiet. The steward makes a mark in his ledger.
        -> outer_exam_question
    - else:
        You lie flat on the ground, and the point of his sword rests on your throat. # mood: 0=calm, you=hurt
        The steward closes his ledger. "Come back when you can stand again," he says without contempt.
        ~ injure(10)
        -> END
    }
+ [Not yet] "Then come when you are ready," says the steward. -> END

=== outer_exam_question ===
"One last question," says the steward, and the crowd falls silent. "Why do you cultivate?" # mood: 0=calm, you=think
+ {attr("dao_heart") >= 20} [Answer from your Dao heart (Dao Heart 20)]
    You tell him as much of the truth as you can tell anybody. The steward is silent for a long time. # mood: 0=moved, you=moved
    Then he takes a small vial from his sleeve. "I saved three years for this Pure Heart Pill," he says quietly. "Keep that heart. I could not keep mine."
    ~ give("pure_heart_pill", 1)
    -> outer_exam_pass
+ {attr("dao_heart") < 20} [§lock:Dao Heart 20§Answer from your Dao heart]
+ {attr("comprehension") >= 20} [Answer with a line from the sect's founding sutra (Comprehension 20)]
    "The Saint was not quick," you recite. "He struck the same blow eight hundred times a day, and he never stopped." # mood: 0=surprise, you=sad
    The steward raises his eyebrows. "So you have read the sutras that you copied!" Your throat has become tight, and you do not tell him why.
    ~ insight(0.1)
    -> outer_exam_pass
+ {attr("comprehension") < 20} [§lock:Comprehension 20§Answer with a line from the founding sutra]
+ [Say that you do not want to sweep floors forever]
    A few people laugh, but the steward almost smiles. "An honest answer," he says. "I swept them myself for six years." # mood: 0=smile, you=calm
    -> outer_exam_pass

=== outer_exam_pass ===
~ promote()
"From today you are an outer disciple of the {sect}!" The steward lays a jade token in your hand. # mood: 0=smile, you=joy
The Treasure Pavilion will serve you now, and the Mission Hall will give you real work.
The disciples who laughed at you step aside to let you pass.
-> END
