# 59 · Your notes on playtest build 7 (2026-12-24)

| # | Your note | Cause | What was done |
|---|---|---|---|
| 1 | Almost all characters have the same hair and clothes | The parts list promised 24 hairstyles and 8 robes for each gender, but only half of the hairstyles and 5 robes were painted. The game quietly put a painted part in place of a missing one | **15 new hairstyles** (now 14 for men, 13 for women, all painted), **5 new cuts of clothes for each gender**: Daoist robe, fitted fighter clothes, wanderer with cape, hunter with fur, merchant. Forehead marks, scars, forehead cord, earrings. More hair colours. Disciples wear the uniform or the second cut of their sect, in its colour. Everybody else wears what fits their trade. In creation you choose from **four cuts** |
| 2 | The text is too bookish, not like xianxia | The events were written as calm storytelling in full paragraphs | **Open: waits for your choice between two samples** (below) |
| 3 | No way to choose or change techniques | It existed only inside a fight (key L), and the choice was lost after every fight | New page **Techniques** (key K, town bar, character screen): three sets, six slots, every art with a picture, cost and one line about what it does. What you change is kept, also what you change in battle |
| 4 | A tab for all tasks | They stood in the middle of the Journal | New page **Tasks** (key J, town bar with a number): sect missions, promises to people, bounties; what to do, where, how many days, the reward, and "Show on the world map". Below: the gem, your next rank, your next breakthrough, who owes you stones |
| 5 | Text and fight disagree about the realm | The text was written by hand ("the twelfth layer"), the fight rolled its own layer from yours | One source for both (`core/foes.gd`). Text, name plate and strength read the same realm. All fights in the story were checked. Named people stand at their real realm; in a friendly fight a stronger one is marked "holding back" |

Found on the way: the bully at the Mission Hall had the name of another person in the fight; now he has his own.

## Not finished
- **The figure in fights** still wears the old clothes, and uses the nearest old hairstyle. It is redrawn with N1, N2 and N8 (`DESIGN/57`).
- **Four faces of eight for each gender are still not painted.** Next art batch.
- **All 15 techniques are still known from the first day.** Learning them comes with T1, T2 and T7 (`DESIGN/44`).

## Note 2: the voice of the text
The rules in `DESIGN/30` part 0 were followed, and still it does not feel right. So first a sample, then your answer, then the 198 events. Direction B, if you choose it:
1. **Short paragraphs:** one to three sentences. A blow or a shock stands alone.
2. **The realm comes first,** as a line of its own, with your reaction.
3. **Your own thoughts,** short and in italics: you count, you sneer, you are afraid.
4. **People boast, threaten and lose face openly.** "You are courting death!"
5. **Half of the text is speech.** Description at most two sentences in a scene.
6. **Words of the genre** instead of pictures from everyday life.
