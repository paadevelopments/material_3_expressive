## Unreleased

### Added

* **Lists:** `M3EListItem.supportingTextMaxLines` sets how many lines the
  supporting text shows before it ellipsizes. Null falls back to the new
  `M3EListItemTheme.supportingMaxLines`, which defaults to 2 (no behavior
  change)
  ([#66](https://github.com/paadevelopments/material_3_expressive/issues/66), thanks @the-asherbrook-06).

## 1.2.5

### Added

* **Text fields:** new `M3ETextFormField`, an `M3ETextField` that takes part
  in a `Form`. It adds `validator`, `onSaved`, `autovalidateMode`,
  `forceErrorText` and `initialValue` (or a `controller`), shows validation
  errors in the field's error slot ahead of `errorText`, and resets to its
  starting text with `FormState.reset`
  ([#64](https://github.com/paadevelopments/material_3_expressive/issues/64), thanks @Stefichen5).

### Changed

* Raise `material_ui` to `^1.13.0`.
* Raise `cupertino_ui` to `^1.1.8`.
* Raise `motor` to `^2.0.0`. Springs now settle exactly on their target by
  default, so the explicit `snapToEnd: true` in `M3ESwipeToDismissBox` and
  `M3ETextField` springs was dropped (no behavior change).
* **Text fields:** `M3ETextField.onChanged` fires only when the text changes.
  It no longer fires with unchanged text when only the cursor or selection
  moves. Typing, the clear button and programmatic text changes still call it.

## 1.2.4

* **Scrollbar:** new `M3EScrollbar` (`.nonInteractive` / `.interactive`), themed by `M3EScrollbarTheme` ([#57](https://github.com/paadevelopments/material_3_expressive/pull/57), thanks @StillMisty).
* **Swipe to dismiss:** new `M3ESwipeToDismissBox` with `M3ESwipeToDismissBoxState` and `M3ESwipeToDismissBoxValue` ([#58](https://github.com/paadevelopments/material_3_expressive/pull/58), thanks @StillMisty).
* **Docs:** `llms.txt` / `llms-full.txt` for AI coding agents, with a Flutter Material → M3E migration map ([#55](https://github.com/paadevelopments/material_3_expressive/pull/55)).
* Raise `material_ui` to `^1.12.0`.
* **Dialogs:** `M3EDialog.title` is optional ([#62](https://github.com/paadevelopments/material_3_expressive/pull/62)).
* **Menus:** no always-visible scrollbar on the menu surface ([#56](https://github.com/paadevelopments/material_3_expressive/pull/56), thanks @StillMisty).
* **App bars:** a title or search bar with no actions ends at the same trailing inset as its leading inset.
* **Dropdown menus:** focus listeners are removed on dispose ([#54](https://github.com/paadevelopments/material_3_expressive/pull/54), thanks @StillMisty).
* **Breaking — color scheme, toolbars:** removed `M3EColorScheme.emphasis` / `onEmphasis` and `M3EToolbarColors.emphasisContainer` / `emphasisContent`. Use `primary` / `onPrimary` instead ([#61](https://github.com/paadevelopments/material_3_expressive/pull/61), thanks @kerberjg).

## 1.2.3

* Raise `material_ui` to `^1.11.1`; add [`cupertino_ui`](https://pub.dev/packages/cupertino_ui) `^1.1.7` and import it instead of `package:flutter/cupertino.dart`.
* **Icon buttons:** semantics report the enabled state, and selection only for toggle buttons ([#51](https://github.com/paadevelopments/material_3_expressive/pull/51), thanks @KuljeetSinghXDA).
* **Search:** suggestions from an older query no longer replace a newer list ([#50](https://github.com/paadevelopments/material_3_expressive/pull/50), thanks @KuljeetSinghXDA).
* **Text fields:** `M3ETextField` follows a runtime `controller`/`focusNode` swap and keeps its text when a passed-in controller is removed ([#49](https://github.com/paadevelopments/material_3_expressive/pull/49), thanks @KuljeetSinghXDA).
* **Sliders:** discrete `M3ERangeSlider` thumbs stay in range and no longer pass each other ([#48](https://github.com/paadevelopments/material_3_expressive/pull/48), thanks @KuljeetSinghXDA).
* **Tabs:** long fixed tab labels truncate with an ellipsis, and primary tabs with an icon keep the label to one line ([#47](https://github.com/paadevelopments/material_3_expressive/pull/47), thanks @KuljeetSinghXDA).
