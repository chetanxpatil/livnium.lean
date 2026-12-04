import Std

namespace Livnium.ResidualApps

/-- Four selectable dashboard panes plus the More sheet action. -/
inductive Pane where
  | home | events | social | ngo
  deriving DecidableEq, Repr

inductive Dock where
  | home | events | social | cells | more
  deriving DecidableEq, Repr

def tap (current : Pane) : Dock → Pane × Bool
  | .home => (.home, false)
  | .events => (.events, false)
  | .social => (.social, false)
  | .cells => (.ngo, false)
  | .more => (current, true)

theorem dashboard_more_keeps_pane (p : Pane) : tap p .more = (p, true) := rfl

theorem dashboard_cells_destination (p : Pane) : tap p .cells = (.ngo, false) := rfl

/-- The account repository joins the nonempty name components and trims the result.
These cases specialize to component strings with no surrounding whitespace. -/
def displayName (first last localPart : String) : String :=
  let name := (String.intercalate " " ([first,last].filter (· != ""))).trimAscii.toString
  if name == "" then localPart else name

theorem account_names_and_fallback (localPart : String) :
    displayName "Ana" "Example" localPart = "Ana Example" ∧
    displayName "" "" localPart = localPart := by
  constructor <;> cbv

/-- SessionState.copyWith retains the current user when given a null argument. -/
def copiedUser (prior patch : Option String) : Option String := patch.orElse (fun _ => prior)

theorem session_copy_semantics (id replacement : String) :
    copiedUser (some id) none = some id ∧
    copiedUser (some id) (some replacement) = some replacement := by constructor <;> rfl

/-- The UI's low-level route builder removes a trailing slash from the base and
prepends a slash to a relative route. The observations below involve valid HTTP bases. -/
def apiEndpoint (base path : String) : String :=
  (if base.endsWith "/" then (base.dropEnd 1).toString else base) ++ "/api" ++
  (if path.startsWith "/" then path else "/" ++ path)

theorem cli_health_paths :
    (["http://fixture.invalid", "http://fixture.invalid/"].flatMap fun base =>
      ["health", "/health"].map (apiEndpoint base)) =
    List.replicate 4 "http://fixture.invalid/api/health" := by cbv

/-- Repository list queries use a strict creation-timestamp cutoff. Equal timestamps
in the SQLite fixture map to the same natural number in this ordering model. -/
def olderThan (ts : Nat) (rows : List (String × Nat)) : List (String × Nat) :=
  rows.filter (fun row => row.2 < ts)

theorem cursor_excludes_tied_pair (a b : String) (t : Nat) :
    olderThan t [(a,t),(b,t)] = [] := by simp [olderThan]

theorem equal_timestamp_page_misses_row (t : Nat) :
    ([("alpha",t),("beta",t)].take 1 ++ olderThan t [("alpha",t),("beta",t)]).length = 1
    ∧ ([("alpha",t),("beta",t)] : List (String × Nat)).length = 2 := by
  simp [cursor_excludes_tied_pair]

inductive Vote where
  | neutral | up | down | cringe
  deriving DecidableEq, Repr

/-- The two handlers involved in the trace. Counts are deltas relative to the
post's initial score and are independent of the Flutter renderer. -/
def down (s : Vote × Int) : Vote × Int :=
  match s.1 with
  | .down => (.neutral, s.2 + 1)
  | .up => (.down, s.2 - 2)
  | _ => (.down, s.2 - 1)

def longDown (s : Vote × Int) : Vote × Int :=
  match s.1 with
  | .cringe => (.neutral, s.2 + 1)
  | .down => (.cringe, s.2)
  | .up => (.cringe, s.2 - 2)
  | .neutral => (.cringe, s.2 - 1)

theorem neutral_vote_count_drift (score : Int) :
    down (down (longDown (.neutral,score))) = (.neutral,score - 1) := by
  simp [down, longDown]

theorem first_sample_post_vote_trace :
    let a := longDown (.neutral,150)
    let b := down a
    let c := down b
    [a,b,c] = [(.cringe,149),(.down,148),(.neutral,149)] := by cbv

/-- The subject field tests ASCII case-insensitive "re:" and otherwise prefixes
"Re: ". Reply composition uses the selected sender address and quoted content. -/
def replySubject (subject : String) : String :=
  if subject.toLower.startsWith "re:" then subject else "Re: " ++ subject

def replyFields (_threadId fromEmail subject dateName body : String) :
    String × String × String :=
  (fromEmail, replySubject subject, "\n\nOn " ++ dateName ++ " wrote:\n" ++
    String.intercalate "\n" ((body.splitOn "\n").map ("> " ++ ·)))

theorem same_content_reply_omits_thread_id (id₁ id₂ email subject header body : String) :
    replyFields id₁ email subject header body = replyFields id₂ email subject header body := rfl

theorem reply_quote_fixture :
    replyFields "thread-A" "person@example.invalid" "Meeting" "fixture date, Ana" "one\ntwo" =
      ("person@example.invalid", "Re: Meeting", "\n\nOn fixture date, Ana wrote:\n> one\n> two") ∧
    replySubject "rE: Meeting" = "rE: Meeting" := by cbv

end Livnium.ResidualApps
