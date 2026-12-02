"""Run a trivial query against the production database so Supabase's
free-tier inactivity pause never triggers.

Usage:  DATABASE_URL=postgresql+asyncpg://... python scripts/keep_db_alive.py
"""
import asyncio
import os
import sys

import asyncpg


async def main() -> int:
    url = os.environ.get("DATABASE_URL", "")
    if not url:
        print("DATABASE_URL is not set", file=sys.stderr)
        return 1
    # SQLAlchemy-style URL -> plain asyncpg DSN
    dsn = url.replace("postgresql+asyncpg://", "postgresql://", 1)
    conn = await asyncpg.connect(dsn, ssl="require", timeout=30)
    try:
        value = await conn.fetchval("SELECT 1")
        print(f"keep-alive OK (SELECT 1 -> {value})")
    finally:
        await conn.close()
    return 0


if __name__ == "__main__":
    sys.exit(asyncio.run(main()))
