# How To Implement Widget Refresh Cycle

HarmonyOS smart watch codelab for keeping a service widget (form) on a refresh cycle. The widget shows the time of its last refresh, a per-widget refresh counter and what triggered it (`onAddForm`, `onUpdateForm`, `onFormEvent`, `Index`). Two mechanisms run together: a one-shot `formProvider.setFormNextRefreshTime` of 5 minutes, re-armed after every refresh, and the periodic `updateDuration` in `form_config.json`. The app page has buttons to refresh all widgets now and to re-arm their next refresh. Part of the [Explore-In-HMOS sample catalog](https://github.com/Explore-In-HMOS/hmos-index).

## Project

| | |
|---|---|
| Platform | Smart wearable (HarmonyOS watch), `deviceTypes: ["wearable"]` |
| Language | ArkTS with ArkUI, Stage model; dynamic ArkTS widget (`uiSyntax: "arkts"`, `isDynamic: true`) |
| SDK | HarmonyOS 6.1.1(24), target and compatible (`build-profile.json5`) |
| Kits | Form Kit (`FormExtensionAbility`, `formBindingData`, `formProvider`, `formInfo`), ArkData (`preferences`), Ability Kit, Basic Services Kit, Performance Analysis Kit |
| Permissions | None |
| Extensions | `EntryFormAbility` (type `form`, `$profile:form_config`), `EntryBackupAbility` |

## Layout

| Path | Role |
|---|---|
| `entry/src/main/ets/common/FormRefreshUtil.ets` | Form id registry and counters in the `form_refresh_cycle` preferences file, `buildData`, `armNextRefresh`, `updateForm`, `refreshNow`, `refreshAll`, `armAll` |
| `entry/src/main/ets/entryformability/EntryFormAbility.ets` | `onAddForm` registers and arms, `onUpdateForm` updates and re-arms, `onFormEvent` handles `refresh`/`arm`, `onRemoveForm` cleans up |
| `entry/src/main/ets/widget/pages/WidgetCard.ets` | Widget UI (`@LocalStorageProp`), "Refresh now" button with `postCardAction` `message` |
| `entry/src/main/ets/pages/Index.ets` | App page: explanation, Refresh all, Arm next refresh, status |
| `entry/src/main/resources/base/profile/form_config.json` | Form `widget_refresh_cycle`, `1*1` and `2*2` (default), `updateDuration: 1` (one 30-minute unit), `designWidth` 454 |

## How the cycle works

- 5 minutes (`REFRESH_INTERVAL_MINUTES`) is the minimum for `setFormNextRefreshTime`; the timer fires once, so it must be re-armed after each refresh.
- `updateDuration` counts 30-minute units; it is the fallback if the one-shot chain breaks.
- `WidgetData` keys must match the `@LocalStorageProp` names in `WidgetCard.ets`.
- The app only knows widgets that went through `onAddForm`; ids are kept in preferences and removed in `onRemoveForm`.
- `onFormEvent` receives the card action's `params` as a JSON string; check how `message` is compared before changing the widget actions.

## Build and run

1. Open the repository root in DevEco Studio 6.1.1 or later; the first sync runs `ohpm install`.
2. Signing: `signingConfigs` in `build-profile.json5` is empty on purpose. Use File > Project Structure > Signing Configs > Automatically generate signature, or a manual profile with the watch UDID.
3. Build: Build > Build Hap(s), or `hvigorw assembleHap --mode module -p product=default` with the DevEco command line tools.
4. Install on a watch, add the Refresh Cycle widget from the widget picker, then open the app. Device setup: [Run on a Smart Wearable](https://github.com/Explore-In-HMOS/hmos-index/blob/main/docs/GETTING_STARTED.md#5-run-on-a-smart-wearable).

## Conventions

- Write "HarmonyOS", never "HarmonyOS NEXT" or "Harmony OS", in code, strings and docs.
- The first line of `README.md` is the catalog index note; keep it first. README titles use "How To ..." with every word capitalized.
- Never commit signing material (`*.p12`, `*.cer`, `*.p7b`).
- License: MIT, `Copyright (c) <year> Explore-In-HMOS`.
