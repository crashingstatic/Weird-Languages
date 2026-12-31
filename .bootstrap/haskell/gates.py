#!/usr/bin/env python3
"""Check the Haskell exercises: python3 .bootstrap/haskell/gates.py 01 [03 07 ...]
or the capstone:              python3 .bootstrap/haskell/gates.py capstone [3 7 ...]

For each exercise in the aspect, or each milestone, its test must
  1. pass on the reference solution,
  2. fail on the unmodified starter, and
  3. fail on every mistake listed in mistakes/<aspect>.toml.
Starters and mistakes must also compile. A test that "fails" because of a typo proves
nothing. (The toml file lists the exceptions, where GHC itself catches the mistake.)

It also checks that each exercise folder is complete and that solutions give no warnings.
Real files are never changed. Needs Python 3.11 and the tools in languages/haskell/README.md.
"""
import os, re, subprocess, sys, tempfile, tomllib
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

HERE = Path(__file__).resolve().parent
COURSE = HERE.parent.parent / "languages" / "haskell"
REFERENCE = COURSE / "capstone" / ".solutions" / "reference"
SECTIONS = ["What you're learning", "The problem", "The interface", "Run the tests"]


def check(target, module=None, code=None, stop_early=False):
    """Run ./check, using `code` in place of the file src/<module> if given."""
    env = {**os.environ, **({"STOP_EARLY": "1"} if stop_early else {})}
    with tempfile.TemporaryDirectory() as folder:
        command = ["./check", "--use-solutions"]
        if code is not None:
            path = Path(folder) / module
            path.parent.mkdir()
            path.write_text(code)
            command += ["--from", folder]
        run = subprocess.run(command + [target], cwd=COURSE, env=env, capture_output=True, text=True, errors="replace")
        return run.returncode, run.stdout + run.stderr


def compiled(output):
    return "tests fail." in output or "tests pass." in output


def folder_problems(folder, module):
    text = (folder / "PROBLEM.md").read_text()
    found = [text.find(f"\n## {name}\n") for name in SECTIONS]
    number = folder.name[:2]
    aspect = folder.parent.parent.name[:2]
    if -1 in found or found != sorted(found):
        yield "PROBLEM.md: a required section is missing or out of order"
    if not text.startswith(f"# Exercise {number}: "):
        yield "PROBLEM.md: wrong title"
    if f"./check {aspect}/{number}\n" not in text:
        yield "PROBLEM.md: wrong test command"
    if f"`src/{module}`" not in text:
        yield "PROBLEM.md: wrong path for the working file"
    for link, target in (("starter.hs", f"src/{module}"), ("test.hs", f"test/{module[:-3]}Spec.hs")):
        if not (folder / link).is_symlink() or (folder / link).resolve() != COURSE / target:
            yield f"{link}: doesn't link to {target}"


def milestone_problems(module):
    starter, test = COURSE / "capstone/starter" / module, COURSE / "capstone/test" / f"{module[:-3]}Spec.hs"
    if not starter.exists() or not test.exists():
        yield "the starter or the test is missing"
    readme = (COURSE / "capstone/README.md").read_text()
    for text in (f"\n### Milestone {test.name[1]}: ", f"(starter/{module})"):
        if text not in readme:
            yield f"README.md: this is missing: {text.strip()}"


def copy_solutions(folder):
    """Copy every reference solution to the path its module needs."""
    (Path(folder) / "Capstone").mkdir()
    for module in REFERENCE.glob("Capstone/M*.hs"):
        (Path(folder) / "Capstone" / module.name).write_text(module.read_text())
    for solution in COURSE.glob("[0-9][0-9]-*/exercises/[0-9][0-9]-*/.solutions/solution.hs"):
        module = (solution.parent.parent / "starter.hs").resolve().relative_to(COURSE / "src")
        (Path(folder) / module).parent.mkdir(exist_ok=True)
        (Path(folder) / module).write_text(solution.read_text())


