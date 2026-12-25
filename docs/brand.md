# Brand

Holiday Island is a travel line of 1996, and every surface is a piece of its printed matter: flat screen-printed colour, a low sun on a hard horizon, ticket and luggage-label shapes.

![Poster of the island: hotel, palms, pier and sailboat before a low sun](../assets/brand/hero.webp)

## Colour

| Name | Value | Text on it at 4.5:1 or better |
| --- | --- | --- |
| Ink | `#05202B` | foam, sand, sun, lagoon, sky, coral |
| Deep | `#0B3A4C` | foam, sand, sun, lagoon |
| Lagoon | `#12B5B0` | ink, deep |
| Sky | `#2E9BE6` | ink |
| Sun | `#FFBF3C` | ink, deep |
| Coral | `#FF6B4A` | ink |
| Sand | `#FFF1D2` | ink, deep and the dark shades |
| Foam | `#FFFFFF` | ink, deep and the dark shades |

- Large areas take real colour. Coral marks the one main action or the current item.
- Foam on coral has only 2.8:1 and foam on sky 3.0:1. Use foam on sky for large display lettering only.
- Coloured text on sand and foam takes a dark shade: lagoon `#0A6E74`, sky `#14609E`, coral `#B8351A`, sun `#8A5A00`. Muted labels and placeholders use `#3D5662` (6.2:1 on sand, 7.1:1 on foam).
- [Status graphs](../tools/gen_status_graphics.py) have their own state colours, chosen to stay apart for colour-blind readers.

## Type

Barlow Condensed 600 to 800 for display, large and tight; IBM Plex Sans for text; JetBrains Mono for code. Vendor the fonts with their licences. Plex's licence reserves its name, so subsets are called Holiday Sans.

## Mark

A sun disc cut by a horizon, with one palm. The sun returns as the dot on the i of the wordmark, and in the logo the horizon is the ticket strip that carries the name.

- Use `mark.svg` from 40 pixels and `mark-small.svg` from 16 to 32. `launcher.ico` holds a drawing for each size.
- Keep a quarter of the mark's width clear around it. Do not recolour, rotate or outline it, and put no glow behind it.
- "Holiday Island" names the game, "holidaydecomp" only this repository.

## Shapes and words

- Top bars use warm sand (`#FFF1D2`), 60 px high, with a 2 px ink bottom border, the mark and wordmark on the left, Barlow Condensed links with a 5 px coral active bar (ink on hover), and 2 px ink borders on controls.
- Action buttons use Barlow Condensed, 2 px ink borders and 4 px corners: foam (`#FFFFFF`) or coral (`#FF6B4A`) hover to sun (`#FFBF3C`); solid ink (`#05202B`) hovers to deep (`#0B3A4C`).
- Notches and perforations belong to things that are a ticket or label. Other corners have a 4 px radius.
- No blur, glow, gradient text, cards inside cards or decorative numbering.
- Do not tint, fade or blur the poster. Its calm part is the left third, for a headline or a ticket.
- Controls say what they do: Play says Play.

## Files

| File | Use | Source |
| --- | --- | --- |
| [mark.svg](../assets/brand/mark.svg), [mark-small.svg](../assets/brand/mark-small.svg), [mark-mono.svg](../assets/brand/mark-mono.svg) | The mark, for small sizes, in one colour | [marks.py](../tools/brand/marks.py) |
| [wordmark.svg](../assets/brand/wordmark.svg), [wordmark-light.svg](../assets/brand/wordmark-light.svg) | "Holiday Island" on light and dark grounds | marks.py |
| [wordmark-holidaydecomp.svg](../assets/brand/wordmark-holidaydecomp.svg), [light](../assets/brand/wordmark-holidaydecomp-light.svg) | "holidaydecomp" on light and dark grounds | marks.py |
| [lockup.svg](../assets/brand/lockup.svg) | Mark and "Holiday Island" on any ground | marks.py |
| [logo.svg](../assets/brand/logo.svg), [logo.png](../assets/logo.png) | The repository's logo | marks.py |
| [icon.svg](../assets/brand/icon.svg), [icon.png](../launcher/icon.png), [launcher.ico](../launcher/launcher.ico) | App icon: Flatpak, launchers | marks.py |
| [get-launcher.svg](../assets/get-launcher.svg) | Download button in the README | marks.py |
| [hero.webp](../assets/brand/hero.webp) | The poster, 3200x1800 | [hero.sh](../tools/brand/hero.sh), pictures.py |
| [header.webp](../assets/header.webp) | README header | [pictures.py](../tools/brand/pictures.py) |
| [social.png](../assets/social.png) | GitHub social preview, 1280x640, uploaded by hand under **Settings → General** | pictures.py |
| [banner.png](../launcher/banner.png) | Python launcher | pictures.py |
| [tokens.css](../assets/brand/tokens.css) | Colours, type scale and spacing for web pages | by hand |
| [fonts](../assets/brand/fonts) | Lettering and status graphs, with licences | subset copies |

## Rebuild

`marks.py` and `pictures.py` need uv and `rsvg-convert`; `hero.sh` needs uv, Blender 5, about 4 GB of memory and two minutes. `hero.sh` prints the poster, also as sky, sea, island and foreground layers. `pictures.py` makes the other pictures from its output.

```sh
uv run tools/brand/marks.py
tools/brand/hero.sh .scratch/hero
uv run tools/brand/pictures.py .scratch/hero
```

[scene.py](../tools/brand/scene.py) models the island and renders which ink covers each pixel and whether the sun reaches it. [press.py](../tools/brand/press.py) prints those masks with two flat inks per material and draws the sky and the water.
