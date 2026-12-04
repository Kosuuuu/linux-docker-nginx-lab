import os
from typing import Literal

from fastapi import FastAPI

app = FastAPI(title="Linux Docker Nginx Lab", version="1.0.0")


@app.get("/health")
def health() -> dict[str, Literal["ok"]]:
    return {"status": "ok"}


@app.get("/info")
def info() -> dict[str, str | int]:
    return {"service": "linux-docker-nginx-lab", "uid": os.getuid()}
