// M1b.2c 2.5: the Xuesha raids 血煞宗劫掠 (DESIGN/15 §6, names in DESIGN/16). Every 3–5 years for 3 months.
// raid_village: Willow Ferry and Qinghe Outskirts (defend it; a Xuesha disciple may lead the raid instead).
// raid_road: slavers on the Qinghe roads. raid_captives: the cages at Puppet Village.

=== raid_village ===
# id: raid_village
# title: Red Robes at the Village
# trigger: enter
# region: qinghe
# weight: 60
# cond: raid_village()
# cooldown: 20
# cg: ev_raid_village
# kind: world
Smoke on the horizon, and the smell of it on the wind before you see the roofs. Red-robed cultivators of the Xuesha Sect are walking through {location == "willow_ferry": Willow Ferry|Qinghe Outskirts} with ropes over their shoulders, choosing.
A Qingxu patrol disciple and a handful of villagers with fishing spears hold the square. They will not hold it long.
{xuesha: One of the red robes sees the blood-sigil at your belt and grins. "{male: Senior Brother {surname}!|Senior Sister {surname}!} The elders want thirty heads from this one. Help us, or stand aside."}
+ [Stand with the villagers]
    You step into the square between the ropes and the spears. # fight: raid_raiders
    {won:
        The last red robe runs for the marsh road, trailing blood and swearing that the sect will remember your face. The villagers cut the ropes off their neighbours.
        ~ temp saved = raid_defend(won)
        {saved}
        ~ money(40)
        ~ dao(0.03)
        {xuesha:
            ~ infamy(5)
            Word will reach the Xuesha elders that one of their own drew on the sect.
        }
    - else:
        You are thrown against a wall, and when the ringing stops the square is full of red robes. You get away, but the village does not.
        ~ injure(20)
    }
    -> END
+ {xuesha and dark} [Lead the raid]
    You draw on the patrol disciple instead, and the red robes cheer. # fight: raid_defenders
    {won:
        By evening the ropes are full. The village burns behind you as you walk the captives toward the marsh, and one of them is yours to keep.
        ~ temp paid = raid_lead(won)
        {paid}
    - else:
        The Qingxu disciple is better than he looked. You limp back to the marsh with nothing but a cut across the ribs.
        ~ injure(15)
    }
    -> END
+ {not xuesha} [Stay out of it]
    You keep to the edge of the fields. Behind you a bell rings and rings, and then stops.
    ~ dao(-0.03)
    -> END
+ {xuesha} [Stand aside]
    "{male: Suit yourself, senior brother.|Suit yourself, senior sister.}" The ropes go on filling.
    -> END

=== raid_road ===
# id: raid_road
# title: Slavers on the Road
# trigger: travel
# region: qinghe
# weight: 25
# cond: raid and sect != "Xuesha Sect"
# cooldown: 30
# cg: ev_raid_road
# kind: world
A net drops out of a pine tree, and you cut through it a breath before it closes. Three Xuesha raiders step onto the road. Behind them, a cart with a cage on it, and faces in the cage.
"A cultivator!" says the one with the net. "Worth ten mortals. Come quietly."
+ [Fight]
    You do not come quietly. # fight: raid_road
    {won:
        You break the cage lock with your heel. The captives scatter into the fields without a word, except one old woman who presses a pouch of copper and two spirit stones into your hands.
        ~ money(25)
        ~ dao(0.02)
        ~ log("Freed a cart of captives from the Xuesha raiders on the Qinghe road.")
    - else:
        You come to on the road, alone, with a net-burn across your face. The cart is gone, and so is your pouch.
        ~ injure(12)
        ~ money(-20)
    }
    -> END
+ {attr("divine_sense") >= 22} [Slip past through the gap in their net formation (Divine Sense 22)]
    Their formation has a gap where the youngest raider stands, and he is watching the cage, not you. You are past them before the net falls.
    -> END
+ {attr("divine_sense") < 22} [§lock:Divine Sense 22§Slip past them] -> END
+ {talent("tyrant")} [Let the Tyrant Body's pressure roll off you (Tyrant Body)]
    ~ temp cowed = intimidate("tyrant")
    {cowed:
        The slaver drops his net. "Not this one," he says to the others, very quietly. While they back away you break the cage lock and the captives run.
        ~ dao(0.02)
        -> END
    - else:
        "A big one!" the slaver laughs, and swings the net. # fight: raid_road
        -> raid_road_after
    }
+ {talent("fiend_eye")} [Turn the Fiend Eye on them (Fiend Eye)]
    ~ temp feared = intimidate("fiend")
    {feared:
        Three red robes look into your eye and see something even the Xuesha elders fear. They run, and leave the cart.
        -> END
    - else:
        "Demonic trickery," the slaver spits. "The elders will pay double." # fight: raid_road
        -> raid_road_after
    }
+ {stones >= 30} [Throw them 30 spirit stones and keep walking]
    ~ money(-30)
    The leader catches the pouch and laughs. "Cultivators are always so reasonable." The cage creaks on toward the marsh.
    ~ dao(-0.02)
    -> END

=== raid_road_after ===
{won:
    You break the cage lock with your heel and the captives scatter into the fields.
    ~ money(15)
- else:
    You come to on the road with a net-burn across your face, and the cart is gone.
    ~ injure(12)
    ~ money(-20)
}
-> END

=== raid_captives ===
# id: raid_captives
# title: The Cages of Puppet Village
# trigger: enter
# location: puppet_village
# weight: 50
# cond: raid
# cooldown: 60
# cg: ev_raid_cages
# kind: dark
The raid season has filled Puppet Village's square with cages. A flesh broker in an oiled apron walks between them with a price board, and the people inside watch him the way a field watches the sky.
"Fresh from the Qinghe villages," he says. "Mortals for the altar, a few cultivators for the discerning. Strong roots on some of them, if you have a knife."
+ {stones >= 80} [Ransom a family and send them home (80 spirit stones)]
    ~ money(-80)
    The broker shrugs and unlocks one cage. A man, a woman and their grown son bow until their foreheads touch the mud, then run for the south road.
    ~ dao(0.05)
    ~ log("Ransomed a captive family at Puppet Village.")
    -> END
+ {stones < 80} [§lock:You need 80 spirit stones§Ransom a family] -> END
+ [Break the cages]
    You put your fist through the first lock, and the broker's men come running. # fight: raid_cages
    {won:
        The cages stand open and the square empties fast. The broker is crawling toward the puppet hall; let him.
        ~ infamy(-3)
        ~ dao(0.06)
        ~ log("Broke the captives' cages at Puppet Village.")
    - else:
        They throw you out of the village gate, bleeding, to great laughter.
        ~ injure(15)
    }
    -> END
+ {dark and stones >= 120} [Buy a captive cultivator (120 spirit stones)]
    ~ temp ok = buy_captive()
    {ok: The broker loops a binding cord around the wrists of an outer disciple from some minor sect and puts the end of it in your hand. "Strong roots," he says again, and winks.}
    -> END
+ {dark and stones < 120} [§lock:You need 120 spirit stones§Buy a captive cultivator] -> END
+ [Walk on]
    -> END
