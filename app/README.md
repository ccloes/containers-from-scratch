# Ship's status board

The small Python web app this lab packs into a container. It is the app from the Git Together lab, plus a captain's log that needs somewhere to live.

```bash
python3 app.py               # then open http://localhost:8000
python3 -m unittest          # run the tests
```

| File | What it does |
|---|---|
| `app.py` | the web server: `/` is the board, `/health` reports the app's state, `POST /log` adds an entry |
| `board.py` | builds the page |
| `logbook.py` | keeps the log in a file, or in PostgreSQL if `DATABASE_URL` is set |
| `settings.py` | the ship's name, motto and alert |
| `crew/*.json` | one card per crew member |
| `requirements.txt` | the one dependency: the PostgreSQL driver |

| Variable | Default | Meaning |
|---|---|---|
| `HOST` | `127.0.0.1` | address to listen on. The default only accepts visitors from the same machine |
| `PORT` | `8000` | port to listen on |
| `DATA_DIR` | `data` next to `app.py` | folder for the log's file |
| `DATABASE_URL` | not set | for example `postgresql://user:password@host:5432/name` |

There is no Dockerfile here. Writing it is Quest 2.
