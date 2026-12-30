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
| Qwen2.5 1.5B | 46 (23%) | 128 (64%) |
| Llama 3.2 3B | 106 (53%) | 161 (81%) |
| Gemma 2 2B | 133 (67%) | 140 (70%) |

The wording of the guide was chosen on half of the requests. On the other
half the models found 81%, 77% and 74%. Answers from which no screen could be
made went from 6 to 1 with Llama and from 1 to 2 with Gemma, and there were
none with Qwen in 1.8.0.

A model of 1.5 billion parameters still leaves things out, above all when a
request names many. A larger or a cloud model leaves out less.

## What changed

- Local models write JSON with a space after each colon and comma. Versions
  1.6 and 1.7 left the spaces out to save tokens. Models are not used to
  that: they stopped early, and in lists of texts the quote, colon and comma
  could repeat until the token limit. In 96 requests for JSON that happened
  3 times without the spaces. It did not happen in 96 where one space was
  allowed, nor in 24 with the final grammar.
- A model lists the parts of the screen first, then writes the screen.
- The grammar for local models leaves out props they misuse, such as
  `weight`, which they take for a font weight.

## What it costs

Median of three answers from Qwen2.5 1.5B, with the tokens written:

| Answer | 1.7.1 | 1.8.0 |
|---|---|---|
| A tool call | 145 ms, 21 tokens | 157 ms, 27 tokens |
| A small JSON object | 254 ms, 28 tokens | 303 ms, 37 tokens |
| A sign-up form as UI | 1959 ms, 134 tokens | 2363 ms, 238 tokens |

The prompts are not those of [speed-1.7.md](speed-1.7.md), so only the
columns of this table compare.

## Other checks

| Check | 1.7 | 1.8.0 |
|---|---|---|
| Qwen, valid JSON (C1) | 200 / 200 | 200 / 200 |
| Qwen, right tool and arguments (C2) | 23 / 24 | 23 / 24 |
| Gemma, right tool and arguments (C2) | 14 / 24 | 14 / 24 |
| Qwen, UI shown without errors | 192 / 200 | 40 / 40 |
| Gemma, UI shown without errors | 37 / 40 | 40 / 40 |

The 69 finished screens from the three models were also drawn 390 and 1200
pixels wide in jackdaw_flutter and 390 wide in genui, and every control in
them pressed, without a layout error.
