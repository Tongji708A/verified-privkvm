# Verified PrivKVM Coupled Key-Value Local Differential Privacy Iterative Estimation in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-privkvm/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-privkvm/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *PrivKV: Key-Value Data Collection with Local Differential Privacy* (PrivKV / PrivKVM) by Qingqing Ye, Haibo Hu, Xiaofeng Meng, and Huadi Zheng (2019 IEEE Symposium on Security and Privacy — IEEE S&P 2019, pp. 317–331), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **PrivKVM** (12 machine-checked declarations across 4 modules, kernel trust level 0):

- **`ε_1 + ε_2` Coupled Key-Value Privacy Composition (`CoupledKeyValuePerturbation.lean`)**: Proves `ε_1 + ε_2` sequential composition and identical `{(1, +1), (1, -1)}` output support across present and absent keys.
- **Geometric Contraction `|m_r - μ| = (1 - w)^r |m_0 - μ|` (`ConditionalMeanFixedPoint.lean`)**: Proves `m_r - μ = (1 - w) * (m_{r-1} - μ)` eliminates virtual-padding bias exponentially fast.
- **Exact Harmony `[-1, 1] → {-1, +1}` Debiasing (`HarmonyValueDiscretization.lean`)**: Proves `(((1 + v)/2 * (2*p2 - 1) - (1 - v)/2 * (2*p2 - 1))) / (2*p2 - 1) = v` (`2*p2 - 1 ≠ 0`).
- **Single-Round Sparse-Key Mean Shrinkage & Unpadded `v = 0` Presence Leak Counterexamples (`PrivKVMSoundnessExtractor.lean`)**: Machine-checks sparse-key `0`-pull bias and `v = 0` deterministic absence leak.

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| PrivKVM's S&P'19 key-value coupling law (`why you CANNOT perturb key presence `k ∈ S` and value `v ∈ [-1, 1]` independently without leaking `k ∈ S` through `v ≠ 0`!`!): when key `k` is absent (`(0, 0)`), the client first perturbs presence bit `1/0` with `p_1 = e^{ε_1}/(e^{ε_1}+1)`, AND whenever perturbed presence outputs `1*` on an absent key, assigns a **virtual value** centered at prior mean estimate `m_prev` so true-present and fake-present reports share identical support `{-1, +1}` at total budget `ε_1 + ε_2`! | `coupled_key_value_sequential_budget`, `observed_positive_key_rate_expansion`, `exact_key_frequency_debiasing` | [`CoupledKeyValuePerturbation.lean`](VerifiedPrivKVM/CoupledKeyValuePerturbation.lean) |
| PrivKVM's iterative fixed-point breakthrough (`why PrivKVM runs `c` rounds instead of `1` round PrivKV!`!): in Round `r`, absent keys that flip to `1*` (`fraction `(1 - f) * (1 - p_1)`) draw virtual values with mean `m_{r-1}`, so the raw server mean of `1*` reports is a convex mixture `w * μ_true + (1 - w) * m_{r-1}` (`0 < w < 1`). Proving `m_r` contracts geometrically toward `μ_true`: **`|m_r - μ_true| = (1 - w)^r * |m_0 - μ_true|`**! | `true_mean_is_exact_fixed_point`, `single_round_error_contracts_by_one_minus_w`, `r_rounds_contract_geometrically` | [`ConditionalMeanFixedPoint.lean`](VerifiedPrivKVM/ConditionalMeanFixedPoint.lean) |
| Proving exact unbiasedness of Harmony `{-1, +1}` value discretization + `p_2 = e^{ε_2}/(e^{ε_2}+1)` sign flip: an input `v ∈ [-1, 1]` quantized to `+1` w.p. `(1 + v)/2` and `-1` w.p. `(1 - v)/2`, then flipped w.p. `1 - p_2`, has expected value `(2 p_2 - 1) * v`, inverted unbiasedly via `y / (2 p_2 - 1)`! | `quantization_probabilities_sum_to_one`, `perturbed_harmony_expectation_equals_scaled_v`, `harmony_debiasing_recovers_exact_v` | [`HarmonyValueDiscretization.lean`](VerifiedPrivKVM/HarmonyValueDiscretization.lean) |
| TWO IEEE S&P'19 counterexamples: (1) **Single-Round Zero-Virtual-Padding Bias (`PrivKV` `m_0 = 0` Pulls True Mean `μ_true = 0.8` Down Toward `0` When Key Sparsity `f = 0.05` Is Low, Because `(1 - f)(1 - p_1)` Fake-Present `0`-Mean Reports Outnumber `f * p_1` True Reports!)**, and (2) **Naive Unpadded `(0, 0)` Value Transmission (`Sending `v = 0` Only When Key Is Absent Reveals `k ∉ S` With Probability `1`, Bypassing `ε_1` Completely!`)**. | `single_round_zero_padding_shrinks_sparse_key_mean_by_82_percent`, `emitting_zero_only_on_absent_keys_violates_key_privacy`, `collapsed_mean_gap_below_true_mean` | [`PrivKVMSoundnessExtractor.lean`](VerifiedPrivKVM/PrivKVMSoundnessExtractor.lean) |

