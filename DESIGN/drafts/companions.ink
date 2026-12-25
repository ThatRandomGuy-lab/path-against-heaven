// DESIGN/41 §5 (L7): the two companions. Ten scenes each, played one after the other; scripts/core/companions.gd STEPS says when,
// and whether the person is where you are ("near") or comes to you ("comes"). In the picture 0 is always the companion, also when
// Master Ruan or Old Hand Gu speaks. Everything that is more than friendship stands behind soul_is("open"): both adults, not
// related, both free to say no (Kin.can_love). There are no nights here.
// What you do is kept in flags, hua_* and ye_*, and later scenes answer to it. The ends: hua_end_* and ye_end_*.

// ================================================================ Hua Yeying: what do you do with a secret that you could sell?
=== hua_1 ===
# id: hua_1
# title: What Is It Worth?
# trigger: soul
# cg: ev_auction
# kind: people
{location == "wanbao_city": It is evening, and the lower hall of the Wanbao Pavilion is as bright as day.|It is evening. The Wanbao Pavilion has sent an appraiser to {soul("place")}, and people have come from far away with bundles under their arms.} A long line waits in front of a single table. Behind it sits a woman in violet silk, and on her finger she wears a ring with a round crystal. She holds the crystal over each thing, and then she says a number. Nobody contradicts her. # mood: 0=calm, you=calm
"That is Hua Yeying," whispers a man behind you. "She is {soul("age")} years old, and she already stands at the peak of Foundation Establishment!" "Is she ever wrong?" asks another. "They say that it has happened once. Nobody knows what it was." # mood: 0=proud, you=think
A fat merchant puts a cup of green jade on the table. "From the table of the Mad Sovereign himself!" he cries. "Three thousand years old! Nine hundred spirit stones!" Everybody falls silent. Hua Yeying looks through her crystal for one breath. "Eleven days old," she says kindly. "The jade is worth four spirit stones. But you tell the story well. For the story I would give you six." The crowd roars with laughter, and the merchant turns dark red. # mood: 0=smile, you=surprise
You do not laugh. "The cups up there were made of plain clay," you say. You did not mean to say it aloud. You can still feel the rough rim against your lips. Nobody pays attention to you, except for her. The crystal turns towards you, and for one breath the smile disappears from her face. # mood: 0=shock, you=sad
Then it is back. "The table is closed," she tells the others, and she points to the chair in front of her. "Sit down, Fellow Daoist. In every book in the world, the Mad Sovereign drinks from gold. Who has told you about clay?" She says it lightly. But she has closed her hand over the ring, so tightly that her knuckles are white. # mood: 0=think, you=doubt
+ ["I remember it. Please do not ask me how."]
    She does not ask. She turns the green cup around on the table once, and then once more. "People bring me lies every day, with a seal and a certificate," she says at last. "You bring me a truth, and you do not even want money for it. I do not know what to give you. That does not happen to me often." # mood: 0=surprise, you=calm
    She pushes a small token of red lacquer across the table. Whoever carries it does not have to stand in line before any table of the Wanbao Pavilion. "This is not a gift," she adds quickly. "I never give gifts. It is an advance." When you turn around once more, she is still looking after you, and she is not smiling. # mood: 0=think, you=smile
    ~ soul_do("favour")
    ~ setflag("hua_plain")
    ~ trait("honest", 4)
    ~ log("Told Hua Yeying, the appraiser of the Wanbao Pavilion, a truth about an old cup, and asked no money for it.")
+ ["I read it in an old book."]
    "In which one?" she asks at once. You name the oldest title that comes to your mind. Hua Yeying nods and seems to be satisfied. "There is one single copy of it in the world," she says. "It lies in our cellar, and the page about the cups has been torn out. I know that because I tore it out myself." # mood: 0=sneer, you=shame
    Your ears grow hot. But then she laughs, and there is no malice in it. "It was a good lie. It was quick, and it was modest. Most people become greedy when they lie." She counts three spirit stones onto the table in front of you. "That is my price for a good lie. The truth would have brought you more. Come back when you want to sell it." # mood: 0=laugh, you=surprise
    ~ money(3)
    ~ setflag("hua_bluff")
    ~ trait("cunning", 4)
    ~ log("Sold a lie to Hua Yeying, the appraiser of the Wanbao Pavilion, for three spirit stones.")
+ ["First tell me what you have just seen in your crystal."]
    Her finger stops in the middle of a movement. "An answer for an answer," she says slowly. "So you know how trade works." She looks at the ring, and you can see that she is thinking about a lie. Then she decides against it. "This crystal shows me how old a thing is. It has never made a mistake. Tonight it has made one." # mood: 0=doubt, you=think
    "What did it show you?" you ask. "That is already the second question, and you have not paid for the first one." She laughs, and for the first time this evening it sounds real. "You are going to cost me my sleep, Fellow Daoist. I will put it on the bill." # mood: 0=laugh, you=smile
    ~ soul_do("respect")
    ~ setflag("hua_crystal")
    ~ trait("calm", 4)
    ~ log("Asked Hua Yeying of the Wanbao Pavilion what her crystal had shown her. She did not want to say it.")
+ ["You put a price on everything. What am I worth?"]
    "Stand up," she says. "The robe, two spirit stones. The boots, one, if the buyer has bad eyes." Somebody in the crowd laughs. Then she looks at your hands, and at the way you stand, and after that she looks into your face for a long time. She opens her mouth to say a number, and no number comes. # mood: 0=proud, you=proud
    "Well?" calls the merchant with the cup. "I do not set a price on something that I do not understand," says Hua Yeying. It becomes very quiet around the table, for nobody here has ever heard these words from her. A clerk drops his brush. She writes a line into her little book, and she covers it with her hand. # mood: 0=think, you=surprise
    ~ soul_do("respect")
    ~ setflag("hua_unpriced")
    ~ trait("proud", 4)
    ~ rumour("Hua Yeying, the appraiser of the Wanbao Pavilion, could not say what {name} is worth.")
    ~ log("Asked Hua Yeying of the Wanbao Pavilion for your own price. She could not name one.")
- -> END

