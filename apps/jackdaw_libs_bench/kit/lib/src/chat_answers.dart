import 'dart:convert';

/// The tool every library is given: it returns the text it gets.
const toolName = 'echo';

/// What the tool does, as the model reads it.
const toolDescription = 'Returns the text';

/// The schema of the arguments of the tool.
const toolSchema = <String, Object?>{
  'type': 'object',
  'properties': {
    'text': {'type': 'string'},
  },
  'required': ['text'],
};

/// How many times the server asks for the tool before it answers.
const toolRounds = 8;

/// The answers of the server, as text deltas, by the first part of the
/// path.
const answers = {'short': 1, 'stream': 1000, 'tools': 1};

/// The whole text of an answer of [deltas] deltas.
String answerText(int deltas) => 'word ' * deltas;

/// The body of the response to [request] for the case [name].
List<int> chatResponse(String name, Map<String, Object?> request) {
  final asked = (request['messages']! as List<Object?>)
      .where((m) => (m! as Map)['role'] == 'tool')
      .length;
  final call = name == 'tools' && asked < toolRounds;
  final calls = [
    {
      'index': 0,
      'id': 'call_$asked',
      'type': 'function',
      'function': {'name': toolName, 'arguments': '{"text":"hi $asked"}'},
    },
  ];
  final reason = call ? 'tool_calls' : 'stop';
  if (request['stream'] != true) {
    final message = {
      'role': 'assistant',
      'content': call ? null : answerText(answers[name]!),
      if (call) 'tool_calls': calls,
    };
    final json = _chunk('chat.completion', 'message', message, reason);
    return utf8.encode(jsonEncode({...json, 'usage': _usage}));
  }
  final deltas = call
      ? [
          {'role': 'assistant', 'tool_calls': calls},
        ]
      : List.filled(answers[name]!, {'role': 'assistant', 'content': 'word '});
  const kind = 'chat.completion.chunk';
  final events = [
    for (final delta in deltas) _chunk(kind, 'delta', delta, null),
    _chunk(kind, 'delta', const {}, reason),
  ].map((json) => 'data: ${jsonEncode(json)}\n\n').join();
  return utf8.encode('${events}data: [DONE]\n\n');
}

const _usage = {'prompt_tokens': 1, 'completion_tokens': 1, 'total_tokens': 2};

Map<String, Object?> _chunk(
  String kind,
  String key,
  Map<String, Object?> value,
  String? reason,
) => {
  'id': 'c',
  'object': kind,
  'created': 1,
  'model': 'bench',
  'choices': [
    {'index': 0, key: value, 'finish_reason': reason},
  ],
};
