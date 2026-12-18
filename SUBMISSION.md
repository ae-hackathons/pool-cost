# The Cost of Max — Can Five Neurons Find the Winner?

## Description

Four numbers go in. The biggest must come out, even when all four are negative. Move the sliders to watch a neural network pick the winner, then try a three-way tie to see where smaller designs fail.

We used Codex and Lean 4 to prove that six first-layer neurons are necessary and sufficient when each reads a signed input or a pairwise difference. Even an arbitrarily wide second ReLU layer can’t rescue five.

Try it at https://ae-hackathons.github.io/pool-cost/

## Submission details

- Team — Tiago de Gaspari
- Suggested category — Machine learning theory, or Other if unavailable
- Tags — Max pooling, neural networks, ReLU, Lean 4, AI-assisted mathematics
- Repository — https://github.com/ae-hackathons/pool-cost
- Live demo — https://ae-hackathons.github.io/pool-cost/
- Public presentation — https://ae-hackathons.github.io/pool-cost/talk.pdf
- Cover image — https://ae-hackathons.github.io/pool-cost/cover.png (1600 × 900 PNG)
- Research paper — https://ae-hackathons.github.io/pool-cost/paper.pdf
- Lean source — https://github.com/ae-hackathons/pool-cost/blob/main/Pool.lean
- Verification log — https://ae-hackathons.github.io/pool-cost/lean.txt
- AI assistance — Codex helped develop the proof, write the code, run experiments and prepare the presentation. Lean 4 checked the formal theorem.

## Five-minute run

Explain what the switches do. Open the demo on slide 3 and show the negative case. On slide 7 use the tie and step-size slider to illustrate why three gaps cannot cancel. Finish with the scope of the theorem. Six counts the first layer only. Each first switch reads a signed input or an ordered difference. Keep talk.pdf open as a fallback.