=== hua_2 ===
# id: hua_2
# title: A Wrong Pearl
# trigger: soul
# cg: ev_city_market
# kind: people
{location == "wanbao_city": At noon the Grand Market is so full that you have to push your way through the crowd.|At noon a crowd is standing around a table in {soul("place")}, for the Wanbao Pavilion has sent out its appraiser again.} In the middle of it sits Hua Yeying. In front of her stands an old fisherman, who is turning his cap in both hands, and on the cloth between them lies a grey pearl. # mood: 0=calm, you=calm
"My daughter can hardly breathe any more," the old man says hoarsely. "The healer wants ninety spirit stones." Beside him stands Master Qiu, a silk merchant with a ring on every finger. "If that is a Dragon-Tear Pearl, I will pay the ninety," he says, and he yawns. "If it is not, throw him out. He is dripping on my shoes." Such a pearl protects the heart during a breakthrough. The sum is more than a fisherman sees in twenty years. # mood: 0=think, you=sad
Hua Yeying holds her crystal over the pearl. One breath goes by, and then a second, and then a third. She has never needed so long. "Genuine," she says. "Ninety spirit stones." # mood: 0=calm, you=think
Beside your heart the gem gives a single, cold beat. In another life you held such pearls in your hand, and they were always warm. This one is not. It comes from the river, and it is worth two spirit stones at the most. The woman who is never wrong has made a mistake! # mood: 0=calm, you=shock
Then you look up and see that she is watching you. There is fear in her eyes, well hidden, and also a request. Now you understand. She knew it from the first breath, and she is lying, before everybody, with her name and her seal. If it comes out, nobody will ever believe a word from her again. Master Qiu is already reaching for his purse. # mood: 0=fear, you=surprise
+ [Say nothing, and let the old man have his ninety spirit stones]
    Master Qiu pays. The old man weeps so much that he cannot count, and then he runs. In the evening Hua Yeying sits down at your table without asking. "You saw it," she says quietly. "What does your silence cost?" "Nothing," you answer. # mood: 0=doubt, you=calm
    She breathes out, and only now do you see how frightened she has been the whole day. "Nothing is the most expensive price that there is," she says. "One can never pay it off." Then she looks into her cup. "I lie once a year. Not more. Qiu will wear that pearl until he is ninety, and he will be happy with it. Today was the day." She does not say why it had to be today. # mood: 0=relief, you=think
    ~ soul_do("favour")
    ~ setflag("hua_pearl_kept")
    ~ trait("calm", 4)
    ~ log("Saw Hua Yeying lie about a pearl so that a fisherman could pay the healer, and said nothing.")
+ ["That pearl is from the river. It is cold."]
    The whole market falls silent. "Hua Yeying has been wrong?" "Impossible!" "She never is!" The blood leaves her face. She bends over the pearl once more, although she does not need to. "The Fellow Daoist is right," she says loudly. "I was wrong." Master Qiu laughs until his rings tinkle, and the old man stands there as if somebody had struck him. # mood: 0=shame, you=resolve
    Then she takes out her own purse and counts ninety spirit stones into the fisherman's hands. "The Pavilion pays for its mistakes," she tells him. You can see that it is not the purse of the Pavilion. As she passes you, she stops for a moment. "You told the truth," she says. "I have no right to be angry about that. Give me a month." # mood: 0=bitter, you=shame
    ~ setflag("hua_pearl_told")
    ~ trait("honest", 6)
    ~ rumour("Hua Yeying of the Wanbao Pavilion called a river pearl genuine, and {name} was the one who noticed it.")
    ~ log("Said before the whole market that a pearl was wrong which Hua Yeying had called genuine.")
+ [Wait until evening. "I know what you did. What is it worth to you?"]
    She does not pretend. She closes the shutters, sits down behind the table and folds her hands. "Of course," she says. "I had hoped for one single evening that you were different. How much?" Your mouth is dry. "Sixty," you say. # mood: 0=cold, you=greedy
    She counts them out, and she counts quickly and exactly. "You could have asked for three hundred," she says without any expression. "You do not know the trade yet. That is a good sign. It will pass." Then she holds the door open for you, and she looks at the wall until you have gone. # mood: 0=bitter, you=shame
    ~ money(60)
    ~ soul_do("insult")
    ~ setflag("hua_pearl_sold")
    ~ trait("cunning", 5)
    ~ dao(-0.02)
    ~ log("Let Hua Yeying pay sixty spirit stones for your silence about a pearl.")
+ {stones >= 100} [Bid one hundred spirit stones for the pearl yourself]
    "One hundred," you say. Everybody turns around. Master Qiu looks you up and down and shrugs his shoulders. "For a grey one? Take it." The fisherman kisses your hands before you can pull them away, and then he runs to the healer as fast as his old legs can carry him. # mood: 0=shock, you=calm
    In the evening Hua Yeying is waiting for you beside your door. "You knew it," she says. "You have paid a hundred spirit stones for two. Why? My lie would have cost nobody anything except for Qiu." "Now nobody has been cheated," you answer. She thinks about it for a long time, and she cannot find the mistake in it. "You are the worst merchant that I have ever met," she says, and her voice is not quite steady. "Keep the pearl. Never sell it." # mood: 0=moved, you=smile
    ~ money(-100)
    ~ soul_do("favour")
    ~ soul_do("respect")
    ~ setflag("hua_pearl_bought")
    ~ trait("righteous", 5)
    ~ dao(0.01)
    ~ log("Paid a hundred spirit stones for a pearl that was worth two, and Hua Yeying knew that you knew it.")
+ {stones < 100} [§lock:100 spirit stones§Bid one hundred spirit stones for the pearl yourself]
- -> END

=== hua_3 ===
# id: hua_3
# title: Flowers without a Name
# trigger: soul
# cg: plum_wall
# kind: people
It is so early that the flower sellers are still lighting their lamps along the wall. You almost walk past her. Hua Yeying is wearing a grey robe without any ornament, her finger is bare, and she is holding a whole basket of white chrysanthemums in her arms. "Four spirit stones," says the flower woman. That is far too much. "Good," says Hua Yeying, and she pays. # mood: 0=sad, you=surprise
You stop. As long as you have known her, she has never paid the first price for anything. Then she notices you, and her face closes like a door. "You have not seen me here," she says. {flag("hua_pearl_kept"): "The last time it cost me nothing. I have thought about that more often than I like."|{flag("hua_pearl_sold"): "What does it cost this time? Sixty again?"|{flag("hua_pearl_bought"): "And please do not buy the flowers. One bad bargain is enough."|"You have good eyes. I know that by now. Please use them for something else today."}}} # mood: 0=cold, you=think
A carter is sitting on the step of his cart behind her, and his leg is in a splint. "I cannot do it, Lady Hua," he says miserably. "They are lying in wait at the pass, three of them. They took the horse, and then they broke my leg because the horse was old. I have driven your flowers to that grave every year. But this year nobody will drive for you." # mood: 0=shock, you=sad
She does not answer him. She looks at the flowers in her arms, and then at the road that leads into the hills, and for the first time you see that she does not know what to do. "They have never been late," she says, very quietly. "Not once, in all these years." # mood: 0=sad, you=moved
"Whose grave is it?" you ask. She lifts her chin, and her voice becomes smooth again. But her eyes are wet. "That answer would cost more than you have, Fellow Daoist." # mood: 0=proud, you=think
+ ["Give them to me. I will carry them over the pass."]
    She looks at you for ten breaths and searches for the price in your face. Then she lays the basket in your arms. "Under the third willow," she says. At noon you reach the pass. A net of dark water falls between the rocks, and three shapes stand up behind it. # cg: ev_ambush_bandits # fight: bandits # mood: 0=surprise, you=resolve
    -> hua_3_after
