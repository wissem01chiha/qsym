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
import shutil
import subprocess as sp
import sys
import tempfile

MAIN = "main"
TESTS_DIR = os.path.abspath(os.path.dirname(__file__))

import qsym

def check_testcase(exe, s):
    with open(os.devnull, "wb") as dev_null:
        p = sp.Popen("timeout -k 5 %d %s" % (5,  exe), # 5 second
                stdin=sp.PIPE, stdout=sp.PIPE, stderr=dev_null, shell=True)
        stdout, stderr = p.communicate(s)
        if stdout.startswith("Good"):
            return True
        else:
            return False

def get_testcases(roots):
    testcases = []
    for root, dirs, files in os.walk(roots):
        basename = os.path.basename(root)
        if basename.startswith("_"):
            continue
        if MAIN in files:
            testcases.append(root)
    return sorted(testcases)

def run_single_test(target):
    output_dir = tempfile.mkdtemp(prefix="qsym-")
    try:
        exe = os.path.join(target, MAIN)
        assert os.path.exists(exe)

        q = qsym.Executor([exe], os.path.join(target, "input.bin"), output_dir)
        q.run(30) # 30 seconds for timeout

        for path in q.get_testcases():
            with open(path, "rb") as f:
                s = f.read()

            if check_testcase(exe, s):
                return True
        return False
    finally:
        shutil.rmtree(output_dir)
