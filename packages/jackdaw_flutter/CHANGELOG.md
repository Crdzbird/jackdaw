## 1.8.0

- A row without weights moves buttons and inputs that do not fit to the
  next line, where they were squeezed or cut off.
- A date picker opens when today or its value is outside `min` and `max`.
  It failed before.
- A slider shows its value next to its label, and moves in whole numbers
  between whole bounds.

## 1.7.1

- A row draws a child without a weight at a readable size when the others
  have large weights. A button next to fields of weight 100 was squeezed
  to a line.
- A shorter description.

## 1.7.0

- No changes. Released together with the other packages.

## 1.6.0

- No changes. Released together with the other packages.

## 1.5.0

- `UiNode` mixes in `UiPlaced` from jackdaw, which now has the code it
  shared with jackdaw_dom. Builders work as before.

## 1.4.0

- Follows the final A2UI v1.0, see the changelog of jackdaw.

## 1.3.0

- No changes. Released together with the other packages.

## 1.2.0

- No changes. Released together with the other packages.

## 1.1.0

- Works without warnings on Flutter 3.50, which deprecates its own Material
  library. The README shows how an app on `material_ui` uses the widgets.

## 1.0.0

First stable release.

- ChatController and ChatView with frame-merged streaming, approval cards
  and a composer with stop.
- UiSurfaceController and UiSurfaceView: agent-built UI on A2UI v1.0 with
  all 18 components of the basic catalog. A data write rebuilds and
  repaints only the components that read it; `trusted` skips the checks
  for messages from a source the app fully trusts.
