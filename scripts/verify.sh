#!/usr/bin/env bash
# Verify gate for dependency upgrades: install → typecheck → lint → test → build.
# Prints PASS / FAIL / SKIPPED per stage and exits non-zero if any stage fails.
# Stages with no matching package.json script are SKIPPED, not FAIL.
#
# Baseline on main (2026-10-24): typecheck 0 errors, lint 0 errors / 27 warnings,
# no test script, build passes.
#
# Read-only with respect to data: never runs prisma migrate / db push / seed.

set -u
cd "$(dirname "$0")/.."

LOG_DIR="${VERIFY_LOG_DIR:-.verify-logs}"
mkdir -p "$LOG_DIR"

names=()
results=()

has_script() {
	node -e "process.exit(require('./package.json').scripts?.[process.argv[1]] ? 0 : 1)" "$1"
}

record() {
	names+=("$1")
	results+=("$2")
}

run_stage() {
	local name=$1
	shift
	printf '▶ %-10s' "$name"
	local start=$SECONDS
	if "$@" >"$LOG_DIR/$name.log" 2>&1; then
		record "$name" PASS
		echo "PASS ($((SECONDS - start))s)"
	else
		record "$name" FAIL
		echo "FAIL ($((SECONDS - start))s) — see $LOG_DIR/$name.log"
		tail -n 15 "$LOG_DIR/$name.log" | sed 's/^/    /'
	fi
}

run_script_stage() {
	local name=$1 script=$2
	if has_script "$script"; then
		run_stage "$name" pnpm run "$script"
	else
		record "$name" SKIPPED
		printf '▶ %-10sSKIPPED (no "%s" script)\n' "$name" "$script"
	fi
}

run_stage install pnpm install
run_script_stage typecheck type-check
run_script_stage lint lint
run_script_stage test test
run_script_stage build build

# Problem counts make it easy to compare lint against the baseline.
if [ -f "$LOG_DIR/lint.log" ]; then
	lint_summary=$(grep -Eo '[0-9]+ problems? \([0-9]+ errors?, [0-9]+ warnings?\)' "$LOG_DIR/lint.log" | tail -n 1)
fi
tsc_errors=$(grep -c 'error TS' "$LOG_DIR/typecheck.log" 2>/dev/null || true)

echo
echo "──────── verify summary ────────"
failed=0
for i in "${!names[@]}"; do
	printf '  %-10s %s\n' "${names[$i]}" "${results[$i]}"
	[ "${results[$i]}" = FAIL ] && failed=1
done
echo "  tsc errors: ${tsc_errors:-0} (baseline 0)"
echo "  lint:       ${lint_summary:-no problems} (baseline 0 errors, 27 warnings)"
echo "────────────────────────────────"
if [ "$failed" = 0 ]; then echo "VERIFY: PASS"; else echo "VERIFY: FAIL"; fi
exit "$failed"
