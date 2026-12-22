// M1b.3 (DESIGN/19 §4): recruiters visit every home in the first two months; hidden roots come to light; guest elders.
// recommend(loc) gives a Recommendation Letter 荐帖: that sect's examination is open to you for 60 days.
// root_unveil("self") or ("found") tells the sect the truth and returns what changes.

=== recruit_qingxu ===
# id: recruit_qingxu
# title: An Elder in Grey
# trigger: mission
# cg: ev_exam_qingxu
# kind: mission
An elder in plain grey robes has set up a folding table in the shade and is drinking the cheapest tea in the place. A hand-painted sign says QINGXU SECT, and somebody has drawn a turtle on it.
"Seventeen children since morning," he says when he notices you. "Fifteen came for the free tea." Then his eyes narrow. "You're cultivating already. Who taught you?"
Nobody did. There was only the black seed, and you are not going to say that.
"No teacher," he repeats after you, and nods slowly. "The Qingxu Sect is small and poor, {surname}. We do not sell our disciples and we do not eat them, and these days that makes us unusual. Come and be examined."
+ [Accept his Recommendation Letter]
    ~ temp letter = recommend("qingxu_sect")
    He writes your name with great care, blows on the ink, and hands you the letter.
    {letter}
    "One warning," he adds. "The stone at our gate is read out loud. In front of everybody. Think about that on the way." He goes back to his tea.
+ ["What happens to disciples with a bad root?"]
    He turns his cup round in his fingers for a while. "They sweep. Some of them climb, all the same. And some leave the mountain one night, and the Law Hall tells us they ran away." He does not look as if he believes the Law Hall.
    ~ temp letter2 = recommend("qingxu_sect")
    "Take the letter. You don't have to use it."
    {letter2}
+ [Decline politely]
    "No sect at all is also a road," he says. "A cold one. Our gate opens once a year, if you change your mind."
- -> END

=== recruit_xuanji ===
# id: recruit_xuanji
# title: The Jade Palanquin
# trigger: mission
# cg: ev_exam_xuanji
# kind: mission
The street goes quiet for a palanquin of white jade. It stops, and a steward in Xuanji silk steps down onto a carpet that somebody unrolls for him. He looks at the crowd the way a cook looks at vegetables.
"The Xuanji Sect is pleased to examine the young people of this town," he announces. His eyes pass over you, stop, and come back. "You. You have opened your meridians. Without permission, I assume."
+ [Bow, and accept the Recommendation Letter]
    ~ temp letter = recommend("xuanji_sect")
    He holds out a letter sealed in jade-green wax, between two fingers.
    {letter}
    "Wash before you come," he says.
+ ["Do I need permission to breathe, too?"]
    The street stops breathing for you. The steward studies you for a long moment, and then, to everyone's surprise, he laughs.
    ~ temp letter2 = recommend("xuanji_sect")
    "The Patriarch likes the ones with spirit," he says, and drops the letter into your hands. "He takes such good care of them."
    {letter2}
+ [Step back into the crowd]
    His eyes have already moved on. The palanquin rises, and the carpet is rolled up behind it.
- -> END

=== recruit_xuesha ===
# id: recruit_xuesha
# title: Red Cords
# trigger: mission
# cg: ev_exam_xuesha
# kind: mission
A woman in a blood-red robe sits on the edge of the well with a bundle of red cords in her lap. The villagers walk round her in a wide circle, and look at the ground.
"I'm not here to take anybody," she calls after them cheerfully. "Not today." She sees you, and pats the stones beside her. "You didn't look at the ground. Sit. Do you know what the difference is between us and the righteous sects, little {surname}?"
+ ["You are honest about it?"]
    She laughs until she has to hold on to the well. "Oh, you'll do very well, or very badly."
    ~ temp letter = recommend("xuesha_sect")
    She ties a cord round a folded letter and tosses it to you.
    {letter}
+ ["You keep puppets."]
    "So do they. Ours are quieter." She stops smiling. "Listen. The strong do well with us, and nobody asks where you came from. But if your blood is very good, be careful who sees it." For a moment she looks at her own hands.
    ~ temp letter2 = recommend("xuesha_sect")
    {letter2}
+ [Keep walking]
    "The pit is open once a year," she calls after you. "Bring a change of clothes!"
- -> END

