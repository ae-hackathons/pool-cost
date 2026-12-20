# The Cost of Max

> **Indago · Local Lean check**
>
> Indago formally verified Theorem 1 and rated the original paper “machine-clean, expert pending”. The revised unrefereed preprint strengthens the shared-reference theorem. All 11 Lean theorem declarations passed locally.
>
> [Indago report](https://indago.ae.studio/submissions/ab506b2d-855c-4545-a84b-2619f353f99a) (AE Studio sign-in) · [Revision and verification record](INDAGO.md) · [Indago checker](https://github.com/ae-hackathons/indago/blob/5411ece1c63b38e4ed3aba070a323145e93eec06/backend/proofaudit/checks/lean/Check.lean)

**Formal proof in Lean 4**

[Slides 10–12](talk.pdf#page=10) explain the proof and show the Lean code for the main steps. The speaker notes document the original proof. The [Lean project](lean-proof.zip) includes the source files, build instructions and verification log. Use the linked ZIP for the revised sources.

[Open the experiment](https://ae-hackathons.github.io/pool-cost/) · [Paper](paper.pdf) · [Lean proof](Pool.lean) · [Talk](talk.pdf)

![Network trace for four real inputs](cover.png)

How many simple switches does a network need to keep the largest of four numbers? In a two-hidden-layer network with a comparison-based first layer, **six first-layer switches are necessary and sufficient**. The second layer may have any finite width.

## Try it

Extract the folder and open index.html. No server or packages are required. Drag the four inputs. Try **All negative** to see how signed values survive switches that clip negative numbers. Then choose **Tie** and scroll down to vary the size of a perturbation. The slider shows what the target maximum does. The proof covers arbitrarily small steps.

## Precise model

The first layer may use ReLU of an input, its negative or the ordered difference of two inputs. No first-layer biases or skip connections are allowed. Second-layer units apply ReLU to arbitrary affine combinations of the first outputs. The output is affine. Inputs range over all of real four-space. Identical gates can be merged by adding outgoing weights.

[Pool.optimum](Pool.lean) proves the exact minimum of six first-layer gates. A network with six then three units works. The proof makes no claim about minimal second-layer width. A comparison of two inputs keeps the positive lead and adds back the baseline. Two sign gates carry that baseline.

For the lower bound, input pairs with different maxima force five hypothetical gates to use one shared reference. Near a three-way tie, the other inputs pass through linearly. Three balanced perturbations then yield zero total forward-minus-reverse gap for any finite second layer, even with biases. The true maximum yields a positive gap. See [the derivation](paper.pdf).

[Safran’s work on depth and size](https://proceedings.mlr.press/v336/safran26a.html) and [two-layer representability](https://arxiv.org/abs/2610.28587) put the question in context. Our result concerns a restricted first layer. It does not establish a general minimum for arbitrary ReLU networks or a hardware speedup. We make no claim of publication priority.

## Verify

Run in this directory using Python 3.10+ and Lean 4.19.0 with Lake. First-time dependency setup requires network access.

```sh
python3 -B test.py
lake update
lake exe cache get
lake env lean Pool.lean
```

Compare [the collision tests](experiment.txt) and [the axiom report](lean.txt). The recorded Lean run used prebuilt Mathlib v4.19.0 on LEAN_PATH. The test covers all 15,504 five-feature subsets of the 20 nonzero features and 28,561 rational construction inputs. Lean proves the universal claim without relying on either test.

## Present

Use [the editable PowerPoint](talk.pptx), [speaker notes](TALK.md) and [submission copy](SUBMISSION.md). Run pdflatex twice on [paper.tex](paper.tex) to regenerate the manuscript. For hosting, serve the directory statically.

Tiago de Gaspari · AIAF Hackathons. Codex assisted with mathematical reasoning, implementation, testing and presentation.
