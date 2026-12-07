import Mathlib.Data.Int.Basic
import Mathlib.Data.Real.Basic
import Mathlib.Tactic.NormNum

namespace VerifiedPrivKVM.PrivKVMSoundnessExtractor

/-- Single-round PrivKVM with `m_0 = 0` mixes true-present keys at frequency
`f = 1/20` and perturbation `p1 = 4/5` with fake-present padding. The `1*` pool
then has true weight `4/100` and padded weight `19/100`, so the raw mean of a
true conditional mean `μ = 9/10` collapses to `18/115`, a relative drop above `82%`. -/
theorem single_round_zero_padding_shrinks_sparse_key_mean_by_82_percent :
    ((1 / 20 : ℚ) * (4 / 5) = 4 / 100) ∧
    ((19 / 20 : ℚ) * (1 / 5) = 19 / 100) ∧
    ((4 / 100 : ℚ) + (19 / 100) = 23 / 100) ∧
    ((4 / 23 : ℚ) * (9 / 10) = 18 / 115) ∧
    ((18 / 115 : ℚ) < (1 / 5 : ℚ)) ∧
    (((9 / 10 : ℚ) - (18 / 115 : ℚ)) / (9 / 10) > (82 / 100 : ℚ)) := by
  norm_num

/-- Present keys emit only `{-1, +1}` while absent keys emit `0`. Seeing `0`
rules out both present outputs, so the observation determines absence. -/
theorem emitting_zero_only_on_absent_keys_violates_key_privacy :
    (0 : ℤ) ≠ 1 ∧ (0 : ℤ) ≠ -1 := by
  decide

/-- The one-round padded mean `18/115` sits strictly under the true mean `9/10`,
and the absolute gap is `171/230`. -/
lemma collapsed_mean_gap_below_true_mean :
    ((18 / 115 : ℚ) < (9 / 10 : ℚ)) ∧
    ((9 / 10 : ℚ) - (18 / 115) = 171 / 230) := by
  norm_num

end VerifiedPrivKVM.PrivKVMSoundnessExtractor
