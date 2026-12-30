import 'package:jackdaw/jackdaw.dart';

/// What the prompt of the UI tab says at first.
const String firstStudioPrompt =
    'A coffee shop sign-up form: a title, a Name field, an Email field and a '
    'Join button';

/// Everything the user asked of a screen as one request: the first
/// description, then each change.
///
/// Small models that see their earlier answer tend to send it again without
/// the change, so it is not part of the request.
Message studioRequest(List<String> asked) => Message.user(
  asked.map((text) => text.trim().replaceFirst(RegExp(r'\.$'), '')).join('. '),
);
