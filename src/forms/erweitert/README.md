# Form sources

Edit the shared [layouts.json](../layouts.json) model. `.DFM` files are generated snapshots.
Run `make forms` after editing the model. `./build.sh erweitert` compiles these layouts into local `HOLIDAYX.RES`.
The source build uses the textual application icon model.
Layouts define geometry, properties and event wiring. Pascal implements callbacks.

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
| `Hintergrund` | `OnActivate` | [FormActivate](../../main/BACKGROU.PAS) | `2:0x1D90` / `ERWEITERT.0x00021d90` |
| `Hintergrund` | `OnClose` | [FormClose](../../main/BACKGROU.PAS) | `2:0x1DA7` / `ERWEITERT.0x00021da7` |
| `Hintergrund` | `OnCreate` | [FormCreate](../../main/BACKGROU.PAS) | `2:0x1D66` / `ERWEITERT.0x00021d66` |
| `Hintergrund` | `OnKeyDown` | [FormKeyDown](../../main/BACKGROU.PAS) | `2:0x1C51` / `ERWEITERT.0x00021c51` |
| `Hintergrund` | `OnShow` | [FormShow](../../main/BACKGROU.PAS) | `2:0x02B5` / `ERWEITERT.0x000202b5` |
| `backgroundimage` | `OnClick` | [backgroundimageClick](../../main/BACKGROU.PAS) | `2:0x1D4F` / `ERWEITERT.0x00021d4f` |
| `FilmPanel` | `OnClick` | [FilmPanelClick](../../main/BACKGROU.PAS) | `2:0x1CD0` / `ERWEITERT.0x00021cd0` |
| `Timer1` | `OnTimer` | [Timer1Timer](../../main/BACKGROU.PAS) | `2:0x0591` / `ERWEITERT.0x00020591` |

## TBaumenue

| Component | Event | Handler | Native address |
| --- | --- | --- | --- |
| `Baumenue` | `OnCreate` | [FormCreate](../../main/BAUMENU.PAS) | `3:0x2D27` / `ERWEITERT.0x00032d27` |
| `Baumenue` | `OnDestroy` | [FormDestroy](../../main/BAUMENU.PAS) | `3:0x318A` / `ERWEITERT.0x0003318a` |
| `Baumenue` | `OnKeyDown` | [FormKeyDown](../../main/BAUMENU.PAS) | `3:0x32A5` / `ERWEITERT.0x000332a5` |
| `Baumenuebild` | `OnMouseDown` | [BaumenuebildMouseDown](../../main/BAUMENU.PAS) | `3:0x021D` / `ERWEITERT.0x0003021d` |
| `Baumenuebild` | `OnMouseMove` | [BaumenuebildMouseMove](../../main/BAUMENU.PAS) | `3:0x0476` / `ERWEITERT.0x00030476` |
| `Baumenuebild` | `OnMouseUp` | [BaumenuebildMouseUp](../../main/BAUMENU.PAS) | `3:0x04FC` / `ERWEITERT.0x000304fc` |

## THauptschirm