def warnings(module, code, solutions):
    with tempfile.TemporaryDirectory() as folder:
        path = Path(folder) / module
        path.parent.mkdir()
        path.write_text(code)
        command = ["cabal", "exec", "-v0", "--", "ghc-9.10.3", "-v0", "-fno-code", "-XGHC2021", "-Wall", "-Wno-orphans", f"-i{folder}:{solutions}:test", str(path)]
        run = subprocess.run(command, cwd=COURSE, capture_output=True, text=True, errors="replace")
        return run.stdout + run.stderr


def main():
    aspect, only = sys.argv[1], sys.argv[2:]
    # Each is: a title, its number, its module, its solution, and what's wrong with its folder.
    exercises = []
    if aspect == "capstone":
        for path in sorted(REFERENCE.glob("Capstone/M*.hs")):
            module = f"Capstone/{path.name}"
            exercises.append((path.stem, path.name[1], module, path.read_text(), milestone_problems(module)))
    for folder in sorted(COURSE.glob(f"{aspect}-*/exercises/[0-9][0-9]-*")):
        number = folder.name[:2]
        source = next((COURSE / "src" / f"A{aspect}").glob(f"Ex{number}*.hs"))
        module = f"A{aspect}/{source.name}"
        solution = (folder / ".solutions" / "solution.hs").read_text()
        exercises.append((folder.name, number, module, solution, folder_problems(folder, module)))
    exercises = [e for e in exercises if not only or e[1] in only]
    listed = tomllib.loads((HERE / "mistakes" / f"{aspect}.toml").read_text())
    mistakes = listed["mistake"]
    solutions = tempfile.TemporaryDirectory()
    copy_solutions(solutions.name)
    jobs = []
    for title, number, module, solution, problems in exercises:
        target = f"{aspect}/{number}"
        for problem in problems:
            jobs.append((title, problem, lambda: (False, "")))

        def solution_gate(target=target, module=module, code=solution):
            status, output = check(target, module, code)
            return status == 0, output

        def starter_gate(target=target, expected=number not in listed.get("starters_that_dont_compile", [])):
            status, output = check(target)
            return status == 1 and compiled(output) == expected, output

        def warning_gate(module=module, code=solution):
            output = warnings(module, code, solutions.name)
            return not output.strip(), output

        jobs.append((title, "solution passes", solution_gate))
        jobs.append((title, "starter fails", starter_gate))
        jobs.append((title, "solution has no warnings", warning_gate))
        own = [m for m in mistakes if m["exercise"] == number]
        if not own:
            jobs.append((title, "has at least one mistake listed", lambda: (False, "")))
        for mistake in own:
            code = solution
            for old, new in [(mistake["old"], mistake["new"]), *mistake.get("also", [])]:
                if solution.count(old) != 1:
                    sys.exit(f"{target}: this must occur exactly once in the solution ({mistake['why']}): {old}")
                code = code.replace(old, new)

            def mistake_gate(target=target, module=module, code=code, expected=mistake.get("compiles", True)):
                # One failure is enough, and an endless loop costs 10 seconds per test.
                status, output = check(target, module, code, stop_early=True)
                return status == 1 and compiled(output) == expected, output

            jobs.append((title, f"rejects: {mistake['why']}", mistake_gate))

    check("01/01")  # builds the libraries first, if needed
    with ThreadPoolExecutor(os.cpu_count() or 2) as pool:
        results = list(pool.map(lambda job: job[2](), jobs))
    failures = 0
    previous = None
    for (name, what, _), (ok, output) in zip(jobs, results):
        if name != previous:
            print(name)
        previous = name
        print(f"  {'ok  ' if ok else 'FAIL'}  {what}")
        if not ok:
            failures += 1
            print("\n".join("        " + line for line in output.splitlines()[-25:]))
    print(f"\n{len(jobs) - failures} of {len(jobs)} checks hold.")
    sys.exit(1 if failures else 0)


main()