+ ["I will tell you something true, and you tell me whose grave it is."]
    That is a language she understands. So you tell her about the dream that comes again and again: three people with swords, and all three of them are weeping. You have never told anybody how much you want to know why. Hua Yeying listens without moving, and her thumb feels for the ring that she is not wearing. # mood: 0=surprise, you=sad
    "It was worth more than you think," she says at the end. "So I will pay in full. It is the grave of somebody whom I sold." Nothing more. She finds another carter, for four times the usual price, and when the cart rolls away, you stand beside each other and look after it. She does not send you away. # mood: 0=sad, you=moved
    ~ soul_do("favour")
    ~ setflag("hua_dream")
    ~ trait("honest", 4)
    ~ log("Told Hua Yeying about three people who weep, and learned that she sends flowers to somebody whom she once sold.")
+ [Go on, and follow the next cart secretly to the grave]
    She finds another carter, and nobody notices you behind the cart. You make a wide circle around the pass, as he does. In the evening he lays the flowers down under a willow in front of a grey stone. You wait until he has gone. The grass is cut short, and there is no dust on the stone. There is also no name on it. # cg: ev_old_grave # mood: 0=sad, you=think
    You walk around the stone twice and find nothing. Somebody pays every year so that this grave is cared for, and has left the name away on purpose. Now you know something that she did not want to tell you. All the way home you feel less clever than you had hoped. # mood: 0=sad, you=shame
    ~ wait(1)
    ~ setflag("hua_followed")
    ~ trait("cunning", 5)
    ~ log("Followed Hua Yeying's flowers in secret, to a grave without a name.")
+ ["It costs nothing. I have not seen you." Go on]
    You nod to her as one nods to a stranger, and you walk on along the wall. You have already reached the corner when you hear her steps. She has run after you, and she is out of breath. "Why do you not want to know it?" she asks. "Everybody wants to know it." # mood: 0=surprise, you=calm
    "You do not want to say it," you answer. "That is enough for me." She stands there with the flowers and finds no reply. That evening somebody brings you a small jar of good tea, without a letter and without a bill. In the Wanbao Pavilion they still talk about it, for nobody there can remember that she ever sent anything without a bill. # mood: 0=moved, you=smile
    ~ soul_do("respect")
    ~ setflag("hua_left_alone")
    ~ trait("humble", 4)
    ~ log("Met Hua Yeying with an armful of white flowers, and did not ask.")
- -> END

=== hua_3_after ===
{won:
    The last of them drops his weapon and runs down the slope. You take the basket out from behind the rock where you had hidden it. Not one flower is broken. Under the third willow stands a grey stone, clean and cared for, and there is no name on it. You lay the flowers down, and you bow, because somebody should. # cg: ev_old_grave # mood: 0=calm, you=moved
    She is waiting at the wall when you come back, in the same place, as if she had not moved all day. She sees the cut on your sleeve. "You found no name there," she says. "No." "And you are not asking me." "No." Hua Yeying opens her mouth twice before she speaks. "I owe you something," she says. She sounds as if she were confessing a crime. # cg: plum_wall # mood: 0=moved, you=calm
    ~ soul_do("favour")
    ~ soul_do("respect")
    ~ rumour("Somebody has cleared the pass of three robbers, and carried a basket of white flowers while doing it.")
    ~ log("Fought your way over the pass with Hua Yeying's flowers, to a grave without a name.")
- else:
    When you come to yourself, they have gone, and your purse is lighter. The basket lies on its side, and somebody has stepped on it. You crawl over the stones and pick up the flowers that are still whole. There are eleven. It is dark before you reach the third willow and lay them down in front of a grey stone without a name. # cg: ev_old_grave # mood: 0=calm, you=hurt
    She is still standing at the wall when you limp back. "Eleven," you say. "The others are broken. I am sorry." She looks at your bandaged head, and her lips begin to tremble. "He could never count," she says. "He would have said that it was the whole basket." Then she takes your arm and leads you to a healer, and she does not ask him about the price. # cg: plum_wall # mood: 0=weep, you=tired
    ~ money(-15)
    ~ soul_do("favour")
    ~ soul_do("respect")
    ~ log("Lost a fight at the pass, and still brought eleven of Hua Yeying's flowers to a grave without a name.")
}
~ setflag("hua_flowers")
~ trait("loyal", 5)
-> END

=== hua_4 ===
# id: hua_4
# title: A Witness
# trigger: soul
# cg: room_night
# kind: people
Late in the evening somebody knocks at your door, three times and very evenly. Hua Yeying is standing outside in the rain, and her violet silk is black with water. It is a journey of many days from the Wanbao Pavilion to you, and she has never come to you before. {flag("hua_flowers"): "You carried something for me once, and you did not send a bill," she says. "So I am asking you first."|{flag("hua_pearl_sold"): "You have a price, and you name it openly," she says. "Today I am almost glad of it."|"I went through everybody I know, one after the other," she says. "At the end only you were left."}} # mood: 0=tired, you=surprise
She warms her hands on your tea and does not drink it. "I need a witness. It must be somebody who owes nothing to Master Ruan, and that is hard to find in Wanbao City." Everybody has heard of Master Ruan of the Wanbao Pavilion. He is about three hundred years old, he has a Golden Core, and nobody has ever heard him raise his voice. He lends spirit stones to people in need. Whoever cannot pay them back belongs to him, with his hands and his head, until he dies. "Others collect porcelain," says Hua Yeying. "He collects people." # mood: 0=bitter, you=think
Some days later you are standing in his hall. An old man with white gloves pours the tea himself and thanks you warmly for the long journey. Behind him, on a shelf that reaches up to the ceiling, stand a hundred and seven cups. Under each of them there is a name. In front of the shelf kneels Smith Kang, a man with enormous hands, who owes two hundred spirit stones. # cg: jade_hall # mood: 0=calm, you=doubt
"Two seals decide what a debtor is worth," Master Ruan explains to you. "If he is worth nothing, he may go home. I am not a cruel man." Hua Yeying bends over the smith and lifts her crystal. "His right hand trembles," she says coolly. "He will never hold a hammer straight again. Worthless." And she sets her seal under it. # mood: 0=cold, you=surprise
You look at the hand. It is trembling with fear, and with nothing else. Master Ruan turns to you with a friendly smile, and the pressure of his Golden Core lies on your neck like a hand of ice. "And what does our guest see?" # mood: 0=fear, you=fear
+ ["I see a hand that will never hold a hammer again. He is worth nothing to you."]
    Your voice does not shake. Master Ruan looks at you for a long time, and it takes all your strength not to lower your eyes. "What a pity," he says at last. He takes a cup down from the shelf and turns it over, and a clerk wipes away the name. Smith Kang does not understand it until he is standing in the street. # mood: 0=calm, you=resolve
    Then he embraces first you and then a stone lion, and he weeps so loudly that people open their windows. "You have lied for a stranger, before a man who can crush you with one finger," says Hua Yeying beside you. "Do you know what such a seal is worth?" "No," you say. "Neither do I," she answers. "I have been calculating since we came out." # cg: ev_city_market_night # mood: 0=moved, you=relief
    ~ soul_do("favour")
    ~ setflag("hua_smith")
    ~ trait("cunning", 4)
    ~ dao(0.02)
    ~ log("Lied to Master Ruan of the Wanbao Pavilion, together with Hua Yeying, and a smith went free.")