| Component | Event | Handler | Native address |
| --- | --- | --- | --- |
| `Hauptschirm` | `OnClose` | [FormClose](../../main/SCHIRM.PAS) | `4:0x28CA` / `ERWEITERT.0x000428ca` |
| `Hauptschirm` | `OnKeyDown` | [FormKeyDown](../../main/SCHIRM.PAS) | `4:0x2E14` / `ERWEITERT.0x00042e14` |
| `Hauptschirm` | `OnShow` | [FormShow](../../main/SCHIRM.PAS) | `4:0x2871` / `ERWEITERT.0x00042871` |
| `NSScrollbild` | `OnMouseDown` | [NSScrollbildMouseDown](../../main/SCHIRM.PAS) | `4:0x0D92` / `ERWEITERT.0x00040d92` |
| `NSScrollbild` | `OnMouseMove` | [NSScrollbildMouseMove](../../main/SCHIRM.PAS) | `4:0x0FA2` / `ERWEITERT.0x00040fa2` |
| `NSScrollbild` | `OnMouseUp` | [NSScrollbildMouseUp](../../main/SCHIRM.PAS) | `4:0x10B6` / `ERWEITERT.0x000410b6` |
| `Kleinbild` | `OnMouseDown` | [KleinbildMouseDown](../../main/SCHIRM.PAS) | `4:0x3266` / `ERWEITERT.0x00043266` |
| `Kleinbild` | `OnMouseUp` | [KleinbildMouseUp](../../main/SCHIRM.PAS) | `4:0x32A0` / `ERWEITERT.0x000432a0` |
| `CloseBild` | `OnMouseDown` | [CloseBildMouseDown](../../main/SCHIRM.PAS) | `4:0x31F2` / `ERWEITERT.0x000431f2` |
| `CloseBild` | `OnMouseUp` | [CloseBildMouseUp](../../main/SCHIRM.PAS) | `4:0x322C` / `ERWEITERT.0x0004322c` |
| `Hauptbild` | `OnMouseDown` | [HauptbildMouseDown](../../main/SCHIRM.PAS) | `4:0x1984` / `ERWEITERT.0x00041984` |
| `Hauptbild` | `OnMouseMove` | [HauptbildMouseMove](../../main/SCHIRM.PAS) | `4:0x1AE6` / `ERWEITERT.0x00041ae6` |
| `Hauptbild` | `OnMouseUp` | [HauptbildMouseUp](../../main/SCHIRM.PAS) | `4:0x1B31` / `ERWEITERT.0x00041b31` |
| `Ueberschriftbild` | `OnMouseDown` | [UeberschriftbildMouseDown](../../main/SCHIRM.PAS) | `4:0x1B8E` / `ERWEITERT.0x00041b8e` |
| `Ueberschriftbild` | `OnMouseMove` | [UeberschriftbildMouseMove](../../main/SCHIRM.PAS) | `4:0x1BD9` / `ERWEITERT.0x00041bd9` |
| `Ueberschriftbild` | `OnMouseUp` | [UeberschriftbildMouseUp](../../main/SCHIRM.PAS) | `4:0x1C58` / `ERWEITERT.0x00041c58` |
| `ButtonImage` | `OnClick` | [ButtonImageClick](../../main/SCHIRM.PAS) | `4:0x1946` / `ERWEITERT.0x00041946` |
| `ButtonImage` | `OnMouseMove` | [ButtonImageMouseMove](../../main/SCHIRM.PAS) | `4:0x1952` / `ERWEITERT.0x00041952` |
| `WOScrollbild` | `OnMouseDown` | [WOScrollbildMouseDown](../../main/SCHIRM.PAS) | `4:0x151A` / `ERWEITERT.0x0004151a` |
| `WOScrollbild` | `OnMouseMove` | [WOScrollbildMouseMove](../../main/SCHIRM.PAS) | `4:0x172A` / `ERWEITERT.0x0004172a` |
| `WOScrollbild` | `OnMouseUp` | [WOScrollbildMouseUp](../../main/SCHIRM.PAS) | `4:0x181F` / `ERWEITERT.0x0004181f` |
| `eckimage` | `OnMouseDown` | [eckimageMouseDown](../../main/SCHIRM.PAS) | `4:0x31BA` / `ERWEITERT.0x000431ba` |
| `AnimationsTimer` | `OnTimer` | [AnimationsTimerTimer](../../main/SCHIRM.PAS) | `4:0x1E9B` / `ERWEITERT.0x00041e9b` |

## TAuktionsform

