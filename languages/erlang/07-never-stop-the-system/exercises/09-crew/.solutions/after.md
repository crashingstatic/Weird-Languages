You had written both parts of this pool. `cage` turns every kind of disaster into a value, so nothing
that a job does can reach the crew. And a failed try is work that creates more work, which `crawl` knows how
to deal with. Nobody has to restart a worker, because every job gets a new one.

If jobs are handed out in turns, whoever has the slow one also has a pile behind it, while the others go
home. If workers fetch their jobs, nobody has to know which ones are slow, as in exercise 04.

Three tries help if a job fails by chance. If it fails every time, they only cost three times as much. You
know how to tell the two apart: compare the reports with your `same_bug` from 04/09.

In Java, a thread that never ends can't be taken from its pool. People run such jobs in processes of the
operating system, or in containers, and pay for that with each of them.

To think about: what happens to the jobs under way if whoever called `run` is killed? And which exercise of
aspect 06 would you use for a crew that never ends?
