# Form sources

`layouts.json` is the editable form model; the `.DFM` files are generated text snapshots.
Run `make forms` after editing the model. `uv run --frozen python tools/gen_forms.py --target english --resource src/main/HOLIDAYE.RES` compiles these layouts into local `HOLIDAYE.RES`.
No artwork or raw binary properties are stored here; local resource builds restore reference assets.
Layouts describe component geometry, properties and event wiring; they do not implement the callbacks.

See [form reconstruction](../../../docs/forms.md) for the build and evidence boundaries.

| Form | Pascal unit | Components | Events |
| --- | --- | ---: | ---: |
| [THintergrund](THintergrund.DFM) | [BACKGROU.PAS](../../main/BACKGROU.PAS) | 5 | 8 |
| [TBaumenue](TBaumenue.DFM) | [BAUMENU.PAS](../../main/BAUMENU.PAS) | 1 | 6 |
| [THauptschirm](THauptschirm.DFM) | [SCHIRM.PAS](../../main/SCHIRM.PAS) | 11 | 23 |
| [TAuktionsform](TAuktionsform.DFM) | [AUKTION.PAS](../../main/AUKTION.PAS) | 6 | 9 |
| [TSabowin](TSabowin.DFM) | [SABOTAGE.PAS](../../main/SABOTAGE.PAS) | 1 | 6 |
| [TInfobox2](TInfobox2.DFM) | [INFOBOXU.PAS](../../main/INFOBOXU.PAS) | 1 | 3 |
| [TDateimenue](TDateimenue.DFM) | [DATMENU.PAS](../../main/DATMENU.PAS) | 1 | 6 |
| [TEndeform](TEndeform.DFM) | [ENDE.PAS](../../main/ENDE.PAS) | 1 | 6 |
| [TKompassform](TKompassform.DFM) | [KOMPASS.PAS](../../main/KOMPASS.PAS) | 1 | 4 |
| [TDummyForm](TDummyForm.DFM) | [DUMMY.PAS](../../main/DUMMY.PAS) | 1 | 1 |
| [TFernseher](TFernseher.DFM) | [MONITOR.PAS](../../main/MONITOR.PAS) | 5 | 8 |
| [TStartform](TStartform.DFM) | [START.PAS](../../main/START.PAS) | 1 | 4 |
| [TLadenForm](TLadenForm.DFM) | [LADEN.PAS](../../main/LADEN.PAS) | 1 | 3 |
| [TOptionenform](TOptionenform.DFM) | [OPTIONEN.PAS](../../main/OPTIONEN.PAS) | 1 | 7 |
| [Thighscoreform](Thighscoreform.DFM) | [HIGHSCOR.PAS](../../main/HIGHSCOR.PAS) | 1 | 2 |
| [TSchlussform](TSchlussform.DFM) | [SCHLUSS.PAS](../../main/SCHLUSS.PAS) | 6 | 5 |
| [TGeldmenuform](TGeldmenuform.DFM) | [GELDMENU.PAS](../../main/GELDMENU.PAS) | 3 | 9 |
| [Tumenuform](Tumenuform.DFM) | [UBERMENU.PAS](../../main/UBERMENU.PAS) | 1 | 4 |
| [TWasNunForm](TWasNunForm.DFM) | [WASNUN.PAS](../../main/WASNUN.PAS) | 1 | 0 |
| [TCreditform](TCreditform.DFM) | [CREDIT.PAS](../../main/CREDIT.PAS) | 1 | 3 |
| [TPauseform](TPauseform.DFM) | [PAUSE.PAS](../../main/PAUSE.PAS) | 1 | 3 |
| [TUebersichtsmap2](TUebersichtsmap2.DFM) | [UEMAP2.PAS](../../main/UEMAP2.PAS) | 7 | 17 |
| [THelpform](THelpform.DFM) | [HELP.PAS](../../main/HELP.PAS) | 1 | 0 |