| Component | Event | Handler | Native address |
| --- | --- | --- | --- |
| `Auktionsform` | `OnKeyDown` | [FormKeyDown](../../main/AUKTION.PAS) | `5:0x3620` / `ERWEITERT.0x00053620` |
| `leiste` | `OnMouseDown` | [leisteMouseDown](../../main/AUKTION.PAS) | `5:0x2AB5` / `ERWEITERT.0x00052ab5` |
| `leiste` | `OnMouseMove` | [leisteMouseMove](../../main/AUKTION.PAS) | `5:0x2B8B` / `ERWEITERT.0x00052b8b` |
| `leiste` | `OnMouseUp` | [leisteMouseUp](../../main/AUKTION.PAS) | `5:0x2C1E` / `ERWEITERT.0x00052c1e` |
| `knopfimage` | `OnMouseDown` | [knopfimageMouseDown](../../main/AUKTION.PAS) | `5:0x2D61` / `ERWEITERT.0x00052d61` |
| `knopfimage` | `OnMouseUp` | [knopfimageMouseUp](../../main/AUKTION.PAS) | `5:0x3146` / `ERWEITERT.0x00053146` |
| `Timer1` | `OnTimer` | [Timer1Timer](../../main/AUKTION.PAS) | `5:0x284B` / `ERWEITERT.0x0005284b` |
| `Timer2` | `OnTimer` | [Timer2Timer](../../main/AUKTION.PAS) | `5:0x287E` / `ERWEITERT.0x0005287e` |
| `Timer3` | `OnTimer` | [Timer3Timer](../../main/AUKTION.PAS) | `5:0x28B1` / `ERWEITERT.0x000528b1` |

## TSabowin

| Component | Event | Handler | Native address |
| --- | --- | --- | --- |
| `Sabowin` | `OnHide` | [FormHide](../../main/SABOTAGE.PAS) | `6:0x0CF0` / `ERWEITERT.0x00060cf0` |
| `Sabowin` | `OnKeyDown` | [FormKeyDown](../../main/SABOTAGE.PAS) | `6:0x104E` / `ERWEITERT.0x0006104e` |
| `Sabowin` | `OnShow` | [FormShow](../../main/SABOTAGE.PAS) | `6:0x0BA4` / `ERWEITERT.0x00060ba4` |
| `Saboimage` | `OnMouseDown` | [SaboimageMouseDown](../../main/SABOTAGE.PAS) | `6:0x0469` / `ERWEITERT.0x00060469` |
| `Saboimage` | `OnMouseMove` | [SaboimageMouseMove](../../main/SABOTAGE.PAS) | `6:0x05CE` / `ERWEITERT.0x000605ce` |
| `Saboimage` | `OnMouseUp` | [SaboimageMouseUp](../../main/SABOTAGE.PAS) | `6:0x0650` / `ERWEITERT.0x00060650` |

## TInfobox2

| Component | Event | Handler | Native address |
| --- | --- | --- | --- |
| `Infobox2` | `OnKeyDown` | [FormKeyDown](../../main/INFOBOXU.PAS) | `7:0x284B` / `ERWEITERT.0x0007284b` |
| `Infoimage` | `OnMouseDown` | [InfoimageMouseDown](../../main/INFOBOXU.PAS) | `7:0x2742` / `ERWEITERT.0x00072742` |
| `Infoimage` | `OnMouseUp` | [InfoimageMouseUp](../../main/INFOBOXU.PAS) | `7:0x27B4` / `ERWEITERT.0x000727b4` |

## TDateimenue

| Component | Event | Handler | Native address |
| --- | --- | --- | --- |
| `Dateimenue` | `OnHide` | [FormHide](../../main/DATMENU.PAS) | `8:0x1805` / `ERWEITERT.0x00081805` |
| `Dateimenue` | `OnKeyDown` | [FormKeyDown](../../main/DATMENU.PAS) | `8:0x1852` / `ERWEITERT.0x00081852` |
| `Dateimenue` | `OnShow` | [FormShow](../../main/DATMENU.PAS) | `8:0x159E` / `ERWEITERT.0x0008159e` |
| `Dateimenuebild` | `OnMouseDown` | [DateimenuebildMouseDown](../../main/DATMENU.PAS) | `8:0x077E` / `ERWEITERT.0x0008077e` |
| `Dateimenuebild` | `OnMouseMove` | [DateimenuebildMouseMove](../../main/DATMENU.PAS) | `8:0x0A45` / `ERWEITERT.0x00080a45` |
| `Dateimenuebild` | `OnMouseUp` | [DateimenuebildMouseUp](../../main/DATMENU.PAS) | `8:0x0AC7` / `ERWEITERT.0x00080ac7` |

