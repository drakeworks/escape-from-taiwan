#!/usr/bin/env python3
"""The combat feedback cues (hit_body, hit_head, hit_kill, hurt; WP-187, D-254) are made by make_blows.py since WP-172, in layers.
This only calls it, so that the old command still gives the right files.
Usage (from the project root): python3 tools/audio/make_hits.py"""
import os, subprocess, sys

if __name__ == "__main__":
    here = os.path.dirname(os.path.abspath(__file__))
    sys.exit(subprocess.call([sys.executable, os.path.join(here, "make_blows.py"), "hurt", "hit_body", "hit_head", "hit_kill"]))
