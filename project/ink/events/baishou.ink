// Baishou Forest (百兽林): the hundred-beast wilds.

=== herb_guardian ===
# id: herb_guardian
# title: The Herb Under the Sleeping Wolf
# trigger: enter
# location: forest_edge
# weight: 10
# cooldown: 360
# cg: ev_herb_guardian
# kind: fortune
At the edge of Baishou Forest you see a blue light between the trees. In a hollow full of moss grows a spirit herb with seven silver-veined leaves. It must be a hundred years old! It would save you months of bitter cultivation. # mood: you=joy
But a white wolf king lies asleep around the hollow, with two younger wolves beside it. Such a beast is as strong as a cultivator at the tenth layer of Qi Condensation. You hold your breath. Fortune is found in danger, and so is death. # mood: you=fear
+ [§fate:a twig is waiting under the moss§Creep in and take the herb]
    ~ temp quiet = chance(0.45 + ladder * 0.03)
    {quiet:
        The warm breath of the wolf king touches your hand while your fingers close around the stem. Its ear moves, and your heart almost stops. Then it sighs deeply and sleeps on. # mood: you=fear
        -> herb_guardian_prize
    - else:
        A twig breaks under your foot, as loud as thunder in the silence. Three pairs of yellow eyes open at the same moment. # fight: herb_guardian # mood: you=shock
        {won:
            The last wolf falls, and the forest is silent again. You wipe the blood from your face and kneel down in front of the blue light. # mood: you=relief
            -> herb_guardian_prize
        - else:
            You run for your life, with hot breath at your back. At the edge of the hollow the wolves stop. They have protected what is theirs. # mood: you=terror
            -> END
        }
    }
+ {talent("dragon_bone")} [Walk in, and let them smell the dragon (True Dragon Bone)]
    The wolf king wakes and shows its teeth. Then it smells the dragon, lowers its proud head before you, and leads its pack away without a sound. # mood: you=proud
    -> herb_guardian_prize
+ {talent("ethereal")} [Send your soul in first, to learn how deeply they sleep (Ethereal Soul Body)]
    Your soul floats over the hollow like mist. You see where every dry twig lies and how deeply each wolf is dreaming, and now you know exactly where to put your feet. # mood: you=closed
    -> herb_guardian_prize
+ [§fate:three wolves, one herb§Challenge the wolves openly]
    You are a cultivator, not a thief. You step into the clearing and release your Qi, and the wolf king jumps up with a howl that shakes the trees. # fight: herb_guardian # mood: you=resolve
    {won:
        -> herb_guardian_prize
    - else:
        You drag yourself away, bleeding from three wounds. Behind you the blue light is still shining, and you swear to yourself that you will come back stronger. # mood: you=pain
        -> END
    }
+ [Leave the herb to the forest]
    No herb is worth your life today. You go back step by step until the blue light has disappeared behind the trees. # mood: you=calm
    -> END

=== herb_guardian_prize ===
You pull the herb out of the moss with all its roots, and its cold scent fills your lungs. People have been murdered for less, so you must decide quickly. # mood: you=resolve
+ [Swallow it raw]
    Icy Qi floods your meridians, and you cry out in pain. Then the cold turns into warmth and sinks into your dantian, and you can feel how much stronger you have become. # mood: you=pain
    ~ insight(0.25)
    ~ log("Ate a seven-leaf spirit herb raw in Baishou Forest.")
    -> END
+ [Keep it to sell]
    You hide it under your robe. That same evening a dealer at the Hunters' Camp counts forty-five spirit stones into your hand, and his fingers tremble with greed. # mood: you=cold
    ~ money(45)
    ~ log("Took a seven-leaf spirit herb from under a sleeping wolf.")
    -> END

=== hunters_tale ===
# id: hunters_tale
# title: Stories Around the Hunters' Fire
# trigger: tavern
# location: hunters_camp
# weight: 10
# cooldown: 180
# cg: ev_hunters_tale
# kind: rumour
At night the hunters of the camp sit around one great fire, and all of them have scars. The best of them is Ma Ju, a huntress of thirty-nine with a patch over one eye. When she speaks, the others put down their cups. # mood: 0=calm, you=calm
"The Silvermane Wolf King," she says roughly to the newcomers. "It's stronger than any elder you've ever bowed to. At the Three Stones it bit my brother in half, and then it sat down beside him and watched the sun set." Hatred burns in her one eye. "I'll have its head, or I'll lie down next to my brother." # mood: 0=angry, you=surprise
+ [Buy a round for the fire and listen]
    ~ money(-5)
    The wine goes round, and the hunters begin to talk. The Silvermane sleeps where three standing stones lean together, and this year serpents have been seen far away from the marsh. "Something's driving them out," mutters an old trapper, and he moves closer to the fire. # mood: 0=cold, you=think
    ~ rumour("Baishou hunters say that the Silvermane Wolf King sleeps where three standing stones lean together.")
    -> END
+ {not spring} [Ask Ma Ju about the hidden Spirit Spring]
    Her hand goes to her knife. "Who told you about that?" Then she takes the hand away again. "Fine. The spring only wakes if you feed it a beast core at new moon. Thirty spirit stones, and I'll draw you the way." # mood: 0=threat, you=doubt
    + + {stones >= 30} [Pay her thirty spirit stones]
        ~ money(-30)
        ~ spring_flow(60)
        She draws the map with charcoal on a piece of hide. Three nights later you stand before a black pool among the roots, and you let the beast core fall into it. The water begins to glow, and spirit qi streams into your face! It will flow for two months. # mood: 0=calm, you=awe
        ~ log("Woke the Spirit Spring in Baishou Forest with a beast core, using Ma Ju's map.")
        -> END
    + + {stones < 30} [§lock:You need 30 spirit stones§Pay her thirty spirit stones] -> END
    + + [Thank her and keep your spirit stones]
        "Your choice," she says. "But don't go looking for it alone, young one. We buried two last year who tried." # mood: 0=sad, you=calm
        -> END
+ {spring} [§lock:The Spirit Spring is already running§Ask Ma Ju about the hidden Spirit Spring] -> END
+ {attr("charm") >= 20 and not spring} [Win Ma Ju over (Charm 20)]
    You tell them how a hawk stole the hat of a Qingxu elder, and how the elder chased it through three villages with his sword drawn. The whole camp roars with laughter, and for a moment the hatred leaves Ma Ju's face. # mood: 0=laugh, you=joy
    "Here," she says, and she pushes a map into your hand. "No charge. Feed the spring a beast core at new moon." You do as she says, and the black pool among the roots begins to shine. # mood: 0=smile, you=joy
    ~ spring_flow(60)
    ~ log("Woke the Spirit Spring with Ma Ju's map, paid for with a story.")
    -> END
+ {attr("charm") < 20 and not spring} [§lock:Charm 20§Win Ma Ju over] -> END
+ [Sit apart and sharpen your sword]
    A young hunter beats his chest and swears that he will strangle the Wolf King with his bare hands. Then a long howl comes out of the forest, and in one jump he is behind Ma Ju's back, white with fear. # mood: 0=surprise, you=smile
    She does not laugh at him. "Twelve like him came here in spring," she says. "Three went home." # mood: 0=sad, you=think
    -> END