## TEndeform

| Component | Event | Handler | Native address |
| --- | --- | --- | --- |
| `Endeform` | `OnHide` | [FormHide](../../main/ENDE.PAS) | `4:0x3CAB` / `ERWEITERT.0x00043cab` |
| `Endeform` | `OnKeyDown` | [FormKeyDown](../../main/ENDE.PAS) | `4:0x3CD6` / `ERWEITERT.0x00043cd6` |
| `Endeform` | `OnShow` | [FormShow](../../main/ENDE.PAS) | `4:0x3B05` / `ERWEITERT.0x00043b05` |
| `EndeImage` | `OnMouseDown` | [EndeImageMouseDown](../../main/ENDE.PAS) | `4:0x3783` / `ERWEITERT.0x00043783` |
| `EndeImage` | `OnMouseMove` | [EndeImageMouseMove](../../main/ENDE.PAS) | `4:0x387A` / `ERWEITERT.0x0004387a` |
| `EndeImage` | `OnMouseUp` | [EndeImageMouseUp](../../main/ENDE.PAS) | `4:0x3905` / `ERWEITERT.0x00043905` |

## TKompassform

| Component | Event | Handler | Native address |
| --- | --- | --- | --- |
| `Kompassform` | `OnKeyDown` | [FormKeyDown](../../main/KOMPASS.PAS) | `8:0x26D6` / `ERWEITERT.0x000826d6` |
| `Bild` | `OnMouseDown` | [BildMouseDown](../../main/KOMPASS.PAS) | `8:0x24A8` / `ERWEITERT.0x000824a8` |
| `Bild` | `OnMouseMove` | [BildMouseMove](../../main/KOMPASS.PAS) | `8:0x25EE` / `ERWEITERT.0x000825ee` |
| `Bild` | `OnMouseUp` | [BildMouseUp](../../main/KOMPASS.PAS) | `8:0x267B` / `ERWEITERT.0x0008267b` |

## TDummyForm

| Component | Event | Handler | Native address |
| --- | --- | --- | --- |
| `DummyForm` | `OnKeyDown` | [FormKeyDown](../../main/DUMMY.PAS) | `0:0x3AD5` / `ERWEITERT.0x00003ad5` |

## TFernseher

| Component | Event | Handler | Native address |
| --- | --- | --- | --- |
| `Fernseher` | `OnHide` | [FormHide](../../main/MONITOR.PAS) | `9:0x29E2` / `ERWEITERT.0x000929e2` |
| `Fernseher` | `OnKeyDown` | [FormKeyDown](../../main/MONITOR.PAS) | `9:0x26F6` / `ERWEITERT.0x000926f6` |
| `Fernseher` | `OnShow` | [FormShow](../../main/MONITOR.PAS) | `9:0x26B0` / `ERWEITERT.0x000926b0` |
| `tvimage` | `OnMouseDown` | [tvimageMouseDown](../../main/MONITOR.PAS) | `9:0x286B` / `ERWEITERT.0x0009286b` |
| `tvimage` | `OnMouseUp` | [tvimageMouseUp](../../main/MONITOR.PAS) | `9:0x287D` / `ERWEITERT.0x0009287d` |
| `tvleiimage` | `OnMouseDown` | [tvleiimageMouseDown](../../main/MONITOR.PAS) | `9:0x288F` / `ERWEITERT.0x0009288f` |
| `tvleiimage` | `OnMouseMove` | [tvleiimageMouseMove](../../main/MONITOR.PAS) | `9:0x2955` / `ERWEITERT.0x00092955` |
| `tvleiimage` | `OnMouseUp` | [tvleiimageMouseUp](../../main/MONITOR.PAS) | `9:0x2922` / `ERWEITERT.0x00092922` |

