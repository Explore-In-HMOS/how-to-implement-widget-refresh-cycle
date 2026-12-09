> **Note:** To access all shared projects, get information about environment setup, and view other guides, please visit [Explore-In-HMOS Index](https://github.com/Explore-In-HMOS/hmos-index).

# How To Implement Widget Refresh Cycle

# Overview

This HarmonyOS Wearable sample shows how to implement widget refresh cycle with ArkTS and ArkUI.

# Preview

<div>
    <img src="./screenshots/img1.png" width="24%" />
    <img src="./screenshots/img2.png" width="24%" />
    <img src="./screenshots/img3.png" width="24%" />
    <img src="./screenshots/img4.png" width="24%" />
</div>

# Use Cases

- Show a widget that refreshes on a fixed cycle.
- Arm and re-arm a one-shot refresh with `setFormNextRefreshTime`.
- Keep a periodic refresh with `updateDuration`.

# Technology

## Stack

- ArkTS, ArkUI, Form Kit, Preferences, Ability Kit.

## Required Permissions

- None.

## Dependencies

- No third-party ohpm dependencies.

# Directory Structure

```text
entry/src/main/
├── ets/
│   ├── common/
│   │   └── FormRefreshUtil.ets
│   ├── entryability/
│   │   └── EntryAbility.ets
│   ├── entrybackupability/
│   │   └── EntryBackupAbility.ets
│   ├── entryformability/
│   │   └── EntryFormAbility.ets
│   ├── pages/
│   │   └── Index.ets
│   └── widget/
│       └── pages/
│           └── WidgetCard.ets
└── module.json5
```

# Constraints and Restrictions

## Supported Device

- HarmonyOS Wearable devices

## Supported Version

- HarmonyOS 6.1.1 (API 24) or later

# License

**How To Implement Widget Refresh Cycle** is distributed under the terms of the MIT License.
See the [LICENSE](./LICENSE) for more information.
