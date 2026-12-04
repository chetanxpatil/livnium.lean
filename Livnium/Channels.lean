import Std

/-! Livnium-Project/recovered/quantum/python-lab/core/QUANTUM_INTERNET_IDEAS.md:62–81,148–166.
This is the classical simulated protocol described there. Fix the pre-shared seed
or lookup table independently of Alice's input. With no extra input-dependent
side information, Bob is a function of the received message. The result
concerns zero-error recovery for every possible input. -/
namespace Livnium.Channels

theorem exact_decoder_capacity {inputs messages : Nat}
    (encode : Fin inputs → Fin messages) (decode : Fin messages → Fin inputs)
    (recovers : ∀ x, decode (encode x) = x) : inputs ≤ messages := by
  have covered : List.finRange inputs ⊆ (List.finRange messages).map decode := by
    intro x _
    exact List.mem_map.mpr ⟨encode x, List.mem_finRange _, recovers x⟩
  simpa using (List.nodup_finRange inputs).length_le_of_subset covered

theorem two_bits_four_basins (x : Fin 4) :
    2*(x.val/2) + x.val%2 = x.val ∧ x.val/2 < 2 ∧ x.val%2 < 2 := by
  have := x.isLt
  omega

theorem two_bits_five_basins_impossible (encode : Fin 5 → Fin 4) (decode : Fin 4 → Fin 5) :
    ¬ (∀ x, decode (encode x) = x) := by
  intro h
  have := exact_decoder_capacity encode decode h
  omega

end Livnium.Channels