## THintergrund

| Component | Event | Handler | Native address |
| --- | --- | --- | --- |
| `Hintergrund` | `OnActivate` | `FormActivate` | not bound |
| `Hintergrund` | `OnClose` | `FormClose` | not bound |
| `Hintergrund` | `OnCreate` | `FormCreate` | not bound |
| `Hintergrund` | `OnKeyDown` | `FormKeyDown` | not bound |
| `Hintergrund` | `OnShow` | `FormShow` | not bound |
| `backgroundimage` | `OnClick` | `backgroundimageClick` | not bound |
| `FilmPanel` | `OnClick` | `FilmPanelClick` | not bound |
| `Timer1` | `OnTimer` | [Timer1Timer](../../main/BACKGROU.PAS) | `2:0x0591` / `ENGLISH.0x00020591` |

## TBaumenue

| Component | Event | Handler | Native address |
| --- | --- | --- | --- |
| `Baumenue` | `OnCreate` | `FormCreate` | not bound |
| `Baumenue` | `OnDestroy` | `FormDestroy` | not bound |
| `Baumenue` | `OnKeyDown` | `FormKeyDown` | not bound |
| `Baumenuebild` | `OnMouseDown` | `BaumenuebildMouseDown` | not bound |
| `Baumenuebild` | `OnMouseMove` | `BaumenuebildMouseMove` | not bound |
| `Baumenuebild` | `OnMouseUp` | `BaumenuebildMouseUp` | not bound |

## THauptschirm

| Component | Event | Handler | Native address |
| --- | --- | --- | --- |
| `Hauptschirm` | `OnClose` | `FormClose` | not bound |
| `Hauptschirm` | `OnKeyDown` | `FormKeyDown` | not bound |
| `Hauptschirm` | `OnShow` | `FormShow` | not bound |
| `NSScrollbild` | `OnMouseDown` | `NSScrollbildMouseDown` | not bound |
| `NSScrollbild` | `OnMouseMove` | `NSScrollbildMouseMove` | not bound |
| `NSScrollbild` | `OnMouseUp` | `NSScrollbildMouseUp` | not bound |
| `Kleinbild` | `OnMouseDown` | `KleinbildMouseDown` | not bound |
| `Kleinbild` | `OnMouseUp` | `KleinbildMouseUp` | not bound |
| `CloseBild` | `OnMouseDown` | `CloseBildMouseDown` | not bound |
| `CloseBild` | `OnMouseUp` | `CloseBildMouseUp` | not bound |
| `Hauptbild` | `OnMouseDown` | `HauptbildMouseDown` | not bound |
| `Hauptbild` | `OnMouseMove` | `HauptbildMouseMove` | not bound |
| `Hauptbild` | `OnMouseUp` | `HauptbildMouseUp` | not bound |
| `Ueberschriftbild` | `OnMouseDown` | `UeberschriftbildMouseDown` | not bound |
| `Ueberschriftbild` | `OnMouseMove` | `UeberschriftbildMouseMove` | not bound |
| `Ueberschriftbild` | `OnMouseUp` | `UeberschriftbildMouseUp` | not bound |
| `ButtonImage` | `OnClick` | `ButtonImageClick` | not bound |
| `ButtonImage` | `OnMouseMove` | `ButtonImageMouseMove` | not bound |
| `WOScrollbild` | `OnMouseDown` | `WOScrollbildMouseDown` | not bound |
| `WOScrollbild` | `OnMouseMove` | `WOScrollbildMouseMove` | not bound |
| `WOScrollbild` | `OnMouseUp` | `WOScrollbildMouseUp` | not bound |
| `eckimage` | `OnMouseDown` | `eckimageMouseDown` | not bound |
| `AnimationsTimer` | `OnTimer` | `AnimationsTimerTimer` | not bound |

## TAuktionsform

