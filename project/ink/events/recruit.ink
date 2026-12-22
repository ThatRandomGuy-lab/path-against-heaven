// M1b.3 (DESIGN/19 §4): recruiters visit every home in the first two months; hidden roots come to light; guest elders.
// recommend(loc) gives a Recommendation Letter 荐帖: that sect's examination is open to you for 60 days.
// root_unveil("self") or ("found") tells the sect the truth and returns what changes.

=== recruit_qingxu ===
# id: recruit_qingxu
# title: An Elder in Grey
# trigger: mission
# cg: ev_exam_qingxu
# kind: mission
An old man in patched grey robes has put up a folding table at the edge of the square. The sign beside him says QINGXU SECT, the oldest of the three great sects, and the poorest. # mood: 0=calm, you=think
"Even his sleeves are mended!" somebody whispers. "Quiet! He is at Core Formation, and he can hear you from the next village!" # mood: you=surprise
The elder calmly drinks his cheap tea. "Seventeen children since sunrise, and two spiritual roots," he says. Then he looks up at you, and his expression changes. "You are already condensing Qi. Who is your master?" # mood: 0=surprise, you=calm
Beside your pounding heart lies the Heaven-Mending Gem, and people have been killed for much poorer treasures. "I learned it alone, Elder," you say, and you give him your name. # mood: 0=doubt, you=fear
"Alone," he repeats, and there is respect in his voice. "Our roofs leak, {surname}, but the Qingxu Sect has never begged, and it has never broken its word. Come to our gate and be examined." # mood: 0=warm, you=resolve
+ [Take his Recommendation Letter with both hands]
    ~ temp letter = recommend("qingxu_sect")
    He writes your name in a beautiful old hand. # mood: 0=smile, you=relief
    {letter}
    "Our Testing Stone is read aloud before three hundred people," he warns you. "A good root brings envy, and a bad root brings laughter. Think on the road about which of the two you can bear." # mood: 0=doubt, you=think
+ ["What happens to disciples with a bad root, Elder?"]
    "They become servants, and some of them climb all the same. And every year some of them leave the mountain at night. The Law Hall writes that they ran away." He does not say whether he believes it, but his fingers have turned white around the cup. # mood: 0=sad, you=think
    ~ temp letter2 = recommend("qingxu_sect")
    "Take the letter," he says at last. "We need people who ask about the weakest first." # mood: 0=smile, you=calm
    {letter2}
+ [Thank him, and decline]
    "Heaven never closes every road," he says with a sigh, "and our gate opens once a year." In the evening there are only three names in his book, and he has drawn a circle around yours. # mood: 0=warm, you=sad
- -> END

=== recruit_xuanji ===
# id: recruit_xuanji
# title: The Jade Palanquin
# trigger: mission
# cg: ev_exam_xuanji
# kind: mission
A palanquin of white jade comes down the street, carried by four cultivators whose feet do not touch the ground. "The Xuanji Sect! The strongest sect in the Yunmu Mountains!" People fall to their knees on both sides. # mood: 0=proud, you=awe
A steward in blue silk walks along a row of thirty youths in their best clothes, and thirty times he shakes his head. Behind the row a mother begins to weep. # mood: 0=cold, you=sad
Then his cold eyes stop on you. "You are already condensing Qi," he says, and for the first time there is interest in his voice. "On our land nobody does that without permission. What is your name?" # mood: 0=surprise, you=calm
+ [Bow, and accept the Recommendation Letter]
    ~ temp letter = recommend("xuanji_sect")
    He holds out the letter between two fingers, so that he does not have to touch you. # mood: 0=sneer, you=doubt
    {letter}
    "Burn those clothes before you come," he says. When he has gone, the noodle seller who chased you away yesterday brings you a full bowl and bows deeply. "Please eat, {male:Young Master|Young Miss} {surname}!" # mood: 0=cold, you=surprise