+ {stones >= 200} [Count two hundred spirit stones onto the table]
    "I see a smith who owes you two hundred," you say. "Here they are." For the first time something moves in the friendly face of Master Ruan. He looks at the spirit stones as if they were not quite clean, and he counts them with his gloved fingers. "Then he belongs to you now," he says kindly. # mood: 0=shock, you=calm
    Smith Kang has already turned around on his knees towards you, with his forehead on the floor. "Get up," you say. "You belong to nobody. Go home." Hua Yeying does not say a word until you reach the bridge. "I had prepared everything for a lie," she says there. "It was a very good lie. It did not occur to me that somebody could simply pay." And she laughs until she has to hold on to the rail. # cg: ev_city_market_night # mood: 0=laugh, you=smile
    ~ money(-200)
    ~ soul_do("favour")
    ~ soul_do("respect")
    ~ setflag("hua_smith")
    ~ trait("righteous", 5)
    ~ rumour("{name} has bought the debt of Smith Kang from Master Ruan, and then sent the man home.")
    ~ log("Paid the debt of a smith to Master Ruan of the Wanbao Pavilion, and told the man that he belongs to nobody.")
+ {stones < 200} [§lock:200 spirit stones§Count two hundred spirit stones onto the table]
+ ["I see a good smith who is afraid."]
    It is the truth, and in the silence it sounds terrible. Smith Kang closes his eyes. "Thank you," says Master Ruan with real warmth. "Honest people have become so rare." He writes a name with a fine brush, and he puts the cup back on the shelf, a hundred and seven in all. # mood: 0=shock, you=calm
    Outside, Hua Yeying walks beside you for a long time without a word. "You only said what was true," she says at last. "I once did that, too. I am the last person who may be angry with you." Her face is grey with tiredness. "I will get him out some other way. It will take longer." At the next corner she turns off without a farewell. # cg: ev_city_market_night # mood: 0=sad, you=doubt
    ~ setflag("hua_smith_lost")
    ~ trait("honest", 6)
    ~ log("Told Master Ruan of the Wanbao Pavilion the truth about a smith. The smith had to stay.")
+ ["That depends. What do you pay your witnesses, Master Ruan?"]
    The old man smiles as if you had given him a present. "Eighty spirit stones," he says. "And my friendship." Then you see what he wants you to see: a strong hand, thirty good years, two hundred spirit stones and much more. You set your seal under it. The smith does not make a sound as they lead him away. # mood: 0=shock, you=greedy
    Hua Yeying waits for you outside in the rain. "I had one name on my list," she says. "Yours. I said to myself, this one is expensive, but not for sale." She gives a short laugh. "Now I have been wrong twice in my life. Good night, Fellow Daoist." # cg: ev_city_market_night # mood: 0=bitter, you=shame
    ~ money(80)
    ~ soul_do("insult")
    ~ setflag("hua_smith_lost")
    ~ setflag("hua_ruan_paid")
    ~ trait("ruthless", 5)
    ~ dao(-0.03)
    ~ log("Took eighty spirit stones from Master Ruan of the Wanbao Pavilion, and a smith lost his freedom.")
- ~ wait(2)
-> END

=== hua_5 ===
# id: hua_5
# title: The White Book
# trigger: soul
# cg: roof_night
# kind: people
{location != "wanbao_city": For this night you have come back to Wanbao City together. }It is midnight, and you are sitting on the highest roof of the Wanbao Pavilion, five floors above the street. Hua Yeying has taken off her shoes so that the tiles do not make a sound. On her knees lies a thick book bound in white leather. An hour ago it was lying under the pillow of Master Ruan. # mood: 0=calm, you=fear
"He sleeps for exactly four hours," she whispers. "When the bell of the fourth hour rings, the book must be back in its place. He opens it before he opens his eyes." She smiles while she says it, but the page trembles between her fingers. "Everybody who belongs to him is in here, with the price and the day. A hundred and seven names. No name has ever been crossed out, except for the dead." # mood: 0=fear, you=surprise
{flag("hua_smith"): "Then Smith Kang will be the first," you say. She turns some pages, and there he stands, with a thin line through him. She lays her finger on the line, and for a moment she looks almost happy.|You turn some pages, and there stands Smith Kang, two hundred spirit stones, thirty good years. The ink is still quite black. Neither of you says anything, and she turns the page.} You find healers in the book, and two sect elders, and a judge of the city watch. Each of them once needed help on one bad day. # mood: 0=think, you=shock
"Somebody has to hold the lamp," says Hua Yeying, "and I wanted it to be somebody whose hand does not shake." She pushes the lamp towards you. You have less than three hours, and the wind is cold. # mood: 0=resolve, you=resolve
+ [Take a brush, and copy the names until the bell rings]
    You take the left pages, and she takes the right ones. After the fortieth name your fingers have become stiff, and she breathes on hers to warm them. She whispers a sentence to nearly every name. This one plays the flute. That one has a son who believes that his father is travelling. By the end you no longer see a list. You see a hundred and seven people. # mood: 0=resolve, you=resolve
    "If he finds this copy, he will kill us both," she says, and she sews the thin roll into the lining of her robe. "He will do it very politely." # mood: 0=fear, you=calm
    ~ soul_do("favour")
    ~ setflag("hua_copy")
    ~ trait("righteous", 4)
    ~ log("Copied the white book of Master Ruan by night on a roof, together with Hua Yeying.")
