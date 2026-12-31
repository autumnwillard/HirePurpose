# HirePurpose Design

How HirePurpose looks and feels. What it does is in [SPEC.md](SPEC.md).

## Feel

A chunky board game with sticker faces. Hiring is serious, but giving feedback shouldn't feel like filing a form. Color and thick shapes make it fun; plain white space and an even grid keep it easy to read.

- One clear action per screen.
- Plain words over jargon ("Hell no", not "Not recommended").
- Everything you can press looks thick enough to press.

## Color

White background on every page, whatever the system setting. There's no dark mode for now.

### Brand

| Token     | Value     | Use                                  |
|-----------|-----------|--------------------------------------|
| `bg`, `surface` | `#FFFFFF` | Page, cards, tiles             |
| `text`    | `#1A1A2E` | Text, input borders, chosen rating   |
| `muted`   | `#565669` | Secondary text, on white only        |
| `lip`     | `#D3DAE8` | Bottom lip on white cards and buttons |
| `accent`  | `#0B7275` | Links, logo                          |
| `primary` | `#FF8FB8` | The main button on a page            |
| `soft`    | `#DDF3F1` | Repeated buttons, success messages   |

### Card colors

| Tint | Fill      | Lip       |
|------|-----------|-----------|
| 1    | `#FF9EC4` | `#DD6C9A` |
| 2    | `#8FD0FF` | `#5AA6DC` |
| 3    | `#FFDE6B` | `#DFB12F` |
| 4    | `#CDB8FF` | `#A189DE` |

Rounds take these in order and keep their color on every page. Metrics and Home cards take turns. They never mean good or bad, and text on them is always `text`.

### Status

Reserved for faces. Nothing else in the UI uses these exact colors.

| Status           | Fill      |
|------------------|-----------|
| Hell no          | `#C8402F` |
| Not a fit        | `#F76B15` |
| On the fence     | `#F5B700` |
| Strong contender | `#8BC34A` |
| Hire this person | `#2E9E57` |
| Pending          | `#9AA0AE` |
| Crown            | `#FFC93C` |

Destructive actions (reject, delete) use a neutral button; the confirmation step uses `#D40B0B`.

## Type

- **Lilita One**: headings, names and big numbers. Thick and rounded, like the faces.
- **Nunito**: everything else, bold by default.

Both from Google Fonts, served from the app itself. The logo stays as its hand-lettered SVG, with the red tie.

## Shape and layout

- Cards and lanes have 32px corners, tiles 24px, buttons 18px. Each has a darker lip along the bottom instead of an outline. Pressing a button moves it down.
- The logo is at the top left of every page. Nothing sits above it.
- One 1120px column with 24px gaps (16px on phones). Everything lines up to it.
- Rows are three across, or two or one when that fills the row. Cards in a row are the same height.
- **Job page**: a lane per round, a tile per candidate. A candidate who moves hops into the next lane.
- **Feedback**: metrics on the left. On the right, picking a face peels it off the row and sticks it in the big slot.
- Motion stops when the system asks for less of it.

## Faces

Sticker style with classic expressions.

- **Sticker**: white die-cut border (`#FFFFFF`), a soft offset shadow, and a `#1A1A2E` outline around the colored face.
- **Classic expressions**: dot eyes and simple line mouths. Same shape and stroke weight on every face; only the expression and fill change.
- Expressions read on their own without color: someone who can't tell red from green still knows Hell no from Hire this person.
- Features (eyes, brows, mouth) are always `#1A1A2E`. Every status fill must keep 3:1 against them.
- **Hire this person** wears a small tilted gold crown, with the same `#1A1A2E` outline.
- **Pending** is a faded gray face with no expression. It isn't a status.
- Status name shows on hover.
- Sizes: small on tiles, medium in the row you pick from, and extra large once picked.

## Accessibility

- Text meets WCAG AA (4.5:1); faces and controls meet 3:1.
- Never rely on color alone (see Faces).
