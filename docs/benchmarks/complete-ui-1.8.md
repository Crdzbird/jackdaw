# Complete screens in 1.8

Date: 2026-12-30. Machine: MacBook Pro with an M3 Max. Models on the GPU at
temperature 0.

The UI benchmark up to 1.7 counted screens that could be shown. A screen
with a title and nothing else counted too. This one counts how much of what
was asked for is there.

## How much of a screen is there

24 requests name 199 things between them, such as "a photo, name, star
rating, price per night, a list of four amenities with icons, a date picker
for check-in, a guests slider and a Book now button". Each is looked for in
the finished screen, by component or by text:

| Model | 1.7.1 | 1.8.0 |
|---|---|---|
| Qwen2.5 1.5B | 46 (23%) | 159 (80%) |
| Llama 3.2 3B | 106 (53%) | 158 (79%) |
| Gemma 2 2B | 133 (67%) | 156 (78%) |

The guide was tuned on these requests, so they flatter it. Twelve more, with
89 things between them, were written afterwards:

| Model | 1.7.1 | 1.8.0 |
|---|---|---|
| Qwen2.5 1.5B | 21 (24%) | 65 (73%) |
| Llama 3.2 3B | 63 (71%) | 74 (83%) |
| Gemma 2 2B | 65 (73%) | 76 (85%) |

20 short requests, such as "a login screen with email, password and a Log in
button", count as right only with every part and the right number of fields
and buttons. The three models got 26 of 60 right with 1.7.1 and 46 with
1.8.0.

A change asked for afterwards, sent together with the first request, was
made in 11 of 14 cases by Qwen and in 8 by Gemma. In a second set of 14 it
was made in 9 and 7, and 28 and 24 of the 30 parts that were to stay did.

Small models still leave things out, above all when a request names many.
Now and then an answer does not end before the token limit: 1 of 47 with
Qwen, 2 of 47 with Llama and none with Gemma in one run. A request that
describes no screen, such as "make it blue" with nothing before it, can get
the example from the guide back.

## What changed

- Local models write JSON with a space after each colon and comma. Versions
  1.6 and 1.7 left the spaces out to save tokens. Models are not used to
  that: they stopped early, and in lists of texts the quote, colon and comma
  could repeat until the token limit. In 96 requests for JSON that happened
  3 times without the spaces. It did not happen in 96 where one space was
  allowed, nor in 24 with the final grammar.
- A model lists up to ten parts of the screen first, then writes the screen.
- The guide has two examples, a screen with cards and then a small form.
  With one alone, models copied its shape whatever was asked for.
- The grammar for local models leaves out props they misuse, such as
  `weight`, which they take for a font weight.

## What it costs

Median of three answers from Qwen2.5 1.5B, with the tokens written. The
versions took turns on a machine that was also doing other work:

| Answer | 1.7.1 | 1.8.0 |
|---|---|---|
| A tool call | 137 ms, 21 tokens | 229 ms, 27 tokens |
| A small JSON object | 222 ms, 28 tokens | 280 ms, 37 tokens |
| A sign-up form as UI | 1500 ms, 134 tokens | 2018 ms, 176 tokens |

The prompts are not those of [speed-1.7.md](speed-1.7.md), so only the
columns of this table compare.

## Other checks

| Check | 1.7 | 1.8.0 |
|---|---|---|
| Qwen, valid JSON (C1) | 200 / 200 | 200 / 200 |
| Qwen, right tool and arguments (C2) | 23 / 24 | 23 / 24 |
| Gemma, right tool and arguments (C2) | 14 / 24 | 14 / 24 |
| Qwen, UI shown without errors | 192 / 200 | 39 / 40 |
| Gemma, UI shown without errors | 37 / 40 | 40 / 40 |

The 106 finished screens of the first two tables were also drawn 390 and 1200
pixels wide in jackdaw_flutter and 390 wide in genui, and every control in
them pressed, without a layout error.