Total machine-checked declarations audited: **12** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **Why `1`-Round `PrivKV` Suffers Massive Mean Shrinkage on Rare Keys (`f = 1%`) and How `PrivKVM` Fixes It ([`ConditionalMeanFixedPoint.lean`](VerifiedPrivKVM/ConditionalMeanFixedPoint.lean))**:
   - **Open Problem During Verification**: Suppose only `1%` of users rated a niche app (`true rating mean = +0.9`), and `1 - p_1 = 20%` of the remaining `99%` non-raters flip `0 → 1*` under `ε_1` RR! If those `19.8%` fake-present users inject `0`-mean virtual ratings, the observed pool is **`95%` fake zeros and only `5%` real `+0.9`s**!
   - **Our Solution**: PrivKVM feeds Round `r-1`'s mean estimate `m_{r-1}` back as Round `r`'s virtual padding mean! Even when `w = 0.2`, `|m_r - μ| = 0.8^r |m_0 - μ|` converges cleanly to `+0.9` without requiring exact cancellation of noisy denominator `(1 - f)(1 - p_1)`!
2. **Why Sending `(1*, 0)` for Absent Keys Completely Destroys Key-Presence Privacy ([`PrivKVMSoundnessExtractor.lean`](VerifiedPrivKVM/PrivKVMSoundnessExtractor.lean))**:
   - **Open Problem During Verification**: Why not reserve `0` for absent keys after Harmony quantizes real values to `{-1, +1}`?
   - **Our Solution**: Because no real user ever emits `0` after `{-1, +1}` quantization, observing `0` would prove `key absent` with probability `1` (`ε = ∞` breach)!

## Scope

This repository mechanizes PrivKVM's coupled `ε_1 + ε_2` key-value perturbation, geometric fixed-point contraction of iterative virtual-mean padding, Harmony `{-1, +1}` value debiasing, and single-round sparse-key shrinkage / unpadded zero-value leak counterexamples.

## Axiom Audit

[`VerifiedPrivKVM/Audit/Axioms.lean`](VerifiedPrivKVM/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedPrivKVM/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_privkvm,
  author       = {Xu, Hao},
  title        = {{Verified PrivKVM}: A {Lean~4} Formalization of Coupled Key-Presence (`ε_1` RR) and Conditional Value-Harmony (`ε_2` Harmony Sign Perturbation with Virtual Padding on Absent Keys) Composition, Key-Frequency Debiasing, Conditional Mean Fixed-Point Iteration Eliminating Fake-Key Zero-Bias Pull, and Single-Round Uniterated Zero-Padding Mean Shrinkage Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-privkvm}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *PrivKV: Key-Value Data Collection with Local Differential Privacy* (PrivKV / PrivKVM) by Qingqing Ye, Haibo Hu, Xiaofeng Meng, and Huadi Zheng (2019 IEEE Symposium on Security and Privacy — IEEE S&P 2019, pp. 317–331). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