+ ["Where do you stand in it?"]
    Her smile goes out. For a while you believe that she will not answer. Then she opens the book at page eighty-eight, without having to search. "Hua Yeying," it says there in a fine hand. "One Core-Condensing Pill. Result: failed." Behind the last word stands a small question mark in red ink. # mood: 0=shame, you=surprise
    "Such a pill is worth fifteen hundred spirit stones, and no shop sells it," she says. "He gave it to me some years ago." You bring the lamp closer. The question mark has been painted over again and again, at least once every year. He has never stopped asking himself. Hua Yeying sees it at the same moment, and all colour leaves her face. # mood: 0=terror, you=doubt
    ~ soul_do("respect")
    ~ setflag("hua_page")
    ~ trait("calm", 3)
    ~ log("Found Hua Yeying's own name in the white book of Master Ruan, with a red question mark behind it.")
+ ["What would the right buyer pay for this book?"]
    She looks at you from the side, and then she really calculates it. "Four thousand," she says. "Perhaps five. And before the next new moon all these people would be dead, for each of them knows something about somebody." She closes the book over her finger. "I calculated that on the way up. I calculate it with everything. I had hoped that you would not." # mood: 0=cold, you=greedy
    You hold the lamp for her, and she reads. For a long time she does not say a word to you. # mood: 0=bitter, you=think
    ~ soul_do("insult")
    ~ trait("cunning", 5)
    ~ log("Asked on a roof what the white book of Master Ruan would bring. Hua Yeying had hoped for another question.")
- Suddenly there are steps under you. A guard has come out onto the gallery. You cover the lamp and press yourselves flat against the tiles, and you both hold your breath until your ears ring. The steps stop, turn around, and go away. # mood: 0=fear, you=fear
Hua Yeying remains lying on her back and looks up at the stars. "Tell me something," she says. "What do you do with a secret that you could sell?" She says it as one talks about the weather. But she has closed her eyes, and she has stopped breathing. # mood: 0=closed, you=think
+ ["I go to the person to whom it belongs, and I say that I know it."]
    "Nobody does that," she says after a while. "You did not do it either," you answer. "On the first evening your crystal showed you something about me. I am still waiting." Now she sits up. In the light of the stars she looks very pale. "Three thousand years," she says. "It showed me three thousand years, and I looked into the face of somebody who had not seen {age < 30: thirty winters|a hundred winters}." # mood: 0=shock, you=surprise
    "And you have not sold it," you say. "No. I have been offered four hundred for anything at all about you." She shakes her head as if she did not understand it herself. "It is the most expensive thing that I have ever kept." Then the bell begins to ring, and you both run. # mood: 0=moved, you=moved
    ~ soul_do("favour")
    ~ setflag("hua_keep")
    ~ trait("honest", 5)
    ~ log("Learned on a roof that Hua Yeying's crystal has shown her three thousand years, and that she has never sold it.")
+ ["First I would ask who will die of it."]
    She does not move. For so long nothing comes from her that you turn your head. Tears are running from the corners of her eyes into her hair, and she does nothing about it. "I know somebody who forgot to ask that," she says at last. Her voice is quite calm. "She was twenty-two years old, and she was so proud of what she knew." # mood: 0=weep, you=shock
    You do not ask any further, and you see that she is grateful for it. When the bell rings, she wipes her face with her sleeve and puts the white book under her arm. "I will tell you one day," she says at the skylight. "Remind me of it when I pretend to have forgotten." # mood: 0=moved, you=moved
    ~ soul_do("favour")
    ~ setflag("hua_whom")
    ~ trait("righteous", 4)
    ~ log("Told Hua Yeying that one must first ask who will die of a secret. She wept, and did not say why.")
+ ["I sell it. Everything has its price. You taught me that."]
    "Yes," she says. "I did." She opens her eyes again and laughs a little, without any joy. "It is the usual answer. Thank you for not dressing it up." She stands up and holds out her hand for the lamp. # mood: 0=sad, you=cold
    When the bell rings, the book is back under the pillow, and nobody has noticed anything. She pays you ten spirit stones for the night, exactly counted, although nobody had spoken of a payment. You understand very well what she is telling you with it. # mood: 0=cold, you=shame
    ~ money(10)
    ~ soul_do("insult")
    ~ setflag("hua_sell")
    ~ trait("ruthless", 3)
    ~ log("Told Hua Yeying that every secret has its price. She paid you for the night.")
+ {soul_is("open")} [Do not answer. Lay your hand on hers]
    She opens her eyes and looks at your hand. "That is not an answer," she says. "No," you say. "I could take my hand away now. That would be the correct thing. One should not hold something when one does not know what it costs." She does not take it away. After a while her fingers turn around, very slowly, and close around yours. # mood: 0=shy, you=warm
    So you lie on the roof above the sleeping city, two people with cold feet and a stolen book, and neither of you says anything clever. When the bell rings, you both start as if it had caught you. "You owe me an answer," says Hua Yeying, and her ears are red. "I will wait for it. With interest." # mood: 0=love, you=smile
    ~ soul_do("warm")
    ~ soul_do("favour")
    ~ setflag("hua_warm")
    ~ trait("calm", 3)
    ~ log("Lay on the highest roof of Wanbao City with Hua Yeying, hand in hand, until the bell rang.")
- -> END