## TStartform

| Component | Event | Handler | Native address |
| --- | --- | --- | --- |
| `Startform` | `OnKeyDown` | [FormKeyDown](../../main/START.PAS) | `11:0x5605` / `ERWEITERT.0x000b5605` |
| `Bild` | `OnMouseDown` | [BildMouseDown](../../main/START.PAS) | `11:0x4EA3` / `ERWEITERT.0x000b4ea3` |
| `Bild` | `OnMouseMove` | [BildMouseMove](../../main/START.PAS) | `11:0x53B3` / `ERWEITERT.0x000b53b3` |
| `Bild` | `OnMouseUp` | [BildMouseUp](../../main/START.PAS) | `11:0x547F` / `ERWEITERT.0x000b547f` |

## TLadenForm

| Component | Event | Handler | Native address |
| --- | --- | --- | --- |
| `LadenForm` | `OnClose` | [FormClose](../../main/LADEN.PAS) | `8:0x311A` / `ERWEITERT.0x0008311a` |
| `Bild` | `OnMouseDown` | [BildMouseDown](../../main/LADEN.PAS) | `8:0x2FA3` / `ERWEITERT.0x00082fa3` |
| `Bild` | `OnMouseUp` | [BildMouseUp](../../main/LADEN.PAS) | `8:0x3074` / `ERWEITERT.0x00083074` |

## TOptionenform

| Component | Event | Handler | Native address |
| --- | --- | --- | --- |
| `Optionenform` | `OnClose` | [FormClose](../../main/OPTIONEN.PAS) | `12:0x33CB` / `ERWEITERT.0x000c33cb` |
| `Optionenform` | `OnHide` | [FormHide](../../main/OPTIONEN.PAS) | `12:0x0E79` / `ERWEITERT.0x000c0e79` |
| `Optionenform` | `OnKeyDown` | [FormKeyDown](../../main/OPTIONEN.PAS) | `12:0x2C72` / `ERWEITERT.0x000c2c72` |
| `Optionenform` | `OnShow` | [FormShow](../../main/OPTIONEN.PAS) | `12:0x0782` / `ERWEITERT.0x000c0782` |
| `bild` | `OnMouseDown` | [bildMouseDown](../../main/OPTIONEN.PAS) | `12:0x2404` / `ERWEITERT.0x000c2404` |
| `bild` | `OnMouseMove` | [bildMouseMove](../../main/OPTIONEN.PAS) | `12:0x29F0` / `ERWEITERT.0x000c29f0` |
| `bild` | `OnMouseUp` | [bildMouseUp](../../main/OPTIONEN.PAS) | `12:0x2B17` / `ERWEITERT.0x000c2b17` |

## Thighscoreform

| Component | Event | Handler | Native address |
| --- | --- | --- | --- |
| `bild` | `OnMouseDown` | [bildMouseDown](../../main/HIGHSCOR.PAS) | `13:0x328B` / `ERWEITERT.0x000d328b` |
| `bild` | `OnMouseUp` | [bildMouseUp](../../main/HIGHSCOR.PAS) | `13:0x34F4` / `ERWEITERT.0x000d34f4` |

## TSchlussform

| Component | Event | Handler | Native address |
| --- | --- | --- | --- |
| `Schlussform` | `OnKeyDown` | [FormKeyDown](../../main/SCHLUSS.PAS) | `14:0x1D44` / `ERWEITERT.0x000e1d44` |
| `Bild` | `OnMouseDown` | [BildMouseDown](../../main/SCHLUSS.PAS) | `14:0x19CD` / `ERWEITERT.0x000e19cd` |
| `Bild` | `OnMouseUp` | [BildMouseUp](../../main/SCHLUSS.PAS) | `14:0x1A9A` / `ERWEITERT.0x000e1a9a` |
| `Panel1` | `OnClick` | [Panel1Click](../../main/SCHLUSS.PAS) | `14:0x1D55` / `ERWEITERT.0x000e1d55` |
| `Timer1` | `OnTimer` | [Timer1Timer](../../main/SCHLUSS.PAS) | `14:0x1C39` / `ERWEITERT.0x000e1c39` |

