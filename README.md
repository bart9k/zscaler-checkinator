# ZscalerCheckinator

macOS menu bar appka, která hlídá, jestli na tvém Macu běží Zscaler.

## Co to dělá

Ukazuje barevný čtverec s "Z" v menu bar liště:

- 🟥 **Červený** = Zscaler běží (jsi "sledovaný")
- 🟩 **Zelený** = Zscaler neběží

## Jak to dělá

Každých 5 sekund kontroluje, jestli běží proces appky Zscaler (bundle identifier
`com.zscaler.zscaler`). Nic jiného se nekontroluje — appka neví, jestli je síťový
tunel skutečně aktivní, jen jestli samotná appka Zscaler běží.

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
