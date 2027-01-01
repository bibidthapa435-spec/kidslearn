# UI and UX design

## Look

Warm paper background, like a Montessori shelf, with one strong colour per subject. The colour belongs to the subject everywhere it appears, so a child can navigate by colour.

| Role | Colour |
| --- | --- |
| Background | `#FFF8EC` |
| Text | `#3A2E39` |
| English letters | `#E4572E` |
| Nepali letters | `#C2397A` |
| Numbers | `#2E7DD1` |
| Colours | `#8E5BD0` |
| Shapes | `#15897B` |
| Animals | `#B7651B` |
| Birds | `#2A8AA8` |
| Fruits | `#D1344B` |
| Vegetables | `#4C8C2B` |

## Rules

- Touch targets are at least 64 px. Main buttons are 72 px tall.
- One main action per screen, in the lower half where small hands reach.
- Every wordless control has a label for screen readers.
- Motion is short (about 250 ms) and is removed when the phone asks for reduced motion.
- Nothing flashes, counts down or takes away points.

## Flow

```
Splash -> Welcome -> Language -> Profile -> Level -> Home
   \________________ returning child _______________^

Home -> ABC, कखग, Numbers -> picture cards
Home -> Shapes & Colours, Animals & Birds, Fruits & Veg -> pick one -> picture cards
Home -> Phonics -> Listen ABC, Listen कखग, Words
Home -> Draw & Trace -> Draw, or Trace ABC / कखग / Numbers -> pick one -> trace
Home -> Games -> Find It, Memory Match
```

Back or close is always at the top left. A menu with one choice is skipped.
A menu says its tile's name as it opens.

## Levels

| | Nursery | LKG | UKG |
| --- | --- | --- | --- |
| Numbers | 1–10 | 1–50 | 1–100 |
| Tracing numbers | 1–10 | 1–10 | 1–100 |
| Find It and Listen choices | 2 | 3 | 4 |
| Memory pairs | 2 | 4 | 6 |

Letters follow the picture cards for each level. Shape, colour, animal and
similar sets grow with the level.

## Activities

- **Listen and tap** (Phonics, Find It): a wrong pick shakes, fades and asks
  again. Nothing is taken away. Six rounds earn a star.
- **Tracing**: finished when most of the letter is covered and most of the
  drawing is on it. Stroke order is not checked.
- **Memory Match**: each card is spoken as it turns. A miss turns both back.

The class is changed by holding the friend picture on Home for three seconds.
The language and mute buttons stay on Home until the parent area replaces the
language button.
