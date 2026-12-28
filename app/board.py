"""Builds the status board. No network code in here, so it is easy to test."""

import html
import json
from pathlib import Path

import settings

CREW_DIR = Path(__file__).parent / "crew"
REQUIRED = ("name", "role", "status")


def load_crew(folder=CREW_DIR):
    """Read every crew/*.json card, sorted by file name."""
    crew = []
    for path in sorted(Path(folder).glob("*.json")):
        card = json.loads(path.read_text(encoding="utf-8"))
        missing = [key for key in REQUIRED if not card.get(key)]
        if missing:
            raise ValueError(f"{path.name} is missing: {', '.join(missing)}")
        crew.append(card)
    return crew


def crew_summary(crew):
    """'1 crew member aboard', '2 crew members aboard'..."""
    noun = "crew member" if len(crew) == 1 else "crew members"
    return f"{len(crew)} {noun} aboard"


def render_log(entries):
    """The captain's log, newest entry first."""
    if not entries:
        return "<p>The log is empty.</p>"
    items = "\n".join(
        "<li><small>{}</small> <strong>{}</strong>: {}</li>".format(*(html.escape(str(part)) for part in entry))
        for entry in entries
    )
    return f"<ul>\n{items}\n</ul>"


def render_page(crew, entries=()):
    """The whole status board as one HTML page."""
    rows = "\n".join(
        "<tr><td>{name}</td><td>{role}</td><td>{status}</td></tr>".format(
            **{key: html.escape(str(card[key])) for key in REQUIRED}
        )
        for card in crew
    )
    return f"""<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>{html.escape(settings.SHIP_NAME)} status board</title>
<style>
body {{ font-family: system-ui, sans-serif; max-width: 40rem; margin: 3rem auto; padding: 0 1rem; }}
table {{ border-collapse: collapse; width: 100%; }}
th, td {{ text-align: left; padding: .5rem; border-bottom: 1px solid #ccc; }}
</style>
</head>
<body>
<h1>{html.escape(settings.SHIP_NAME)}</h1>
<p><em>{html.escape(settings.MOTTO)}</em></p>
<p><strong>{html.escape(settings.ALERT)}</strong></p>
<p>{crew_summary(crew)}</p>
<table>
<tr><th>Name</th><th>Role</th><th>Status</th></tr>
{rows}
</table>
<h2>Captain's log</h2>
<form method="post" action="/log">
<input name="author" placeholder="Your name" aria-label="Your name" maxlength="40" required>
<input name="message" placeholder="What happened?" aria-label="What happened?" maxlength="200" required>
<button>Write it down</button>
</form>
{render_log(entries)}
</body>
</html>
"""