| Component | Event | Handler | Native address |
| --- | --- | --- | --- |
| `Auktionsform` | `OnKeyDown` | `FormKeyDown` | not bound |
| `leiste` | `OnMouseDown` | `leisteMouseDown` | not bound |
| `leiste` | `OnMouseMove` | `leisteMouseMove` | not bound |
| `leiste` | `OnMouseUp` | `leisteMouseUp` | not bound |
| `knopfimage` | `OnMouseDown` | `knopfimageMouseDown` | not bound |
| `knopfimage` | `OnMouseUp` | `knopfimageMouseUp` | not bound |
| `Timer1` | `OnTimer` | `Timer1Timer` | not bound |
| `Timer2` | `OnTimer` | `Timer2Timer` | not bound |
| `Timer3` | `OnTimer` | `Timer3Timer` | not bound |

## TSabowin

| Component | Event | Handler | Native address |
| --- | --- | --- | --- |
| `Sabowin` | `OnHide` | `FormHide` | not bound |
| `Sabowin` | `OnKeyDown` | `FormKeyDown` | not bound |
| `Sabowin` | `OnShow` | `FormShow` | not bound |
| `Saboimage` | `OnMouseDown` | `SaboimageMouseDown` | not bound |
| `Saboimage` | `OnMouseMove` | `SaboimageMouseMove` | not bound |
| `Saboimage` | `OnMouseUp` | `SaboimageMouseUp` | not bound |

## TInfobox2

| Component | Event | Handler | Native address |
| --- | --- | --- | --- |
| `Infobox2` | `OnKeyDown` | `FormKeyDown` | not bound |
| `Infoimage` | `OnMouseDown` | `InfoimageMouseDown` | not bound |
| `Infoimage` | `OnMouseUp` | `InfoimageMouseUp` | not bound |

## TDateimenue

| Component | Event | Handler | Native address |
| --- | --- | --- | --- |
| `Dateimenue` | `OnHide` | `FormHide` | not bound |
| `Dateimenue` | `OnKeyDown` | [FormKeyDown](../../main/DATMENU.PAS) | `8:0x1852` / `ENGLISH.0x00081852` |
| `Dateimenue` | `OnShow` | `FormShow` | not bound |
| `Dateimenuebild` | `OnMouseDown` | [DateimenuebildMouseDown](../../main/DATMENU.PAS) | `8:0x077E` / `ENGLISH.0x0008077e` |
| `Dateimenuebild` | `OnMouseMove` | `DateimenuebildMouseMove` | not bound |
| `Dateimenuebild` | `OnMouseUp` | [DateimenuebildMouseUp](../../main/DATMENU.PAS) | `8:0x0AC7` / `ENGLISH.0x00080ac7` |

## TEndeform

| Component | Event | Handler | Native address |
| --- | --- | --- | --- |
| `Endeform` | `OnHide` | `FormHide` | not bound |
| `Endeform` | `OnKeyDown` | `FormKeyDown` | not bound |
| `Endeform` | `OnShow` | `FormShow` | not bound |
| `EndeImage` | `OnMouseDown` | `EndeImageMouseDown` | not bound |
| `EndeImage` | `OnMouseMove` | `EndeImageMouseMove` | not bound |
| `EndeImage` | `OnMouseUp` | `EndeImageMouseUp` | not bound |

## TKompassform

| Component | Event | Handler | Native address |
| --- | --- | --- | --- |
| `Kompassform` | `OnKeyDown` | `FormKeyDown` | not bound |
| `Bild` | `OnMouseDown` | `BildMouseDown` | not bound |
| `Bild` | `OnMouseMove` | `BildMouseMove` | not bound |
| `Bild` | `OnMouseUp` | `BildMouseUp` | not bound |

## TDummyForm

| Component | Event | Handler | Native address |
| --- | --- | --- | --- |
| `DummyForm` | `OnKeyDown` | `FormKeyDown` | not bound |

## TFernseher

