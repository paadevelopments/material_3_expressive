## 1.2.4

### Added

* **Scrollbar:** new `M3EScrollbar` expressive overlay scrollbar, with
  `M3EScrollbar.nonInteractive` and `M3EScrollbar.interactive` variants,
  styled by `M3EScrollbarTheme` (`M3EThemeData.scrollbarTheme`)
  ([#57](https://github.com/paadevelopments/material_3_expressive/pull/57), thanks @StillMisty).
* **Swipe to dismiss:** new `M3ESwipeToDismissBox`, driven by
  `M3ESwipeToDismissBoxState` (`dismiss` / `reset`) and
  `M3ESwipeToDismissBoxValue`
  ([#58](https://github.com/paadevelopments/material_3_expressive/pull/58), thanks @StillMisty).
* **Docs:** [`llms.txt`](https://paadevelopments.github.io/material_3_expressive/llms.txt)
  and [`llms-full.txt`](https://paadevelopments.github.io/material_3_expressive/llms-full.txt)
  for AI coding agents, generated from the README by
  `tools/llms/generate_llms.dart`, with a Flutter Material → M3E migration map
  ([#55](https://github.com/paadevelopments/material_3_expressive/pull/55), for [#53](https://github.com/paadevelopments/material_3_expressive/issues/53)).

### Changed

* Raise `material_ui` to `^1.12.0`.
* **Dialogs:** `M3EDialog.title` is optional (`String?`). Without a title the
  content starts at the top padding, and the dialog's semantic label falls
  back to `semanticLabel`, then a generic "Dialog" label
  ([#62](https://github.com/paadevelopments/material_3_expressive/pull/62)).
* **Menus:** the menu surface no longer shows an always-visible scrollbar
  ([#56](https://github.com/paadevelopments/material_3_expressive/pull/56), thanks @StillMisty).
* **Breaking — color scheme, toolbars:** removed the unused `emphasis` /
  `onEmphasis` roles from `M3EColorScheme` (constructor, fields and
  `copyWith`) and `emphasisContainer` / `emphasisContent` from
  `M3EToolbarColors`. Use `primary` / `onPrimary` instead
  ([#61](https://github.com/paadevelopments/material_3_expressive/pull/61), fixes [#60](https://github.com/paadevelopments/material_3_expressive/issues/60), thanks @kerberjg).

### Fixed

* **App bars:** a title or search bar with no actions ends **16** from the
  trailing edge, matching its leading inset, instead of **4**.
* **Dropdown menus:** `M3EDropdownMenu` removes its focus listeners on
  dispose, so closed menus are no longer kept in memory
  ([#54](https://github.com/paadevelopments/material_3_expressive/pull/54), thanks @StillMisty).

## 1.2.3

* Raise `material_ui` to `^1.11.1`; add [`cupertino_ui`](https://pub.dev/packages/cupertino_ui) `^1.1.7` and import it instead of `package:flutter/cupertino.dart`.
* **Icon buttons:** semantics report the enabled state, and selection only for toggle buttons ([#51](https://github.com/paadevelopments/material_3_expressive/pull/51), thanks @KuljeetSinghXDA).
* **Search:** suggestions from an older query no longer replace a newer list ([#50](https://github.com/paadevelopments/material_3_expressive/pull/50), thanks @KuljeetSinghXDA).
* **Text fields:** `M3ETextField` follows a runtime `controller`/`focusNode` swap and keeps its text when a passed-in controller is removed ([#49](https://github.com/paadevelopments/material_3_expressive/pull/49), thanks @KuljeetSinghXDA).
* **Sliders:** discrete `M3ERangeSlider` thumbs stay in range and no longer pass each other ([#48](https://github.com/paadevelopments/material_3_expressive/pull/48), thanks @KuljeetSinghXDA).
* **Tabs:** long fixed tab labels truncate with an ellipsis, and primary tabs with an icon keep the label to one line ([#47](https://github.com/paadevelopments/material_3_expressive/pull/47), thanks @KuljeetSinghXDA).

## 1.2.2

* **FAB menu:** new `closeOnItemTap` (default `true`); an item with an `openBuilder` keeps the menu open so its transform returns to it ([#43](https://github.com/paadevelopments/material_3_expressive/issues/43), thanks @allasca).
* **Cards:** `M3ECardContainerTransform.show` takes an optional `originBoundary` that cross-fades with the container.
* **Container transforms:** the origin's content cross-fades out and back in instead of landing as a blank shape, the origin hides while open, and the destination is built once ([#43](https://github.com/paadevelopments/material_3_expressive/issues/43)).
* **FAB, extended FAB:** closing transform lands with the resting shadow and icon position.
* **Carousel:** an item's transform opens on tap; closing transform no longer shows a stale hover highlight.
* **Menus, split buttons:** popups inside a nested `Navigator` anchor to their trigger ([#44](https://github.com/paadevelopments/material_3_expressive/pull/44), thanks @StillMisty).
* **Dropdown menus:** long selection chip labels truncate with an ellipsis ([#45](https://github.com/paadevelopments/material_3_expressive/pull/45), thanks @SafalFrom2050).
