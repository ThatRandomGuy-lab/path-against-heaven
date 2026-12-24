// M1b.3 (DESIGN/19 §4): recruiters visit every home in the first two months; hidden roots come to light; guest elders.
// recommend(loc) gives a Recommendation Letter 荐帖: that sect's examination is open to you for 60 days.
// root_unveil("self") or ("found") tells the sect the truth and returns what changes.

=== recruit_qingxu ===
# id: recruit_qingxu
# title: An Elder in Grey
# trigger: mission
# cg: ev_exam_qingxu
# kind: mission
QINGXU SECT, says the sign at the edge of the square. The oldest of the three great sects, and the poorest. # mood: 0=calm, you=think
Behind a folding table sits an old man in patched grey robes and drinks cheap tea.
"Even his sleeves are mended!" somebody whispers. "Quiet!" hisses his neighbour. "He is at Core Formation! He can hear you from the next village!" # mood: you=surprise
"Seventeen children since sunrise, and two spiritual roots," the elder sighs. Then he looks up at you, and his expression changes. # mood: 0=surprise, you=calm
"You are already condensing Qi! Who is your master?"
Your heart pounds. Beside it lies the Heaven-Mending Gem. # mood: 0=doubt, you=fear
«People have been killed for much poorer treasures!»
"I learned it alone, Elder," you say, and you give him your name.
"Alone," he repeats, and there is respect in his voice. "Our roofs leak, {surname}. But the Qingxu Sect has never begged, and it has never broken its word. Come to our gate and be examined!" # mood: 0=warm, you=resolve
+ [Take his Recommendation Letter with both hands]
    ~ temp letter = recommend("qingxu_sect")
    He writes your name in a beautiful old hand. # mood: 0=smile, you=relief
    {letter}
    "Our Testing Stone is read aloud before three hundred people," he warns you. "A good root brings envy. A bad root brings laughter. Think on the road about which of the two you can bear." # mood: 0=doubt, you=think
+ ["What happens to disciples with a bad root, Elder?"]
    "They become servants, and some of them climb all the same." He is silent for a moment. # mood: 0=sad, you=think
    "And every year some of them leave the mountain at night. The Law Hall writes that they ran away." His fingers have turned white around the cup.
    ~ temp letter2 = recommend("qingxu_sect")
    "Take the letter," he says at last. "We need people who ask about the weakest first." # mood: 0=smile, you=calm
    {letter2}
+ [Thank him, and decline]
    "Heaven never closes every road," he says with a sigh, "and our gate opens once a year." # mood: 0=warm, you=sad
    In the evening there are only three names in his book. He has drawn a circle around yours.
- -> END

=== recruit_xuanji ===
# id: recruit_xuanji
# title: The Jade Palanquin
# trigger: mission
# cg: ev_exam_xuanji
# kind: mission
A palanquin of white jade comes down the street. The feet of its four carriers do not touch the ground! # mood: 0=proud, you=awe
"The Xuanji Sect! The strongest sect in the Yunmu Mountains!" On both sides people fall to their knees.
A steward in blue silk walks along a row of thirty youths in their best clothes. Thirty times he shakes his head. Behind the row a mother begins to weep. # mood: 0=cold, you=sad
Then his cold eyes stop on you. "You are already condensing Qi," he says. "On our land nobody does that without permission. Your name?" # mood: 0=surprise, you=calm
+ [Bow, and accept the Recommendation Letter]
    ~ temp letter = recommend("xuanji_sect")
    He holds out the letter between two fingers, so that he does not have to touch you. # mood: 0=sneer, you=doubt
    {letter}
    "Burn those clothes before you come," he says, and the palanquin floats away. # mood: 0=cold, you=surprise
    Yesterday the noodle seller chased you from his door. Now he runs up with a full bowl and bows deeply. "Please eat, {male:Young Master|Young Miss} {surname}!"
+ ["Do I need permission to breathe, too?"]
    The whole street draws a cold breath. # mood: 0=threat, you=pain
    Boom! The pressure of the fourteenth layer of Qi Condensation falls on you like a mountain. Your knees tremble. But you do not kneel!
    Suddenly the steward laughs.
    ~ temp letter2 = recommend("xuanji_sect")
    "Patriarch Qin likes the ones with spirit," he says. "He takes such good care of them. He even has their portraits painted." # mood: 0=laugh, you=resolve
    {letter2}
