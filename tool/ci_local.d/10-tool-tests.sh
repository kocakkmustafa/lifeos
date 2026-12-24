#!/usr/bin/env bash
# L2-020 — kapının kendi araç testleri (yerel `hooks` adımı). Uzakta aynı testler architecture.yml ve
# gate-extras.yml içinde koşar. step_gates'in zaten koştukları (policy, katalog, node) burada tekrar edilmez;
# test_ci_local_python.py'yi test_ci_local.sh koşar. Yalnız geçici dizine yazar; ağ yok.
set -u
cd "${CI_LOCAL_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}" || exit 70
export PYTHONDONTWRITEBYTECODE=1
# Çağıran kapının ortamı sahte depolara sızmasın.
unset CI_LOCAL_ROOT CI_LOCAL_OUT CI_LOCAL_BASE CI_LOCAL_COVERAGE_DIR AGIR_IS_KILIDI AGIR_IS_KILIDI_TUTULUYOR SUPABASE_DB_URL

rc=0
python3 -I tool/tests/test_ci_parity.py || rc=1
python3 -I tool/tests/test_build_settings.py || rc=1
python3 -I tool/tests/test_architecture_rules.py || rc=1
python3 -I tool/tests/test_android_16kb_elf_check.py || rc=1
bash tool/tests/test_ci_local.sh || rc=1
bash tool/tests/test_ci_local_receipt.sh || rc=1
bash tool/tests/test_rust_gates.sh || rc=1
bash tool/tests/test_local_gate_patterns.sh || rc=1
python3 -I tool/tests/test_secret_scan_rules.py || rc=1
python3 -I docs/acceptance/capture-set/test_check_capture_set.py || rc=1
exit "$rc"
