# Indago verification for The Cost of Max: How many neurons does a neural network really need?

Checked [revision 7a962a4c](https://github.com/ae-hackathons/pool-cost/tree/7a962a4ca933c133337ebc1c6f8172a7091c2025) with Lean and Mathlib 4.19.0.

## Local kernel replay

Indago’s local Lean checker passed 11 theorem declarations in one module. No checked module had a kernel rejection. The theorem dependencies used only standard Lean axioms.

The local run used [Indago’s Check.lean](https://github.com/ae-hackathons/indago/blob/5411ece1c63b38e4ed3aba070a323145e93eec06/backend/proofaudit/checks/lean/Check.lean) on macOS. Each source was compiled in dependency order. The checker read the compiled modules as data and replayed the declarations in Lean’s kernel. This checks the formal statements as written. Establishing whether they capture the claims in the paper requires a separate review.

[Read the hosted Indago review](https://indago.ae.studio/submissions/ab506b2d-855c-4545-a84b-2619f353f99a) (AE Studio sign-in). The report tracks the verdict for each claim.

| Module | Theorem declarations |
|---|---:|
| [Pool.lean](https://github.com/ae-hackathons/pool-cost/blob/7a962a4ca933c133337ebc1c6f8172a7091c2025/Pool.lean) | 11 |
| **Total** | **11** |
