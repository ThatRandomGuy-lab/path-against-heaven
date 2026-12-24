// M1b.2c 2.4: Bounty Hall targets (DESIGN/15 §6, names in DESIGN/16). Played when you arrive where a taken
// target was last seen (trigger "mission"; the director never picks these).

=== bounty_red_silk ===
# id: bounty_red_silk
# title: The Red-Silk Thief
# trigger: mission
# cg: ev_red_silk
# kind: bounty
A strip of red silk hangs on the signpost at the edge of the town. "Whoever is hunting me may come to the teahouse," it says, "and pay for my tea." # mood: 0=smile, you=doubt
«She is waiting for me?»
In the teahouse a woman of twenty-six raises her cup to you. She stands at {foe("bounty_red_silk")}, and half the merchants on the river roads curse her name. # mood: 0=angry, you=calm
"Three hundred spirit stones," she says, and her eyes flash with anger. "Is that all I am worth? What an insult!"
"Sit down and drink. Or draw your sword!"
+ [Draw]
    Her chair falls over, and she is upon you before your blade has left its sheath! # fight: bounty_red_silk # mood: 0=rage, you=surprise
    {won:
        She kneels in the yard with a split lip, but her head is still high. # mood: 0=proud, you=calm
        "I have always wondered who would catch me," she says. "Take me to Wanbao. And do not forget to pay for the tea!"
    - else:
        When you get up again, she is gone. # mood: 0=smile, you=shame
        A strip of red silk is tied around your wrist, as on everybody she has beaten. Your face burns.
        ~ injure(10)
    }
    ~ temp said = bounty_result(won)
    {said}
    -> END
+ [Leave her for now]
    "A wise decision," she says. She has turned back to her tea before you are out of the door. # mood: 0=calm, you=calm
    -> END

=== bounty_hu ===
# id: bounty_hu
# title: Bone-Digger Hu
# trigger: mission
# cg: ev_hu
# kind: bounty
Behind the market a short man of forty-nine with a friendly face bargains over the price of a jade box. # mood: 0=smile, 1=calm, you=cold
Bone-Digger Hu! He cuts rare talents out of living people and sells them. In Wanbao whole families pray for his death every evening.
And he stands at {foe("bounty_hu")}.
He sees you, and his smile grows wider. "Ah, the dog of the Bounty Hall! Or have you come to buy?" # mood: 0=sneer, you=fear
He taps a jade knife against his palm. "I would love to see what Heaven has put into *your* bones."
A chill runs down your back.
+ [Take him]
    "Kill {male:him|her}," says Hu, still smiling. His apprentice drops the sack and draws his sword. # fight: bounty_hu # mood: 0=smile, 1=threat, you=resolve
    {won:
        Hu lies in the mud, and his smile is gone at last. "Not the families!" he screams. "Kill me here! Do not give me to the families!" # mood: 0=terror, 1=fear, you=cold
        His jade box has rolled under a cart.
    - else:
        You wake up in the mud, and Hu is gone. # mood: 0=calm, 1=calm, you=fear
        Thin lines of ink are drawn on your ribs. This is where he wanted to cut, before something disturbed him! Cold sweat breaks out all over your body.
        ~ injure(15)
    }
    ~ temp said = bounty_result(won)
    {said}
    -> END
+ [Not now]
    "Another time, then!" says Hu brightly. "I am easy to find. There is always somebody who wants something cut out." # mood: 0=joy, 1=calm, you=doubt
    -> END