| Component | Event | Handler | Native address |
| --- | --- | --- | --- |
| `Fernseher` | `OnHide` | `FormHide` | not bound |
| `Fernseher` | `OnKeyDown` | `FormKeyDown` | not bound |
| `Fernseher` | `OnShow` | `FormShow` | not bound |
| `tvimage` | `OnMouseDown` | `tvimageMouseDown` | not bound |
| `tvimage` | `OnMouseUp` | `tvimageMouseUp` | not bound |
| `tvleiimage` | `OnMouseDown` | `tvleiimageMouseDown` | not bound |
| `tvleiimage` | `OnMouseMove` | `tvleiimageMouseMove` | not bound |
| `tvleiimage` | `OnMouseUp` | `tvleiimageMouseUp` | not bound |

## TStartform

| Component | Event | Handler | Native address |
| --- | --- | --- | --- |
| `Startform` | `OnKeyDown` | [FormKeyDown](../../main/START.PAS) | `11:0x5605` / `ENGLISH.0x000b5605` |
| `Bild` | `OnMouseDown` | [BildMouseDown](../../main/START.PAS) | `11:0x4EA3` / `ENGLISH.0x000b4ea3` |
| `Bild` | `OnMouseMove` | [BildMouseMove](../../main/START.PAS) | `11:0x53B3` / `ENGLISH.0x000b53b3` |
| `Bild` | `OnMouseUp` | [BildMouseUp](../../main/START.PAS) | `11:0x547F` / `ENGLISH.0x000b547f` |

## TLadenForm

| Component | Event | Handler | Native address |
| --- | --- | --- | --- |
| `LadenForm` | `OnClose` | `FormClose` | not bound |
| `Bild` | `OnMouseDown` | `BildMouseDown` | not bound |
| `Bild` | `OnMouseUp` | `BildMouseUp` | not bound |

## TOptionenform

| Component | Event | Handler | Native address |
| --- | --- | --- | --- |
| `Optionenform` | `OnClose` | `FormClose` | not bound |
| `Optionenform` | `OnHide` | `FormHide` | not bound |
| `Optionenform` | `OnKeyDown` | `FormKeyDown` | not bound |
| `Optionenform` | `OnShow` | `FormShow` | not bound |
| `bild` | `OnMouseDown` | `bildMouseDown` | not bound |
| `bild` | `OnMouseMove` | `bildMouseMove` | not bound |
| `bild` | `OnMouseUp` | `bildMouseUp` | not bound |

## Thighscoreform

| Component | Event | Handler | Native address |
| --- | --- | --- | --- |
| `bild` | `OnMouseDown` | [bildMouseDown](../../main/HIGHSCOR.PAS) | `13:0x328B` / `ENGLISH.0x000d328b` |
| `bild` | `OnMouseUp` | [bildMouseUp](../../main/HIGHSCOR.PAS) | `13:0x34F4` / `ENGLISH.0x000d34f4` |

## TSchlussform

| Component | Event | Handler | Native address |
| --- | --- | --- | --- |
| `Schlussform` | `OnKeyDown` | `FormKeyDown` | not bound |
| `Bild` | `OnMouseDown` | `BildMouseDown` | not bound |
| `Bild` | `OnMouseUp` | `BildMouseUp` | not bound |
| `Panel1` | `OnClick` | `Panel1Click` | not bound |
| `Timer1` | `OnTimer` | `Timer1Timer` | not bound |

## TGeldmenuform

