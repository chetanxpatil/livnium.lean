import Std

namespace Livnium.ResidualDocumentation

/-- Literal filenames are sufficient for task 10's specific delivery-path check. -/
def missingDocs (required present : List String) :=
  required.filter fun path => !present.contains path

def guide : String := "docs/DEVELOPER_GUIDE.md"
def observed : List String := ["docs/AI_AGENT_APP_SIGHT_PLAN.md", "docs/WHERE_TO_SEE_CHANGES.md"]

theorem promised_guide_absent : missingDocs [guide] observed = [guide] := by decide

end Livnium.ResidualDocumentation
