#!/usr/bin/env python3
"""Source codes for `npx -y @testmuai/kane-setup --ref <code>`: mint one per placement, then read the funnel per source.

  ref.py new rd claudecode donegate-post      -> mints rd.claudecode.donegate-post.1215, logs it, prints the command
  ref.py report events.ndjson                 -> installs, logins and login rate per code and per channel
  ref.py selftest

Code shape: <channel>.<community>.<asset>.<MMDD>   (kane-setup accepts letters, digits and . _ : -, max 128)
  channel: rd reddit | x | hn | yt | gh | dc discord | blog | dm | ref (referral from an existing user)

`report` reads one JSON object per line with the fields kane-setup 0.2.0 already sends
(code, install_id, timestamp; login adds user_id) plus "event": "install" | "login".
ponytail: the setup events stop at login. A first-run column needs kane-cli to report the same
install_id on its first `run_end`; until then join login.user_id to run data on the warehouse side.
"""
import csv, datetime, json, re, statistics, sys
from collections import defaultdict
from pathlib import Path

CODE = re.compile(r"^[A-Za-z0-9._:-]{1,128}$")  # same pattern kane-setup enforces
LEDGER = Path(__file__).with_name("ledger.csv")


def mint(channel, community, asset, today=None):
    day = (today or datetime.date.today()).strftime("%m%d")
    code = f"{channel}.{community}.{asset}.{day}"
    if not CODE.match(code):
        sys.exit(f"invalid code {code!r}: letters, digits and . _ : - only, max 128")
    return code


def new(channel, community, asset):
    code = mint(channel, community, asset)
    fresh = not LEDGER.exists()
    with LEDGER.open("a", newline="") as f:
        w = csv.writer(f)
        if fresh:
            w.writerow(["code", "channel", "community", "asset", "created", "url_where_posted"])
        w.writerow([code, channel, community, asset, datetime.date.today().isoformat(), ""])
    print(f"npx -y @testmuai/kane-setup --ref {code}")


def report(lines):
    installs, logins = {}, {}  # install_id -> (code, ts)
    for line in lines:
        if not line.strip():
            continue
        e = json.loads(line)
        ts = datetime.datetime.fromisoformat(e["timestamp"].replace("Z", "+00:00"))
        (installs if e["event"] == "install" else logins).setdefault(e["install_id"], (e["code"], ts))
    rows = defaultdict(lambda: {"installs": 0, "logins": 0, "secs": []})
    for iid, (code, ts) in installs.items():
        for key in (code, code.split(".")[0] + ".*"):
            rows[key]["installs"] += 1
            if iid in logins:
                rows[key]["logins"] += 1
                rows[key]["secs"].append((logins[iid][1] - ts).total_seconds())
    out = []
    for key in sorted(rows, key=lambda k: (not k.endswith(".*"), -rows[k]["installs"], k)):
        r = rows[key]
        med = f'{statistics.median(r["secs"]):.0f}' if r["secs"] else "-"
        out.append((key, r["installs"], r["logins"], f'{100 * r["logins"] / r["installs"]:.0f}%', med))
    return out


def show(table):
    print(f'{"source":44} {"installs":>8} {"logins":>7} {"rate":>5} {"median install->login s":>24}')
    for row in table:
        print(f"{row[0]:44} {row[1]:>8} {row[2]:>7} {row[3]:>5} {row[4]:>24}")


def selftest():
    assert mint("rd", "claudecode", "post1", datetime.date(2026, 12, 15)) == "rd.claudecode.post1.1215"
    ev = lambda e, c, i, t: json.dumps({"event": e, "code": c, "install_id": i, "timestamp": t})
    t = report([
        ev("install", "rd.claudecode.post1.1215", "a", "2026-12-15T10:00:00Z"),
        ev("login", "rd.claudecode.post1.1215", "a", "2026-12-15T10:02:00Z"),
        ev("install", "rd.claudecode.post1.1215", "b", "2026-12-15T11:00:00Z"),
        ev("install", "x.thread1.p4.1216", "c", "2026-12-16T09:00:00Z"),
        ev("install", "x.thread1.p4.1216", "c", "2026-12-16T09:00:05Z"),  # retried send, same install_id
    ])
    assert ("rd.*", 2, 1, "50%", "120") in t and ("x.thread1.p4.1216", 1, 0, "0%", "-") in t, t
    print("selftest ok")


if __name__ == "__main__":
    a = sys.argv[1:]
    if a[:1] == ["new"] and len(a) == 4:
        new(*a[1:])
    elif a[:1] == ["report"] and len(a) == 2:
        show(report(Path(a[1]).read_text().splitlines()))
    elif a[:1] == ["selftest"]:
        selftest()
    else:
        sys.exit(__doc__)