| Component | Event | Handler | Native address |
| --- | --- | --- | --- |
| `Geldmenuform` | `OnKeyDown` | `FormKeyDown` | not bound |
| `UeberschriftImage` | `OnMouseDown` | `UeberschriftImageMouseDown` | not bound |
| `UeberschriftImage` | `OnMouseMove` | `UeberschriftImageMouseMove` | not bound |
| `UeberschriftImage` | `OnMouseUp` | `UeberschriftImageMouseUp` | not bound |
| `BildImage` | `OnMouseDown` | `BildImageMouseDown` | not bound |
| `BildImage` | `OnMouseUp` | `BildImageMouseUp` | not bound |
| `MenuImage` | `OnMouseDown` | `MenuImageMouseDown` | not bound |
| `MenuImage` | `OnMouseMove` | `MenuImageMouseMove` | not bound |
| `MenuImage` | `OnMouseUp` | `MenuImageMouseUp` | not bound |

## Tumenuform

| Component | Event | Handler | Native address |
| --- | --- | --- | --- |
| `umenuform` | `OnKeyDown` | [FormKeyDown](../../main/UBERMENU.PAS) | `17:0x2040` / `ENGLISH.0x00112040` |
| `bild` | `OnMouseDown` | [bildMouseDown](../../main/UBERMENU.PAS) | `17:0x1C3B` / `ENGLISH.0x00111c3b` |
| `bild` | `OnMouseMove` | [bildMouseMove](../../main/UBERMENU.PAS) | `17:0x1E69` / `ENGLISH.0x00111e69` |
| `bild` | `OnMouseUp` | [bildMouseUp](../../main/UBERMENU.PAS) | `17:0x1F2D` / `ENGLISH.0x00111f2d` |

## TWasNunForm

| Component | Event | Handler | Native address |
| --- | --- | --- | --- |

## TCreditform

| Component | Event | Handler | Native address |
| --- | --- | --- | --- |
| `Creditform` | `OnClose` | `FormClose` | not bound |
| `Bild` | `OnMouseDown` | `BildMouseDown` | not bound |
| `Bild` | `OnMouseUp` | `BildMouseUp` | not bound |

## TPauseform

| Component | Event | Handler | Native address |
| --- | --- | --- | --- |
| `Pauseform` | `OnClose` | `FormClose` | not bound |
| `Pauseform` | `OnKeyDown` | `FormKeyDown` | not bound |
| `Pausebild` | `OnClick` | `PausebildClick` | not bound |

## TUebersichtsmap2

| Component | Event | Handler | Native address |
| --- | --- | --- | --- |
| `Uebersichtsmap2` | `OnKeyDown` | `FormKeyDown` | not bound |
| `Ueberschriftbild` | `OnMouseDown` | `UeberschriftbildMouseDown` | not bound |
| `Ueberschriftbild` | `OnMouseMove` | `UeberschriftbildMouseMove` | not bound |
| `Ueberschriftbild` | `OnMouseUp` | `UeberschriftbildMouseUp` | not bound |
| `Umschaltbild` | `OnMouseDown` | `UmschaltbildMouseDown` | not bound |
| `Umschaltbild` | `OnMouseUp` | `UmschaltbildMouseUp` | not bound |
| `NSScrollbild` | `OnMouseDown` | `NSScrollbildMouseDown` | not bound |
| `NSScrollbild` | `OnMouseMove` | `NSScrollbildMouseMove` | not bound |
| `NSScrollbild` | `OnMouseUp` | `NSScrollbildMouseUp` | not bound |
| `Menubild` | `OnMouseDown` | `MenubildMouseDown` | not bound |
| `Menubild` | `OnMouseMove` | `MenubildMouseMove` | not bound |
| `Menubild` | `OnMouseUp` | `MenubildMouseUp` | not bound |
| `MapBild` | `OnMouseDown` | `MapBildMouseDown` | not bound |
| `MapBild` | `OnMouseMove` | `MapBildMouseMove` | not bound |
| `MapBild` | `OnMouseUp` | `MapBildMouseUp` | not bound |
| `NSScrolltimer` | `OnTimer` | `NSScrolltimerTimer` | not bound |
| `WOScrolltimer` | `OnTimer` | `WOScrolltimerTimer` | not bound |

## THelpform

| Component | Event | Handler | Native address |
| --- | --- | --- | --- |
