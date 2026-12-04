# Linux, Docker Compose i Nginx na Debianie

Laboratorium wdrożeniowe na Debianie. Uruchomiłem FastAPI w kontenerze za
Nginxem i sprawdziłem dostępność API oraz restart po awarii procesu.
Repozytorium zawiera wersję demonstracyjną tego układu z własnym małym API.

## Uruchomienie

W głównym katalogu projektu, przy uruchomionym Dockerze:

```powershell
docker compose up -d --build --wait
docker compose ps
curl.exe -fsS http://localhost:8500/health
curl.exe -fsS http://localhost:8500/info
```

Na Linuksie użyj `curl` zamiast `curl.exe`. Swagger UI otwiera się pod
[localhost:8500/docs](http://localhost:8500/docs).

- `/health` zwraca `{"status":"ok"}`.
- `/info` zwraca nazwę usługi i identyfikator użytkownika procesu `10001`.

## Przepływ żądania

| Etap | Adres | Rola |
| --- | --- | --- |
| Host | `127.0.0.1:8500` | Port opublikowany przez Docker |
| Kontener proxy | `proxy:80` | Nginx przyjmuje żądanie i przekazuje je do API |
| Kontener aplikacji | `app:8000` | Uvicorn obsługuje żądanie FastAPI |

Compose tworzy wspólną sieć usług. Nginx używa w `proxy_pass` nazwy
`app`, którą rozwiązuje DNS Dockera. Na hoście publikowany jest port proxy.
Backend ma healthcheck, politykę restartu `unless-stopped` oraz limity
CPU i pamięci. Dockerfile uruchamia aplikację z UID `10001`.

## Co sprawdziłem na Debianie

| Sprawdzenie | Wynik |
| --- | --- |
| `curl -fsS http://127.0.0.1:8500/health` i `/info` | Oba endpointy odpowiedziały przez proxy |
| `docker compose ps` | Usługi proxy i aplikacji działały |
| Test restartu po zakończeniu głównego procesu | Zmienił się PID na hoście, a `RestartCount` wzrósł do `1` |

W wersji demonstracyjnej GitHub Actions buduje kontenery, wykonuje
[`scripts/smoke-test.sh`](scripts/smoke-test.sh) i sprawdza powrót API po
zakończeniu procesu. Skrypt można też uruchomić lokalnie pod Bashem z Pythonem 3,
gdy oba kontenery działają.

## Diagnostyka

```bash
docker compose logs app proxy
docker inspect --format '{{.State.Health.Status}} {{.RestartCount}}' "$(docker compose ps -q app)"
docker compose top app
docker stats --no-stream
```

Aby zatrzymać lab, użyj `docker compose down`.