+ [Step back into the crowd]
    "The Xuanji Sect does not ask twice," he says coldly. The palanquin rises above the roofs, and the mother is still weeping. # mood: 0=cold, you=think
- -> END

=== recruit_xuesha ===
# id: recruit_xuesha
# title: Red Cords
# trigger: mission
# cg: ev_exam_xuesha
# kind: mission
A woman in a blood-red robe sits on the edge of the well with a bundle of red cords in her lap. Her face is gentle. For an hour nobody has dared to fetch water. # mood: 0=smile, you=doubt
"I'm not here to take anybody today!" she calls cheerfully. # mood: 0=joy, you=fear
Then her Qi brushes against you, thick and warm like blood.
«Foundation Establishment! She could kill everybody here before nightfall!»
"You didn't look at the ground," she says, and she pats the stone beside her. "I like that. Do you know the difference between us and the righteous sects, little {surname}?" # mood: 0=surprise, you=calm
+ ["You are honest about it?"]
    She laughs so loudly that shutters slam all around the square. "They take people too! They only have prettier words for it!" # mood: 0=laugh, you=surprise
    ~ temp letter = recommend("xuesha_sect")
    She ties a red cord around a folded letter. # mood: 0=smile
    {letter}
    "One in ten dies in our pit," she says. "But whoever climbs out is our blood. If somebody kills you after that, three thousand of us will come for him!" # mood: 0=resolve, you=shock
+ ["You turn people into puppets."]
    "Yes, we do," she says simply. "The righteous sects have puppets as well. Theirs can still say 'Yes, Elder', that's all." # mood: 0=shame, you=think
    Then her smile disappears. "The strong do well with us. But if your blood is very good, be careful who sees it." She looks down at the red cords. "I have tied a lot of these."
    ~ temp letter2 = recommend("xuesha_sect")
    {letter2}
+ [Keep walking, and do not answer]
    "The pit opens once a year!" she calls after you. "Bring clothes you don't love!" # mood: 0=joy, you=smile
    The next morning she is gone. A red cord is tied around the handle of your door.
- -> END

=== recruit_wanbao ===
# id: recruit_wanbao
# title: Three Tables in Wanbao
# trigger: mission
# location: wanbao_city
# cg: ev_auction
# kind: mission
Once a year the three great sects look for talent in Wanbao City. Three tables, and four hundred young people who push towards them! # mood: you=awe
"Go to Xuanji, they are the richest!" "They never take more than three. The Xuesha Sect takes everybody!" "Yes, but it does not give everybody back." # mood: you=think
An elder in patched grey pours his own tea. A steward in blue silk ignores the crowd. A woman in blood red throws dice against a sweating man. # mood: you=surprise
You come within ten steps, and all three lift their heads at the same moment!
+ [Go to the elder in grey (Qingxu Sect)]
    "We are not rich," he says frankly. "But your teachers will know your name. And when you are in danger, they will come for you." # mood: you=calm
    ~ temp a = recommend("qingxu_sect")
    {a}
+ [Go to the steward in silk (Xuanji Sect)]
    "Of course," says the steward, and he is already reaching for the seal. "We own ninety thousand jade slips. The Patriarch himself watches over every gifted disciple." # mood: you=doubt
    ~ temp b = recommend("xuanji_sect")
    {b}
+ [Go to the woman in red (Xuesha Sect)]
    "We throw you into a pit, and you climb out," she says. "Then you're one of us, and whoever touches you touches all of us!" # mood: you=fear
    She throws the dice again. The sweating man turns as white as chalk.
    ~ temp c = recommend("xuesha_sect")
    {c}
+ [Turn around. You belong to nobody]
    "I would sell my house for such a letter!" somebody cries behind you. # mood: you=doubt
    The elder sighs. But the steward writes something into a small book, and he looks at you while he writes.
- -> END