## TGeldmenuform

| Component | Event | Handler | Native address |
| --- | --- | --- | --- |
| `Geldmenuform` | `OnKeyDown` | [FormKeyDown](../../main/GELDMENU.PAS) | `15:0x39BF` / `ERWEITERT.0x000f39bf` |
| `UeberschriftImage` | `OnMouseDown` | [UeberschriftImageMouseDown](../../main/GELDMENU.PAS) | `15:0x0820` / `ERWEITERT.0x000f0820` |
| `UeberschriftImage` | `OnMouseMove` | [UeberschriftImageMouseMove](../../main/GELDMENU.PAS) | `15:0x08E0` / `ERWEITERT.0x000f08e0` |
| `UeberschriftImage` | `OnMouseUp` | [UeberschriftImageMouseUp](../../main/GELDMENU.PAS) | `15:0x096D` / `ERWEITERT.0x000f096d` |
| `BildImage` | `OnMouseDown` | [BildImageMouseDown](../../main/GELDMENU.PAS) | `15:0x0300` / `ERWEITERT.0x000f0300` |
| `BildImage` | `OnMouseUp` | [BildImageMouseUp](../../main/GELDMENU.PAS) | `15:0x04D3` / `ERWEITERT.0x000f04d3` |
| `MenuImage` | `OnMouseDown` | [MenuImageMouseDown](../../main/GELDMENU.PAS) | `15:0x09F7` / `ERWEITERT.0x000f09f7` |
| `MenuImage` | `OnMouseMove` | [MenuImageMouseMove](../../main/GELDMENU.PAS) | `15:0x0AD5` / `ERWEITERT.0x000f0ad5` |
| `MenuImage` | `OnMouseUp` | [MenuImageMouseUp](../../main/GELDMENU.PAS) | `15:0x0ADD` / `ERWEITERT.0x000f0add` |

## Tumenuform

| Component | Event | Handler | Native address |
| --- | --- | --- | --- |
| `umenuform` | `OnKeyDown` | [FormKeyDown](../../main/UBERMENU.PAS) | `17:0x2040` / `ERWEITERT.0x00112040` |
| `bild` | `OnMouseDown` | [bildMouseDown](../../main/UBERMENU.PAS) | `17:0x1C3B` / `ERWEITERT.0x00111c3b` |
| `bild` | `OnMouseMove` | [bildMouseMove](../../main/UBERMENU.PAS) | `17:0x1E69` / `ERWEITERT.0x00111e69` |
| `bild` | `OnMouseUp` | [bildMouseUp](../../main/UBERMENU.PAS) | `17:0x1F2D` / `ERWEITERT.0x00111f2d` |

## TWasNunForm

| Component | Event | Handler | Native address |
| --- | --- | --- | --- |

## TCreditform

| Component | Event | Handler | Native address |
| --- | --- | --- | --- |
| `Creditform` | `OnClose` | [FormClose](../../main/CREDIT.PAS) | `7:0x3C63` / `ERWEITERT.0x00073c63` |
| `Bild` | `OnMouseDown` | [BildMouseDown](../../main/CREDIT.PAS) | `7:0x3BA7` / `ERWEITERT.0x00073ba7` |
| `Bild` | `OnMouseUp` | [BildMouseUp](../../main/CREDIT.PAS) | `7:0x3C05` / `ERWEITERT.0x00073c05` |

## TPauseform

