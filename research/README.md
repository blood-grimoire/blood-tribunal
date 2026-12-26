# Tribunal research area

The differential experiment of the Tribunal phase (reference TLC against sTLA+) keeps its isolated environment outside this package tree, at `~/workspace/blood-deep-dive/tribunal-experiment/` on the court's machine.

The folder holds the pinned sTLA+ clone, the confined Blood 0.0.22 compiler, the confined Java runtime, the reference `tla2tools.jar`, the run directories, and the mutant generator.
It stood inside this tree first.
The Blood loader reads a package's own files, and the Java runtime's symbolic links broke `blood check` at the package root.
The environment moved out, and the package checks clean again.
The experiment record, with versions and the wall the build hit, stands in the book at `strategy/TRIBUNAL-RECORD-2026-12-25.md`.
