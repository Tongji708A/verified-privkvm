import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.FieldSimp

namespace VerifiedPrivKVM.CoupledKeyValuePerturbation

/-- Sequential composition of the key-presence and value-harmony mechanisms:
the joint privacy budget is the sum of the two positive budgets, and each
component budget is strictly smaller than that sum. -/
theorem coupled_key_value_sequential_budget (eps1 eps2 : ℝ) (h1 : 0 < eps1) (h2 : 0 < eps2) :
    let eps := eps1 + eps2
    eps1 < eps ∧ eps2 < eps := by
  dsimp
  constructor <;> linarith

/-- Expected rate of the perturbed key bit `1*` when a true key of frequency `f`
is kept with probability `p1` and an absent key is flipped to `1` with
probability `1 - p1`. -/
theorem observed_positive_key_rate_expansion (f p1 : ℝ) :
    f * p1 + (1 - f) * (1 - p1) = (1 - p1) + f * (2 * p1 - 1) := by
  ring

/-- Invert the affine map from true key frequency `f` to the expected `1*` rate,
provided the retention gap `2 * p1 - 1` is nonzero. -/
theorem exact_key_frequency_debiasing (f p1 : ℝ) (h : 2 * p1 - 1 ≠ 0) :
    (((1 - p1) + f * (2 * p1 - 1)) - (1 - p1)) / (2 * p1 - 1) = f := by
  have hsub : ((1 - p1) + f * (2 * p1 - 1)) - (1 - p1) = f * (2 * p1 - 1) := by ring
  rw [hsub]
  field_simp [h]

end VerifiedPrivKVM.CoupledKeyValuePerturbation
