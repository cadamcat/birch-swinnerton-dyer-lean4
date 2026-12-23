#!/usr/bin/env bash
# Check Submission.solution against MathDB's frozen statement for problem 315850 and require the standard axioms only.
# The repository carries a byte copy of MathDB's module and its Challenge.lean (FtpEvalBench/); this script fetches
# both at a pinned commit of mathdb-lean/problems, compares them byte for byte and with MathDB's target_hash, builds
# Submission.lean in place, prints the axioms, and checks that MathDB's Challenge.lean (the statement proved by
# `sorry`) shows sorryAx.
set -euo pipefail
cd "$(dirname "$0")/.."
MATHDB=a112aa3920fb2ca51721c59b0fb85732c340fe72
PROBLEM=315850
MOD=ABirchSwinnertonDyer
fail() { echo "verify: $*" >&2; exit 2; }
sha() { if command -v sha256sum >/dev/null; then sha256sum "$1"; else shasum -a 256 "$1"; fi | cut -d' ' -f1; }
v=.verify
mkdir -p "$v"
raw=https://raw.githubusercontent.com/mathdb-lean/problems/$MATHDB/problems/$PROBLEM
curl -fsSL "$raw/$MOD.lean" -o "$v/$MOD.lean"
curl -fsSL "$raw/$MOD/Challenge.lean" -o "$v/Challenge.lean"
curl -fsSL "$raw/problem.toml" -o "$v/problem.toml"
cmp -s "$v/$MOD.lean" "FtpEvalBench/$MOD.lean" || fail "FtpEvalBench/$MOD.lean differs from MathDB's module"
cmp -s "$v/Challenge.lean" "FtpEvalBench/$MOD/Challenge.lean" || fail "FtpEvalBench/$MOD/Challenge.lean differs from MathDB's"
h=$(sha "FtpEvalBench/$MOD.lean" | cut -c1-16)
want=$(awk -v m="module = \"FtpEvalBench.$MOD\"" '/^\[\[task\]\]/{t=0} $0==m{t=1} t && /^ *target_hash = /{gsub(/[" ]/,"",$3); print $3; exit}' "$v/problem.toml")
[ -n "$want" ] || fail "no target_hash for FtpEvalBench.$MOD in MathDB's problem.toml"
[ "$h" = "$want" ] || fail "MathDB's module hashes to $h, problem.toml records $want"
echo "verify: FtpEvalBench.$MOD is MathDB's module at $MATHDB (target_hash $h)"
lake exe cache get
lake build Submission "FtpEvalBench.$MOD.Challenge"
out=$(lake env lean Verification/Axioms.lean 2>&1)
printf '%s\n' "$out"
report=$(printf '%s' "$out" | tr '\n' ' ' | sed -E 's/ +/ /g' | grep -oE "'Submission.solution' depends on axioms: \[[^]]*\]" || true)
[ "$report" = "'Submission.solution' depends on axioms: [propext, Classical.choice, Quot.sound]" ] || fail "unexpected axioms: ${report:-none}"
printf 'import FtpEvalBench.%s.Challenge\n#print axioms Submission.solution\n' "$MOD" > "$v/Control.lean"
lake env lean "$v/Control.lean" 2>&1 | grep -q sorryAx || fail "control: MathDB's Challenge.lean did not show sorryAx"
echo "verify: OK (Submission.solution : Problem.Target, standard axioms; the sorry control shows sorryAx)"
