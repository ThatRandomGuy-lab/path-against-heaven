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
Smoke hangs over the roofs of {location == "willow_ferry": Willow Ferry|Qinghe Outskirts}. Red-robed cultivators of the Xuesha Sect go from house to house with ropes over their shoulders, and they choose the people they want. # mood: 0=calm, you=angry
In the square stands a single patrol disciple of the Qingxu Sect with a dozen villagers, who have only fishing spears. "The Qingxu Sect does not leave you!" he shouts hoarsely, but everybody can see that he will be dead before nightfall. # mood: 0=rage, you=resolve
{xuesha: One of the red robes sees the blood sigil at your belt, and he grins. "{male:Senior Brother {surname}!|Senior Sister {surname}!} The elders want thirty heads from this village. Help your own blood, or stand aside!"}
+ [Stand with the villagers]
    You step into the square between the ropes and the spears, and the red robes laugh. # fight: raid_raiders # mood: 0=fear, you=resolve
    {won:
        "The Xuesha Sect will remember your face!" screams the last raider as he flees towards the marsh. The villagers cut the ropes from their neighbours, and they press forty spirit stones into your hand, everything that they own together. # mood: 0=moved, you=relief
        ~ temp saved = raid_defend(won)
        {saved}
        ~ money(40)
        ~ dao(0.03)
        {xuesha:
            ~ infamy(5)
            But you have fought against your own blood, and among the Xuesha there is no greater crime. The elders will hear of it. # mood: 0=relief, you=think
        }
    - else:
        You are thrown against a wall, and the world turns black. When you can see again, the square is full of red robes. You escape into the reeds, but the village does not. # mood: 0=sad, you=hurt
        ~ injure(20)
    }
    -> END
+ {xuesha and dark} [Lead the raid]
    You turn your weapon against the patrol disciple, and the red robes cheer. He looks at you with contempt and lifts his sword. # fight: raid_defenders # mood: 0=sneer, you=cold
    {won:
        By evening no rope is left empty. The village burns behind you while you lead the captives to the marsh, and nobody curses you. They only look at your back. One of them belongs to you now. # mood: 0=hollow, you=cold
        ~ temp paid = raid_lead(won)
        {paid}
    - else:
        The Qingxu disciple is better than he looked, and he has something to fight for. You limp back to the marsh with a deep cut across your ribs. # mood: 0=angry, you=hurt
        ~ injure(15)
    }
    -> END
+ {not xuesha} [Stay out of it]
    You stay at the edge of the fields. Behind you the village bell rings and rings, and then it stops in the middle of a stroke. The silence follows you for the whole day. # mood: 0=calm, you=sad
    ~ dao(-0.03)
    -> END
+ {xuesha} [Stand aside]
    "As you wish, {male:Senior Brother|Senior Sister}," he says, and he is disappointed. The patrol disciple looks at you once before they reach him. # mood: 0=sad, you=cold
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
A net drops out of a pine tree, and you cut through it one breath before it closes around you. Three Xuesha raiders step onto the road. Behind them stands a cart with a cage on it, and five pale faces look out between the bars. # mood: 0=threat, 1=sneer, you=surprise
"That one's a cultivator!" says the raider with the second net, and greed shines in his eyes. "Worth ten mortals! Come quietly, and we won't hurt you." "Please don't leave us here," whispers somebody in the cage. # mood: 0=greedy, 1=calm, you=cold
+ [Fight for the people in the cage]
    "Then we'll do it the hard way," says the raider, and he swings his net. # fight: raid_road # mood: 0=threat, 1=sneer, you=resolve
    {won:
        You break the lock of the cage with your heel, and the captives run into the fields. One woman comes back, kneels down before you, and then she runs too. In the raiders' purse lie twenty-five spirit stones, five for each of them. # mood: 0=fear, 1=fear, you=relief
        ~ money(25)
        ~ dao(0.02)
        ~ log("Freed a cart of captives from the Xuesha raiders on the Qinghe road.")
    - else:
        You wake up alone on the road, with the marks of the net burnt into your face. The cart is gone, and so is your purse. # mood: 0=calm, 1=calm, you=hurt
        ~ injure(12)
        ~ money(-20)
    }
    -> END
+ {attr("divine_sense") >= 22} [Slip through the gap in their net formation (Divine Sense 22)]
    Their formation has one gap, where the youngest raider stands. He is watching the cage, and he looks ashamed. You are past them before the second net falls, but the voice from the cage stays in your ears. # mood: 0=shame, 1=angry, you=sad
    -> END
