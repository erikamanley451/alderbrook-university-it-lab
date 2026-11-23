# 01 — Creating the Server VM

## Goal
Create a virtual computer that will become Alderbrook University's
first domain controller.

A domain controller manages domain user accounts and sign-ins.
That role has not been configured yet.

## What I did
1. Installed UTM on my Mac.
2. Downloaded the Windows Server 2022 evaluation ISO.
3. Created an emulated x86_64 Windows VM.
4. Assigned 4096 MiB of memory and an 80 GiB virtual disk.
5. Attached the Windows Server ISO as installation media.
6. Left shared directories unconfigured.
7. Named the VM AU-DC01.

## Why I chose these settings
My Mac uses an Apple M5 processor, while Windows Server requires
an x64 processor. Emulation translates between the two architectures,
with a performance tradeoff.

The VM has 4 GB of RAM to start, leaving memory available for macOS.
The virtual disk provides room for Windows and lab files.

## Verification
The VM appears in UTM as AU-DC01 and successfully boots into
Windows Server. Installation and initial network checks are
documented in [Windows installation and initial checks](02-windows-installation.md).

## What I learned
UTM creates and runs the virtual computer.
The ISO provides the Windows installation files.
Creating a VM and installing an operating system are separate steps.