=== hua_6 ===
# id: hua_6
# title: The Water Stands Still
# trigger: soul
# cg: waterfall
# kind: people
She has asked you to come to a waterfall in the hills, an hour away from the last house. There the water makes so much noise that nobody can listen. Hua Yeying has checked the path behind you twice. Now she pulls the ring from her finger and lays it on a rock, and without it her hand looks strangely bare. # mood: 0=fear, you=doubt
"What do you see when you look at me?" she asks. "Foundation Establishment, Peak Stage," you say. She nods. "That is what everybody sees. Master Ruan, too." She closes her eyes and breathes out slowly, as if she were putting down a load that she had been carrying for years. # mood: 0=closed, you=think
The waterfall stops. A thousand drops hang motionless in the air, and in each of them burns a tiny golden sun. No bird sings any more. {realm >= 3: You know this light, for it burns in your own dantian, and the hair on your arms stands up.|The pressure of a whole realm sinks upon your shoulders, and you have to put one hand on the rock so that your knees do not bend.} Hua Yeying is standing in the middle of it with golden eyes. She has a Golden Core! # mood: 0=power, you=awe
Then the water falls again, and she is only a woman in violet silk who is shivering. "The pill did not fail," she says. "I told him that it did. If it fails, I owe him an apology. If it succeeds, I belong to him, my eyes and my judgement. That is in the contract. I would sit behind his curtain and tell him what people are worth, so that he knows whom he should buy next. A Golden Core lives for five hundred years." # mood: 0=bitter, you=shock
She looks at you, and she is afraid, and she does not hide it. "Nobody knows this except for you. I have sold many secrets. I have never given one away before. I wanted to know what it feels like." She tries to smile. "It feels awful." # mood: 0=fear, you=moved
+ ["Then I will give you one in return. I have lived before."]
    You tell her everything. You tell her about nine mountains, about the tea on the last night, and about three disciples with drawn swords. She does not interrupt you a single time. "Three thousand years," she says at the end, very quietly. "So the crystal was right. I had it repaired twice because of you." # mood: 0=awe, you=sad
    Then she becomes serious. "They burn you every winter," she says. "I have thrown straw myself. I am sorry." You had not known that you were waiting for somebody to say that. For a moment you cannot speak. "Now each of us could ruin the other," you say hoarsely. "Yes," says Hua Yeying, and she puts the ring on again. "It is the first fair contract of my life." # mood: 0=moved, you=weep
    ~ soul_do("favour")
    ~ setflag("hua_told")
    ~ trait("honest", 6)
    ~ dao(0.02)
    ~ log("Hua Yeying showed you her Golden Core, and you told her who you were three thousand years ago.")
+ ["Show me what it can do. I will not be careful, either."]
    She stares at you. Then something wakes up in her face that you have never seen there. "For three years I have not struck a single honest blow," she says. She ties up her sleeves. "Please do not hold back. I have no idea how strong I am!" The gravel begins to float around her feet. # fight: soul_spar # mood: 0=joy, you=resolve
    -> hua_6_after
+ ["Why today? What has happened?"]
    "He has invited a healer from the Yunmu Mountains," she says. "The man can lay two fingers on somebody's wrist and look into the dantian. At the end of the year everybody in the house is to be examined. For our health." She laughs, and it sounds bitter. "If I vanish one day, I want one person to know that I did not go on a journey." # mood: 0=fear, you=doubt
    So you make a plan, soberly, like two merchants. Every new moon she will send you a price list. As long as there is a mistake in it, all is well. "And if there is no mistake in it?" you ask. "Then somebody else has written it," says Hua Yeying. Her hands are quiet again. "I should have told somebody years ago." # mood: 0=relief, you=resolve
    ~ soul_do("favour")
    ~ setflag("hua_list")
    ~ trait("calm", 5)
    ~ log("Hua Yeying showed you her Golden Core. If her price list ever comes without a mistake, she is in danger.")
+ ["Do you know what Master Ruan would pay me for this?"]
    She turns as white as the foam behind her. "Yes," she says. "Six hundred. I calculated it before I asked you to come. I calculate everything." She picks up her ring, and it takes her two attempts to put it on. # mood: 0=shock, you=sneer
    "It was a joke," you say. "No," says Hua Yeying. "It was a question. You wanted to see my face, and now you have seen it." She goes down the path before you with a straight back, and she does not once look around. In the valley she says good night to you, politely, as to somebody who has bought something. # mood: 0=cold, you=shame
    ~ soul_do("insult")
    ~ setflag("hua_threat")
    ~ trait("ruthless", 4)
    ~ dao(-0.01)
    ~ log("Hua Yeying showed you her Golden Core, and you asked what Master Ruan would pay for it.")
- -> END

=== hua_6_after ===
{won:
    When the spray has settled, she is sitting in the middle of the pool, up to her waist in the water, and her bun has come undone. She looks at you. Then she begins to laugh, louder and louder, until the rocks answer. "I lost!" she cries. "With a Golden Core! Do you know what that means? I am terribly bad at it!" # mood: 0=laugh, you=surprise
    You pull her out of the water. "I have never been bad at anything before that I liked," she says, still breathless. She wrings out her sleeves, and she looks happier than you have ever seen her. "Again, next month. Tell nobody. And tell me everything that I did wrong." # mood: 0=joy, you=laugh
- else:
    You are lying on your back in the shallow water, and the sky above you is turning. Hua Yeying's face appears over you, dripping wet and full of horror. "Are you alive? Say something! Say a number!" "Seven," you groan. She sits down in the water beside you, and she is so relieved that she begins to laugh, and she cannot stop. # mood: 0=fear, you=hurt
    "I broke a rock," she says in wonder. "Did you see it? I have carried this around with me for three years like stolen goods. I had no idea that it could be beautiful." You had seen the rock, from very close. She helps you up, and she does not let go of your arm until you are back on the path. # mood: 0=joy, you=smile
}
~ soul_do("favour")
~ setflag("hua_spar")
~ trait("hot", 4)
~ insight(0.05)
~ log("Hua Yeying showed you her Golden Core, and then what it can do. A waterfall has one rock less now.")
-> END

=== hua_7 ===
# id: hua_7
# title: The Third Willow
# trigger: soul
# cg: gate_night
# kind: people
Hua Yeying is standing before your gate in the grey robe, with a basket of white chrysanthemums on her arm. Snow is lying on her hair. She must have been standing there for a long time. "This year I did not want to send them," she says. "I wanted to go myself. I have come as far as your gate. From here on I cannot do it alone." # mood: 0=fear, you=surprise
{
- flag("hua_flowers"):
    "You know the way," she adds. "You have carried them there before." # mood: 0=moved, you=calm
- flag("hua_followed"):
    "You know the way," she adds. "The carter saw you behind his cart, that time. I waited to see whether you would tell me yourself." You feel your face grow hot. "I know why you did it," she says. "I would have done the same. Come." # mood: 0=calm, you=shame
- flag("hua_whom"):
    "You asked me who dies of a secret," she adds. "I said that I would tell you one day. It is today." # mood: 0=sad, you=calm
- else:
    "You do not have to say anything there," she adds. "It is enough if you are standing beside me." # mood: 0=sad, you=calm
}
Two days later you are standing under the third willow behind the pass. The stone is grey and clean, and there is no name on it. Hua Yeying puts down the flowers, and then she kneels in the wet grass, silk or no silk. # cg: ev_old_grave # mood: 0=sad, you=sad
"He was my first partner in the trade," she says. "We had one table, one lamp and one purse. He taught me how to look at a thing until it tells you the truth. I was twenty-two. A friendly man in white gloves gave me forty spirit stones for a single sentence. He wanted to know where my partner slept that night, because of a debt. It was correct information. I was so proud that my information was always correct." # mood: 0=bitter, you=shock
Her voice breaks. "They only wanted to frighten him, I thought. In the morning he was dead. I have never told this to anybody." She is weeping now, without a sound, and she does not hide her face from you. # mood: 0=weep, you=sad
+ ["You did that. It was true, and he died of it."]
    She flinches, and then she nods, several times. "Yes," she says. "Yes. I did that." She breathes in deeply, like somebody who comes up out of deep water. "I always knew what people would say if I told them. That I could not have known it. That it was not my fault. I would have had to thank them for it, and I would never have spoken to them again." # mood: 0=weep, you=resolve
    She wipes her face with her sleeve. "You are the first one who has not given me a discount." # mood: 0=relief, you=calm
    ~ soul_do("respect")
    ~ soul_do("favour")
    ~ setflag("hua_hard")
    ~ trait("honest", 5)