+ {attr("divine_sense") < 22} [§lock:Divine Sense 22§Slip through the gap in their net formation] -> END
+ {talent("tyrant")} [Let the Tyrant Body's pressure fall on them (Tyrant Body)]
    ~ temp cowed = intimidate("tyrant")
    {cowed:
        The ground trembles under your foot. The net falls out of the raider's hand, and his knees begin to bend. "Not this one," he whispers to the others. While they run, you break the lock of the cage, and the captives are free. # mood: 0=terror, 1=fear, you=threat
        ~ dao(0.02)
        -> END
    - else:
        "This one is as strong as an ox!" laughs the raider, and he swings the net. # fight: raid_road # mood: 0=laugh, 1=joy, you=angry
        -> raid_road_after
    }
+ {talent("fiend_eye")} [Turn the Fiend Eye on them (Fiend Eye)]
    ~ temp feared = intimidate("fiend")
    {feared:
        Three red robes look into your eye, and they see something there that even the elders of the Xuesha Sect fear. The blood leaves their faces. They run, and they leave the cart to you. # mood: 0=terror, 1=terror, you=threat
        -> END
    - else:
        "Demonic trickery," says the raider, and he spits. "The elders will pay double for an eye like that." # fight: raid_road # mood: 0=sneer, 1=angry, you=cold
        -> raid_road_after
    }
+ {stones >= 30} [Throw them 30 spirit stones and keep walking]
    ~ money(-30)
    The raider catches the purse and laughs. "Cultivators are always so reasonable!" The cart rolls on towards the marsh. Nobody in the cage calls after you, and you walk faster. # mood: 0=laugh, 1=sneer, you=shame
    ~ dao(-0.02)
    -> END

=== raid_road_after ===
{won:
    You break the lock of the cage with your heel, and the captives run into the fields. In the raiders' purse lie fifteen spirit stones. # mood: 0=calm, 1=calm, you=relief
    ~ money(15)
- else:
    You wake up on the road with the marks of the net burnt into your face, and the cart is gone. # mood: 0=calm, 1=calm, you=hurt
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
It is the season of the raids, and the square of Puppet Village is full of cages. The people inside no longer cry. A flesh broker in an oiled apron walks between them with a board of prices. # mood: 0=calm, you=sad
"They are fresh from the Qinghe villages!" he calls proudly. "I have mortals for the altar, and a few cultivators for guests who can pay. Some of them have strong roots, if you own a sharp knife!" Anger rises in your throat. # mood: 0=proud, you=angry
+ {stones >= 80} [Ransom a family and send them home (80 spirit stones)]
    ~ money(-80)
    The broker counts the spirit stones twice and unlocks one cage. A man, a woman and their grown son bow until their foreheads touch the mud. "We will burn incense for you every morning, benefactor," says the man with a breaking voice. They run for the south road, and the other cages stay closed. # mood: 0=greedy, you=sad
    ~ dao(0.05)
    ~ log("Ransomed a captive family at Puppet Village.")
    -> END
+ {stones < 80} [§lock:You need 80 spirit stones§Ransom a family] -> END
+ [Break the cages]
    The first lock bursts under your fist, and the broker's men come running from all sides. # fight: raid_cages # mood: 0=shock, you=rage
    {won:
        The cages stand open, and within ten breaths the square is empty. "The Xuesha Sect has already paid for them!" whimpers the broker from the mud. "They will ask me for your name!" # mood: 0=fear, you=resolve
        ~ infamy(-3)
        ~ dao(0.06)
        ~ log("Broke the captives' cages at Puppet Village.")
    - else:
        They throw you out of the village gate, and they laugh while you lie bleeding in the mud. # mood: 0=laugh, you=pain
        ~ injure(15)
    }
    -> END
+ {dark and stones >= 120} [Buy a captive cultivator (120 spirit stones)]
    ~ temp ok = buy_captive()
    {ok: The broker ties a binding cord around the wrists of an outer disciple from some small sect and puts the end of it into your hand. "Strong roots, as I promised," he says. The captive does not look at you.}
    -> END
+ {dark and stones < 120} [§lock:You need 120 spirit stones§Buy a captive cultivator] -> END
+ [Walk on]
    "Come back before the new moon!" the broker calls after you. "Whatever is left then goes to the altar!" # mood: 0=sneer, you=bitter
    -> END
