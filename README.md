# Linux, Docker Compose i Nginx na Debianie

Wersja v5 aplikacji z mojego labu wdrożeniowego na Debianie. FastAPI działa
za Nginxem, a Docker Compose definiuje sieć, port proxy, politykę restartu
i ograniczenia zasobów.

## Uruchomienie

Przy uruchomionym Dockerze wykonaj w katalogu repozytorium:

```powershell
docker compose up -d --build --wait
docker compose ps
curl.exe -fsS http://localhost:8500/health
curl.exe -fsS http://localhost:8500/info
```

Na Linuksie użyj `curl` zamiast `curl.exe`. Compose buduje obraz
`devops-app:v5` z dołączonego Dockerfile. Swagger UI jest dostępne pod
[localhost:8500/docs](http://localhost:8500/docs).

| Endpoint | Odpowiedź w Compose |
| --- | --- |
| `GET /` | `{"message":"DevOps application"}` |
| `GET /health` | `{"status":"healthy"}` |
| `GET /info` | `{"version":"5.0.0","environment":"production"}` |

## Przepływ żądania

| Etap | Adres | Rola |
| --- | --- | --- |
| Host | `127.0.0.1:8500` | Port opublikowany przez Docker |
| Nginx w `devops-proxy` | `nginx:80` | Przyjmuje żądanie i przekazuje je do API |
| FastAPI w `devops-compose` | `app:8000` | Uvicorn obsługuje żądanie HTTP |

Nginx rozwiązuje nazwę `app` przez DNS sieci Compose. Port backendu `8000`
jest dostępny w sieci Compose, a port `8500` hosta prowadzi do proxy.

- **Dockerfile** — Python 3.13, użytkownik `appuser` z UID `10001`
  i healthcheck wykonujący żądanie do `/health`.
- **Compose** — `APP_ENV` i `APP_VERSION` zasilają `/info`. Kontener
  aplikacji ma limit 0,5 CPU i 128 MB pamięci. `shared-data/` jest
  montowany pod `/data` tylko do odczytu. Obie usługi mają restart
  `unless-stopped`.
- **Nginx** — konfiguracja z `nginx.conf` jest montowana tylko do odczytu.
  Proxy przekazuje m.in. nagłówki `Host`, `X-Real-IP` i `X-Forwarded-For`.

## Weryfikacja

Na Debianie sprawdziłem odpowiedzi `/health` i `/info` przez Nginx.
Po wymuszonym zakończeniu głównego procesu zmienił się PID na hoście,
a `RestartCount` wzrósł do `1`.

### Odpowiedzi przez Nginx na Debianie

Terminal pokazuje oba kontenery, mapowanie `127.0.0.1:8500 → 80` oraz odpowiedzi `/health` i `/info` dla wersji 5.0.0 w środowisku `production`.

[![Docker Compose na Debianie i odpowiedzi aplikacji v5 przez Nginx](docs/images/debian-compose.png)](docs/images/debian-compose.png)

GitHub Actions buduje kontenery, wykonuje
[`scripts/smoke-test.sh`](scripts/smoke-test.sh), sprawdza UID procesu
w kontenerze oraz powrót API po zakończeniu procesu.

## Diagnostyka

```bash
docker compose logs app nginx
docker inspect --format '{{.State.Health.Status}} {{.RestartCount}}' devops-compose
docker compose top app
docker stats --no-stream
```

Aby zatrzymać lab, użyj `docker compose down`.
