import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring

namespace VerifiedPrivKVM.ConditionalMeanFixedPoint

/-- One PrivKVM expectation update: convex combination of the true mean and the previous estimate. -/
def privkvmStep (w muTrue mPrev : ℝ) : ℝ :=
  w * muTrue + (1 - w) * mPrev

/-- The true mean is an exact fixed point of one virtual-padding update. -/
theorem true_mean_is_exact_fixed_point (w muTrue : ℝ) :
    privkvmStep w muTrue muTrue = muTrue := by
  unfold privkvmStep
  ring

/-- One round multiplies the estimation error by the contraction factor `1 - w`. -/
theorem single_round_error_contracts_by_one_minus_w (w muTrue mPrev : ℝ) :
    privkvmStep w muTrue mPrev - muTrue = (1 - w) * (mPrev - muTrue) := by
  unfold privkvmStep
  ring

/-- Iterate the PrivKVM mean update for `r` rounds, starting from `m0`. -/
def iterMean (w muTrue m0 : ℝ) : ℕ → ℝ
  | 0 => m0
  | r + 1 => privkvmStep w muTrue (iterMean w muTrue m0 r)

/-- After `r` rounds the error is the initial error scaled by `(1 - w) ^ r`. -/
theorem r_rounds_contract_geometrically (w muTrue m0 : ℝ) (r : ℕ) :
    iterMean w muTrue m0 r - muTrue = ((1 - w) ^ r) * (m0 - muTrue) := by
  induction r with
  | zero =>
    simp [iterMean]
  | succ r ih =>
    calc
      iterMean w muTrue m0 (r + 1) - muTrue
          = privkvmStep w muTrue (iterMean w muTrue m0 r) - muTrue := by rfl
      _ = (1 - w) * (iterMean w muTrue m0 r - muTrue) :=
          single_round_error_contracts_by_one_minus_w w muTrue (iterMean w muTrue m0 r)
      _ = (1 - w) * (((1 - w) ^ r) * (m0 - muTrue)) := by rw [ih]
      _ = ((1 - w) ^ (r + 1)) * (m0 - muTrue) := by
          rw [pow_succ]
          ring

end VerifiedPrivKVM.ConditionalMeanFixedPoint
