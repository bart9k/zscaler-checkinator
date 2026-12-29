# ZscalerCheckinator

macOS menu bar appka, která hlídá, jestli na tvém Macu běží Zscaler.

## Co to dělá

Ukazuje barevný čtverec s "Z" v menu bar liště:

- 🟥 **Červený** = Zscaler běží a tunel je potvrzeně aktivní (podle vlastního logu Zscaleru) → provoz je tunelovaný
- 🟨 **Žlutý** = Zscaler běží, ale tunel NENÍ potvrzeně aktivní → nejisté
- 🟩 **Zelený** = Zscaler neběží

Po kliknutí na ikonu uvidíš i rozpad jednotlivých komponent:

- Zscaler (tray), ZscalerService, ZscalerTunnel (proces) — 🟢 běží / 🔴 neběží
- Tunel aktivní (log) — ✅ / ❌
- Dostupnost interního webu — ✅ / ❌
- Pokud je web dostupný, ale tunel potvrzeně aktivní není, appka navíc upozorní,
  že jsi na interní síti jinou cestou (kabel, firemní WiFi), ne přes Zscaler.

## Jak to dělá

Každých 5 sekund kontroluje, jestli běží proces appky Zscaler (bundle identifier
`com.zscaler.zscaler`), jeho pozaďové komponenty `ZscalerService` a `ZscalerTunnel`,
a vlastní servisní log Zscaleru (`ZSAService_*.log` v `/Library/Application Support/Zscaler/`),
kde hledá poslední řádek `ZSTunnel running` / `ZSTunnel not running` — to je signál,
podle kterého se řídí barva ikony. Každých 15 sekund navíc zkusí HTTPS HEAD dotaz
na interní web jako doplňkovou informaci (viz výše).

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

Zapneš/vypneš přepínačem **"Spouštět při přihlášení"** v Nastavení appky.
Appka se registruje jako login item přes moderní `SMAppService` API (macOS 13+),
takže se v Login Items (System Settings → General) zobrazuje se správnou
barevnou ikonkou, ne jako generický "exec".

Funguje i s ad-hoc podpisem, žádný vývojářský certifikát není potřeba.

## Poznámka

Appka je podepsaná jen ad-hoc a není notarizovaná. Při prvním spuštění je
potřeba pravým klikem → **Open** → **Open Anyway** (Gatekeeper varování).

## Licence

[MIT](LICENSE)
