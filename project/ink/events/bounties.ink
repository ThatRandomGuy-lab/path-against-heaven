// M1b.2c 2.4: Bounty Hall targets (DESIGN/15 §6, names in DESIGN/16). Played when you arrive where a taken
// target was last seen (trigger "mission"; the director never picks these).

=== bounty_red_silk ===
# id: bounty_red_silk
# title: The Red-Silk Thief
# trigger: mission
# cg: ev_red_silk
# kind: bounty
A strip of red silk is tied to the signpost at the edge of the town, and on it stands in neat characters: "Whoever is hunting me may come to the teahouse and pay for my tea." # mood: 0=smile, you=doubt
At the teahouse a woman of twenty-six with a red sash raises her cup to you. She has robbed half the merchants on the river roads, and nobody has ever caught her. "Three hundred spirit stones are an insult," she says, and there is real anger in her eyes. "Sit down and drink, or draw your sword." # mood: 0=angry, you=calm
+ [Draw]
    Her chair falls over, and she is upon you before your blade has left its sheath. # fight: bounty_red_silk # mood: 0=rage, you=surprise
    {won:
        She kneels in the yard with a split lip, but she still holds her head high. "I have always wondered who would catch me," she says. "Take me to Wanbao, and do not forget to pay for the tea." # mood: 0=proud, you=calm
    - else:
        When you get up again, she is gone. A strip of red silk is tied around your wrist, as on everybody she has beaten, and your face burns with shame. # mood: 0=smile, you=shame
        ~ injure(10)
    }
    ~ temp said = bounty_result(won)
    {said}
    -> END
+ [Leave her for now]
    "A wise decision," she says, and she turns back to her tea before you have even left. # mood: 0=calm, you=calm
    -> END

=== bounty_hu ===
# id: bounty_hu
# title: Bone-Digger Hu
# trigger: mission
# cg: ev_hu
# kind: bounty
Behind the market Bone-Digger Hu is bargaining over the price of a jade box. He is a short man of forty-nine with a friendly face, and he cuts rare talents out of living people and sells them. In Wanbao there are families who pray for his death every evening. # mood: 0=smile, 1=calm, you=cold
He sees you, and his smile grows wider. "Ah, the dog of the Bounty Hall! Or have you come to buy?" He taps a jade knife against his palm, and a chill runs down your back. "I would like to see what Heaven has put into your bones." # mood: 0=sneer, you=fear
+ [Take him]
    His apprentice drops the sack and draws his sword. # fight: bounty_hu # mood: 0=smile, 1=threat, you=resolve
    {won:
        Hu lies in the mud, and the smile has left his face at last. "Do not give me to the families!" he begs, trembling with fear. His jade box has rolled under a cart. # mood: 0=terror, 1=fear, you=cold
    - else:
        You wake up in the mud, and Hu is gone. Thin lines of ink are drawn on your ribs, where he wanted to cut before something disturbed him. Cold sweat breaks out all over your body. # mood: 0=calm, 1=calm, you=fear
        ~ injure(15)
    }
    ~ temp said = bounty_result(won)
    {said}
    -> END
+ [Not now]
    "Another time, then," Hu says brightly. "I am easy to find. There is always somebody who wants something cut out." # mood: 0=joy, 1=calm, you=doubt
    -> END
