# Prolog prototype

Working code behind `../ASPECTS.md` and `../CAPSTONE.md`. It's for authors, not students.
Delete it once the module has reference solutions that replace it.

| File | What it is |
|------|------------|
| `finder.pl` | The whole capstone in one file, in the order of the milestones |
| `protocols/` | Example protocols |
| `brute.py` | An independent, slower attack finder that makes random protocols |
| `compare.pl` | Runs `finder.pl` on `brute.py`'s protocols and compares the verdicts |
| `ideas/` | The boldest exercises, tried out. Each line of output should say `ok`. A few were dropped later. |
| `ideas/habits.pl` | 24 exercises, each solved the Prolog way and the way a C or Java developer would. The same test must accept the first and reject the second. |

You need SWI-Prolog 10 or newer (written with 11.0.4). Without an install, put
`docker run --rm -v "$PWD:/p" -w /p swipl:11.0.4` in front of each `swipl`.

```bash
cd .bootstrap/prolog/prototype
swipl -g main -t halt finder.pl -- protocols/ns.txt protocols/frog.txt
swipl -g main -t halt ideas/types.pl
swipl -g main -t halt ideas/habits.pl

python3 brute.py 1 300 > random.txt     # seed, how many
swipl -g main -t halt compare.pl -- random.txt
rm random.txt
```
