# The Cost of Max

## Description

Keeping the largest number in a group of four sounds trivial. What if your only switches can keep positive numbers and discard negative ones? Watch a neural network find the winner even when every number is negative.

We used Codex and Lean 4 to prove that a comparison-based first layer needs exactly six switches for exact four-way max pooling. Even an arbitrarily wide second layer cannot rescue five. Try the interactive network, then see how a three-way tie exposes the limit.

## Submission details

- Team — Tiago de Gaspari
- Category — Machine learning theory or Other
- Cover — cover.png, 1600 × 900
- Demo — index.html with style.css alongside it
- Presentation — talk.pptx or talk.pdf
- Evidence — Pool.lean, lean.txt, paper.pdf and experiment.txt

## Five-minute run

Explain what the switches do. Open the demo on slide 3 and show the negative case. On slide 7 use the tie and step-size slider to illustrate why three gaps cannot cancel. Finish with the scope of the theorem. Six counts the first layer only. Each first switch reads a signed input or an ordered difference. Keep talk.pdf open as a fallback.
