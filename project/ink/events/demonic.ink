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
Where the road narrows between the pines, three cultivators in white and blue are waiting for you with drawn swords. The eldest, a man of a hundred and fifty years, holds up a notice. You see your name, your face, and a sum in spirit stones. # mood: 0=cold, 1=cold, you=surprise
"Widows have given their last spirit stones for this paper," he says, and there is cold contempt in his eyes. "The sects of Qinghe and Yunmu want you before their judges. Nobody has told us that you must arrive alive." Your mouth becomes dry. # mood: 0=sneer, 1=angry, you=fear
+ [Fight them] # fight: hunters
    -> bounty_hunters_after
+ {talent("tyrant")} [§fate:they are more afraid of you than they look§Let the Tyrant Body's pressure roll off you (Tyrant Body)]
    ~ temp cowed = intimidate("tyrant")
    {cowed:
        The pressure rolls over the road like thunder, and the two juniors fall to their knees. The eldest is still standing, but the notice trembles in his hand. "Not for this price," he says hoarsely. He looks at you as one looks at a wild beast. # mood: 0=fear, 1=terror, you=cold
        -> END
    - else:
        "It is only a trick of the blood!" shouts the eldest, although his face has turned pale. "Seize {male:him|her}!" # fight: hunters # mood: 0=angry, 1=fear, you=threat
        -> bounty_hunters_after
    }
+ {talent("fiend_eye")} [§fate:fear spreads, and so does your name§Turn the Fiend Eye on them (Fiend Eye)]
    ~ temp feared = intimidate("fiend")
    {feared:
        The eldest looks into the Fiend Eye, and the notice slips out of his fingers. An old man of a hundred and fifty years begins to weep like a child. His juniors lead him away by the hand. Deep behind your eye something is warm and content, and it asks for more. # mood: 0=weep, 1=shock, you=smile
        -> END
    - else:
        "It is only a trick of the blood!" shouts the eldest, although his face has turned pale. "Seize {male:him|her}!" # fight: hunters # mood: 0=angry, 1=fear, you=threat
        -> bounty_hunters_after
    }
+ {stones >= 300} [Buy your way out (300 spirit stones)]
    ~ money(-300)
    ~ infamy(-15)
    Shame passes over his face when he takes the pouch, and then he tears your notice in half. "We have never met," he says. "But there are others on the road, and not all of them can be bought." # mood: 0=shame, 1=calm, you=calm
    -> END
+ {stones < 300} [§lock:You need 300 spirit stones§Buy your way out]
    -> END
+ [Run]
    ~ temp fled = chance(0.4)
    {fled:
        You leave the road and run straight over the ridge, and the pines close behind you. Only when it is completely dark do you dare to stop. # mood: 0=angry, 1=cold, you=resolve
        -> END
    - else:
        The youngest of them is faster than you, and a blade bars your way. # fight: hunters # mood: 0=cold, 1=sneer, you=shock
        -> bounty_hunters_after
    }

=== bounty_hunters_after ===
{won:
    The road is quiet again. A letter from home has fallen out of the eldest's sleeve, and you do not dare to open it. With each hunter who dies, the sum on your notice grows, and stronger ones will come. # mood: 0=closed, 1=closed, you=think
    ~ infamy(5)
    ~ log("Killed the three bounty hunters who came for you. Stronger ones will follow.")
- else:
    They take your pouch and tie your hands. Then hooves sound on the road, and they leave you in the ditch and disappear among the trees. It was only a caravan. You are alive by pure chance, and you know it. # mood: 0=greedy, 1=sneer, you=relief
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
At dusk the road leads past an old graveyard, and suddenly a hooded man is walking beside you. You have not heard a single step. A sack of pale bones knocks against his back, and his eyes are of a dull, wet green. # mood: 0=calm, you=surprise
"Forgive me, little friend," he says kindly. "I could smell it from the next valley. Heaven has given you something very rare, and I would like to have it." The jade knife is already in his hand, and fear closes around your throat. # mood: 0=hollow, you=fear
+ [Fight him] # fight: bone_digger
    -> bone_digger_after
+ {talent("truth_eye") or attr("divine_sense") >= 24} [§fate:he is slower when he is seen§You saw him a valley away: slip off the road (Truth-Seeing Eye or Divine Sense 24)]
    You have been watching him for a long time. When he reaches for you, his hand closes on empty air, for you are already lying in the reeds with held breath. "What a pity," he says into the dark, and he walks on with his sack. # mood: 0=surprise, you=calm
    -> END
+ [§fate:half the time he is faster§Run]
    ~ temp fled = chance(0.5)
    {fled:
        You run until your lungs burn. When you look back, the road is empty. But for many nights you will wake up because you believe that you have heard bones knocking together. # mood: 0=calm, you=terror
        -> END
    - else:
        You run, and suddenly he is standing in front of you, and he is still smiling. # fight: bone_digger # mood: 0=smile, you=shock
        -> bone_digger_after
    }

=== bone_digger_after ===
{won:
    The bone digger lies still. In his sack you find the talents of other people, and there is a name on each of them. In Wanbao they would bring thousands of spirit stones. You dig a grave beside the road and bury them one by one. # mood: 0=closed, you=sad
    ~ log("Killed a bone digger who came for your talent, and buried what he had taken from others.")
- else:
    ~ temp lost = lose_talent()
    {lost != "":
        You wake up in the ditch with a long, clean wound, and deep inside you there is a cold emptiness. Your {lost} is gone. Somewhere a stranger will pay for it, and he will never ask your name. # mood: 0=smile, you=pain
        ~ rumour("The Bounty Hall of Wanbao has put up a notice for a bone digger named Hu. Whatever he cuts out, he keeps in a jade box until it is sold.")
    - else:
        You wake up in the ditch, and every bone hurts, but nothing is missing. He has found nothing that was worth the trouble, and you are so relieved that your hands shake. # mood: 0=calm, you=relief
    }
}
-> END
