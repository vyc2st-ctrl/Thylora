# World packets, custody 1063

Laws L83 to L87 are in `CLAUDE.md` §21. Backend: `thylora_works`, `thylora_papers`, `thylora_math_equation_registry`.

## 1. Stillwall Round: the doll house

Build it: `node play/src/house/build.mjs out.html`. One file, opens anywhere, works on a phone. Drag it, lift the roof, touch a part, and the person who made it talks.

- Every number comes out of `play/src/house/house.mjs`. Change one there and the drawing, the weight, the trucks and the price all move together.
- 1,604 square feet, 50 pieces, 487,778 pounds, 12 truckloads, 1,092 miles there and back.
- $459,788 to $613,240 for what has a price. Ten things don't have one yet, and the page lists them. Sources are linked line by line. A second person still has to check the prices (L44).
- **The boo-boo.** The first drawing gave the Still Room two doors onto the same ring. The check tried every room with every door stuck and every fire, and found one person with no way out. It got a little hall. 363 tries now, nobody left. `tests/house.test.mjs` puts the mistake back on purpose and makes sure it gets caught.
- **Still missing:** soil, steel, foundation, pipes, wires, four side views, an Earth engineer, and tie it down or let water in.
- Eight-sided houses are old on Earth. What's ours: every room has its own way out, a safe house inside the house, bird homes in the wall, bedrooms all the same size, one maker to a part.

## 2. The movie prompt: Monster Chasers, Who Wants to Help Look?

> Yngolstat, on the river Danyub, a November night a little after nine, the year written 17 and a blank. The rain just quit. Wet stones, torch smoke, lamp oil. The whole street is out with torches because somebody said there's a monster. Slow push through the crowd at knee height. Everybody is looking somewhere different. We stop at Jost Danyub, a very big, bald, gentle man who unloads the boats at night. He has come to help. He opens his coat and it's full of badges, and no two match, because the badge man charged by the point and he ran out of money.
>
> JOST: Who wants to help look?
>
> Two boys put their hands out. The little one counts the points on his with one finger.
>
> LITTLE PIKE: Mine's missing one.
>
> JOST: Well. That's what we're looking for.
>
> They look in a barrel. They look under a cart. Two men look at each other, scream, and apologize. Behind them the camera goes up, past the torches, into the dark, to one lit attic window. A student at a table. Something on the table sits up. Down in the street Jost holds his own torch higher, right in front of his eyes, and says, "I don't see him."

**Why it's funny.** He's looking for himself, and nobody has the heart to say it. A torch blinds whoever is holding it. The one badge with a point missing is the clue. The mismatched badges in the Chairman's first picture stay just the way they are.

**Told by** Veronica Peete, Storyteller, Story Works. **Other names for the big man:** Toomer Fyeld, Handluh, Brevard Mote, Lowry Quay. Danyub is tentative.

## 3. Two companies

| Ours (tentative) | Earth mirror | What it does our way | Other names |
|---|---|---|---|
| **Hearthwick** | Lowe's | You shop by room. Every tag says what it's made of, who made it, and its number. | Room & Kin, Lampwell, The Kept House, Doorstill |
| **Plumbline Yard** | Home Depot | You bring the job, and they hand you the whole list, cut, tested and delivered. The person who cut it signs it. | Trueyard, Fourth Corner, Squarebeam, The Job List |

Nothing gets on a shelf at either one until `play/src/goods/goods.mjs` finds no zero. One web search found no company using those two names. Trademark records haven't been searched.

## 4. Everybody Survives and Life First

S = ∏ (1 − ∏ (1 − w)), and P = L × S. HOW TO SAY IT: S equals the product, over every person, of one minus the product, over every way out, of one minus w. P equals L times S. THE SIGNS: ∏ is capital pi, the product sign. w is 1 if that way out works for that person and 0 if it doesn't. L is `MATH-L-001`. WHAT IT MEANS: one person with no way out makes the whole thing zero. From the Chairman's words in custody 647, about fifty people on a boat.

## 5. The Nice Equation

R = ∫ L × A × (T + E + C) dt, from the day of the lie to the day the truth is told.

HOW TO SAY IT: R equals the integral, from the day of the lie to the day the truth is told, of L times A times the quantity T plus E plus C, d t.

THE SIGNS: ∫ is the integral sign. It adds up every day. L is the lie. A is the act. T is the taking. E is the erasing. C is the cover-up. + is the plus sign. dt is one little piece of time.

WHAT IT MEANS: Somebody tells a lie about people, and somebody acts on it. Things get taken, names get erased, and then it gets covered up. It keeps adding up every single day until somebody tells the truth. It counts what was done. It never counts who anybody was born as.

**One that really happened.** In 1924 Virginia passed a law that let a person be only "white" or "colored" on paper. A man named Walter Plecker kept the birth records, and he [changed what Native families' papers said](https://uncommonwealth.lva.virginia.gov/blog/2025/04/25/supposed-to-be-his-daughter/) for years. Congress [recognized six of them on January 29, 2018](https://www.govinfo.gov/bulkdata/PLAW/115/public/PLAW-115publ121.xml). That's 94 years. L and A are 1. T, E and C are 1 each, so 3. R = 1 × 1 × 3 × 94 = 282. Some certificates he signed still said "Indian." That is on paper too.

**Then there's understanding.** U = P × W. HOW TO SAY IT: U equals P times W. P is the proof. W is wanting to know. If somebody doesn't want it, U is zero, and we leave them be. We show it one time.

If the lie is zero, all of it is zero.

## 6. The clean lens

G = R − T. HOW TO SAY IT: G equals R minus T. THE SIGNS: − is the minus sign. R is what the record shows. T is what we were taught. WHAT IT MEANS: what's left is what got wiped off. Before a page goes out, ask who first said each thing, who it helped, and what was here before they came. Write down what you wiped.

## 7. Uncommon questions

A page has at least five questions, and none of them can be the first thing somebody would think of. Throw out the first five you write. Keep one only if the answer could change what a person does.

## 8. The painting

It hangs in our museum in Lorran. Museum, tentative: **The Louvyr**. Painting, tentative: **Frum Grandmuh tu Grandawtuh**, same sound, our spelling. The day it was painted is coming from the Chairman. The painter's name stays out of this repository.
