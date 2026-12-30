import 'package:jackdaw/src/ui/schema/ui_format.dart';

/// How to write UI as a tree, at the start of the catalog guide.
const String uiTreeIntro =
    'Write one JSON object for the screen: a surfaceId, the parts and the '
    'root component. First list every part the user asks for in parts, '
    'then write each of them in the root. A component is '
    '{"component": "Name", ...props}. Containers hold their children '
    'inside them: children is a list of components and child is one '
    'component. The root is usually a Column with every part the user asks '
    'for, in their order, and the real text written in the components. '
    'Repeat components for repeated parts: three cards are three Card '
    'components. A value is a literal, {"@path": "/a/b"} for what an '
    'input field holds, or {"@call": "name", "args": {...}} to call a '
    'function.';

/// How to write UI as A2UI messages, at the start of the catalog guide.
const String uiMessagesIntro =
    'Write A2UI v1.0 messages as a JSON list. A screen is usually one '
    'createSurface message with every component and the initial '
    'dataModel. Each component has an id and a component name; the top '
    'one has the id root and children are listed by id. A value is a '
    'literal, {"@path": "/a/b"} to read the data model, or {"@call": '
    '"name", "args": {...}} to call a function.';

/// A small screen in the basic catalog in [format], shown to the model as
/// an example.
String uiGuideExample(UiFormat format) => switch (format) {
  UiFormat.tree =>
    'Example, a plant shop with two offers, a name field and a button:\n'
        '{"surfaceId": "plants", "parts": ["title", '
        '"row of two cards with icon, name and price", "Name field", '
        '"Order button"], "root": {"component": "Column", '
        '"children": [{"component": "Text", "text": "Plant shop"}, '
        '{"component": "Row", "children": [{"component": "Card", '
        '"child": {"component": "Column", "children": [{"component": '
        '"Icon", "name": "favorite"}, '
        '{"component": "Text", "text": "Fern"}, '
        r'{"component": "Text", "text": "$12"}]}}, {"component": "Card", '
        '"child": {"component": "Column", "children": [{"component": '
        '"Icon", "name": "star"}, '
        '{"component": "Text", "text": "Cactus"}, '
        r'{"component": "Text", "text": "$8"}]}}]}, '
        '{"component": "TextField", "label": "Name", '
        '"value": {"@path": "/name"}}, {"component": "Button", "child": '
        '{"component": "Text", "text": "Order"}, "action": {"event": '
        '{"name": "order", "context": {"name": {"@path": "/name"}}}}}]}}\n'
        'Build the whole screen the user asks for, with every part, not '
        'only the first ones.',
  UiFormat.messages =>
    'Example, a name field and a button that sends it:\n'
        '[{"version": "1.0", "createSurface": {"surfaceId": "greet", '
        '"components": [ '
        '{"id": "root", "component": "Column", "children": ["name", "go"]}, '
        '{"id": "name", "component": "TextField", "label": "Name", '
        '"value": {"@path": "/name"}}, '
        '{"id": "go", "component": "Button", "child": "goText", '
        '"action": {"event": {"name": "greet", '
        '"context": {"name": {"@path": "/name"}}}}}, '
        '{"id": "goText", "component": "Text", "text": "Say hi"}], '
        '"dataModel": {"name": ""}}}]',
};
