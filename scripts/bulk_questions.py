#!/usr/bin/env python3
"""Checks and counts the per-category bulk question files.

  python3 scripts/bulk_questions.py stats            # counts per category x difficulty, whole bank
  python3 scripts/bulk_questions.py check FILE [CATEGORY]  # schema + duplicate check of a draft batch
  python3 scripts/bulk_questions.py add CATEGORY FILE
      # checks a draft batch, then appends the clean questions to
      # App/Resources/bulk-<category>.json; rejects are printed, not added

Duplicates are caught on normalized prompts (exact) and on prompt + answer
word overlap (likely same fact). Rules: docs/question-pipeline/bulk-writer-rules.md
"""
import json, re, sys, collections, unicodedata
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RES = ROOT / "App" / "Resources"
CATEGORIES = ["General", "Science", "History", "Geography", "Movies", "TV", "Music",
              "Sports", "Food", "Nature", "Space", "Human Body", "Words", "Books", "Art",
              "Mythology", "Holidays", "Brands", "Vehicles", "Cartoons", "Comics", "Tech",
              "Games", "Pop Culture", "Anime"]
SOURCE = "Quizio original (AI-drafted, bulk)"
STOP = set("the a an of in on to is was which what who whose whom where when how many much did does do "
           "for by with from and or as at this that these those its it be are were has have had his her "
           "their called known name named famous most first one".split())

GENERIC = set("holiday holidays festival month celebrates celebrated state season country city word words language languages english spanish french german latin greek means meaning called which planet country first person world famous where there about".split())

def bulk_path(cat): return RES / f"bulk-{cat.lower().replace(' ', '-')}.json"

def load(p):
    return json.loads(p.read_text()) if p.exists() else []

def bank():
    qs = []
    for n in ["originals", "originals-ai", "opentdb", "events"]:
        qs += load(RES / f"{n}.json")
    for c in CATEGORIES:
        qs += load(bulk_path(c))
    return qs

def norm(s):
    # Drop accents and text in parentheses so "Bifröst" matches "Bifrost"
    # and "Apep (Apophis)" matches "Apep".
    s = unicodedata.normalize("NFKD", re.sub(r"\([^)]*\)", " ", s))
    s = "".join(ch for ch in s if not unicodedata.combining(ch))
    return re.sub(r"[^a-z0-9 ]", "", s.lower().replace("&", " and ")).split()

def key(q): return " ".join(norm(q["prompt"]))

def fact(q):
    words = {w for w in norm(q["prompt"]) if w not in STOP and len(w) > 2}
    return words, " ".join(norm(q["choices"][q["correctIndex"]]))

def problems(q):
    out = []
    for f in ["category", "difficulty", "prompt", "choices", "correctIndex"]:
        if f not in q: out.append(f"missing {f}")
    if out: return out
    if q["category"] not in CATEGORIES: out.append(f"unknown category {q['category']}")
    if q["difficulty"] not in ("easy", "medium", "hard"): out.append("bad difficulty")
    if len(q["choices"]) != 4: out.append("needs 4 choices")
    if len({c.strip().lower() for c in q["choices"]}) != len(q["choices"]): out.append("repeated choice")
    if not 0 <= q["correctIndex"] < len(q["choices"]): out.append("bad correctIndex")
    return out

def reverse_of(q, existing):
    """True if an existing question asks the same pair the other way round:
    its answer is named in this prompt and this answer is named in its prompt
    ("Who wrote Dracula?" vs "Which Bram Stoker novel features a count?")."""
    a = " ".join(norm(q["choices"][q["correctIndex"]]))
    p = " " + " ".join(norm(q["prompt"])) + " "
    if len(a) < 5: return False
    for o in existing:
        if "choices" not in o or not 0 <= o.get("correctIndex", -1) < len(o["choices"]): continue
        b = " ".join(norm(o["choices"][o["correctIndex"]]))
        if len(b) >= 5 and f" {b} " in p and f" {a} " in " " + " ".join(norm(o["prompt"])) + " ":
            return True
    return False

def shares_key_name(q, existing):
    """A bank answer (5+ chars) is named in this prompt, and this answer is one
    of that bank question's choices: often the same pair asked another way."""
    a = " ".join(norm(q["choices"][q["correctIndex"]]))
    p = " " + " ".join(norm(q["prompt"])) + " "
    if len(a) < 4: return None
    for o in existing:
        if "choices" not in o or not 0 <= o.get("correctIndex", -1) < len(o["choices"]): continue
        b = " ".join(norm(o["choices"][o["correctIndex"]]))
        if len(b) >= 5 and f" {b} " in p and a in {" ".join(norm(c)) for c in o["choices"]}:
            return o["prompt"]
    return None

