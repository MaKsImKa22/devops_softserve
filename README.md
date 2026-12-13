# TeachUA - DevOps Crash Course

Команда: Lagoda Maksym, Havriluk Vadim.

Застосунок Teach Application (backend: Spring Boot 3 / Java 17, frontend: React 17)
з репозиторію `softservedata/devopscc2026` (гілки `back` і `front`).
Усе розгортається на віртуальній машині Ubuntu Server 24.04 (VirtualBox).

| # | Завдання | Де в репозиторії |
|---|---|---|
| 1 | Підняти Web-застосунок (Java + React) | `backend/`, `frontend/` |
| 2 | Докеризувати: Dockerfile + Docker Compose | `backend/Dockerfile`, `frontend/Dockerfile`, `docker-compose.yml` |
| 3 | CI/CD на Jenkins, автозапуск при новому коді на GitHub | `Jenkinsfile`, `jenkins/README.md` |
| 4 | CI/CD на GitHub Actions | `.github/workflows/ci-cd.yml` |
| 5 | Моніторинг: Prometheus + Grafana | `monitoring/` |
| 6 | Створити віртуальну машину за допомогою Terraform | `terraform/` |
| + | Бот у Discord про новий pull request (бонус) | `.github/workflows/pr-discord.yml` |

## Віртуальна машина

- VirtualBox VM `devops-ubuntu`: 4 CPU, 6 GB RAM, 40 GB диск, NAT.
- Підготовка: `bash vm/setup.sh` (Docker Engine, Compose, Jenkins на порту 8081).
- Порти проброшені на Windows (тільки 127.0.0.1):

| Сервіс | Адреса з Windows |
|---|---|
| SSH | `ssh -p 2222 devops@127.0.0.1` |
| Backend | http://localhost:8080/dev/ |
| Frontend | http://localhost:8088/dev/ |
| Jenkins | http://localhost:8081/ |
| Prometheus | http://localhost:9090/ |
| Grafana | http://localhost:3000/ |

## Запуск

```bash
cp .env.example .env        # і змінити паролі
docker compose up -d --build                                   # застосунок
docker compose -f docker-compose.yml \
  -f monitoring/docker-compose.monitoring.yml up -d --build    # застосунок + моніторинг
```

## Зміни в коді застосунку

- `backend/pom.xml`: додано `spring-boot-starter-actuator` і `micrometer-registry-prometheus`
  (метрики на `/dev/actuator/prometheus`, health на `/dev/actuator/health`).
- `frontend/src/config/ApplicationConfig.js`: адреса backend береться з `REACT_APP_ROOT_SERVER`.

## Секрети

- `.env` не комітиться, приклад у `.env.example`.
- GitHub: secret `DISCORD_WEBHOOK_URL` (бот), `TEACHUA_ENV` і variable `DEPLOY_ENABLED=true` (deploy).
- Jenkins: credential типу "Secret file" з id `teachua-env` (вміст `.env`).