+ ["What was he like when he was alive?"]
    She looks at you as if you had spoken a foreign language. Nobody has asked her this, for nobody knew about him. "He could not count," she says slowly. "He once sold a chamber pot as the crown of a queen. The next day he ran after the buyer through half the city to apologise, and the buyer did not want to give it back!" And in the middle of her tears she has to laugh. # mood: 0=laugh, you=surprise
    Then she tells you more. He sang when he was afraid. He gave his gloves away every winter, and every winter he was surprised that his hands were cold. She has kept all of it, for all these years, and she has never been able to show it to anybody. # mood: 0=moved, you=warm
    ~ soul_do("favour")
    ~ setflag("hua_alive")
    ~ trait("humble", 4)
+ ["I once lay on the other side of such a stone. I can tell you what they think."]
    {flag("hua_told"): She knows what you mean, and she holds her breath.|She looks up. You had not planned to say it. But you tell her, there in the wet grass: a last night, three thousand years ago, and swords in the hands of people whom you had trusted.} "At first there is only anger," you say. "For a long time. I wanted all of them to suffer as I had suffered." # mood: 0=shock, you=sad
    "And then?" she whispers. "Then I began to ask why. And after that I could no longer be angry in the same way." You look at the stone. "I cannot speak for him. But I have never wished that one of them would kneel in the wet grass for the rest of his life." Hua Yeying lays her forehead against the stone and stays like that for a long time. # mood: 0=weep, you=moved
    ~ soul_do("favour")
    ~ setflag("hua_told")
    ~ trait("righteous", 5)
    ~ dao(0.03)
- When it grows dark, she takes a small chisel out of the basket, from under the flowers. "I bring it to the wall every year, and every year I take it home again," she says. "I have told everybody that the grave has no name because he had enemies. The truth is that I was afraid. Somebody could have asked who had put up the stone." # mood: 0=shame, you=think
+ ["Write his name. I will hold the lamp."]
    She sets the chisel on the stone, and it slips three times. Then it holds. You bring the lamp close, and she cuts one stroke after the other, until her fingers are bleeding and the moon stands over the willow. *Pei Song*, it says there. "Pei Song," she reads aloud. She has not spoken these two words since she was twenty-two. # mood: 0=weep, you=calm
    "The second stroke is crooked," she says after a while. "He would not have noticed it." On the way back she walks beside you quietly, and once she says the name again, only to hear that she can do it. # mood: 0=relief, you=moved
    ~ soul_do("favour")
    ~ setflag("hua_name")
    ~ trait("loyal", 5)
    ~ log("Held the lamp while Hua Yeying cut a name into a nameless stone: Pei Song.")
+ ["Leave it empty until you can say his name without trembling."]
    She thinks about it. Then she lays the chisel at the foot of the stone, beside the flowers, and does not take it with her again. "So I must come myself from now on," she says. "Every year, until it is finished. I cannot send a carter who does that for me." # mood: 0=think, you=calm
    "That was my thought," you say. She looks at you from the side, and for the first time in two days a little of the old mockery is in her eyes. "You make bargains in which I always have to work," she says. "Nobody in Wanbao City would dare." # mood: 0=smile, you=smile
    ~ soul_do("respect")
    ~ setflag("hua_blank")
    ~ trait("calm", 5)
    ~ log("Went with Hua Yeying to the nameless grave of her first partner. She will come back every year now, until she can write his name.")
+ ["Then write that, too. His name, and yours, and the forty spirit stones."]
    Her face turns white, and you believe that you have gone too far. But then she kneels down again and begins. It takes until midnight. *Pei Song. Sold by Hua Yeying for forty spirit stones.* Everybody who passes will be able to read it. "Now nobody can sell this about me any more," she says, and she looks at her bleeding fingers in wonder. # mood: 0=shock, you=cold
    A month later the whole of Wanbao City knows it. Some people no longer sit down at her table. Those who still come lie to her less. # mood: 0=resolve, you=think
    ~ soul_do("respect")
    ~ setflag("hua_name")
    ~ setflag("hua_sentence")
    ~ trait("ruthless", 3)
    ~ rumour("Behind the pass stands a grave on which Hua Yeying of the Wanbao Pavilion has written her own guilt with her own hand.")
    ~ log("Hua Yeying wrote her guilt on the grave of her first partner, because you told her to: sold for forty spirit stones.")
+ {soul_is("open") and not soul_is("loved")} [Hold the lamp for her. And on the way back, tell her that you love her]
    She writes the name, *Pei Song*, and you hold the lamp. You say nothing about yourself in front of this stone. Only when you have left the pass behind you and the first stars come out, you stop. "I love you," you say. "I do not want to buy anything with it. I only want you to know it." # cg: roof_night # mood: 0=shock, you=resolve
    {
    - flag("hua_warm"):
        Hua Yeying looks at you for a long time. She has tears on her lashes, and she is smiling. "On that roof I held your hand, and since then I have been trying to work out what it costs me," she says. "I have given up. I love you, too. Yes." The kiss is cold from the wind and warm from her mouth, and afterwards she keeps hold of your sleeve the whole way down. # mood: 0=love, you=love
        ~ soul_do("lover")
        ~ soul_do("warm")
        ~ log("Hua Yeying cut the name of Pei Song into the stone. On the way back you told her that you love her, and she said yes.")
    - else:
        Hua Yeying lowers her eyes. "Today I would say yes because I am sad, and because you held the lamp," she says at last. "That would be a bad bargain for you. Ask me again when I no longer belong to anybody. I would like to have something of my own when I answer you." "I can wait," you say, and she presses your hand once, very hard. # mood: 0=moved, you=calm
        ~ soul_do("warm")
        ~ setflag("hua_asked")
        ~ log("Hua Yeying cut the name of Pei Song into the stone. On the way back you told her that you love her, and she asked you to wait until she is free.")
    }
    ~ soul_do("favour")
    ~ setflag("hua_name")
    ~ trait("honest", 5)
- ~ wait(4)
-> END

