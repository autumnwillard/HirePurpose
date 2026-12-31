# HirePurpose Design

How HirePurpose looks and feels. What it does is in [SPEC.md](SPEC.md).

## Feel

Friendly, honest, a little playful. Hiring is serious, but giving feedback shouldn't feel like filing a form. The faces bring the personality; everything around them stays calm and simple so they stand out.

- One clear action per screen.
- Plain words over jargon ("Hell no", not "Not recommended").
- Faces look like stickers; the rest of the UI is clean and rounded.

## Color

Follows the system light/dark setting.

### Brand

| Token     | Dark      | Light     | Use                          |
|-----------|-----------|-----------|------------------------------|
| `bg`      | `#040316` | `#EEEEF7` | Page background              |
| `surface` | `#11182B` | `#FBFBFE` | Cards, panels                |
| `text`    | `#EAE9FC` | `#040316` | Body text                    |
| `muted`   | `#9AA0AE` | `#5F6270` | Secondary text, control borders |
| `border`  | `#2A3148` | `#C1C1D1` | Dividers, card edges         |
| `accent`  | `#27CBCE` | `#0B7275` | Links, primary buttons, logo |

Teal is outside the status scale on purpose, so a button never looks like a feeling.

### Status

Reserved for faces. Nothing else in the UI uses these colors.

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

- **Baloo 2**: page headings. Rounded and bold, matches the faces.
- **Nunito**: everything else. Rounded and friendly, but easy to read at small sizes.

Both from Google Fonts, served from the app itself. The logo stays as its current hand-lettered SVG.

## Shape

Corners are 14px on cards, buttons and inputs.

## Faces

Sticker style with classic expressions.

- **Sticker**: white die-cut border (`#FFFFFF` light, `#F8F7FC` dark), a soft offset shadow, and a `#1A1A2E` outline around the colored face. The outline stays dark in dark mode so it shows against the sticker border.
- **Classic expressions**: dot eyes and simple line mouths. Same shape and stroke weight on every face; only the expression and fill change.
- Expressions read on their own without color: someone who can't tell red from green still knows Hell no from Hire this person.
- Features (eyes, brows, mouth) are always `#1A1A2E`. Every status fill must keep 3:1 against them.
- **Hire this person** wears a small tilted gold crown, with the same `#1A1A2E` outline.
- **Pending** is a faded gray face with no expression. It isn't a status.
- Status name shows on hover.
- Sizes: small in list rows, large in the feedback form status picker.

## Accessibility

- Text meets WCAG AA (4.5:1); faces and controls meet 3:1.
- Never rely on color alone (see Faces).
