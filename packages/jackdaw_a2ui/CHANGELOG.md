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
