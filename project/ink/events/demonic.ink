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
Three cultivators in white and blue block the road between the pines. Their swords are already drawn. # mood: 0=cold, 1=cold, you=surprise
The eldest is a hundred and fifty years old and stands at {foe("hunters")}. He holds up a notice. Your name. Your face. A sum in spirit stones!
"Widows gave their last spirit stones for this paper," he says with cold contempt. "The sects of Qinghe and Yunmu want you before their judges." # mood: 0=sneer, 1=angry, you=fear
"Nobody has told us that you must arrive alive."
+ [Fight them] # fight: hunters
    -> bounty_hunters_after
+ {talent("tyrant")} [§fate:they are more afraid of you than they look§Let the Tyrant Body's pressure roll off you (Tyrant Body)]
    ~ temp cowed = intimidate("tyrant")
    {cowed:
        Your pressure rolls over the road like thunder! Both juniors fall to their knees. # mood: 0=fear, 1=terror, you=cold
        The eldest is still standing, but the notice trembles in his hand. "Not for this price," he says hoarsely, and he backs away as if from a wild beast.
        -> END
    - else:
        "It is only a trick of the blood!" shouts the eldest, although his face has turned pale. "Seize {male:him|her}!" # fight: hunters # mood: 0=angry, 1=fear, you=threat
        -> bounty_hunters_after
    }
+ {talent("fiend_eye")} [§fate:fear spreads, and so does your name§Turn the Fiend Eye on them (Fiend Eye)]
    ~ temp feared = intimidate("fiend")
    {feared:
        The eldest looks into the Fiend Eye, and the notice slips out of his fingers. # mood: 0=weep, 1=shock, you=smile
        An old man of a hundred and fifty years begins to weep like a child! His juniors lead him away by the hand.
        Deep behind your eye something is warm and content. It asks for more.
        -> END
    - else:
        "It is only a trick of the blood!" shouts the eldest, although his face has turned pale. "Seize {male:him|her}!" # fight: hunters # mood: 0=angry, 1=fear, you=threat
        -> bounty_hunters_after
    }
+ {stones >= 300} [Buy your way out (300 spirit stones)]
    ~ money(-300)
    ~ infamy(-15)
    He weighs the pouch, and for a moment he cannot look at his juniors. Then he tears your notice in half. # mood: 0=shame, 1=calm, you=calm
    "We have never met," he says. "But there are others on the road, and not all of them can be bought!"
    -> END
+ {stones < 300} [§lock:You need 300 spirit stones§Buy your way out]
    -> END
+ [Run]
    ~ temp fled = chance(0.4)
    {fled:
        You leave the road and run straight over the ridge, and the pines close behind you. # mood: 0=angry, 1=cold, you=resolve
        Only when it is completely dark do you dare to stop.
        -> END
    - else:
        The youngest of them is faster than you. A blade bars your way! # fight: hunters # mood: 0=cold, 1=sneer, you=shock
        -> bounty_hunters_after
    }

=== bounty_hunters_after ===
{won:
    The road is quiet again. A letter from home has fallen out of the eldest's sleeve. You do not dare to open it. # mood: 0=closed, 1=closed, you=think
    «With each hunter who dies, my price grows. And next time they will send somebody stronger.»
    ~ infamy(5)
    ~ log("Killed the three bounty hunters who came for you. Stronger ones will follow.")
- else:
    They take your pouch and tie your hands. Then hooves sound on the road! # mood: 0=greedy, 1=sneer, you=relief
    They throw you into the ditch and vanish among the trees. It is only a caravan.
    «I am alive by pure luck. By nothing else!»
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
At dusk the road leads past an old graveyard. Suddenly a hooded man is walking beside you. # mood: 0=calm, you=surprise
«I did not hear a single step!»
A sack of pale bones knocks against his back, and his eyes are a dull, wet green. His Qi is that of {foe("bone_digger")}.
"Forgive me, little friend," he says kindly. "I could smell it from the next valley. Heaven has given you something very rare." # mood: 0=hollow, you=fear
A jade knife is already in his hand. "And I would like to have it."
+ [Fight him] # fight: bone_digger
    -> bone_digger_after
+ {talent("truth_eye") or attr("divine_sense") >= 24} [§fate:he is slower when he is seen§You saw him a valley away: slip off the road (Truth-Seeing Eye or Divine Sense 24)]
    He reaches for you, and his hand closes on empty air. You are already lying in the reeds with held breath. # mood: 0=surprise, you=calm
    "What a pity," he says into the dark, and he walks on with his sack.
    -> END
+ [§fate:half the time he is faster§Run]
    ~ temp fled = chance(0.5)
    {fled:
        You run until your lungs burn. When you look back, the road is empty. # mood: 0=calm, you=terror
        But for many nights you will wake up and listen for bones that knock together.
        -> END
    - else:
        You run, and suddenly he is standing in front of you. He is still smiling. # fight: bone_digger # mood: 0=smile, you=shock
        -> bone_digger_after
    }

=== bone_digger_after ===
{won:
    The bone digger lies still. In his sack you find the talents of other people, and on each of them there is a name. # mood: 0=closed, you=sad
    «In Wanbao these would bring thousands of spirit stones...»
    You dig a grave beside the road and bury them, one by one.
    ~ log("Killed a bone digger who came for your talent, and buried what he had taken from others.")
- else:
    ~ temp lost = lose_talent()
    {lost != "":
        You wake up in the ditch with a long, clean wound. Deep inside you there is a cold emptiness. # mood: 0=smile, you=pain
        Your {lost} is gone!
        Somewhere a stranger will pay for it, and he will never ask your name.
        ~ rumour("The Bounty Hall of Wanbao has put up a notice for a bone digger named Hu. Whatever he cuts out, he keeps in a jade box until it is sold.")
    - else:
        You wake up in the ditch, and every bone hurts. You feel yourself all over with shaking hands. Nothing is missing! # mood: 0=calm, you=relief
        He has found nothing that was worth the trouble. Never in your life were you so glad about an insult.
    }
}
-> END
