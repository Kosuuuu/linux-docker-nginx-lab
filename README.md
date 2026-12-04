# Linux, Docker Compose i Nginx na Debianie

Laboratorium wdrożeniowe na maszynie wirtualnej Debian. FastAPI uruchomiłem
w kontenerze za Nginxem. Sprawdziłem dostępność API przez proxy i odtworzenie
procesu po awarii.

## Przepływ żądania

| Etap | Adres | Rola |
| --- | --- | --- |
| Host Debian | `127.0.0.1:8500` | Port opublikowany przez Docker |
| Kontener proxy | `proxy:80` | Nginx przyjmuje żądanie i przekazuje ścieżkę do API |
| Kontener aplikacji | `app:8000` | Uvicorn obsługuje żądanie FastAPI |

Nginx odwołuje się do nazwy usługi `app` przez DNS sieci Compose. Port
backendu jest dostępny wewnątrz tej sieci.

## Weryfikacja na Debianie

| Sprawdzenie | Wynik |
| --- | --- |
| `curl -fsS http://127.0.0.1:8500/health` | API zwróciło poprawną odpowiedź JSON przez Nginx |
| `curl -fsS http://127.0.0.1:8500/info` | API zwróciło informacje o uruchomionej usłudze |
| `docker compose ps` | Usługi proxy i aplikacji działały |
| Test restartu po zakończeniu głównego procesu | Zmienił się PID, a `RestartCount` wzrósł do `1` |

W laboratorium backend działał z UID `10001`, miał osobny healthcheck,
politykę restartu `unless-stopped` oraz limity CPU i RAM. Stan procesu i
zużycie zasobów sprawdzałem za pomocą `docker inspect`, `docker top` i
`docker stats`.

## Przykład konfiguracji

[`compose.example.yaml`](compose.example.yaml) i
[`nginx/default.conf`](nginx/default.conf) odtwarzają topologię labu.
Aby uruchomić ten wariant, potrzebujesz lokalnego obrazu API
`devops-app:v5` z aplikacją nasłuchującą na `0.0.0.0:8000` i endpointem
`/health`. Wskaż nazwę własnego obrazu w polu `image`, jeśli ma inny tag.

```bash
docker compose -f compose.example.yaml config
docker compose -f compose.example.yaml up -d
docker compose -f compose.example.yaml ps
curl -fsS http://127.0.0.1:8500/health
```

Przy problemach z odpowiedzią aplikacji sprawdź logi obu usług za pomocą
`docker compose -f compose.example.yaml logs app proxy`.
