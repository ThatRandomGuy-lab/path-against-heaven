// Qinghe Kingdom (清河国): the mortal river kingdom.

=== ferry_toll ===
# id: ferry_toll
# title: The Ferryman of Willow Ferry
# trigger: travel
# location: willow_ferry
# weight: 10
# cooldown: 720
# cg: ev_ferry_toll
# kind: place
In the early morning, thick fog lies on the river. The ferryman is seventy-four years old, a mortal without a thread of Qi. When he sees that you are a cultivator, he bows deeply, but he does not step aside. # mood: 0=calm, you=think
"Three spirit stones to cross, young Immortal," he says hoarsely. His hands tremble, but he looks you in the eye. "A prince pays the same. If this old man works for nothing, my grandson goes hungry." # mood: 0=fear, you=surprise
+ {stones >= 3} [§fate:he speaks to the water when he is paid§Pay the three spirit stones]
    ~ money(-3)
    In the middle of the river he stops rowing. Fear appears in his old eyes, and he looks at the dark water, not at you. # mood: 0=fear, you=doubt
    "The beasts of Baishou are restless," he says in a low voice. "My grandson saw a wolf on the north bank, as big as an ox, and it did not fear our fire. The last time that happened, we pulled the dead out of this river for nine days." # mood: 0=sad, you=think
    ~ rumour("The ferryman at Willow Ferry says that the beasts of Baishou Forest are restless. A wolf as big as an ox drank at the north bank and did not fear the fire.")
    -> END
+ {stones < 3} [§lock:You need 3 spirit stones§Pay the three spirit stones] -> END
+ {ladder >= 5} [Release your Qi, and let him see who is standing before him]
    You release your Qi. The fog is thrown back on all sides, and the old man's knees bend as if a mountain lay on his shoulders. The blood leaves his face. # mood: 0=terror, you=calm
    "This old man had eyes, but he did not see Mount Tai!" he cries. "Please sit down, Immortal! For you it costs nothing!" On the other bank his hands are still shaking. # mood: 0=fear, you=surprise
    ~ dao(-0.01)
    -> END
+ {ladder < 5} [§lock:Your Qi is too thin to impress anyone (Qi Condensation 5)§Release your Qi, and let him see who is standing before him] -> END
+ {attr("charm") >= 20} [Trade him a story for the crossing (Charm 20)]
    You tell him about the fox who married a magistrate and lost every lawsuit against her own husband. The old man laughs until tears run down into his beard. # mood: 0=laugh, you=smile
    "I have not laughed like that since my wife died," he says, and he presses something wrapped in a lotus leaf into your palm. "A Qingxu disciple once paid me with this pill. It would kill a mortal like me, but it can help you." # mood: 0=moved, you=surprise
    ~ give("qi_gathering", 1)
    -> END
