#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Build and run one apb VIP build with simulator command templates (VPKG-04).

The VIP source holds no simulator option; give the commands here. Placeholders:
  {filelist} {top} {test} {seed} {defines}
Builds: quickstart (top apb_quickstart_top), passive (apb_passive_top), selftest (apb_st_tb_top).

Example (illustrative; adapt to the installed simulator):
  python sim/run.py --build selftest --test st_<check>_neg --seed 1 \
    --compile "xrun -uvm -sv -f {filelist} {defines} -top {top} -elaborate" \
    --run "xrun -R +UVM_TESTNAME={test} -svseed {seed}"
"""
import argparse
import subprocess
import sys
from pathlib import Path

TOPS = {"quickstart": "apb_quickstart_top", "passive": "apb_passive_top", "selftest": "apb_st_tb_top"}


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--build", choices=sorted(TOPS), default="quickstart")
    ap.add_argument("--compile", required=True, help="compile command template")
    ap.add_argument("--run", required=True, help="run command template")
    ap.add_argument("--test", default="")
    ap.add_argument("--seed", type=int, default=1)
    ap.add_argument("--define", action="append", default=[], help="MACRO=VALUE, for example APB_VIP_ADDR_W=16")
    a = ap.parse_args()
    root = Path(__file__).resolve().parent.parent
    fields = {"filelist": f"sim/{a.build}.f", "top": TOPS[a.build], "test": a.test, "seed": a.seed,
              "defines": " ".join(f"+define+{d}" for d in a.define)}
    for tmpl in (a.compile, a.run):
        cmd = tmpl.format(**fields)
        if a.build == "selftest" and tmpl is a.run and "+VLSIT_SEED=" not in cmd:
            cmd += f" +VLSIT_SEED={a.seed}"
        print(f"run.py: {cmd}")
        rc = subprocess.run(cmd, shell=True, cwd=root).returncode
        if rc != 0:
            return rc
    return 0


if __name__ == "__main__":
    sys.exit(main())
