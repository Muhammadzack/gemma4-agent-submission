#!/usr/bin/env python3
"""Packs this folder into submission.zip in the shape the competition requires.

Run on the Kaggle notebook (or any machine with Python 3):

    python3 package.py

Output: submission.zip next to this script, containing at its root:
agent.yaml, configs/, prompts/, sub_agents/, skills/
"""
import os
import zipfile

ROOT = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(ROOT, "submission.zip")

WANT_DIRS = ("configs", "prompts", "sub_agents", "skills")
WANT_ROOT_FILES = ("agent.yaml", "eval_config.yaml")  # eval_config optional


def main():
    with zipfile.ZipFile(OUT, "w", zipfile.ZIP_DEFLATED) as z:
        for name in WANT_ROOT_FILES:
            p = os.path.join(ROOT, name)
            if os.path.isfile(p):
                z.write(p, name)
        for d in WANT_DIRS:
            base = os.path.join(ROOT, d)
            for dirpath, _, files in os.walk(base):
                for f in files:
                    full = os.path.join(dirpath, f)
                    rel = os.path.relpath(full, ROOT)
                    z.write(full, rel)
    size = os.path.getsize(OUT)
    print(f"Wrote {OUT} ({size:,} bytes)")
    with zipfile.ZipFile(OUT) as z:
        names = z.namelist()
        print(f"{len(names)} files:")
        for n in sorted(names):
            print(" ", n)
        assert "agent.yaml" in names, "agent.yaml must be at the root of the zip"


if __name__ == "__main__":
    main()
