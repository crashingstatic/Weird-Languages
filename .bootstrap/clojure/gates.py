#!/usr/bin/env python3
"""Check the Clojure exercises: python3 .bootstrap/clojure/gates.py 01 [04 07 ...]

For each exercise in the aspect, its test must
  1. pass on the reference solution,
  2. fail on the unmodified starter, which must load, and
  3. fail on every mistake listed in mistakes/<aspect>.toml.
A mistake that doesn't compile proves nothing, so it must load too. Exercises without a listed
mistake are shown as a note, because those from before this script were checked by hand.

It also checks that each folder is complete. Real files are never changed.
Needs Python 3.11, and the Clojure CLI with its packages already downloaded.
"""
import os, re, subprocess, sys, tempfile, tomllib
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

HERE = Path(__file__).resolve().parent
COURSE = HERE.parent.parent / "languages" / "clojure"
SECTIONS = ["What you're learning", "The problem", "The interface", "Run the tests"]


def run_test(classpath, module, code=None):
    """Run one exercise's test, with `code` in place of its starter if given."""
    with tempfile.TemporaryDirectory() as folder:
        if code is not None:
            path = Path(folder) / module
            path.parent.mkdir(parents=True)
            path.write_text(code)
        namespace = module.removesuffix(".clj").replace("/", ".").replace("_", "-") + "-test"
        run = subprocess.run(["java", "-XX:TieredStopAtLevel=1", "-cp", f"{folder}:{classpath}", "clojure.main", "-m", "cognitect.test-runner", "-n", namespace],
                             cwd=COURSE, capture_output=True, text=True, errors="replace")
        output = run.stdout + run.stderr
        return run.returncode, output, bool(re.search(r"Ran [1-9]\d* tests? containing [1-9]", output))


def folder_problems(folder, module):
    for path in (folder / "PROBLEM.md", folder / "starter.clj", folder / "test.clj", COURSE / "src" / module):
        if not path.exists():
            yield f"{path.name} is missing"
            return
    if (folder / "starter.clj").resolve() != (COURSE / "src" / module).resolve():
        yield "starter.clj isn't a link to its file in src/"
    text = (folder / "PROBLEM.md").read_text()
    found = [text.find(f"\n## {name}\n") for name in SECTIONS]
    if -1 in found or found != sorted(found):
        yield "PROBLEM.md: a required section is missing or out of order"


def main():
    aspect, only = sys.argv[1], sys.argv[2:]
    listed = HERE / "mistakes" / f"{aspect}.toml"
    mistakes = tomllib.loads(listed.read_text())["mistake"] if listed.exists() else []
    paths = subprocess.run(["clojure", "-Spath", "-M:test"], cwd=COURSE, capture_output=True, text=True, check=True).stdout.strip()
    jobs, notes = [], []
    for folder in sorted(COURSE.glob(f"{aspect}-*/exercises/[0-9][0-9]-*")):
        number = folder.name[:2]
        if only and number not in only:
            continue
        module = str((folder / "starter.clj").resolve().relative_to(COURSE / "src"))
        for problem in folder_problems(folder, module):
            jobs.append((folder.name, problem, lambda: (False, "")))
        [solution_file] = (folder / ".solutions").glob("*.clj")
        solution = solution_file.read_text()

        def solution_gate(module=module, solution=solution):
            status, output, ran = run_test(paths, module, solution)
            return status == 0 and ran, output

        def starter_gate(module=module):
            status, output, ran = run_test(paths, module)
            return status != 0 and ran, output

        jobs.append((folder.name, "solution passes", solution_gate))
        jobs.append((folder.name, "starter loads, and fails", starter_gate))
        own = [m for m in mistakes if m["exercise"] == number]
        if not own:
            notes.append(folder.name)
        for mistake in own:
            code = solution
            for old, new in [(mistake["old"], mistake["new"]), *mistake.get("also", [])]:
                if solution.count(old) != 1:
                    sys.exit(f"{aspect}/{number}: this must occur exactly once in the solution ({mistake['why']}): {old}")
                code = code.replace(old, new)

            def mistake_gate(module=module, code=code):
                status, output, ran = run_test(paths, module, code)
                caught = re.search(r"^(?:FAIL|ERROR) in .*\n(.*)$", output, re.M)
                return status != 0 and ran, output, "caught by: " + (caught.group(1).strip() if caught else "?")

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
    if notes:
        print("\nNo mistake listed for: " + ", ".join(notes))
    print(f"\n{len(jobs) - failures} of {len(jobs)} checks hold.")
    sys.exit(1 if failures else 0)


main()
