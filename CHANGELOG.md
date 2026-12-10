# Changelog

## 2.0.0-dev.2

- Fix startup on the WoW 1.12 client by using native backslash paths in the addon manifest; load the namespace before skins and public API composition.
- Preserve settings, appearance, public API and threat behavior.

## 2.0.0-dev.1

- Replace the mutable legacy facade with an explicit public API; keep model, module and frame references private.
- Remove direct state writes, internal table exports, sort-buffer helpers and the incomplete icon-targeting hook. Use scalar threat/peer reads and owner-routed operations instead.
- Preserve existing settings, XML callbacks, commands, threat behavior and standalone installation. The major version marks the incompatible technical API; no SavedVariables migration is needed.

## 1.4.0-dev.7

- Restrict screen data access to scalar reads, keeping model records and sort buffers with their services.
- Remove refactor-only public runtime exports; preserve original legacy interfaces, appearance and standalone installation.

## 1.4.0-dev.6

- Refresh derived row ordering after threat changes, including packets received while no target is selected.
- Cancel bar animation when rows are hidden and fullscreen glow when disabled; retain independent threat tracking and warnings.

## 1.4.0-dev.5

- Stop hidden and settled bar animation while threat tracking and independent indicators continue.
- Keep settings preview data separate from live threat, including tank identity, roles and history.
- Give layout normalization and TankMode visibility single owners, without changing window appearance or standalone installation.

## 1.4.0-dev.4

- Complete ownership boundaries for target actions, saved settings, peer data and window presentation.
- Keep indicators and warning decisions independent of bar rendering, with the same visibility, polling and legacy message behavior.

## 1.4.0-dev.3

- Separate startup/settings, threat data processing and UI responsibilities while preserving appearance and behavior.
- Keep standalone installation, existing saved settings/commands and legacy-compatible version messages.

## 1.4.0-dev.2

- Fix errors when comparing development versions received from party, raid or guild members.
- Keep version messages compatible with older TWThreat clients by sending the numeric version core.

## 1.4.0-dev.1

- Add window dimensions, colors, fonts and texture choices with an appearance preview.
- Add group-based hiding and make out-of-combat hiding independent of threat tracking.
- Keep live data while adjusting settings; support `/twt settings` with a hidden main header.

## 1.3.0

- Fork baseline from MarcelineVQ/TWThreat; see README for earlier changes.
