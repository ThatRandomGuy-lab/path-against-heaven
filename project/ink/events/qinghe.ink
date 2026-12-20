// Qinghe Kingdom (清河国): the mortal river kingdom.

=== ferry_toll ===
# id: ferry_toll
# title: The Ferryman's Toll
# trigger: travel
# location: willow_ferry
# weight: 10
# cooldown: 720
# cg: ev_ferry_toll
# kind: place
Mist lies on the river like spilled rice water. The ferryman at Willow Ferry is older than his boat, and his boat is older than the kingdom.
"Three stones to cross, young immortal," he says, not looking up from the rope he is splicing. "The river does not care how strong you are. Neither do I."
+ {stones >= 3} [Pay the three spirit stones]
    ~ money(-3)
    He pockets the stones without counting them. Halfway across, he speaks to the water rather than to you.
    "The beasts in Baishou have been restless. My grandson saw a wolf the size of an ox drinking at the north bank." He spits. "When the forest moves, the ferry gets busy. Busy with the dead."
    ~ rumour("The Willow Ferry ferryman says Baishou's beasts grow restless; one wolf drank at the river like an ox.")
    -> END
+ {stones < 3} [§lock:You have fewer than 3 spirit stones§Pay the three spirit stones] -> END
+ {ladder >= 5} [Let your qi rise, and let him see what you are]
    The air around you tightens. The splicing rope goes still in his hands.
    For a long moment the old man looks at you, then he laughs, a dry sound like reeds.
    "Fine. Fine. Sit at the front where the spray is worst, Immortal. Free passage for the brave." He poles you across himself, humming an old Qinghe tune about a fox who married a magistrate.
    ~ dao(-0.01)
    -> END
+ {ladder < 5} [§lock:Your qi is too thin to impress anyone (Qi Condensation 5)§Let your qi rise, and let him see what you are] -> END
+ [Mend his nets instead of paying]
    You spend the morning with your hands in cold river water, untangling knots a mortal would curse at. The ferryman watches you work with something close to respect.
    ~ wait(1)
    ~ dao(0.02)
    "Hands that do not mind work," he says when you finish. "Rare in your kind. Cross for free, and come back when your sect forgets to feed you."
    -> END

=== village_boars ===
# id: village_boars
# title: Boars in the Fields
# trigger: enter
# location: willow_ferry
# weight: 8
# cond: not tide
# cooldown: 540
# cg: ev_village_boars
# kind: fight
The headman of Willow Ferry meets you at the gate with his hat in his hands and mud to his knees.
"Immortal, please. Two iron-hide boars came down from the hills. They have torn up the millet and gored Old Wu's ox. Our spears bend on them."
He glances at the sword at your hip, then at his own empty hands. "We can pay twenty-five stones. It is all the village has."
+ [Hunt the boars]
    You follow the trail of uprooted millet to the riverbank. The boars are waiting for you, bristles raised like iron needles. # fight: village_boars
    {won:
        The second boar falls into the irrigation ditch with a sound like a dropped cart. Children who were told to stay indoors cheer from the rooftops.
        The headman presses a cloth bundle of stones into your hands and bows until his forehead nearly touches the mud.
        ~ money(25)
        ~ setflag("ferry_friend")
        ~ log("Killed two iron-hide boars that were ravaging Willow Ferry's fields.")
    - else:
        The boars drive you back to the river. By the time you can stand straight again, they have gone back to the hills, and the millet is gone with them.
        The headman says nothing. That is worse than anything he could have said.
    }
    -> END
+ [Refuse: mortals must learn to guard their own fields]
    The headman bows again, more stiffly this time, and walks back toward the fields. Behind you, someone spits.
    ~ dao(-0.02)
    -> END

=== tide_ferry ===
# id: tide_ferry
# title: The Defence of Willow Ferry
# trigger: enter
# location: willow_ferry
# weight: 40
# cond: tide
# cooldown: 120
# cg: ev_tide_ferry
# kind: world
Willow Ferry has become a fortress made of carts and fishing boats. Smoke rises from the north bank, where the Baishou Beast Tide has already eaten two hamlets.
The headman is on the barricade with a fishing spear. When he sees you, his face breaks open with relief.
{flag("ferry_friend"): "The boar-hunter! Heaven still remembers us." | "Immortal, the beasts come at dusk. Whatever your sect pays you, we will pay more. Please."}
+ [Hold the barricade at dusk]
    Dusk comes red. The first wolves reach the carts before the last light leaves the river, and behind them come boars, and above them a thunder hawk screaming like tearing silk. # fight: tide
    {won:
        By midnight the riverbank is quiet except for the frogs. The villagers drag carcasses into the shallows and count their living, and the count is good.
        The headman pours you the village's only jar of plum wine. "We will tell our grandchildren about this night," he says, "and we will get your name wrong, but we will tell it."
        ~ defend_ferry()
        ~ money(60)
        ~ insight(0.15)
        ~ log("Held the barricade at Willow Ferry against the Baishou Beast Tide.")
    - else:
        The barricade breaks. You fight your way out along the river with a child under one arm and blood in your eyes. Willow Ferry will burn tonight, but some of it will live.
        ~ injure(30)
        ~ log("Fought for Willow Ferry during the Beast Tide, and could not hold it.")
    }
    -> END
+ [Leave. The tide is not your concern]
    You take the south road. Behind you, the ferry bell rings and rings, and then it stops.
    ~ dao(-0.04)
    -> END

=== black_seed ===
# id: black_seed
# title: The Black Seed Stirs
# trigger: rest
# cond: origin == mortal
# weight: 12
# cooldown: 720
# cg: ev_black_seed
# kind: fortune
You dream of a mountain made of nine steps, each step a sect, each sect a ruin. At the top, a man in black robes stands with his back to you, and his voice comes from inside your own chest.
"Again you are small," he says. "Again you are slow. Good. Slow roots go deep."
The black seed in your dantian turns once, like a sleeper rolling over.
+ [Reach for the man in black]
    You climb. Every step tears something in your meridians, and every tear fills with cold, dark qi. When you wake, your sheets are soaked through, and your cultivation has moved.
    ~ insight(0.2)
    ~ injure(15)
    ~ log("Dreamed of the nine-stepped mountain. The black seed answered.")
    -> END
+ [Turn away from him]
    You turn your back on the mountain. The dream lets you go gently, almost fondly, as if it has all the time in the world.
    You wake rested and clear-headed.
    ~ dao(0.03)
    -> END