=== hua_8 ===
# id: hua_8
# title: White Gloves
# trigger: soul
# cg: patriarch_supper
# kind: people
{location != "wanbao_city": You have come back to Wanbao City because of a letter. }The invitation was written on white paper, and it was so polite that you read it three times. Now you are sitting on a terrace above a lotus pond, and Master Ruan is pouring tea with his white gloves. At his right hand sits Hua Yeying with lowered eyes. She has greeted you like a stranger, and you understand that this is a warning. # mood: 0=cold, you=doubt
{flag("hua_ruan_paid"): "You were very useful to me once," says Master Ruan warmly. "I do not forget that."|"We met because of a poor smith," says Master Ruan warmly. "I have thought of you often since then."} He sets a new cup before you, as thin as a petal. You lift it and look at the bottom. There stands your own name, in a fine hand: {name}. # mood: 0=fear, you=shock
"When my appraiser had seen you for the first time, I asked her what the crystal had shown," he goes on. "'Nothing special,' she said. She has said 'stolen' to me, and 'worthless', and once even 'charming'. She has never said 'nothing special'." He smiles at her like a father. Hua Yeying does not move. {soul_is("loved"): Only her ear, the one that you kissed this morning, has turned white.|Only the cup in her hand gives off a very soft ringing.} # mood: 0=fear, you=think
"You will never be in need again," says the old man to you. "Pills, protection, a door that is always open. I do not ask for anything that hurts. I only ask that you drink." That is the custom of his house, and all of Wanbao knows it. Whoever drinks from the cup with his own name has agreed. # mood: 0=calm, you=fear
Hua Yeying lays her hand on the table. One finger moves, by the width of a hair: no. # mood: 0=fear, you=resolve
+ [Turn the cup upside down, and push it back to him with both hands]
    "I am not thirsty, Master Ruan," you say, and you bow exactly as deeply as politeness demands. It is a no that nobody can call an insult. The old man looks at the bottom of the cup, where your name is drying in the evening air. "How rare," he says, and it sounds almost like respect. "Most people at least ask me how much." # mood: 0=relief, you=calm
    ~ soul_do("respect")
    ~ setflag("hua_cup")
    ~ trait("calm", 5)
    -> hua_8_light
+ ["Strike out her name, and I will drink."]
    "No!" says Hua Yeying, and it is much too loud. A frog jumps into the pond. Master Ruan puts the teapot down very slowly. "For a pill that failed?" he asks with interest. "You would give yourself for somebody who owes me nothing but an apology?" He looks from you to her and back again, and you see how he puts two things together. # mood: 0=terror, you=resolve
    Under the table her foot strikes your shin with full force. But when you look at her, her eyes are full of tears. # mood: 0=moved, you=pain
    ~ soul_do("favour")
    ~ setflag("hua_offered")
    ~ trait("loyal", 6)
    -> hua_8_light
+ [Throw the cup into the pond]
    The thin porcelain breaks on a stone, and the sound goes through the whole house. Somewhere above you a hundred and seven cups begin to ring on their shelf. Master Ruan closes his eyes for a moment, in real pain. "That was a very beautiful piece," he says. Then the paper doors open, and two hired blades step out onto the terrace. # fight: auction_blades # mood: 0=shock, you=angry
    -> hua_8_after
+ [Look at Hua Yeying, and then at him. "The pill did not fail. What do you pay for that?"]
    "Six hundred," says Master Ruan at once, as if the sum had been lying ready for years. Hua Yeying does not cry out. She only looks at you, and it is the look with which she examined the grey pearl: one breath, two, three. "Genuine," she says tonelessly. "I called it genuine." # mood: 0=hollow, you=greedy
    He takes down a cup, moistens his brush, and paints over the red question mark. She will sit behind his curtain now, and tell him what people are worth, and she will always be right. The bag is heavy. On the way out you hear how he pours tea for her and asks whether she is cold. You will see her now and then, behind the silk. She will never speak to you again. # mood: 0=closed, you=shame
    ~ money(600)
    ~ soul_do("betrayal")
    ~ setflag("hua_sold")
    ~ trait("ruthless", 10)
    ~ dao(-0.08)
    ~ rumour("Hua Yeying of the Wanbao Pavilion has a Golden Core, they say, and she belongs to Master Ruan now for five hundred years.")
    ~ log("Sold the secret of Hua Yeying to Master Ruan for six hundred spirit stones.")
    -> END

=== hua_8_after ===
{won:
    One of them lies in the lotus, and the other one drags him out and does not look back. Your breath comes in gasps. Master Ruan has not even put down his teapot. "Strong as well," he says thoughtfully. "She did not mention that, either." # mood: 0=awe, you=resolve
- else:
    You are lying on the boards, and a boot is pressing your cheek into the spilled tea. "Gently," says Master Ruan. "That is a guest." The boot disappears, and he himself helps you up with his gloved hand. It is the most frightening thing that he could have done. # mood: 0=terror, you=hurt
}
~ soul_do("respect")
~ setflag("hua_cup")
~ trait("hot", 5)
-> hua_8_light

=== hua_8_light ===
"Then I would at least like to know what I am losing," says Master Ruan with a sigh. He does not even stand up. {realm >= 4: You could crush him, and he knows it. So his killing intent does not turn against you. It falls on the old gardener who is raking the path behind you, and the man collapses without a sound.|The pressure of three hundred years falls upon you like a mountain. The table splits. You taste blood, and your heart stumbles, and then it stops beating.} # mood: 0=shock, you=terror
And then it is over. Golden light stands above the pond, and in the middle of the night every lotus opens. Hua Yeying is standing in front of {realm >= 4:the old man|you} with spread arms. "Stop it!" she screams. "Do not touch {realm >= 4:him|{male: him|her}}!" Her Golden Core shines through her robe like a small sun. She did not think about it for a single breath. # mood: 0=rage, you=awe
It becomes very quiet. She looks down at her shining hands, and horror appears in her face. Master Ruan claps softly with his white gloves. "There it is," he says tenderly. "It did not fail." Now you understand. He never wanted you at all. The cup with your name was only the bait. # mood: 0=terror, you=shock
"I will call out the debt at the great auction, my dear, so that everything is done according to the law," he says. "Until then, please rest." On the stairs she holds on to your arm, for her knees are giving way. "I calculated everything," she whispers. "For years. And then I did not calculate at all." She sounds shocked. She also sounds a little proud. # mood: 0=hollow, you=moved
~ soul_do("favour")
~ setflag("hua_seen")
~ log("Hua Yeying showed her Golden Core to Master Ruan in order to protect somebody at his table. He will call out her debt at the great auction.")
-> END
