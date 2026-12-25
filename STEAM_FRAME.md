# Open Saber für Steam Frame (Linux ARM64)

Inoffizieller Build von [leandrodreamer/BeepSaber](https://github.com/leandrodreamer/BeepSaber) (MIT), ohne Übersetzungsschicht.

## Installieren

Mit dem SteamOS Devkit Client (Valves dokumentierter Weg):

1. Auf dem Frame: Settings > System > Developer Mode einschalten, dann unter Developer ein Passwort setzen und "Pair new host".
2. Im Devkit Client verbinden, "Title Upload", den entpackten Ordner wählen.
3. Start Command: `OpenSaber.arm64`, Runtime: "Steam Linux Runtime 3.0 ARM64 (Sniper)".
4. Das Spiel steht danach unter Library > Non-Steam.

Alternativ den Ordner per SSH kopieren und `OpenSaber.arm64` als Nicht-Steam-Spiel hinzufügen. Dabei **kein** Proton erzwingen.
Falls es nicht startet: `chmod +x OpenSaber.arm64`.

`OpenSaber.pck` muss immer neben `OpenSaber.arm64` liegen.

## Einstellen

- Bildrate: höchstens 90 Hz. Mit der Steam-Startoption `OPENSABER_HZ=120 %command%` geht mehr, mit `72` läuft es ruhiger.
- Glow ("glare") ist aus. Im Spiel einschaltbar, schaltet aber Foveated Rendering ab und kostet viel Leistung.
- "Foveated Rendering" ist aus. Eingeschaltet spart es Leistung, dafür wird während der Songs der Rand des Bildes unschärfer. Die Menüs bleiben scharf. Der Schalter erscheint nur, wenn das Headset es unterstützt.
- "Smooth Edges in Songs" glättet die Kanten während der Songs, normal ist 2x. Die Menüs nutzen immer 4x.
- Aussehen: "Scenery" (Umgebung), "Blocks" (Boxen), "Saber Type" (Schwerter) und "Saber Trail" (Schweif) haben mehrere Varianten, dazu Schalter für Wände, Effekte und Punkteanzeige. "Classic look" und "New look" stellen alles auf einmal um.
- Falls es ruckelt: "Smooth Edges in Songs" auf Off stellen, dann "Foveated Rendering" einschalten. Danach "Neon Hall" oder "Classic" als Scenery nehmen, denn "Aurora Lake" kostet am meisten.
- Falls einem schwindlig wird: "Scenery Motion" ausschalten.
- FPS-Anzeige: Debug-Info in den Spieleinstellungen.

Songs und Einstellungen liegen in `~/.local/share/godot/app_userdata/Open Saber/`, eigene Songs dort unter `OpenSaber/Songs/`.

## Neu bauen

Mit Godot 4.8 das Preset "Steam Frame (Linux ARM64)" als PCK exportieren und das Release-Template `linux_release.arm64`
derselben Godot-Version als `OpenSaber.arm64` danebenlegen. So reicht auch ein Mono-Editor ohne installierte Templates.
