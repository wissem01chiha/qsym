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
import logging
import os
import shutil
import tempfile

from test_utils import TESTS_DIR, qsym, check_testcase

SCHEDULE_DIR = os.path.join(TESTS_DIR, "schedule")
logging.getLogger('qsym.Executor').setLevel(logging.DEBUG)

def get_testcases(exe, bitmap, input_binary):
    output_dir = tempfile.mkdtemp(prefix="qsym-")
    input_file = tempfile.NamedTemporaryFile(prefix="qsym-", delete=False).name
    new_inputs = []

    with open(input_file, "wb") as f:
        f.write(input_binary)

    try:
        q = qsym.Executor([exe], input_file, output_dir, bitmap=bitmap)
        q.run()

        for path in q.get_testcases():
            with open(path, "rb") as f:
                data = f.read()
            new_inputs.append(data)
        return new_inputs
    finally:
        shutil.rmtree(output_dir)
        os.unlink(input_file)
    return None

def get_seeds(target_dir):
    seeds = []
    inputs_dir = os.path.join(target_dir, "inputs")
    for name in os.listdir(inputs_dir):
        path = os.path.join(inputs_dir, name)
        with open(path, "rb") as f:
            data = f.read()
        seeds.append(data)
    return seeds

def get_all_testcases(target, max_iter=30):
    target_dir = os.path.join(SCHEDULE_DIR, target)
    exe = os.path.join(target_dir, "main")
    inputs = get_seeds(target_dir)
    processed = []
    bitmap = tempfile.NamedTemporaryFile(prefix="qsym-", delete=False).name

    try:
        for i in xrange(max_iter):
            if not inputs:
                break
            input_binary = inputs.pop()
            new_inputs = get_testcases(exe, bitmap, input_binary)
            assert new_inputs is not None
            inputs.extend(new_inputs)
            processed.append(input_binary)
        return processed
    finally:
        os.unlink(bitmap)

def check_testcases(exe, testcases):
    input_file = tempfile.NamedTemporaryFile(prefix="qsym-", delete=False).name

    try:
        for testcase in testcases:
            if check_testcase(exe, testcase):
                return True
    finally:
        os.unlink(input_file)

    return False

def test_dup():
    testcases = get_all_testcases("dup")
    # default + 0xdeadbeef
    assert len(testcases) == 2