def check(batch, existing):
    exact = {key(q) for q in existing}
    by_answer = collections.defaultdict(list)
    for q in existing:
        if "choices" in q and 0 <= q.get("correctIndex", -1) < len(q["choices"]):
            w, a = fact(q); by_answer[a].append(w)
    good, bad = [], []
    for q in batch:
        why = problems(q)
        if not why:
            k = key(q); w, a = fact(q)
            if k in exact: why.append("duplicate prompt")
            elif reverse_of(q, existing): why.append("reverse repeat (bank asks it the other way round)")
            else:
                for other in by_answer.get(a, []):
                    if w and other and len(w & other) / min(len(w), len(other)) >= 0.35:
                        why.append("likely same fact (same answer, similar wording)"); break
                else:
                    # Same answer and a shared topic word: maybe the same fact
                    # asked another way ("Who discovered penicillin?"). Printed
                    # as WARN for a human look; not rejected.
                    for other in by_answer.get(a, []):
                        shared = {x for x in w & other if len(x) > 4 and x not in GENERIC}
                        if len(a) > 3 and shared:
                            print("WARN same answer + shared word", sorted(shared), "|", q["prompt"]); break
        if not why:
            other = shares_key_name(q, existing)
            if other: print("WARN key name in bank question |", q["prompt"], "| bank:", other)
            # Giveaway: a word of the right answer appears in the prompt.
            pw = set(norm(q["prompt"]))
            aw = {x for x in norm(q["choices"][q["correctIndex"]]) if len(x) > 3 and x not in STOP}
            if aw & pw:
                print("WARN giveaway? answer word in prompt", sorted(aw & pw), "|", q["prompt"])
        if why: bad.append((q, why))
        else:
            good.append(q); exact.add(key(q)); w, a = fact(q); by_answer[a].append(w)
    return good, bad

def stats():
    c = collections.defaultdict(collections.Counter)
    seen = set()
    for n in ["originals", "originals-ai", "opentdb"] + [bulk_path(x).stem for x in CATEGORIES]:
        for q in load(RES / f"{n}.json"):
            k = q["prompt"].lower()
            if k in seen: continue
            seen.add(k); c[q["category"]][q.get("difficulty") or "unrated"] += 1
    print(f"{'category':12} {'total':>6} {'easy':>5} {'med':>5} {'hard':>5}")
    for cat in sorted(c, key=lambda x: sum(c[x].values())):
        d = c[cat]; print(f"{cat:12} {sum(d.values()):6} {d['easy']:5} {d['medium']:5} {d['hard']:5}")
    print("total", len(seen))

def read_batch(path, cat=None):
    """A .json list, or a .txt draft with one question per line:
    e|Prompt?|Right answer|Wrong 1|Wrong 2|Wrong 3   (e/m/h = easy/medium/hard).
    The right answer's position is spread evenly, so the file order doesn't matter."""
    path = Path(path)
    if path.suffix == ".json": return json.loads(path.read_text())
    out, levels = [], {"e": "easy", "m": "medium", "h": "hard"}
    for n, line in enumerate(l for l in path.read_text().splitlines() if l.strip() and not l.startswith("#")):
        parts = [x.strip() for x in line.split("|")]
        if len(parts) != 6 or parts[0] not in levels: sys.exit(f"bad line: {line}")
        right, wrong = parts[2], parts[3:]
        i = n % 4
        choices = wrong[:i] + [right] + wrong[i:]
        out.append({"category": cat, "difficulty": levels[parts[0]], "prompt": parts[1],
                    "choices": choices, "correctIndex": i})
    return out

def main(a):
    if a[:1] == ["stats"]: return stats()
    if a[:1] == ["check"]:
        good, bad = check(read_batch(a[1], a[2] if len(a) > 2 else "General"), bank())
    elif a[:1] == ["add"]:
        cat = a[1]; batch = read_batch(a[2], cat)
        for q in batch:
            q["category"] = q.get("category") or cat
            q.setdefault("category", cat); q.setdefault("source", SOURCE); q.setdefault("reviewed", False)
        wrong = [q for q in batch if q["category"] != cat]
        if wrong: sys.exit(f"{len(wrong)} questions are not {cat}")
        good, bad = check(batch, bank())
        p = bulk_path(cat); cur = load(p)
        order = ["category", "difficulty", "prompt", "choices", "correctIndex", "source", "reviewed"]
        cur += [{k: q[k] for k in order} for q in good]
        p.write_text(json.dumps(cur, indent=2, ensure_ascii=False) + "\n")
    else:
        sys.exit(__doc__)
    for q, why in bad: print("REJECT", "; ".join(why), "|", q.get("prompt"))
    d = collections.Counter(q["difficulty"] for q in good)
    print(f"ok {len(good)} (easy {d['easy']}, medium {d['medium']}, hard {d['hard']}), rejected {len(bad)}")

if __name__ == "__main__":
    main(sys.argv[1:])