| Component | Event | Handler | Native address |
| --- | --- | --- | --- |
| `Pauseform` | `OnClose` | [FormClose](../../main/PAUSE.PAS) | `5:0x3EB1` / `ERWEITERT.0x00053eb1` |
| `Pauseform` | `OnKeyDown` | [FormKeyDown](../../main/PAUSE.PAS) | `5:0x3EA0` / `ERWEITERT.0x00053ea0` |
| `Pausebild` | `OnClick` | [PausebildClick](../../main/PAUSE.PAS) | `5:0x3E8F` / `ERWEITERT.0x00053e8f` |

## TUebersichtsmap2

| Component | Event | Handler | Native address |
| --- | --- | --- | --- |
| `Uebersichtsmap2` | `OnKeyDown` | [FormKeyDown](../../main/UEMAP2.PAS) | `24:0x4C95` / `ERWEITERT.0x00184c95` |
| `Ueberschriftbild` | `OnMouseDown` | [UeberschriftbildMouseDown](../../main/UEMAP2.PAS) | `24:0x3AC3` / `ERWEITERT.0x00183ac3` |
| `Ueberschriftbild` | `OnMouseMove` | [UeberschriftbildMouseMove](../../main/UEMAP2.PAS) | `24:0x3C9B` / `ERWEITERT.0x00183c9b` |
| `Ueberschriftbild` | `OnMouseUp` | [UeberschriftbildMouseUp](../../main/UEMAP2.PAS) | `24:0x3D2B` / `ERWEITERT.0x00183d2b` |
| `Umschaltbild` | `OnMouseDown` | [UmschaltbildMouseDown](../../main/UEMAP2.PAS) | `24:0x1C74` / `ERWEITERT.0x00181c74` |
| `Umschaltbild` | `OnMouseUp` | [UmschaltbildMouseUp](../../main/UEMAP2.PAS) | `24:0x1D21` / `ERWEITERT.0x00181d21` |
| `NSScrollbild` | `OnMouseDown` | [NSScrollbildMouseDown](../../main/UEMAP2.PAS) | `24:0x222B` / `ERWEITERT.0x0018222b` |
| `NSScrollbild` | `OnMouseMove` | [NSScrollbildMouseMove](../../main/UEMAP2.PAS) | `24:0x2421` / `ERWEITERT.0x00182421` |
| `NSScrollbild` | `OnMouseUp` | [NSScrollbildMouseUp](../../main/UEMAP2.PAS) | `24:0x24A1` / `ERWEITERT.0x001824a1` |
| `Menubild` | `OnMouseDown` | [MenubildMouseDown](../../main/UEMAP2.PAS) | `24:0x29A2` / `ERWEITERT.0x001829a2` |
| `Menubild` | `OnMouseMove` | [MenubildMouseMove](../../main/UEMAP2.PAS) | `24:0x2E01` / `ERWEITERT.0x00182e01` |
| `Menubild` | `OnMouseUp` | [MenubildMouseUp](../../main/UEMAP2.PAS) | `24:0x2E99` / `ERWEITERT.0x00182e99` |
| `MapBild` | `OnMouseDown` | [MapBildMouseDown](../../main/UEMAP2.PAS) | `24:0x37F5` / `ERWEITERT.0x001837f5` |
| `MapBild` | `OnMouseMove` | [MapBildMouseMove](../../main/UEMAP2.PAS) | `24:0x39B1` / `ERWEITERT.0x001839b1` |
| `MapBild` | `OnMouseUp` | [MapBildMouseUp](../../main/UEMAP2.PAS) | `24:0x3AAB` / `ERWEITERT.0x00183aab` |
| `NSScrolltimer` | `OnTimer` | [NSScrolltimerTimer](../../main/UEMAP2.PAS) | `24:0x216E` / `ERWEITERT.0x0018216e` |
| `WOScrolltimer` | `OnTimer` | [WOScrolltimerTimer](../../main/UEMAP2.PAS) | `24:0x28E5` / `ERWEITERT.0x001828e5` |

## THelpform

| Component | Event | Handler | Native address |
| --- | --- | --- | --- |
