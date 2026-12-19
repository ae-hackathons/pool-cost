# The Cost of Max

Five-minute talk. Open index.html and talk.pdf before presenting.

## 1. The Cost of Max

How many simple switches does it take to keep the biggest number?

Tiago de Gaspari   /   AIAF Hackathons



Think of a small patch of four responses in a vision model. We want to pass only the strongest one to the next stage. What does that cost if the only switches available clip negative numbers?

Pool.lean, Pool.optimum

paper.pdf, Sections 1–5

## 2. What is max pooling?

Four numbers go in. One comes out.

Imagine four neighboring spots in an image. A detector scores each spot. Max pooling keeps the strongest response in the patch.

We want the exact answer for any four real numbers, even if all four are negative.

We count switches in the first of two hidden layers. A switch called ReLU keeps positive numbers and outputs zero otherwise. A first switch may read one number, its negative, or a difference.

https://proceedings.mlr.press/v336/safran26a.html

Pool.lean, Pool.optimum

paper.pdf, Sections 1–5

## 3. First compare two pairs

7 beats −3. 5 beats 2.

Subtract the second number from the first. Keep only a positive lead and add it back to the second number.

The winners are 7 and 5. Compare them the same way and 7 wins.

Open the demo. In the left pair the lead is 10 and the baseline is negative three. On the right the lead is zero. Try moving a slider past a tie.

index.html, reset example

Pool.lean, pair

## 4. Why do we need both signs?

The winner can be negative

A switch turns −3 into zero. A second switch sees its opposite, +3. Subtract the two outputs to recover −3.

Each pair uses two switches to remember a number and one to compare. That makes six.

Click All negative. A careless implementation would output zero. The actual answer is negative three. The second layer uses three more switches. Our proof concerns the first layer.

index.html, all-negative example

Pool.lean, built and works

## 5. Could five switches work?

Different winners need different signals

Raise one input from 1 to 2 and keep the others at zero. Some switch must notice. Each of the four inputs needs its own way to signal a rise.

Now raise all four from −2 to −1. Every difference stays zero. A fifth switch must read a negative sign.

The second layer can have as many switches as we like. If the first layer sends identical signals on two inputs with different maxima, no later computation can recover the answer.

Pool.lean, Pool.optimum

paper.pdf, Sections 1–5

## 6. Five switches force a shared reference

Only 32 of 15,504 choices survive

Try pairs of inputs with different maxima. Reject any set of five switches that sends the same signals for both.

Every survivor compares against just one reference or reads an input directly. The proof now has to rule out all 32.

The test uses the pairs in Section 3. Moving all four inputs together forces the reference to have both signs. Moving the other three together forces comparisons to use that reference.

test.py

experiment.txt

Pool.lean, forced

## 7. The tie that breaks every survivor

Start at 1, 1, 1 and hold the fourth at 0

Raise the first number by 0.2 and lower the other two by 0.1. The maximum is 1.2. Reverse the move and it is 1.1.

Let each number take a turn going up. The three forward moves cancel as changes to the inputs, yet the three gaps add to 0.3.

Use the Step size slider. The target gives a positive total no matter how small the step. The proof needs arbitrarily small steps, so the slider only illustrates the idea.

Pool.lean, Pool.optimum

paper.pdf, Sections 1–5

## 8. Why the switches cannot match it

Their three gaps must add to zero

Near the tie, the first layer simply passes the three numbers through. Each later switch either stays on, stays off, or sits right at its turning point.

For small enough steps, its forward minus reverse gap is proportional to the input change. The changes cancel, so every switch contributes zero in total.

At the turning point the difference between the clipped values of a number and its negative is the number itself. Away from the turning point the switch stays on one side for a small move. Any finite collection has a common small step.

Pool.lean, localOdd and cancel

paper.pdf, Section 4

## 9. Six first-layer switches are optimal

Six work. Five cannot.

Lean checked the reasoning for all real inputs and any finite second-layer width. We also tested the construction on 28,561 examples.

The answer depends on the allowed switches. It gives a precise benchmark for this comparison model.

Codex helped discover and formalize the proof. More general switches can mix arbitrary inputs. We make no claim about their minimum cost or hardware speed.

Pool.lean, optimum

lean.txt

experiment.txt

## Formal proof in Lean 4

[Slides 10–12](talk.pdf#page=10) explain the proof and show the Lean code for the main steps. The appendix speaker notes contain the full source. The [Lean project](lean-proof.zip) includes the source files, build instructions and verification log. The same ZIP is attached to the PDF.

### 10. Six first-layer gates suffice

Write R(x) = max(x, 0). The difference R(b) − R(−b) recovers b, even for negative inputs. Adding R(a − b) gives the larger input. Use this identity for two pairs and once more in the second layer.

The construction has six first-layer gates and three second-layer gates. The theorem optimizes the first layer only.

### 11. Five gates would force a shared reference

Compare inputs that have different maxima. The first layer must distinguish each such pair. Four gates must detect increases in the four coordinates. A fifth must distinguish two constant negative inputs. Further comparisons force a common reference d.

The forced lemma starts by comparing two constant vectors. The full proof handles every allowed choice of signed coordinates and ordered differences.

### 12. A three-way tie rules out five gates

Hold the reference at zero and the other inputs at one. Cycle the changes (2t, −t, −t) across those three inputs. For small t > 0 the three forward-minus-reverse gaps cancel for the network. For the true maximum each gap equals t.

The proof covers any finite second layer. The first layer permits only ReLU of a signed coordinate or ordered difference, with no biases or skip connections.
