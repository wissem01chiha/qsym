#
# Copyright (C) 2010-2026 Intel Corporation.
# SPDX-License-Identifier: MIT
#

This folder contains components that allow you to write a custom IDE extension
to Visual Studio 2022 that interfaces with the Pin Advanced Debugging Extensions.
Most users of the Pin Advanced Debugging Extensions will NOT need to use the
contents of this folder.  If you simply want to write a Pin tool that interfaces
with the Visual Studio debugger, follow the instruction in the Pin User Manual
chapter titled "The Pin Advanced Debugging Extensions".

If you do want to author your own Visual Studio IDE extension for the Pin
Advanced Debugging features, you should already be familiar with the Visual
Studio SDK.  The header file "pinadx-vsplugin.hpp" contains the additional
APIs that you will need for launching a debugger session under Pin and for
communicating between your IDE extension and the Pin debugging infrastructure.

