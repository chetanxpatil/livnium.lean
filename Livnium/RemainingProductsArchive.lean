import Std
namespace Livnium.RemainingProducts
-- These values are observations extracted from the archive. Kernel checking compares the finite values.
def readerTrace0 := "UAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUA"
def renderedTrace0 := "UAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUA"
def readerTrace1 := "UAUAUAUAUAUAAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUA"
def renderedTrace1 := "UAUAUAUAUAUAAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUAUA"
theorem readerBranchRoles : readerTrace0 = renderedTrace0 ∧ readerTrace1 = renderedTrace1 ∧ readerTrace0.length = 110 ∧ readerTrace1.length = 59 := by decide
def manifestCheckpoints : List (String × Nat × String) := [("noun_collapse_pure.pt",104704445,"537707dfdd82a6caffacadfa683a88f32029e0bfbdcb8edb380a4f429953a4ea"), ("nli_epoch20.pt",52614341,"2ae8026dc25deaeb7a904b3980ed1fc6b95312874304d05b201bf645b796958d"), ("premise_from_hyp_align_53.pt",24306725,"a5ba5abcd140d80d8bbf19c7a1fdb5129bb733b57154d82fee49d2de8251001a")]
def measuredCheckpoints : List (String × Nat × String) := [("noun_collapse_pure.pt",104704445,"537707dfdd82a6caffacadfa683a88f32029e0bfbdcb8edb380a4f429953a4ea"), ("nli_epoch20.pt",52614341,"2ae8026dc25deaeb7a904b3980ed1fc6b95312874304d05b201bf645b796958d"), ("premise_from_hyp_align_53.pt",24306725,"a5ba5abcd140d80d8bbf19c7a1fdb5129bb733b57154d82fee49d2de8251001a")]
theorem checkpointManifest : manifestCheckpoints = measuredCheckpoints ∧ measuredCheckpoints.length = 3 := by decide
end Livnium.RemainingProducts
