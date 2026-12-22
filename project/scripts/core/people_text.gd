class_name PeopleText
extends RefCounted
## M1b.3 E (DESIGN/20): what the twelve say on the People screen. Scenes are in ink/events/people_*.ink.
## cold / plain / warm: small talk by opinion. yes / no: how your tone landed. love / thanks: gifts. won / lost: you
## won or lost the spar. help: a favour. enemy: you turned on them.

static func line(id: String, band: String, n: int) -> String:
	var a: Array = TEXT[id][band]
	return a[n % a.size()]

static func reply(id: String, taste: int) -> String:
	if taste == 0:
		return "You talk a little longer, about nothing much."
	return TEXT[id].yes if taste > 0 else TEXT[id].no

static func gift(id: String, loved: bool) -> String:
	return TEXT[id].love if loved else TEXT[id].thanks

static func spar(id: String, won: bool) -> String:
	return TEXT[id].won if won else TEXT[id].lost

const TEXT := {
	"old_liu": {
		"cold": ["\"Gate's open. Gate's shut. That's all the conversation I sell to you.\"", "Old Liu looks into his gourd until you go away."],
		"plain": ["\"They repainted the gate in the spring. Same red. It was a better red once.\" He doesn't say when.", "\"Thirty-one went down the mountain this month with a basket on their back. I counted thirty come up. I'm bad at counting, mind.\"", "\"Rain tomorrow. My knee says so, and my knee is older than the Weather Hall.\""],
		"warm": ["He pushes the gourd toward you, remembers how old you are, and pulls it back. \"Tea, then. Sit.\"", "\"You hold a broom like someone who used to hold a brush,\" he says, and then talks about pickles for a quarter of an hour.", "\"I had a master once. Terrible temper. Drew circles on everything: tables, walls, me.\" He smiles at the road."],
		"yes": "He grunts and moves over on the bench. From him that is a lot.", "no": "\"Save that for the elders. They have to be thanked for breathing.\"",
		"love": "The stones are gone before you see his hand move. \"For the roof of the gatehouse,\" he says. The gatehouse has no hole in it. It has a wine jar.", "thanks": "He turns it over twice. \"Nobody has given me one of these since the river ran the other way.\"",
		"won": "He sits down in the dust, laughing until he coughs. \"Good. Again when I'm younger.\"", "lost": "You never saw the broom move. \"Your feet were asking me a question,\" he says. \"So I answered.\"",
		"help": "He draws nine circles in the dust with the wine gourd, each inside the last, and tells you to look at the space between them. Then he tells you what somebody told him about it, a very long time ago. By morning you understand a little of it.",
		"enemy": "He listens to all of it. Then he shuts the small gate, gently, with himself on the other side. \"I've waited for worse people,\" he says through the wood. \"I only thought you were a better one.\""},
	"su_wan": {
		"cold": ["She keeps sweeping. The dust goes over your shoes.", "\"I have nine rooms left to clean. Was there something?\""],
		"plain": ["\"The kitchen gives out the burnt rice after the second bell. If you say it's for the pigs, they give you more.\"", "\"My brother went to the Law Hall's farm in the south. He says the food is good. He always writes that first, because I always ask it first.\"", "She shows you how to carry two buckets so that the pole does the work. She has clearly shown a lot of people."],
		"warm": ["\"I kept you a sweet bun. It was round when I put it in my sleeve.\"", "\"Do you ever count the beds in the servants' hall? I do. I wish I didn't.\"", "She has learned the second verse of the breathing chant by listening under a window, and recites it to you, very fast, before anyone comes."],
		"yes": "Her shoulders come down a little. She talks for longer than she meant to and has to run for the bell.", "no": "She says \"Yes, of course\" in the voice she uses for stewards, and picks up her broom.",
		"love": "She smells it, closes her eyes, and tells you the three things it's good for. Then she hides it where nobody will find it.", "thanks": "\"For me?\" She looks behind her to make sure.",
		"won": "\"I hit you once,\" she says, out of breath and delighted. \"I did, didn't I? I hit you once.\"", "lost": "She stands over you with her hand on her mouth. \"I'm so sorry. Was that the right move? Should I do it again?\"",
		"help": "Two evenings later there is a bundle on your step, tied with grass: bath herbs, washed, sorted and dried. She must have been up on the north slope before every shift.",
		"enemy": "She doesn't argue. She gives you back the bowl you lent her, washed. After that the servants stop talking when you come in, all of them, everywhere."},
	"zhou_hao": {
		"cold": ["\"Oh, look. It walks.\" Two of his friends laugh, a little late.", "He puts his shoulder into you as he passes. \"Mind where I'm going.\""],
		"plain": ["\"Ninth layer at twenty-two. Know how many in this hall can say that?\" He waits. You're supposed to ask.", "\"My uncle says I have the bones for the inner gate. He says it every year.\"", "He is teaching three smaller disciples a sword form, and he's better at it than you expected. He sees you watching and starts shouting at them."],
		"warm": ["\"Sit. You're the only one here who doesn't laugh before I've finished the joke.\"", "\"Don't go into the Law Hall by the side door,\" he says, not looking at you. \"No reason. It sticks.\"", "He pays for the tea and then tells you three times that he paid for the tea."],
		"yes": "He grins and hits you on the arm. It hurts. It's meant kindly.", "no": "\"Why are you looking at me like that? Say something, or go and be quiet at somebody else.\"",
		"love": "\"Finally, someone with manners.\" It's in his sleeve already.", "thanks": "\"What am I supposed to do with this?\" He keeps it, though.",
		"won": "\"I slipped.\" He looks round to see who was watching. \"The ground's wet. Everybody saw it was wet.\"", "lost": "He helps you up, loudly, so that everyone can see him helping you up.",
		"help": "He goes into the Mission Hall with his thumbs in his belt. You hear his uncle's name twice. He comes out and says, \"Some of your old tasks were counted wrong. They're counted right now. You didn't see me.\"",
		"enemy": "His face goes through surprise, and then, for a moment, through hurt. Then it settles into something he's had more practice with. \"Good,\" he says. \"I was getting bored of being nice.\""},
	"fang_ji": {
		"cold": ["\"Child. I've been hearing your name. I do hope I stop.\"", "He smiles and doesn't invite you to sit."],
		"plain": ["\"And how are you eating? Sleeping? Good. The young forget to look after the body. It is, after all, the thing of value.\"", "He is writing in a ledger. He turns it over, without hurry, while he greets you.", "\"I began as a servant, you know. People find that touching.\""],
		"warm": ["\"One sees so little sense in the young. You, I think, understand that a mountain has a cost, and that somebody has to do the sums.\"", "He pours the tea himself. The cups are bone, very thin and very white.", "\"If anyone in the servants' hall should seem unhappy, I'd take it as a kindness to be told. Unhappy people wander off.\""],
		"yes": "\"How refreshing,\" he says, and seems to file you in a different drawer.", "no": "\"Ah,\" says the elder. He lets the silence go on until it is you who fills it.",
		"love": "He holds it to the light and works out its price; you can see it happen. \"You have an eye, child.\"", "thanks": "\"How thoughtful.\" A servant carries it away before you've left.",
		"won": "He steps back and dusts his sleeve. He had both hands behind him the whole time. \"I gave you that one. Remember who gives you things.\"", "lost": "One finger, once, under the ribs. \"There,\" he says kindly. \"That's where it would go in.\"",
		"help": "\"You were quite right to come to me.\" He counts two pills into your palm from a jar with no label. He writes something in the ledger, and doesn't turn it over fast enough: it is your name.",
		"enemy": "\"I see,\" says Elder Fang Ji. He doesn't sound angry. He reaches for his brush and draws one neat line under something. \"Do take care on the stairs.\""},
	"shen_lan": {
		"cold": ["\"You came for a lesson. Here it is: I'm busy.\"", "She marks your exercise without looking up. There is a lot of red."],
		"plain": ["\"A formation is a promise made in stone. So find out who is promising, and to whom.\"", "\"How long can you look at one line without wanting it to end? Yesterday it was forty breaths. Again.\"", "She has moved every piece on the board by one square since yesterday, and wants to know when you noticed."],
		"warm": ["\"You did that well,\" she says, and glances at the door. \"So we'll say it was done adequately.\"", "\"If I ever send you to buy ink at Cloudmist Town after dark, take your good boots. That's all. Practise.\"", "She has fallen asleep over a map. When you put a blanket on her shoulders she says, clearly, \"Not this one. He's had enough,\" and doesn't wake."],
		"yes": "She puts down her brush. That doesn't happen often.", "no": "\"Flattery is a formation too,\" she says. \"A cheap one. I can see all your stones.\"",
		"love": "\"Clearwort. Picked at the right hour, too.\" She breathes it in. \"My own master used to burn this, the week he died.\"", "thanks": "\"You should be spending that on yourself.\" She puts it on the shelf where she can see it.",
		"won": "\"I was fighting at a tenth of my strength,\" she says, \"and that last step would have worked at a fifth. Show me again.\"", "lost": "\"You lost eleven breaths ago, when you decided I'd go left. Where did that idea come from?\"",
		"help": "She bars the door and gives you a whole evening, no riddles this time. She draws the thing plainly, line by line, and burns each sheet when you've understood it.",
		"enemy": "She goes on wiping her brush until it's clean. \"I've buried six disciples,\" she says. \"I thought I knew all the ways to lose one.\""},
	"bai_ruxue": {
		"cold": ["She looks at your stance, then at the sky, as if the sky were better made.", "\"You're standing in my line.\""],
		"plain": ["\"Four hundred cuts before breakfast. The first three hundred are to get rid of yesterday.\"", "\"Your left foot lies about where you're going. Fix it, or learn to lie with the right one too.\"", "There is frost on the grass around her in a perfect circle. A snail has stopped at the edge to think it over."],
		"warm": ["\"I had a wooden sword with a rabbit on it,\" she says, with no warning. \"If you repeat that, I'll know who did.\"", "She corrects your grip without a word and stays for a second set. People are staring. She has never stayed for a second set.", "\"When the Patriarch asks what you dream about,\" she says, eyes on her blade, \"dream about nothing.\""],
		"yes": "She gives a short nod, the kind she gives a clean cut.", "no": "The air around your cup turns cold enough to crack it.",
		"love": "\"This is the right one.\" She sounds almost annoyed. \"How did you know which one?\"", "thanks": "\"It isn't necessary.\" She takes it with both hands all the same.",
		"won": "She looks at the cut in her sleeve for a while. \"Tomorrow,\" she says. \"The same hour. Don't be late.\"", "lost": "The point stops a finger's width from your throat. \"Better than last time. You were dead later.\"",
		"help": "She takes you above the snow line and makes you stand under the waterfall, and stands there herself, one step further in. When you come down your qi runs like cold water: slower, and all in one direction.",
		"enemy": "\"Then we understand each other,\" says Bai Ruxue. The frost reaches your shoes, stops there very exactly, and stays."},
	"xiao_chengfeng": {
		"cold": ["\"The new treasure. Do they polish you every night, or only before guests?\"", "He reads a scroll while you talk. It's upside down. He dares you to say so."],
		"plain": ["\"Do you know what the last golden disciple is called? Nor does anyone.\"", "\"Ninety-one out of a hundred on the Nine Gates paper. The hall still has it framed. I pass it on the way to breakfast.\"", "He has a crowd around him, and he's very funny, and he looks at the back of the crowd to see if you're laughing."],
		"warm": ["\"Your answer on the third gate was wrong,\" he says, \"and better than the right one. I've been furious since Tuesday.\"", "\"If you beat me, do it properly. I couldn't stand being beaten by luck.\"", "He slides half his notes across the table. The margins are full of drawings of the elders as geese."],
		"yes": "He laughs, the real one, which is shorter.", "no": "\"Please don't. I have people for that.\"",
		"love": "\"You killed this yourself?\" He's impressed, and it costs him something. \"Hm.\"", "thanks": "\"A present. How do I know it isn't poisoned? No, don't tell me. It's more flattering.\"",
		"won": "He stays on one knee longer than the blow deserved. Then he claps, slowly, and means it. \"Again. I saw how you did that.\"", "lost": "He bows to the watchers, and then, a little lower, to you.",
		"help": "\"I owe you nothing, and this isn't a gift. I'm bored.\" The Mission Hall finds that a formation repair of his was really done by you. It was very well done, too.",
		"enemy": "\"Oh, thank Heaven,\" says Xiao Chengfeng pleasantly. \"I was so tired of being fair.\""},
	"qin_wuya": {
		"cold": ["\"You're thinner,\" says the Patriarch sadly. \"That won't do at all.\"", "He feeds the fish. He leaves a place for you on the bench. He waits."],
		"plain": ["\"Come, sit in the sun with an old man. You have such a good colour. Your meridians must be wide as rivers.\"", "\"I knew the founder's grandson. A dull boy. Strong lungs, though.\"", "He asks after your sleep, your food, your knees and your dreams, in that order, and remembers every answer from last time."],
		"warm": ["\"I've had many disciples. You're the first I would have liked to be.\" He laughs, and pats your hand, and doesn't let go of it straight away.", "\"Nascent Soul! That's when a life truly begins. How I look forward to yours.\"", "He gives you his own cushion. It is warm. The hall is full of portraits of young people, and none of them is smiling quite the way he is."],
		"yes": "\"What a comfort you are,\" he says, and his thumb rests on your wrist, on the pulse.", "no": "For a moment nothing at all lives in his face. Then the grandfather comes back. \"Spirit! Good. Spirit is good.\"",
		"love": "\"For my tea? You shouldn't have.\" He sends the cup back and forth under his nose. \"I hardly taste things now. But I remember tasting.\"", "thanks": "\"Keep your strength for yourself, child. It's so much better kept there.\"",
		"won": "", "lost": "",
		"help": "\"Of course. Of course! Nothing is too good for you.\" The pill is worth more than the pavilion you're standing in. He watches you put it away, and then he watches where you put it.",
		"enemy": "\"There, there,\" says the Patriarch. \"I was angry at your age, too.\" He goes back to his fish. Behind you, without a sound, somebody has closed the garden gate."},
	"granny_mei": {
		"cold": ["\"Mm,\" says Granny Mei, with four needles in her mouth.", "\"Soup's gone,\" she says. The pot is steaming."],
		"plain": ["\"Hold this thread. No, tighter. You'd think nobody ever taught you to be useful.\"", "\"They bring me the torn ones. Coats, banners, now and then an arm.\" She bites off the thread.", "\"Eat first. Whatever it is, eat first. It'll still be terrible in a quarter of an hour.\""],
		"warm": ["She has mended your sleeve without asking. Inside the cuff, where no one will look, there is a very small plum blossom.", "\"I had legs like a deer,\" she says. \"I used them to walk out of here, once. He was ever so nice about it.\"", "\"If you feel a bit cold just here,\" and she taps the middle of your chest, \"you come and tell Granny. Not the healers. Granny.\""],
		"yes": "She shifts her cushions so there's room for you by the brazier.", "no": "\"You can take that voice outside, and leave it there.\"",
		"love": "\"Now where did you find this at your age?\" She puts it straight into the pot, and into your bowl.", "thanks": "\"Silly child. Wear a scarf.\"",
		"won": "", "lost": "",
		"help": "\"Shirt off that shoulder. Hush.\" The needle goes in so fast that you only feel the thread. When she ties the knot, everything that hurt has stopped. She tucks a pill in your collar. \"For the next time you're stupid.\"",
		"enemy": "She puts the lid on the pot. \"I've been frightened of cleverer people than you,\" says Granny Mei, \"and fed them, too. Off you go.\""},
	"chi_yao": {
		"cold": ["A puppet opens the door, looks you over with glass eyes, and closes it.", "\"I'm told you're saying things about me. Do try to make them interesting.\""],
		"plain": ["\"Everyone in this sect is holding a knife behind their back. I just find it rude not to compliment the knife.\"", "She's repainting a puppet's eyebrows. \"Surprised, or sad? He was a tax collector.\"", "\"I'll give you a secret for nothing: the elder with the red beard dyes it. You see? Now you wonder what I want.\""],
		"warm": ["\"You I would warn,\" says Chi Yao. \"Once. Quietly. And I'd deny it beautifully.\"", "Her puppets have started bowing when you come in. She says she didn't tell them to.", "\"I was brought here in a cage at your age,\" she says to the puppet she's mending, not to you. \"It was this one who carried the cage.\""],
		"yes": "\"Oh, very good,\" says Chi Yao, and applauds with somebody else's hands.", "no": "\"You're being sincere at me. Stop it, it itches.\"",
		"love": "\"Tusks! Do you know what I can do with tusks?\" You find that you'd rather not.", "thanks": "\"How sweet. How badly wrapped.\" A puppet puts it on a high shelf, with the others.",
		"won": "\"You broke his good arm!\" She sounds thrilled. \"He never could guard that side when he was alive, either.\"", "lost": "The puppets help you up, brush the dust off you, and check your pockets.",
		"help": "\"No questions,\" says Chi Yao, and drops a purse in your lap. \"That's what the money is for. You not asking any.\"",
		"enemy": "She's silent for so long that the puppets start to fidget. \"What a shame,\" she says at last. \"I had such a nice shelf picked out for our friendship.\""},
	"xue_lang": {
		"cold": ["He draws his thumb along the edge of his knife and looks at your neck, comparing.", "\"Still breathing? I'll ask again tomorrow.\""],
		"plain": ["\"There were forty in my year. You want to know the trick? Don't be fond of anyone who sleeps near the door.\"", "He's eating alone with his back to a wall. He kicks the other stool out for you. It may be a trap. It's also the only stool.", "\"The Blood Pit's easy. The dormitory was hard.\""],
		"warm": ["\"I'd kill you last,\" he says. He seems to have given it real thought.", "\"You don't smell right,\" says Xue Lang. \"Everybody here smells of fear. You smell of rain. What are you?\"", "He throws you half of whatever he's eating. He watches to see if you'll check it for poison, and nods when you do."],
		"yes": "He bares his teeth. After a moment you work out that it's a smile.", "no": "\"Talk like that again and I'll take the tongue it came on.\"",
		"love": "\"You pulled this out while it was alive.\" He weighs it. It's the nearest thing to respect you've seen on him.", "thanks": "\"What's it for?\" he asks, honestly puzzled. \"What do you want?\"",
		"won": "He gets up. He gets up again. The third time he stays down and laughs at the ceiling, with blood on his teeth. \"I hate you,\" he says, quite warmly. \"Tomorrow I'll hate you better.\"", "lost": "The knife is cold against your ear. \"Dead,\" he says, and takes it away. \"You drop the elbow. Fix it. I don't want somebody else getting you.\"",
		"help": "He comes back with a torn Mission Hall token and somebody else's sleeve. \"He wasn't using his points,\" says Xue Lang. You decide not to ask who.",
		"enemy": "\"Good,\" says Xue Lang. He takes out the bone dice and throws one of them into the marsh. \"I was keeping that one for you. Doesn't matter now.\""},
	"ku_rong": {
		"cold": ["He looks at you as one looks at a cracked jar, deciding.", "The Sect Master says nothing. A disciple behind you begins, very quietly, to cry."],
		"plain": ["\"You have grown two finger-widths since the spring.\" He makes a mark on a slip of bone.", "\"Do you know why the marsh is red? No. No one asks. That interests me more than the marsh.\"", "Behind his chair stand eleven attendants, perfectly still. The twelfth place is empty."],
		"warm": ["\"Good joints,\" says Ku Rong. From him this is praise. It's probably praise.", "\"The others are afraid I will hurt them. You are afraid of what I'm for. That is more intelligent.\"", "He lets you see the workshop from the door. The tools hang in order of size, and they are all very clean."],
		"yes": "He inclines his head by the width of a needle.", "no": "He doesn't answer. The lamps lean away from him.",
		"love": "He turns it over with one long nail. \"Dense. It didn't want to die.\" He seems pleased for it.", "thanks": "He sets it down exactly in the middle of the table, and goes on looking at you instead.",
		"won": "", "lost": "",
		"help": "\"One maintains what one intends to use.\" The box is black, and so is the pill's shadow. It is, all the same, the best medicine in the marsh.",
		"enemy": "\"Spirited,\" says the Sect Master. He makes one more mark on the slip of bone, next to the others. \"It improves the grain.\""},
}
