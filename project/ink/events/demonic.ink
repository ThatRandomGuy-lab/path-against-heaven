// M1b.2b: the consequences of the demonic path (DESIGN/13 §4) and of carrying a rare talent (§2.1).

=== bounty_hunters ===
# id: bounty_hunters
# title: Bounty Hunters
# trigger: travel
# weight: 14
# cooldown: 60
# cond: infamy >= 30
# cg: ev_bounty_hunters
# kind: ambush
Three figures in white and blue stand across the road where it narrows between the pines. Their swords are already drawn. The eldest holds up a strip of paper so you can see the brushwork: your name, your face, a sum in spirit stones.
"The sects of Qinghe and Yunmu would like a word with you," he says. "They were not specific about the condition you arrive in."
+ [Fight them] # fight: hunters
    -> bounty_hunters_after
+ {talent("tyrant")} [§fate:they are more afraid of you than they look§Let the Tyrant Body's pressure roll off you (Tyrant Body)]
    ~ temp cowed = intimidate("tyrant")
    {cowed:
        You let them feel what they were paid to bring back. The juniors lower their swords first. The eldest folds the notice carefully into his sleeve. "Not for this price," he says.
        -> END
    - else:
        "A trick of the blood," the eldest snaps. "Take them!" # fight: hunters
        -> bounty_hunters_after
    }
+ {talent("fiend_eye")} [§fate:fear spreads, and so does your name§Turn the Fiend Eye on them (Fiend Eye)]
    ~ temp feared = intimidate("fiend")
    {feared:
        The Fiend Eye opens on the eldest. He sees something in it, and the notice slips out of his fingers. They leave without a word, and the story they tell will add to your price.
        -> END
    - else:
        "A trick of the blood," the eldest snaps. "Take them!" # fight: hunters
        -> bounty_hunters_after
    }
+ {stones >= 300} [Buy your way out (300 spirit stones)]
    ~ money(-300)
    ~ infamy(-15)
    He weighs the pouch, looks at his juniors, and tears your notice in half. "We never met. The next ones won't be so reasonable."
    -> END
+ {stones < 300} [§lock:You need 300 spirit stones§Buy your way out]
    -> END
+ [Run]
    ~ temp fled = chance(0.4)
    {fled:
        You go over the ridge instead of down the road, and the pines swallow you. Their shouts fall behind.
        -> END
    - else:
        The youngest is faster than you. # fight: hunters
        -> bounty_hunters_after
    }

=== bounty_hunters_after ===
{won:
    The road is quiet again. Killing hunters does not shorten a bounty; it only makes the next hunters better.
    ~ infamy(5)
    ~ log("Killed the bounty hunters who came for you.")
- else:
    They take your pouch and leave you in the ditch, alive only because a corpse is harder to collect on.
    ~ money(-100)
}
-> END

=== bone_digger ===
# id: bone_digger
# title: The Bone Digger
# trigger: travel
# weight: 8
# cooldown: 240
# cond: rare_talent()
# cg: ev_bone_digger
# kind: ambush
A man in a grey hood falls into step beside you as if he has always been there. A sack of pale bones knocks against his back. His eyes are a dull, wet green.
"Forgive me," he says pleasantly. "I could smell it from the next valley. You carry something rare in you, little friend. I would like to have it."
His jade knife is already in his hand.
+ [Fight him] # fight: bone_digger
    -> bone_digger_after
+ {talent("truth_eye") or attr("divine_sense") >= 24} [§fate:he is slower when he is seen§You saw him a valley away: slip off the road (Truth-Seeing Eye or Divine Sense 24)]
    You were watching him long before he fell into step with you. When he reaches for you, you are already gone into the ditch-reeds, and he walks on smiling at nothing.
    -> END
+ [§fate:half the time he is faster§Run]
    ~ temp fled = chance(0.5)
    {fled:
        You run until your lungs burn. When you look back, the road is empty, but you will be listening for his footsteps for a long time.
        -> END
    - else:
        He is already in front of you, smiling. # fight: bone_digger
        -> bone_digger_after
    }

=== bone_digger_after ===
{won:
    The bone digger lies still. His sack holds other people's talents, cut out and dried. You bury them.
    ~ log("Killed a bone digger who came for your talent.")
- else:
    ~ temp lost = lose_talent()
    {lost != "":
        You wake in the ditch with a cold ache deep inside, and a long neat wound. Your {lost} is gone, and so is he. Someone, somewhere, will want to buy it.
        ~ rumour("The Wanbao Bounty Hall has a notice up for a bone digger called Hu. Whatever he cuts out, he keeps in a jade box until it sells.")
    - else:
        You wake in the ditch, bruised. He found nothing worth taking after all.
    }
}
-> END
