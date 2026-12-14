#!/usr/bin/env python3
"""KCNA practice quiz and mock exam. Standard library only.

  python3 quiz/quiz.py --list
  python3 quiz/quiz.py --domain fundamentals --count 10
  python3 quiz/quiz.py --exam            # 60 questions (or the whole bank if smaller), 90 min, feedback at the end
"""
import argparse, json, random, sys, time
from collections import defaultdict
from pathlib import Path

BANK = Path(__file__).with_name("questions.json")
WEIGHTS = {"fundamentals": 46, "orchestration": 22, "architecture": 16, "observability": 8, "delivery": 8}
PASS_PCT = 75
EXAM_Q, EXAM_MIN = 60, 90


def load():
    return json.loads(BANK.read_text())


def pick_exam(bank, n):
    """Sample roughly in line with the exam weights, topping up from the leftovers."""
    by = defaultdict(list)
    for q in bank:
        by[q["domain"]].append(q)
    chosen = []
    for d, w in WEIGHTS.items():
        pool = by.get(d, [])
        random.shuffle(pool)
        chosen += pool[: round(n * w / 100)]
    ids = {q["id"] for q in chosen}
    rest = [q for q in bank if q["id"] not in ids]
    random.shuffle(rest)
    chosen += rest[: max(0, n - len(chosen))]
    random.shuffle(chosen)
    return chosen[:n]


def ask(i, total, q, show_feedback):
    print(f"\n[{i}/{total}] ({q['domain']})  {q['q']}")
    for k, o in enumerate(q["options"]):
        print(f"   {'abcd'[k]}) {o}")
    while True:
        a = input("   answer> ").strip().lower()
        if a in list("abcd"[: len(q["options"])]):
            break
        print("   enter a, b, c or d")
    idx = "abcd".index(a)
    ok = idx == q["answer"]
    if show_feedback:
        print("   correct" if ok else f"   wrong - answer: {'abcd'[q['answer']]}) {q['options'][q['answer']]}")
        print(f"   {q['why']}")
    return idx, ok


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--domain", choices=WEIGHTS)
    ap.add_argument("--count", type=int, default=10)
    ap.add_argument("--exam", action="store_true")
    ap.add_argument("--list", action="store_true")
    ap.add_argument("--seed", type=int)
    a = ap.parse_args()
    if a.seed is not None:
        random.seed(a.seed)
    bank = load()

    if a.list:
        c = defaultdict(int)
        for q in bank:
            c[q["domain"]] += 1
        for d, w in WEIGHTS.items():
            print(f"{d:14} exam weight ~{w:2}%   questions in bank: {c[d]}")
        return

    if a.exam:
        qs = pick_exam(bank, EXAM_Q)
        print(f"Mock exam: {len(qs)} questions, {EXAM_MIN} minutes, pass mark {PASS_PCT}%. No feedback until the end.")
        if len(qs) < EXAM_Q:
            print(f"(bank only has {len(qs)} questions; add more to quiz/questions.json for a full-length run)")
    else:
        pool = [q for q in bank if not a.domain or q["domain"] == a.domain]
        random.shuffle(pool)
        qs = pool[: a.count]

    start, results = time.time(), []
    limit = EXAM_MIN * 60
    try:
        for i, q in enumerate(qs, 1):
            if a.exam and time.time() - start > limit:
                print("\nTime is up.")
                break
            idx, ok = ask(i, len(qs), q, show_feedback=not a.exam)
            results.append((q, idx, ok))
    except (KeyboardInterrupt, EOFError):
        print("\nStopped early.")

    if not results:
        return
    score = sum(ok for _, _, ok in results)
    pct = 100 * score / len(qs)
    mins = (time.time() - start) / 60
    print(f"\nScore: {score}/{len(qs)} ({pct:.0f}%) in {mins:.1f} min")
    if a.exam:
        print("PASS" if pct >= PASS_PCT else f"Below the {PASS_PCT}% pass mark")
    per = defaultdict(lambda: [0, 0])
    for q, _, ok in results:
        per[q["domain"]][1] += 1
        per[q["domain"]][0] += ok
    for d, (s, t) in sorted(per.items(), key=lambda x: x[1][0] / x[1][1]):
        print(f"  {d:14} {s}/{t}")
    wrong = [(q, i) for q, i, ok in results if not ok]
    if wrong and a.exam:
        print("\nReview of missed questions:")
        for q, i in wrong:
            print(f"- {q['q']}\n    you: {q['options'][i]}\n    right: {q['options'][q['answer']]}\n    {q['why']}")


if __name__ == "__main__":
    sys.exit(main())