+ {attr("charm") < 20} [§lock:Charm 20§Trade him a story for the crossing] -> END
+ [§fate:a day of cold hands, and an old man's respect§Mend his nets instead of paying]
    You sit on the bank and mend his torn nets until evening. The water is so cold that your fingers turn blue, but Qi would burn the old threads, and so you bear it. # mood: 0=surprise, you=cold
    ~ wait(1)
    ~ dao(0.02)
    "For sixty years I have rowed Immortals across this river," he says slowly, and there is respect in his eyes. "You are the first one who ever touched a net. Cross for free, and come back when {sect == "": your purse is empty again|your sect forgets to feed you}." # mood: 0=warm, you=smile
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
The village head of Willow Ferry is waiting for you at the gate, a thin man of fifty-eight with mud up to his knees. "Immortal, please save us!" he cries. "Two iron-hide boars came down from the hills last night. They tore up half of our millet and killed Old Wu's ox, and our spears bend on them!" # mood: 0=fear, you=calm
For a cultivator this is a hunt. For the forty families behind the gate, it means a winter with bread or a winter without. # mood: 0=sad, you=think
He holds out a small cloth bundle, and his ears turn red with shame. "Twenty-five spirit stones. It is all that we have." # mood: 0=shame, you=calm
+ [§fate:a hard fight, and a village that will not forget you§Hunt the boars]
    You follow the broken millet down to the riverbank. The two boars lift their heads, and the bristles on their backs rise like iron needles. Then the ground begins to shake. # fight: village_boars # mood: 0=fear, you=resolve
    {won:
        The second boar falls into the ditch, and the whole village begins to shout. "The Immortal has killed both of them!" "We will eat this winter!" # mood: 0=joy, you=calm
        The village head puts the bundle into your hands and kneels down in the mud. "Willow Ferry has forty roofs," he says with wet eyes. "From today on, you have a home under every one of them." # mood: 0=moved, you=smile
        ~ money(25)
        ~ setflag("ferry_friend")
        ~ log("Killed two iron-hide boars that were destroying the fields of Willow Ferry.")
    - else:
        The boars throw you into the river. When you climb out, bleeding, they have gone, and there is no millet left in the field. # mood: 0=sad, you=hurt
        "We thank the Immortal for trying," says the village head with a grey face. Behind him a woman begins to cry, and your ears burn with shame. # mood: 0=sad, you=shame
    }
    -> END
+ {talent("dragon_bone")} [Let the boars smell the dragon in your bones (True Dragon Bone)]
    You walk into the millet with empty hands. The boars lower their tusks, and then they catch your scent. A dragon! They run for the hills, squealing with terror. # mood: 0=surprise, you=cold
    "They were afraid of the Immortal!" whispers a child on a rooftop. The village head pays you with a deep bow. # mood: 0=awe, you=calm
    ~ money(25)
    ~ setflag("ferry_friend")
    ~ log("Drove two iron-hide boars away from Willow Ferry. They smelled the True Dragon Bone and fled.")
    -> END
+ {attr("divine_sense") >= 20} [§fate:no blood, and the boars never come back§Find them with your divine sense and drive them off without a fight (Divine Sense 20)]
    Your divine sense finds them asleep under the hazel bushes. You drive a needle of Qi into the ground between them, and the earth cracks like thunder. The boars flee up the hill, and they will never come back. # mood: 0=surprise, you=calm
    "The Immortal did not even draw a sword!" says the village head in awe, and he pays you the full price. # mood: 0=awe, you=smile
    ~ money(25)
    ~ setflag("ferry_friend")
    -> END
+ {attr("divine_sense") < 20} [§lock:Divine Sense 20§Find them with your divine sense and drive them off without a fight] -> END
+ [Refuse: mortals must learn to guard their own fields]
    The hope leaves his face. He bows once more, because he does not dare to be angry with a cultivator. "They only come when they want our grain," says a bitter voice behind the gate. # mood: 0=sad, you=shame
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
The evening sky is red, and black smoke rises on the north bank. Every few years the spirit beasts of Baishou Forest come out in their hundreds, mad with hunger. This is the Beast Tide. Yesterday it swallowed two hamlets. # mood: you=surprise
Willow Ferry has only a wall of carts and fishing boats. The village head stands on top of it with a fishing spear. His teeth are chattering with fear, but he has not run away. # mood: you=resolve
{flag("ferry_friend"): "It is the one who fought the boars for us!" he shouts. "Heaven has not forgotten Willow Ferry! Immortal, please stand with us once more!" | "Immortal, the beasts will come at dusk, and there are children here! {sect == "": We cannot pay much, but everything we have is yours.|Whatever your sect gives you for a mission, we will find more.} Please stand with us!"}
+ [§fate:fire on the river, and the ferry stands if you do§Hold the barricade at dusk]
    The last light leaves the river, and the howling begins. The wolves come first, a grey flood with burning eyes. Behind them come the boars, and high above a thunder hawk screams. # fight: tide # mood: you=fear
    {won:
        By midnight the riverbank is quiet. The villagers count their people by torchlight. "All of them," says the village head, and his voice breaks. "They are all alive!" # mood: you=relief
        The whole village kneels before you in the bloody mud. "I will tell my grandchildren about this night," he says, "and they will tell theirs." # mood: you=moved
        ~ defend_ferry()
        ~ money(60)
        ~ insight(0.15)
        ~ log("Held the barricade at Willow Ferry against the Baishou Beast Tide.")
    - else:
        The barricade breaks with a terrible crash. You take a crying child under one arm and cut a way to the boats. From the middle of the river you watch Willow Ferry burn, and half of the boats beside you are empty. # mood: you=sad
        ~ injure(30)
        ~ log("Fought for Willow Ferry during the Beast Tide, and could not hold it.")
    }
    -> END
+ [§fate:a bell that stops ringing§Leave. The tide is not your concern]
    The village head turns pale, but he bows. "Then take the south road, Immortal. It is still open." When it grows dark, the ferry bell begins to ring behind you, fast and wild. It rings for a long time, and then it stops. # mood: you=shame
    ~ dao(-0.04)
    -> END

=== black_seed ===
# id: black_seed
# title: The Nine-Stepped Mountain
# trigger: rest
# weight: 12
# cooldown: 720
# cg: ev_black_seed
# kind: fortune
In the night, the Heaven-Mending Gem grows warm beside your heart and sends you a dream. You are standing before a mountain with nine steps. Once ten thousand disciples lived on it. Now every step is a ruin under a giant moon. # mood: you=surprise
At the top stands the Jiuchong Sovereign, in a white robe and a mask of jade. Your heart pounds. You know the weight of that mask, for in another life it was your own. # mood: you=shock
"So weak," says the Sovereign, and the voice comes out of your own chest, cold and lonely. "Everything that I was is still lying up here. Come and take it, if you can bear it." # mood: you=cold
+ [§fate:power, paid for in pain§Climb the steps and reach for the power]
    You climb. On every step something tears in your meridians, and each time the gem pours cold, pure Qi into the wound. You are screaming when your fingers touch the white robe. # mood: you=pain
    Then you wake with blood on your lips. But your Qi is deeper than it was in the evening. # mood: you=surprise
    ~ insight(0.2)
    ~ injure(15)
    ~ log("Dreamed of the nine-stepped mountain, and climbed it. The gem paid for the pain with power.")
    -> END
+ {attr("dao_heart") >= 22} [§fate:the Sovereign listens to a still heart§Do not climb and do not flee: sit down in stillness (Dao Heart 22)]
    You sit down on the lowest step and breathe until your heart is calm. After a long time you hear the rustle of a robe. The Sovereign has come down all nine steps and sits beside you, and neither of you speaks. # mood: you=calm
    When you wake, your cultivation has moved forward, and nothing in you is torn. # mood: you=relief
    ~ insight(0.12)
    ~ dao(0.02)
    -> END
+ {attr("dao_heart") < 22} [§lock:Dao Heart 22§Do not climb and do not flee: sit down in stillness] -> END
+ {talent("ethereal")} [Let your soul fly up, and see the face behind the mask (Ethereal Soul Body)]
    Your soul rises past the broken palaces like a thread of light, and you lift the mask of jade. It is your own face, as it was at the end of that other life. You have never seen anybody so lonely. # mood: you=moved
    "Not yet," says the Sovereign softly, and takes the mask back. You wake with tears on your cheeks. # mood: you=sad
    ~ insight(0.08)
    ~ setflag("seed_face")
    ~ log("In the dream of the nine-stepped mountain, looked behind the jade mask of the Sovereign. The face was your own.")
    -> END
+ [Turn away from the mountain]
    You turn around and walk away. You expect anger, but the Sovereign only watches you go, and there is something like envy in that silence. When you wake, it is morning, and your heart is at peace. # mood: you=calm
    ~ dao(0.03)
    -> END
