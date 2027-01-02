#!/usr/bin/env python3
"""Check the Prolog exercises: python3 .bootstrap/prolog/gates.py 01 [04 07 ...]
or the capstone:             python3 .bootstrap/prolog/gates.py capstone [03 07 ...]

For each exercise in the aspect, or each milestone, its test must
  1. pass on the reference solution, which must also load without warnings,
  2. fail on the unmodified starter,
  3. fail on every mistake listed in mistakes/<aspect>.toml, and
  4. for exercises 04-10 and milestone 04, answer at least one question with
     .solutions/old-way.pl, and reject it on at least one other.
All of these files must load. A test that "fails" because of a typo proves nothing.

It also checks that each exercise folder is complete. Real files are never changed.
Needs Python 3.11, and swipl on the PATH (the course's version is in the Dockerfile).
"""
import os, re, subprocess, sys, tempfile, tomllib
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

HERE = Path(__file__).resolve().parent
COURSE = HERE.parent.parent / "languages" / "prolog"
SECTIONS = ["What you're learning", "The problem", "The interface", "Run the tests", "After it passes"]


def check(target, file, *options):
    run = subprocess.run(["./check", "--use-solutions", *options, "--file", str(file), target], cwd=COURSE, capture_output=True, text=True, errors="replace")
    return run.returncode, run.stdout + run.stderr


def milestone_problems(folder, number):
    for name in ["starter.pl", "test.pl", ".solutions/solution.pl"] + [".solutions/old-way.pl"] * (number == "04"):
        if not (folder / name).exists():
            yield f"{name} is missing"
    readme = (COURSE / "capstone/README.md").read_text()
    for text in (f"\n### Milestone {int(number)}: ", f"({folder.name}/starter.pl)"):
        if text not in readme:
            yield f"README.md: this is missing: {text.strip()}"


def folder_problems(folder, aspect, number):
    guided = int(number) > 3
    for name in ["PROBLEM.md", "starter.pl", "test.pl", ".solutions/solution.pl"] + [".solutions/old-way.pl"] * guided:
        if not (folder / name).exists():
            yield f"{name} is missing"
            return
    text = (folder / "PROBLEM.md").read_text()
    wanted = SECTIONS if guided else SECTIONS[:-1]
    found = [text.find(f"\n## {name}\n") for name in wanted]
    if -1 in found or found != sorted(found):
        yield "PROBLEM.md: a required section is missing or out of order"
    if not text.startswith(f"# Exercise {number}: "):
        yield "PROBLEM.md: wrong title"
    if f"./check {aspect}/{number}\n" not in text:
        yield "PROBLEM.md: wrong test command"
    if guided and ".solutions/old-way.pl" not in text:
        yield "PROBLEM.md: doesn't point to the old way"


def main():
    aspect, only = sys.argv[1], sys.argv[2:]
    mistakes = tomllib.loads((HERE / "mistakes" / f"{aspect}.toml").read_text())["mistake"]
    work = tempfile.TemporaryDirectory()
    jobs = []
    folders = "capstone/[0-9][0-9]-*" if aspect == "capstone" else f"{aspect}-*/exercises/[0-9][0-9]-*"
    for folder in sorted(COURSE.glob(folders)):
        number = folder.name[:2]
        if only and number not in only:
            continue
        target = f"{aspect}/{number}"
        milestone = aspect == "capstone"
        problems = list(milestone_problems(folder, number) if milestone else folder_problems(folder, aspect, number))
        jobs += [(folder.name, problem, lambda: (False, "")) for problem in problems]
        if any("missing" in p for p in problems):
            continue
        solution = (folder / ".solutions/solution.pl").read_text()

        def solution_gate(target=target, file=folder / ".solutions/solution.pl"):
            status, output = check(target, file)
            return status == 0 and "Warning" not in output, output

        def starter_gate(target=target, file=folder / "starter.pl"):
            status, output = check(target, file, "--brief")
            return status == 1 and bool(re.search(r"^  FAIL  ", output, re.M)), output

        def old_gate(target=target, file=folder / ".solutions/old-way.pl"):
            status, output = check(target, file)
            passed, failed = (re.findall(rf"^  {word}  (.*)$", output, re.M) for word in ("pass", "FAIL"))
            return status == 1 and bool(passed) and bool(failed) and "Warning" not in output, output, f"{len(passed)} answered, rejected on: " + "; ".join(failed)

        jobs.append((folder.name, "solution passes, without warnings", solution_gate))
        jobs.append((folder.name, "starter fails", starter_gate))
        if number == "04" if milestone else int(number) > 3:
            jobs.append((folder.name, "old way answers something, and fails", old_gate))
        own = [m for m in mistakes if m["exercise"] == number]
        if not own:
            jobs.append((folder.name, "has at least one mistake listed", lambda: (False, "")))
        for i, mistake in enumerate(own):
            code = solution
            for old, new in [(mistake["old"], mistake["new"]), *mistake.get("also", [])]:
                if solution.count(old) != 1:
                    sys.exit(f"{target}: this must occur exactly once in the solution ({mistake['why']}): {old}")
                code = code.replace(old, new)
            path = Path(work.name) / f"{aspect}_{number}_{i}.pl"
            path.write_text(code)

            def mistake_gate(target=target, path=path):
                status, output = check(target, path, "--brief")
                failed = re.findall(r"^  FAIL  (.*)$", output, re.M)
                return status == 1 and bool(failed), output, "caught by: " + "".join(failed)

            jobs.append((folder.name, f"rejects: {mistake['why']}", mistake_gate))

    with ThreadPoolExecutor(os.cpu_count() or 2) as pool:
        results = list(pool.map(lambda job: job[2](), jobs))
    failures, previous = 0, None
    for (name, what, _), (ok, output, *note) in zip(jobs, results):
        if name != previous:
            print(name)
        previous = name
        print(f"  {'ok  ' if ok else 'BAD '}  {what}" + (f"  ({note[0]})" if note else ""))
        if not ok:
            failures += 1
            print("\n".join("        " + line for line in output.splitlines()[-40:]))
    print(f"\n{len(jobs) - failures} of {len(jobs)} checks hold.")
    sys.exit(1 if failures else 0)


main()
