# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

Minimal FHEM module (Perl) for Iluminize / Sunricher Wi-Fi LED controllers: only `set <name> on|off` (plus FHEM SetExtensions like `on-for-timer`). Not a standalone program — `24_Iluminize.pm` is copied into an FHEM installation's `FHEM/` directory.

The module also lives in the official FHEM SVN (`trunk/fhem/FHEM/24_Iluminize.pm`, maintainer VolkerKettenbach / SVN user `vk`); this repo is where development happens. `$Id$` lines are SVN keywords — don't hand-edit them. As of 2026-12-13 repo and SVN are identical. `PHP/illuminize.php` is a standalone PHP equivalent, not used by FHEM.

## Running / testing

- `prove -I t/lib t/` — test suite, runs without FHEM and without a controller (also in GitHub Actions, `.github/workflows/test.yml`). Single file: `prove -v -I t/lib t/iluminize.t`.
- `perl -I t/lib -MFHEMStub -c 24_Iluminize.pm` — syntax check. `t/lib/` stubs fhem.pl (`FHEMStub.pm`), `GPUtils` (its `GP_Import` aliases `main::` symbols into `package Iluminize`), `SetExtensions` and `IO::Socket::Timeout`. When adding a name to the module's `GP_Import` list, the stub needs that function too.
- The tests replace `IO::Socket::INET::new` with a fake socket and check the exact on/off frames, host/port and `state` handling.
- Real hardware: `reload 24_Iluminize`, `define led Iluminize <ip>`, `set led on`.

## Architecture

- Uses FHEM's package style: `main::Iluminize_Initialize` maps `DefFn/SetFn/...` to subs in `package Iluminize`; FHEM functions and globals are pulled in via `GP_Import` in a `BEGIN` block — anything new from fhem.pl must be added to that list.
- Protocol: one fire-and-forget TCP connect to port 8899 per command, writing a fixed 12-byte frame (`$on` / `$off`; bytes 9–10 differ). No reply is read, there is no polling and no Get. `state` is updated only after the frame has been written; if the connection fails, `Set` returns the error and `state` stays as it was.
- `Initialize` registers the empty `Get` as `ReadFn` (not `GetFn`); harmless because the module has no file descriptor, but `get` is not available.

## Docs

Commandref is the POD (`=begin html` / `=begin html_DE`) at the end of the module. Support thread: https://forum.fhem.de/index.php/topic,92007.0.html
