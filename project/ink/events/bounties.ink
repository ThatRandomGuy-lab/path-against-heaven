// M1b.2c 2.4: Bounty Hall targets (DESIGN/15 §6, names in DESIGN/16). Played when you arrive where a taken
// target was last seen (trigger "mission"; the director never picks these).

=== bounty_red_silk ===
# id: bounty_red_silk
# title: The Red-Silk Thief
# trigger: mission
# cg: ev_red_silk
# kind: bounty
A strip of red silk is tied to the signpost at the edge of town, fluttering. Someone has written under it, in neat characters: "Whoever is hunting me, I am at the teahouse. Pay for the tea."
At the teahouse a slim woman in a travel-stained red sash raises her cup to you. "The Bounty Hall is offering three hundred spirit stones? I am insulted. Sit, or draw."
+ [Draw]
    She is out of her chair before your blade clears the sheath. # fight: bounty_red_silk
    {won:
        She ends on her knees in the teahouse yard, laughing through a split lip. "Fine. Take me to Wanbao. The tea is on you."
    - else:
        By the time you get up, the yard is empty except for a strip of red silk tied around your wrist.
        ~ injure(10)
    }
    ~ temp said = bounty_result(won)
    {said}
    -> END
+ [Leave her for now]
    "Wise," she says, and does not watch you go.
    -> END

=== bounty_hu ===
# id: bounty_hu
# title: Bone-Digger Hu
# trigger: mission
# cg: ev_hu
# kind: bounty
You find him behind the market, haggling over the price of a jade box with a man who has no eyebrows. Bone-Digger Hu is short and cheerful, and his apprentice carries the sack.
He sees you and his smile widens. "Ah. You are the hall's dog. Or are you a buyer? Either way, you have something I would like to see."
+ [Take him]
    The apprentice drops the sack and draws. # fight: bounty_hu
    {won:
        Hu lies in the mud, still smiling a little. His jade box has rolled under a cart.
    - else:
        You wake under the same cart. Hu and his apprentice are long gone, and someone has carefully counted your ribs.
        ~ injure(15)
    }
    ~ temp said = bounty_result(won)
    {said}
    -> END
+ [Not now]
    "Another time," Hu says brightly. "I will be around. People always need things cut out."
    -> END
