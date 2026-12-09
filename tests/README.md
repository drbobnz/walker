# Integration validation (v1.9.0)

The following September results describe the pre-merge version, not this integration.
Run `test/run_tests.sh` with GARMIN_DEV_KEY set on your Mac for the upstream and floor lifecycle suites. Run the commands below for dedicated FR970/Venu 4 layout checks. The v1.9.0 integration has passed Python project integrity checks; Monkey C compilation and simulator checks remain to be run on your Mac.

# Floor verification

Use Connect IQ SDK 9.1.0, with its simulator running:

```sh
monkeyc -f 'monkey.jungle;tests/tests.jungle' -t -d venu441mm -y /path/to/developer_key -o /tmp/walker-tests.prg
monkeydo /tmp/walker-tests.prg venu441mm -t
```

Repeat for `fr970` and `venu445mm`. Floor lifecycle tests are included in the normal `test` source path. The dedicated layout test uses this additional jungle file.

Verified on 2026-09-05:

| Device | Production compilation | Simulator tests |
| --- | --- | --- |
| fr970, 454x454 | Passed, no errors or warnings | 5 passed |
| venu441mm, 390x390 | Passed, no errors or warnings | 5 passed |
| venu445mm, 454x454 | Passed, no errors or warnings | 5 passed |
| fr55 (older, eight-colour device) | Passed, no errors or warnings | Not run |

`test/FloorsTest.mc` injects daily counter samples into the real timer methods. It covers start, duplicate start/stop, stop-boundary sampling, pause, resume, reset, daily rollover while running and paused, rollover when the new count exceeds the old one, counter decreases, null/negative readings, transient recovery, unknown boundary samples, and shutdown persistence followed by a fresh resume baseline. The resume-later test restores the saved property explicitly; it does not simulate Garmin's full activity-save UI.

`LayoutTest.mc` exercises the real `onUpdate()` using the target simulator's font metrics. It checks bottom-row text and icon bounds, circular-display icon clipping, 88,888 steps, 888 floors, `--`, and red secondary values on both backgrounds. Existing layout coordinate files need no changes. SVG resources are rasterized by the resource compiler, including on older devices.

Daily-counter differences have the same sampling limitation as Walker's steps: increments between the last pre-midnight sample and the counter reset cannot be reconstructed. Missing start/stop readings mark the activity total unavailable until reset; a transient missing reading within a running interval retains the baseline and can recover. Normal Garmin calorie recording and the existing step FIT contributions are unchanged.

During development, test compilation reported three missing `Application` symbol errors and six syntax diagnostics from unsupported `foreach` loops. Both were fixed. No compiler warnings occurred. SVG compilation initially aborted inside the sandbox and succeeded with permission outside it. Simulator connection/screen-capture restrictions were resolved after permissions changed; menu automation remained unavailable. The runner returned exit status 1 even for its explicit `PASSED (passed=5, failed=0, errors=0)` results, so the printed test summaries were checked.

All build artifacts were written to `/tmp/walker-verification`; no `.iq` archive was generated. Historical manifest UUID `865df23b-9a4e-4553-a506-760a22c40905` (current fork UUID: `394387f2-f3fa-4c55-b103-2477cc106c26`) and all 102 supported product entries were retained.
