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
A blue light shines between the trees at the edge of Baishou Forest. You push the branches aside, and your breath stops. # mood: you=joy
A spirit herb! Seven leaves with silver veins. It must be a hundred years old!
«With this I save months of bitter cultivation!»
Then you see the white fur around it. A wolf king lies asleep in the moss, with two younger wolves beside it. # mood: you=fear
Such a beast is as strong as a cultivator at {foe("herb_guardian")}.
Fortune is found in danger. So is death.
+ [§fate:a twig is waiting under the moss§Creep in and take the herb]
    ~ temp quiet = chance(0.45 + ladder * 0.03)
    {quiet:
        One step. Another step. The warm breath of the wolf king touches your hand while your fingers close around the stem. # mood: you=fear
        Its ear moves! Your heart almost stops.
        Then it sighs deeply and sleeps on.
        -> herb_guardian_prize
    - else:
        Crack! A twig breaks under your foot. # mood: you=shock
        Three pairs of yellow eyes open at the same moment. # fight: herb_guardian # mood: you=resolve
        {won:
            The last wolf falls, and the forest is silent again. You wipe the blood from your face and kneel down in front of the blue light. # mood: you=relief
            -> herb_guardian_prize
        - else:
            You run for your life, with hot breath at your back. At the edge of the hollow the wolves stop. # mood: you=terror
            They have protected what is theirs. You have not even a leaf.
            -> END
        }
    }
+ {talent("dragon_bone")} [Walk in, and let them smell the dragon (True Dragon Bone)]
    The wolf king wakes and shows its teeth. Then it smells the dragon. # mood: you=proud
    The king of this forest lowers its head before you and leads its pack away without a sound.
    -> herb_guardian_prize
+ {talent("ethereal")} [Send your soul in first, to learn how deeply they sleep (Ethereal Soul Body)]
    Your soul floats over the hollow like mist. Here a dry twig, there a light sleeper. # mood: you=closed
    When you open your eyes, you know exactly where to put your feet.
    -> herb_guardian_prize
+ [§fate:three wolves, one herb§Challenge the wolves openly]
    «I am a cultivator, not a thief!» # mood: you=resolve
    You step into the clearing and release your Qi. The wolf king jumps up with a howl that shakes the trees. # fight: herb_guardian # mood: you=resolve
    {won:
        -> herb_guardian_prize
    - else:
        You drag yourself away, bleeding from three wounds. Behind you the blue light is still shining. # mood: you=pain
        «Wait for me. I will come back stronger!»
        -> END
    }
+ [Leave the herb to the forest]
    No herb is worth your life today. You go back step by step, until the blue light has disappeared behind the trees. # mood: you=calm
    -> END

=== herb_guardian_prize ===
You pull the herb out of the moss with all its roots. Its cold scent fills your lungs. # mood: you=resolve
«People have been murdered for less. Decide, and quickly!»
+ [Swallow it raw]
    Icy Qi floods your meridians, and you cry out in pain! # mood: you=pain
    Then the cold turns into warmth and sinks into your dantian. You clench your fist. So much stronger!
    ~ insight(0.25)
    ~ log("Ate a seven-leaf spirit herb raw in Baishou Forest.")
    -> END
+ [Keep it to sell]
    That same evening a dealer at the Hunters' Camp unwraps the cloth, and his hands begin to shake. # mood: you=cold
    "S-seven leaves?" He counts forty-five spirit stones into your hand, before you can change your mind.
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
The hunters of the camp sit around one great fire, and every one of them has scars. The best of them is Ma Ju, a huntress of thirty-nine with a patch over one eye. # mood: 0=calm, you=calm
When she speaks, the others put down their cups.
"The Silvermane Wolf King," she says roughly to the newcomers. "It's stronger than any elder you've ever bowed to!" # mood: 0=angry, you=surprise
"At the Three Stones it bit my brother in half. Then it sat down beside him and watched the sun set." Hatred burns in her one eye. "I'll have its head, or I'll lie down next to him!"
+ [Buy a round for the fire and listen]
    ~ money(-5)
    The wine goes round, and tongues grow loose. The Silvermane sleeps where three standing stones lean together. And this year serpents have been seen far away from the marsh. # mood: 0=cold, you=think
    "Something's driving them out," mutters an old trapper, and he moves closer to the fire.
    ~ rumour("Baishou hunters say that the Silvermane Wolf King sleeps where three standing stones lean together.")
    -> END
+ {not spring} [Ask Ma Ju about the hidden Spirit Spring]
    Her hand goes to her knife. "Who told you about that?" # mood: 0=threat, you=doubt
    Then she takes the hand away again. "Fine. The spring only wakes if you feed it a beast core at new moon. Thirty spirit stones, and I'll draw you the way."
    + + {stones >= 30} [Pay her thirty spirit stones]
        ~ money(-30)
        ~ spring_flow(60)
        She draws the map with charcoal on a piece of hide. Three nights later you stand before a black pool among the roots and let the beast core fall. # mood: 0=calm, you=awe
        The water begins to glow. Spirit qi streams into your face! It will flow for two whole months.
        ~ log("Woke the Spirit Spring in Baishou Forest with a beast core, using Ma Ju's map.")
        -> END
    + + {stones < 30} [§lock:You need 30 spirit stones§Pay her thirty spirit stones] -> END
    + + [Thank her and keep your spirit stones]
        "Your choice," she says. "But don't go looking for it alone, young one. We buried two last year who tried." # mood: 0=sad, you=calm
        -> END
+ {spring} [§lock:The Spirit Spring is already running§Ask Ma Ju about the hidden Spirit Spring] -> END
+ {attr("charm") >= 20 and not spring} [Win Ma Ju over (Charm 20)]
    You tell them how a hawk stole the hat of a Qingxu elder, and how the elder chased it through three villages with his sword drawn. # mood: 0=laugh, you=joy
    The whole camp roars with laughter! For a moment even Ma Ju forgets her hatred.
    "Here!" She pushes a map into your hand. "No charge. Feed the spring a beast core at new moon." # mood: 0=smile, you=joy
    You do as she says, and the black pool among the roots begins to shine.
    ~ spring_flow(60)
    ~ log("Woke the Spirit Spring with Ma Ju's map, paid for with a story.")
    -> END
+ {attr("charm") < 20 and not spring} [§lock:Charm 20§Win Ma Ju over] -> END
+ [Sit apart and sharpen your sword]
    "I'll strangle that wolf with my bare hands!" shouts a young hunter, and he beats his chest. # mood: 0=surprise, you=smile
    A long howl comes out of the forest. In one jump he is behind Ma Ju's back, white as paper.
    She does not laugh at him. "Twelve like him came here in spring," she says. "Three went home." # mood: 0=sad, you=think
    -> END
