## 1.8.0

- No changes. Released together with the other packages.

## 1.7.1

- An example that runs without a model, and a shorter description.

## 1.7.0

- No changes. Released together with the other packages.

## 1.6.0

- No changes. Released together with the other packages.

## 1.5.0

- No changes. Released together with the other packages.

## 1.4.0

- `A2uiCoreTarget` sends A2UI v1.0 to a processor with v1.0 catalogs, so
  placeholders, slider steps and video posters are no longer dropped. A
  processor with v0.9 catalogs still receives v0.9.
- `a2uiProtocolOf` tells which version a processor receives.

## 1.3.0

- No changes. Released together with the other packages.

## 1.2.0

- No changes. Released together with the other packages.

## 1.1.0

- Moves to a2ui_core 0.12. `uiActionFromA2ui` takes its
  `A2uiRendererAction`, the new name of `A2uiClientAction`, and keeps the
  action's `userMessage`.
- `A2uiCoreTarget` needs a processor with a v0.9 catalog, for example
  `BasicCatalog.v0_9()`. The processor no longer takes a
  `protocolVersion`.

## 1.0.0

- A2uiCoreTarget sends the UI a jackdaw agent builds to an a2ui_core
  MessageProcessor, lowered to A2UI v0.9, and reports what a2ui_core
  rejects; uiActionFromA2ui turns its actions into actions for the agent.
