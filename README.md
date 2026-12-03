# ZscalerCheckinator

macOS menu bar appka, která hlídá, jestli na tvém Macu běží Zscaler.

## Co to dělá

Ukazuje barevný čtverec s "Z" v menu bar liště:

- 🟥 **Červený** = Zscaler běží a interní web je dostupný → provoz je tunelovaný
- 🟨 **Žlutý** = Zscaler běží, ale interní web NENÍ dostupný → nejisté
- 🟩 **Zelený** = Zscaler neběží

Po kliknutí na ikonu uvidíš i rozpad jednotlivých komponent:

- Zscaler (tray), ZscalerService, ZscalerTunnel — 🟢 běží / 🔴 neběží
- Dostupnost interního webu — ✅ / ❌

## Jak to dělá

Každých 5 sekund kontroluje, jestli běží proces appky Zscaler (bundle identifier
`com.zscaler.zscaler`) a jeho pozaďové komponenty `ZscalerService` a `ZscalerTunnel`.
Každých 15 sekund navíc zkusí HTTPS HEAD dotaz na interní web — pokud odpoví,
provoz skutečně jde přes tunel (samotný běžící proces appky to nezaručuje, protože
launchd ho stejně hned restartuje, i po Quit).

## Konfigurace

Appka čte adresu testovaného interního webu z lokálního souboru, který **není
v gitu** (obsahuje informaci o vnitřní infrastruktuře):

```bash
mkdir -p ~/.config/zscalercheckinator
cp config.example.json ~/.config/zscalercheckinator/config.json
# pak uprav webCheckURL na svoji interní adresu
```

Formát viz [config.example.json](config.example.json).

## Build

```bash
./build.sh
```

Vytvoří:

- `ZscalerCheckinator.app` — appku s LSUIElement (bez ikony v Docku)
- `ZscalerCheckinator` — samostatný jednosouborový spustitelný binary (arm64/Apple Silicon)

## Autostart

```bash
cp io.github.bart9k.zscalercheckinator.plist ~/Library/LaunchAgents/
launchctl load ~/Library/LaunchAgents/io.github.bart9k.zscalercheckinator.plist
```

## Poznámka

Appka je jen ad-hoc podepsaná, ne notarizovaná. Při prvním spuštění je potřeba
pravým klikem → **Open** → **Open Anyway** (Gatekeeper varování).
