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
Where an old oak has split in two, a hollow full of moss glows faintly blue. A spirit herb grows there with seven leaves, each leaf veined with silver. Even from here you can smell it, cold and green like snowmelt.
Curled around the hollow, nose on its paws, sleeps the wolf king of this pack. Its ribs rise and fall. Two younger wolves doze a little further off.
+ [§fate:a twig is waiting under the moss§Creep in and take the herb]
    ~ temp quiet = chance(0.45 + ladder * 0.03)
    {quiet:
        You move the way Qingxu servant disciples move past sleeping elders: weight on the outside of the foot, breath held in the belly. Your fingers close around the stem. The wolf king's ear twitches, and then it sighs and sleeps on.
        -> herb_guardian_prize
    - else:
        A twig cracks like a firecracker. Three pairs of yellow eyes open at once. # fight: herb_guardian
        {won:
            When the last wolf is still, the herb is still glowing in its hollow, untouched, as though nothing happened.
            -> herb_guardian_prize
        - else:
            You run. The wolves let you go once you leave their hollow; the herb was never theirs to give anyway.
            -> END
        }
    }
+ {talent("dragon_bone")} [Walk in and let them smell the dragon (True Dragon Bone)]
    The wolf king wakes as you step into the clearing. It looks at you for a long moment, then gets up, stretches, and leads its pack away into the ferns without a sound.
    -> herb_guardian_prize
+ {talent("ethereal")} [Send your soul in first, to learn how deeply they sleep (Ethereal Soul Body)]
    Your soul drifts over the hollow like mist. The wolf king dreams of running; the young ones dream of nothing at all. You know exactly where to put each foot.
    -> herb_guardian_prize
+ [§fate:three wolves, one herb§Challenge the wolves openly]
    You step into the clearing and let your Qi flare. The wolf king is on its feet before you finish the breath. # fight: herb_guardian
    {won:
        -> herb_guardian_prize
    - else:
        You retreat into the trees, bleeding. The herb glows behind you like a lantern in a window you cannot reach.
        -> END
    }
+ [Leave the herb to the forest]
    Some fortunes are bait. You leave the hollow behind, and the wolves never wake.
    -> END

=== herb_guardian_prize ===
The herb comes out of the moss with a sound like a sigh.
+ [Swallow it raw]
    Cold Qi floods your meridians, so sharp it is almost pain, then warm, then simply yours.
    ~ insight(0.25)
    ~ log("Ate a seven-leaf spirit herb raw in Baishou Forest.")
    -> END
+ [Keep it to sell]
    You wrap it in a wet cloth. The Hunters' Camp will pay well, and the Wanbao alchemists better.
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
The Hunters' Camp has no tavern, only a long fire, a cauldron of something with antlers in it, and a dozen men and women who smell of blood and pine resin.
A one-eyed huntress named Ma Ju is telling the newcomers about the Wolf King. "Silver mane, eyes like moons. Bit my brother in half at the Three Stones and then sat down to watch the sunset."
+ [Buy a round for the fire and listen]
    ~ money(-5)
    The wine loosens every tongue. You learn that the Silvermane sleeps where three standing stones lean together, that boars avoid the eastern hills before rain, and that serpents have been seen far from the marsh this year.
    ~ rumour("Baishou hunters say the Silvermane Wolf King dens where three standing stones lean together.")
    -> END
+ {not spring} [Ask Ma Ju about the hidden Spirit Spring]
    Her single eye narrows. "Who told you that?" Then she laughs. "Fine. The spring wakes if you feed it a beast core at the new moon. Thirty spirit stones and I'll draw you the way, and tell you which night."
    + + {stones >= 30} [Pay her thirty spirit stones]
        ~ money(-30)
        ~ spring_flow(60)
        Her map is drawn in charcoal on a scrap of hide. Three nights later, you stand at a cold pool among the roots, drop the beast core into the water, and watch it begin to glow. The Spirit Spring runs with Qi. It will not last long.
        ~ log("Woke the Spirit Spring in Baishou Forest with a beast core, using Ma Ju's map.")
        -> END
    + + {stones < 30} [§lock:You need 30 spirit stones§Pay her thirty stones] -> END
    + + [Thank her and keep your spirit stones]
        "Suit yourself." She turns back to the fire. "The spring doesn't care who's poor."
        -> END
+ {spring} [§lock:The Spirit Spring is already running§Ask Ma Ju about the hidden Spirit Spring] -> END
+ {attr("charm") >= 20 and not spring} [Win Ma Ju over (Charm 20)]
    You trade her a story about a hawk that stole a Qingxu elder's hat, and she laughs until her eye waters. "For that, the map's free. Feed the spring a core at the new moon."
    ~ spring_flow(60)
    ~ log("Woke the Spirit Spring with Ma Ju's map, paid for with a story.")
    -> END
+ {attr("charm") < 20 and not spring} [§lock:Charm 20§Win Ma Ju over] -> END
+ [Sit apart and sharpen your sword]
    You listen without joining in. Somewhere in the stories is the shape of the forest: where the dangerous things sleep, where the fools die.
    -> END
