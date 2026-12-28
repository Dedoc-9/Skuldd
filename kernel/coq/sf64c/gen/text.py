# SFX_File.v from printed/sfx64.inc (2026-12-28). Author: the assistant.
#   python3 -B sf64c/gen/text.py     prints SFX_File.v: the bytes of printed/sfx64.inc as one string
# gate.json names this script as the generator of SFX_File.v, so the gate runs it and compares byte for byte. That the
# string is what the proved program prints is SFX_PRINTED of SFX_IEEE_Statement.v.
import hashlib, os, sys
sys.dont_write_bytecode = True
DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
with open(os.path.join(DIR, 'printed', 'sfx64.inc'), 'rb') as fh: b = fh.read()
sys.stdout.buffer.write(('(* SFX_File.v: the printed C text, printed/sfx64.inc, sha256\n   %s,\n   as one string. gen/text.py writes this file; '
    'the gate compares it with what that script prints. *)\nFrom Coq Require Import String.\nOpen Scope string_scope.\n\n'
    'Definition sfx64_file : string := "%s".\n' % (hashlib.sha256(b).hexdigest(), b.decode('ascii').replace('"', '""'))).encode('ascii'))
