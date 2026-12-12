#!/usr/bin/env python3
"""
Copyright (c) 2015, The Regents of the University of California
All rights reserved.

Redistribution and use in source and binary forms, with or without
modification, are permitted provided that the following conditions are met:

* Redistributions of source code must retain the above copyright notice, this
  list of conditions and the following disclaimer.

* Redistributions in binary form must reproduce the above copyright notice,
  this list of conditions and the following disclaimer in the documentation
  and/or other materials provided with the distribution.

THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDER OR CONTRIBUTORS BE LIABLE
FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL
DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR
SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER
CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY,
OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
"""
import os
import logging
import subprocess

l = logging.getLogger('qsym.tests.build')

KNOWN_ERRORS = [
    "SSE4.1 instruction set not enabled",
    "SSE instruction set not enabled",
    "Only for x86_64"
]

if __name__ == "__main__":
    logging.basicConfig(level=logging.INFO)

    for root, dirs, files in os.walk(os.path.dirname(os.path.realpath(__file__))):
        for dn in dirs:
            dp = os.path.join(root, dn)
            makefile = os.path.join(dp, "Makefile")
            if os.path.exists(makefile):
                pipe = subprocess.PIPE
                devnull = open(os.devnull, "wb")
                subprocess.call(["make", "clean", "-C", dp], stdout=devnull, stderr=devnull)
                p = subprocess.Popen(["make", "-C", dp], stdout=pipe, stderr=pipe)
                stdout, stderr = p.communicate()
                if p.returncode != 0:
                    # We know this error
                    if any([error in stderr for error in KNOWN_ERRORS]):
                        continue
                    l.info("dir=%s" % dp)
                    l.info("stderr=%s" % stderr)
