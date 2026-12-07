import Mathlib.Data.Real.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring

namespace VerifiedPrivKVM.HarmonyValueDiscretization

/-- Harmony randomized quantization of a value in `[-1, 1]`:
emit `+1` with probability `(1 + v) / 2` and `-1` with probability `(1 - v) / 2`. -/
theorem quantization_probabilities_sum_to_one (v : ℝ) :
    ((1 + v) / 2 : ℝ) + ((1 - v) / 2) = 1 := by
  ring

/-- After binary perturbation, `+1` has conditional mean `2 * p2 - 1` and `-1` has
conditional mean `-(2 * p2 - 1)`. The law of total expectation scales `v` by that gap. -/
theorem perturbed_harmony_expectation_equals_scaled_v (v p2 : ℝ) :
    ((1 + v) / 2) * (2 * p2 - 1) + ((1 - v) / 2) * (-(2 * p2 - 1)) = (2 * p2 - 1) * v := by
  ring

/-- Dividing the scaled expectation by the nonzero perturbation gap `2 * p2 - 1`
recovers the original harmony value. -/
theorem harmony_debiasing_recovers_exact_v (v p2 : ℝ) (h : 2 * p2 - 1 ≠ 0) :
    (((2 * p2 - 1) * v) / (2 * p2 - 1)) = v := by
  field_simp [h]

end VerifiedPrivKVM.HarmonyValueDiscretization
