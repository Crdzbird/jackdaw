## 1.8.0

- A slider moves in whole numbers between whole bounds.

## 1.7.1

- No changes. Released together with the other packages.

## 1.7.0

- No changes. Released together with the other packages.

## 1.6.0

- No changes. Released together with the other packages.

## 1.5.0

- `UiDomNode` mixes in `UiPlaced` from jackdaw, which now has the code it
  shared with jackdaw_flutter. Builders work as before.

## 1.4.0

- Labels, live regions and hidden parts that an agent sets for screen
  readers reach the page as `aria-` attributes.
- Follows the final A2UI v1.0, see the changelog of jackdaw.

## 1.3.0

- No changes. Released together with the other packages.

## 1.2.0

- No changes. Released together with the other packages.

## 1.1.0

- Tested on Dart 3.14 with current dependencies. No changes to the API.

## 1.0.0

- UiDomController and UiDomView: A2UI v1.0 surfaces drawn as plain HTML,
  each component built once and updated in place by the data writes it
  reads.
- UiDomController.applyAll takes `trusted`, which skips jackdaw's
  checks for messages from a source the app fully trusts.
- Builders for all 18 components of the basic catalog, and default
  styles in uiDomStyles.
- The Material icons of the catalog's icon names as SVG paths, converted
  from the font that ships with Flutter.