+ ["Do I need permission to breathe, too?"]
    The whole street draws a cold breath. The pressure of the fourteenth layer of Qi Condensation falls on you like a mountain. Your knees tremble, but you do not kneel, and suddenly the steward laughs. # mood: 0=threat, you=pain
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
At dusk a woman in a blood-red robe sits on the edge of the well with a bundle of red cords in her lap. Her face is gentle, but for an hour nobody has dared to fetch water. # mood: 0=smile, you=doubt
"I'm not here to take anybody today!" she calls cheerfully. Then her Qi brushes against you, thick and warm like blood, and a chill runs down your back. She is at Foundation Establishment, and she could kill everybody here before nightfall. # mood: 0=joy, you=fear
"You didn't look at the ground," she says, and she pats the stone beside her. "Do you know the difference between us and the righteous sects, little {surname}?" # mood: 0=surprise, you=calm
+ ["You are honest about it?"]
    She laughs so loudly that shutters slam all around the square. "They take people too," she agrees. "They only have prettier words for it." # mood: 0=laugh, you=surprise
    ~ temp letter = recommend("xuesha_sect")
    She ties a red cord around a folded letter. # mood: 0=smile
    {letter}
    "One in ten dies in our pit," she says. "But whoever climbs out is our blood. If somebody kills you after that, three thousand of us will come for him." # mood: 0=resolve, you=shock
+ ["You turn people into puppets."]
    "Yes, we do," she says simply. "The righteous sects have puppets as well, only theirs can still say 'Yes, Elder'." Then her smile disappears. "The strong do well with us. But if your blood is very good, be careful who sees it." She looks down at the red cords, and for a moment there is shame in her eyes. "I have tied a lot of these." # mood: 0=shame, you=think
    ~ temp letter2 = recommend("xuesha_sect")
    {letter2}
+ [Keep walking, and do not answer]
    "The pit opens once a year!" she calls after you. "Bring clothes you don't love!" The next morning she is gone, and a red cord is tied around the handle of your door. # mood: 0=joy, you=smile
- -> END

=== recruit_wanbao ===
# id: recruit_wanbao
# title: Three Tables in Wanbao
# trigger: mission
# location: wanbao_city
# cg: ev_auction
# kind: mission
Once a year the three great sects look for talent in Wanbao City. Their tables stand side by side in front of the auction house, and four hundred young people are pushing towards them. # mood: you=awe
"Go to Xuanji, they are the richest!" "They never take more than three. The Xuesha Sect takes everybody!" "Yes, but it does not give everybody back." # mood: you=think
An elder in patched grey pours his own tea, a steward in blue silk ignores the crowd, and a woman in blood red throws dice against a sweating man. When you come within ten steps, all three lift their heads at the same moment. # mood: you=surprise
+ [Go to the elder in grey (Qingxu Sect)]
    "We are not rich," he says frankly. "But your teachers will know your name, and when you are in danger, they will come for you." # mood: you=calm
    ~ temp a = recommend("qingxu_sect")
    {a}
+ [Go to the steward in silk (Xuanji Sect)]
    "Of course," says the steward, who is already reaching for the seal. "We own ninety thousand jade slips, and the Patriarch himself watches over every gifted disciple." # mood: you=doubt
    ~ temp b = recommend("xuanji_sect")
    {b}
+ [Go to the woman in red (Xuesha Sect)]
    "We throw you into a pit, and you climb out," she says. "Then you're one of us, and whoever touches you touches all of us." She throws the dice again, and the man turns as white as chalk. # mood: you=fear
    ~ temp c = recommend("xuesha_sect")
    {c}
+ [Turn around. You belong to nobody]
    "I would sell my house for such a letter!" somebody cries behind you. The elder sighs, but the steward writes something into a small book, and he looks at you while he writes. # mood: you=doubt
- -> END

