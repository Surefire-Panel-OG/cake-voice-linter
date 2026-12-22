"""Assertions for the CAKE Voice Linter test suite. Called by tests/run.sh.

Standard library only. Runs Vale once over every fixture and both samples,
then checks the counts in tests/expected.json.
"""
import collections
import json
import pathlib
import subprocess
import sys

ROOT = pathlib.Path(sys.argv[1]).resolve()
TESTS = ROOT / "tests"
FIXTURES = TESTS / "fixtures"
RULES_DIR = ROOT / "styles" / "AITells"
STYLE = "AITells"

expected = json.loads((TESTS / "expected.json").read_text(encoding="utf-8"))
rules_expected = expected["rules"]
before_exp = expected["samples"]["before"]
after_exp = expected["samples"]["after"]

failures = []
notes = []


def rel(p):
    return str(pathlib.Path(p).resolve().relative_to(ROOT))


# 1. Every rule file has an expected entry and both fixtures, and nothing is orphaned.
rule_names = sorted(p.stem for p in RULES_DIR.glob("*.yml"))
for name in rule_names:
    if name not in rules_expected:
        failures.append(f"{name}: no entry in tests/expected.json")
    for kind in ("fail", "pass"):
        f = FIXTURES / f"{name}.{kind}.md"
        if not f.exists():
            failures.append(f"{name}: missing fixture {rel(f)}")
for name in rules_expected:
    if name not in rule_names:
        failures.append(f"{name}: listed in expected.json but styles/{STYLE}/{name}.yml does not exist")

# 2. Run Vale once over everything.
targets = sorted(FIXTURES.glob("*.md")) + [ROOT / "samples" / "before.md", ROOT / "samples" / "after.md"]
proc = subprocess.run(
    ["vale", "--config", str(ROOT / ".vale.ini"), "--output=JSON", "--no-exit"] + [str(t) for t in targets],
    cwd=ROOT, capture_output=True, text=True,
)
try:
    raw = json.loads(proc.stdout or "{}")
except json.JSONDecodeError:
    print("FAIL: Vale did not return JSON.")
    print(proc.stdout[:2000])
    print(proc.stderr[:2000])
    sys.exit(2)
if proc.returncode not in (0, 1) or (proc.stderr.strip() and not raw):
    print(f"FAIL: Vale exited {proc.returncode}")
    print(proc.stderr[:2000])
    sys.exit(2)

alerts = {rel(k): v for k, v in raw.items()}


def counts(path):
    return collections.Counter(a["Check"] for a in alerts.get(rel(path), []))


def matches(path, check):
    return [f'line {a["Line"]}: "{a["Match"][:70]}"' for a in alerts.get(rel(path), []) if a["Check"] == check]


# 3. Fixture pairs.
checked = 0
for name in rule_names:
    exp = rules_expected.get(name)
    if not exp:
        continue
    check = f"{STYLE}.{name}"
    fail_f = FIXTURES / f"{name}.fail.md"
    pass_f = FIXTURES / f"{name}.pass.md"
    if fail_f.exists():
        checked += 1
        got = counts(fail_f)[check]
        if got < exp["fail_min"]:
            failures.append(f"{name}: {rel(fail_f)} raised {check} {got} time(s), expected at least {exp['fail_min']}")
        elif got > exp["fail_min"]:
            notes.append(f"{name}: fail fixture raised {got}, above the expected {exp['fail_min']}; raise fail_min if that is intended")
    if pass_f.exists():
        checked += 1
        got = counts(pass_f)[check]
        if got:
            failures.append(f"{name}: {rel(pass_f)} raised {check} {got} time(s), expected 0: " + "; ".join(matches(pass_f, check)))

# 4. Samples.
before = ROOT / "samples" / "before.md"
bc = counts(before)
checked += 1
if sum(bc.values()) < before_exp["min_total"]:
    failures.append(f"samples/before.md raised {sum(bc.values())} alerts, baseline is at least {before_exp['min_total']}")
for check, n in before_exp.get("min_by_check", {}).items():
    if bc[check] < n:
        failures.append(f"samples/before.md raised {check} {bc[check]} time(s), baseline is at least {n}")

after = ROOT / "samples" / "after.md"
ac = counts(after)
known = after_exp.get("known_exceptions", {})
checked += 1
unexpected = []
known_seen = 0
for check, n in sorted(ac.items()):
    allowed = known.get(check, 0)
    known_seen += min(n, allowed)
    if n > allowed:
        unexpected.append(f"{check} x{n - allowed} (" + "; ".join(matches(after, check)) + ")")
if sum(ac.values()) - known_seen > after_exp["max_total"]:
    failures.append("samples/after.md raised alerts that should not be there: " + " | ".join(unexpected))
for check in known:
    if ac[check] == 0:
        notes.append(f"samples/after.md no longer raises {check}; remove it from known_exceptions and KNOWN-ISSUES.md")

# 5. Report.
for n in notes:
    print(f"note: {n}")
if known_seen:
    print(f"note: samples/after.md raised {known_seen} known alert(s) listed in tests/KNOWN-ISSUES.md")
if failures:
    print(f"\nFAILED: {len(failures)} problem(s) across {len(rule_names)} rules")
    for f in failures:
        print(f"  - {f}")
    sys.exit(1)
print(f"\nPASSED: {len(rule_names)} rules, {checked} checks ({len(rule_names) * 2} fixtures + 2 samples), 0 failures")