=== recruit_wanbao ===
# id: recruit_wanbao
# title: Three Tables in Wanbao
# trigger: mission
# location: wanbao_city
# cg: ev_auction
# kind: mission
Wanbao City sells everything, so once a year it also sells futures. Three tables stand side by side outside the auction house. At one, an elder in grey drinks cheap tea. At the second, a steward in Xuanji silk inspects his fingernails. At the third, a woman in blood red is winning at dice against a man who can't afford it.
All three of them notice you at the same moment.
+ [Go to the elder in grey (Qingxu Sect)]
    "Small and poor," he says frankly, "but you will know your teachers' names, and they will know yours."
    ~ temp a = recommend("qingxu_sect")
    {a}
+ [Go to the steward in silk (Xuanji Sect)]
    "Naturally," the steward says, and reaches for the wax. "The strongest sect in five regions, and the best library. Our Patriarch takes a personal interest in talent."
    ~ temp b = recommend("xuanji_sect")
    {b}
+ [Go to the woman in red (Xuesha Sect)]
    "No rules worth mentioning," she says, without looking up from the dice. "Climb out of a pit and you're one of us." She wins again.
    ~ temp c = recommend("xuesha_sect")
    {c}
+ [Belong to nobody]
    "The best price of all," says the man who is losing at dice, and raises his cup to you.
- -> END

=== root_reveal ===
# id: root_reveal
# title: No More Hiding
# trigger: mission
# cg: ev_exam_qingxu
# kind: mission
The steward of the hall is halfway through the morning's list when you walk up to the Spirit-root Testing Stone and put your palm on it. "You have been tested, {surname}," he says without looking up. "The stone will not change its mind."
You stop holding your breath. You have been holding it since the day you joined.
{mut != "": The stone goes dark. Then it finds {mut_name}, and that light belongs to none of the five elements. The steward gets to his feet without noticing it.}
{mut == "": {root_tier <= 1: Light fills the hall to the rafters. The steward's brush rolls off the table and across the floor, and nobody picks it up.|The stone burns brighter, and clearer, than the root in the steward's book. He looks at the page. He looks at the stone.}}
"You hid this," he says at last. "From us?" Behind him, the whispering has already reached the door.
+ ["I wanted to be judged by my hands first."]
    Some of the older disciples nod. That is an answer they can respect.
+ ["I wanted to know who my friends were."]
    A few people in the crowd suddenly find the floor very interesting.
- ~ temp change = root_unveil("self")
{change}
{sect == "Xuanji Sect" and (root_tier <= 1 or mut == "heaven" or mut == "chaos"): That evening, a basket of rare fruit is waiting at your door, with a card in an old man's elegant hand. *What a fine child. Come and drink tea with me.*}
-> END

=== root_discovered ===
# id: root_discovered
# title: The Colour of Your Breakthrough
# trigger: mission
# cg: ev_exam_xuanji
# kind: mission
A breakthrough cannot be folded up and put in a sleeve. When your new realm settles, the light of your true root stands over the roof for three breaths. The whole mountain sees it.
By the time you open your door, there are two Law Hall disciples outside it, being very polite.
"The sect's book says something different, {surname}," says one. "The elders would like to hear why."
+ {attr("charm") >= 25} ["I was afraid. I should have trusted you." (Charm 25)]
    You say it to the elders as you would say it to your own family, and after a while the oldest of them sighs. "At that age I would have done the same."
    ~ temp soft = root_unveil("self")
    {soft}
+ {attr("charm") < 25} [§lock:Charm 25§"I was afraid. I should have trusted you."]
+ ["You never asked twice."]
    Nobody laughs. They correct the book in red ink, and somebody reads the rule about lying to the hall aloud, all four pages of it.
    ~ setflag("root_mark")
    ~ temp hard = root_unveil("found")
    {hard}
- -> END

=== guest_elder ===
# id: guest_elder
# title: The Guest Seat
# trigger: mission
# cg: ev_hermit_chess
# kind: mission
You are far too old for the lines of children in the square, and far too strong. The gate disciples see your robe stir in a wind that isn't there, and one of them runs. He comes back with an elder, who bows as an equal bows.
"Foundation Establishment, and no sect," the elder says over tea. "That is either a very free life or a very lonely one. We keep a seat for people like you: a room, an allowance and the Treasure Pavilion. In return, when the mountain is in danger, you stand on it."
+ [Take the guest seat]
    ~ temp seat = guest_join()
    He pours the third cup himself, which makes it official.
    {seat}
+ [Finish the tea and stay free]
    "The tea will still be here," he says.
- -> END