=== root_reveal ===
# id: root_reveal
# title: No More Hiding
# trigger: mission
# cg: ev_exam_qingxu
# kind: mission
Two hundred disciples stand in the great hall for the morning roll call. You walk up to the Spirit-root Testing Stone and lay your palm on it. # mood: 0=calm, you=resolve
"You have already been tested, {surname}," says the steward of the hall. "The stone will not change its mind." Somebody in the back row laughs. # mood: 0=sneer, you=calm
«Since the day I joined, I have pressed my Qi down and let you look down on me.»
«Enough!»
You let go.
{mut != "": The stone turns black. Then the light of {mut_name} breaks out of it, and that light belongs to none of the five elements! "A mutated root!" cries the steward. "In our hall! And we did not know it!"}
{mut == "": {root_tier <= 1: Light of a single colour shoots up to the roof beams! The brush falls out of the steward's hand. "A Heavenly root," he says hoarsely. "In our hall! And we did not know it!"|The stone shines far brighter than on the day of your examination. The steward looks at the root in his book, then at the stone, and his face turns red.}}
"Is that really {surname}?" "I am finished! Only last week I made {male:him|her} carry my water!" # mood: 0=shock, you=proud
"You have hidden this from us," says the steward. The whole hall waits for your answer. # mood: 0=doubt, you=calm
+ ["I wanted to be judged by my hands, and not by my root."]
    The oldest disciples have worked twenty years for their rank. One after the other they cup their fists to you. This answer they can respect. # mood: 0=moved, you=resolve
+ ["I wanted to know who would be my friend without it."]
    Your eyes pass over the rows. Those who laughed at you last month look at the floor. One of them is trembling. # mood: 0=surprise, you=proud
- ~ temp change = root_unveil("self")
The steward writes your name on a clean page. # mood: 0=smile, you=relief
{change}
{sect == "Xuanji Sect" and (root_tier <= 1 or mut == "heaven" or mut == "chaos"): That evening a basket of rare fruit stands before your door. The card is written in an elegant and very old hand: "What a fine child! Come and drink tea with this old man." You do not know why your fingers turn cold.}
-> END

=== root_discovered ===
# id: root_discovered
# title: The Colour of Your Breakthrough
# trigger: mission
# cg: ev_exam_xuanji
# kind: mission
Your new realm settles, and for one moment you are too happy to be careful. # mood: 0=calm, 1=calm, you=joy
The true light of your root rises through the roof! For three breaths it stands in the sky, and the whole mountain sees it.
"That comes from {surname}'s room!" "Impossible! {male:His|Her} root is much worse than that!" # mood: you=shock
When you open your door, two disciples of the Law Hall are waiting outside. Both at Foundation Establishment. # mood: 0=smile, 1=cold, you=fear
"The book of the sect says something different, {surname}," says the man politely. "The elders wish to hear the reason."
+ {attr("charm") >= 25} ["I was afraid. I should have trusted you." (Charm 25)]
    You kneel. You tell them that you had heard what happens to gifted disciples who have no family. Your voice shakes, and it is not a lie. # mood: 0=sad, 1=sad, you=sad
    "At that age I would have done the same," the oldest elder says with a sigh. "Stand up, child."
    ~ temp soft = root_unveil("self")
    {soft}
+ {attr("charm") < 25} [§lock:Charm 25§"I was afraid. I should have trusted you."]
+ ["You never asked twice."]
    Crack! An elder strikes the table with his palm, and the wood splits. "Insolent!" # mood: 0=angry, 1=cold, you=shame
    You must listen on your knees while a clerk reads out the whole law about lying to the sect.
    ~ setflag("root_mark")
    ~ temp hard = root_unveil("found")
    {hard}
    But beside your name there is a red mark now, and nobody will ever remove it. # mood: 0=calm, 1=doubt, you=think
- -> END

=== guest_elder ===
# id: guest_elder
# title: The Guest Seat
# trigger: mission
# cg: ev_hermit_chess
# kind: mission
"Go to the end of the line!" shouts a gate disciple, and he reaches for your sleeve. # mood: 0=fear, you=cold
Then he feels the pressure of Foundation Establishment, and the blood leaves his face. "S-Senior! I had eyes, but I did not see Mount Tai!"
Ten breaths later an elder comes down the steps and bows to you as an equal. # mood: 0=smile, you=calm
"At Foundation Establishment, and without a sect," the elder says over good tea. "A free life, but a lonely one. Take a room, an allowance and the Treasure Pavilion from us. In return, when the mountain is in danger, you stand on it." # mood: 0=warm, you=think
+ [Take the guest seat]
    The elder fills your cup with both hands, and with that it is decided. # mood: 0=joy, you=smile
    "We greet the guest elder!" cry three hundred youths at the gate.
    ~ temp seat = guest_join()
    {seat}
+ [Finish the tea, and stay free]
    "A pity." The elder puts down the pot. "A lone tiger is strong until the day it is wounded. On that day, remember where our gate is." # mood: 0=sad, you=calm
- -> END
