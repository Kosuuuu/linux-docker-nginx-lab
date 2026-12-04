import os

from fastapi import FastAPI

APP_ENV = os.getenv("APP_ENV", "development")
APP_VERSION = os.getenv("APP_VERSION", "1.0.0")

app = FastAPI()


@app.get("/")
def home():
    return {"message": "DevOps application"}


@app.get("/health")
def health():
    return {"status": "healthy"}


@app.get("/info")
def info():
    return {"version": APP_VERSION, "environment": APP_ENV}
