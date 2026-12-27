/// Notes that make the prompt about 250 tokens long.
const _notes = '''
The western jackdaw is a small crow with a grey neck and pale eyes. It lives
in Europe, western Asia and North Africa, in towns, on cliffs and in open
woodland. Pairs stay together for life and nest in holes of trees, chimneys
and old buildings. A flock has a strict order, and a bird that pairs with a
higher one takes its place. Jackdaws eat insects, seeds, fruit, eggs and
scraps, and hide what they cannot eat at once. They follow the eyes of
people to find food and learn quickly from each other. Their call is short
and sharp and gave the bird its name. Young birds leave the nest after about
five weeks and stay with the flock through the winter, when they often fly
to roost with rooks. The oldest known wild jackdaw lived for twenty years.
Farmers once paid for dead jackdaws because they thought the birds ate the
grain, though most of what they take from fields is insects and larvae.
''';

/// The question of [round]. The number at the start keeps the library from
/// reusing the prompt of the round before.
List<(String, String)> question(int round, String text) => [
  ('system', 'Conversation $round. Answer from these notes.\n$_notes'),
  ('user', text),
];

/// A question with an answer longer than the limit of the bench.
const longQuestion =
    'Write a detailed story of a year in the life of a jackdaw.';

/// A question that is answered as JSON.
const jsonQuestion = 'Describe the jackdaw as JSON.';

/// The schema of that JSON.
const birdSchema = <String, Object?>{
  'type': 'object',
  'properties': {
    'name': {'type': 'string'},
    'colors': {
      'type': 'array',
      'items': {'type': 'string'},
      'minItems': 2,
      'maxItems': 4,
    },
    'habitat': {
      'type': 'object',
      'properties': {
        'continent': {'type': 'string'},
        'places': {
          'type': 'array',
          'items': {'type': 'string'},
          'minItems': 3,
          'maxItems': 3,
        },
      },
      'required': ['continent', 'places'],
      'additionalProperties': false,
    },
    'oldest': {'type': 'integer'},
    'social': {'type': 'boolean'},
    'summary': {'type': 'string'},
  },
  'required': ['name', 'colors', 'habitat', 'oldest', 'social', 'summary'],
  'additionalProperties': false,
};
