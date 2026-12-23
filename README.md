# BackPAC-Backend

[![CI](https://github.com/TanishSen/BackPAC-Backend/actions/workflows/ci.yml/badge.svg)](https://github.com/TanishSen/BackPAC-Backend/actions/workflows/ci.yml)

The API behind **backPAC**, a travel planner you talk to. It starts voice calls, keeps every conversation, searches trips and decides who is Premium.

| Repository | What it holds |
|---|---|
| [BackPAC-Fe](https://github.com/TanishSen/BackPAC-Fe) | The Flutter app, and the overview of all three |
| **BackPAC-Backend** (this one) | Accounts, history, trip search and Premium |
| [BackPAC-Agent](https://github.com/TanishSen/BackPAC-Agent) | The voice pipeline and the LangGraph agents |

## What it does

- **Voice calls**: checks the caller's plan, creates a LiveKit room and token, and sends the agent into it.
- **History**: conversations, groups, favourites and saved trips. A chat can be resumed where it stopped.
- **Trip search**: live flight prices from Travelpayouts when a token is set. Trains and stays are sample data for now.
- **Premium**: a server-side copy of the RevenueCat entitlement, kept current by webhook and a direct check. The free plan's limit is enforced here, not in the app.
- **Access**: Supabase sign-in tokens are verified against the project's public keys. Every table has row-level security, and call starts and searches are rate limited.

## How it is built

FastAPI and async SQLAlchemy on PostgreSQL, with Alembic migrations. Every request takes the same path:

```
router → service → repository → database
```

Each domain in `app/domains` (account, billing, sessions, trips, voice) follows it.

## Run it

You need Python 3.12 and [uv](https://docs.astral.sh/uv/).

```bash
cp .env.example .env            # fill it in
uv venv --python 3.12
uv pip install -r requirements.txt
source .venv/bin/activate
alembic upgrade head
uvicorn app.main:app --reload --port 8000
```

Then open http://localhost:8000/docs.

## Tests

```bash
pytest
```

18 of the 75 tests need a real PostgreSQL and are skipped without one. To run them all, start a throwaway database:

```bash
docker run -d --rm --name backpac-test -p 127.0.0.1:5434:5432 \
  -e POSTGRES_HOST_AUTH_METHOD=trust -e POSTGRES_DB=backpac_test postgres:17-alpine
for i in $(seq 30); do docker exec backpac-test pg_isready -qh 127.0.0.1 && break; sleep 1; done
docker exec -i backpac-test psql -h 127.0.0.1 -U postgres -d backpac_test < tests/supabase_roles.sql
export TEST_DATABASE_URL=postgresql+asyncpg://postgres@localhost:5434/backpac_test
DATABASE_URL=$TEST_DATABASE_URL alembic upgrade head
pytest
```

Stop it with `docker stop backpac-test`. The database tests empty every table, so never point them at data you need.

## Read more

- [API_GUIDE.md](API_GUIDE.md): every endpoint and setting, for developers
- [ENDPOINTS_FOR_BEGINNERS.md](ENDPOINTS_FOR_BEGINNERS.md): the same endpoints in plain words

MIT licensed, see [LICENSE](LICENSE).