=== root_reveal ===
# id: root_reveal
# title: No More Hiding
# trigger: mission
# cg: ev_exam_qingxu
# kind: mission
Two hundred disciples stand in the great hall for the morning roll call when you lay your palm on the Spirit-root Testing Stone. # mood: 0=calm, you=resolve
"You have already been tested, {surname}," says the steward of the hall. "The stone will not change its mind." Somebody in the back row laughs. Since the day you joined, you have pressed your Qi down and let them look down on you. Now you let go. # mood: 0=sneer, you=calm
{mut != "": The stone turns black. Then the light of {mut_name} breaks out of it, and that light belongs to none of the five elements. "There was a mutated root in our hall," cries the steward, "and we did not know it!"}
{mut == "": {root_tier <= 1: Light of a single colour shoots up to the roof beams, and the brush falls out of the steward's hand. "There was a Heavenly root in our hall," he says hoarsely, "and we did not know it!"|The stone shines far brighter than on the day of your examination. The steward looks at the root in his book, and then at the stone, and his face turns red with shame.}}
"Is that really {surname}?" "I am finished. Only last week I made {male:him|her} carry my water!" # mood: 0=shock, you=proud
"You have hidden this from us," says the steward, and the whole hall waits for your answer. # mood: 0=doubt, you=calm
+ ["I wanted to be judged by my hands, and not by my root."]
    The oldest disciples have worked twenty years for their rank. One after the other they cup their fists to you, for they can respect this answer. # mood: 0=moved, you=resolve
+ ["I wanted to know who would be my friend without it."]
    Your eyes pass over the rows. Those who laughed at you last month look at the floor, and one of them is trembling. # mood: 0=surprise, you=proud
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
Your new realm settles, and for one moment you are too happy to be careful. The true light of your root rises through the roof and stands in the sky for three breaths. The whole mountain sees it. # mood: 0=calm, 1=calm, you=joy
"That comes from {surname}'s room!" "Impossible! {male:His|Her} root is much worse than that!" # mood: you=shock
When you open your door, two disciples of the Law Hall are waiting outside, both at Foundation Establishment. "The book of the sect says something different, {surname}," says the man politely. "The elders wish to hear the reason." # mood: 0=smile, 1=cold, you=fear
+ {attr("charm") >= 25} ["I was afraid. I should have trusted you." (Charm 25)]
    You kneel and tell them that you had heard what happens to gifted disciples who have no family. Your voice shakes, and it is not a lie. "At that age I would have done the same," the oldest elder says with a sigh. "Stand up, child." # mood: 0=sad, 1=sad, you=sad
    ~ temp soft = root_unveil("self")
    {soft}
+ {attr("charm") < 25} [§lock:Charm 25§"I was afraid. I should have trusted you."]
+ ["You never asked twice."]
    An elder strikes the table with his palm, and the wood splits. You must listen on your knees while a clerk reads out the whole law about lying to the sect. # mood: 0=angry, 1=cold, you=shame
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
"Go to the end of the line!" shouts a gate disciple, and he reaches for your sleeve. Then he feels the pressure of Foundation Establishment, and the blood leaves his face. "Forgive me, Senior! I had eyes, but I did not see!" # mood: 0=fear, you=cold
Ten breaths later an elder comes down the steps and bows to you as an equal. # mood: 0=smile, you=calm
"At Foundation Establishment, and without a sect," the elder says over good tea. "That is a free life, but a lonely one. Take a room, an allowance and the Treasure Pavilion from us. In return, when the mountain is in danger, you stand on it." # mood: 0=warm, you=think
+ [Take the guest seat]
    The elder fills your cup with both hands, and with that it is decided. "We greet the guest elder!" cry three hundred youths at the gate. # mood: 0=joy, you=smile
    ~ temp seat = guest_join()
    {seat}
+ [Finish the tea, and stay free]
    The elder does not hide the disappointment. "A lone tiger is strong until the day it is wounded. On that day, remember where our gate is." # mood: 0=sad, you=calm
- -> END
