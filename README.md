# Cricket Stats Dashboard

Project Statement 6: Docker-Based Application Deployment (Cloud Computing and DevOps).

A web dashboard where you browse career batting records (Test, ODI, T20I) and compare two players side by side. It runs as **three Docker containers** started with one command.

## Architecture

```
Browser --> nginx (port 8080) --> app (Node.js + Express, port 3000) --> PostgreSQL (named volume)
            [frontend network]    [frontend + backend networks]          [backend network only]
```

The database is on a private network, so nothing outside Docker can reach it. Only nginx is exposed.

## Run it

```bash
cp .env.example .env          # then edit DB_PASSWORD
docker compose up -d --build
docker compose ps             # all three should show "healthy" / "running"
```

Open http://localhost:8080

- Stop (data kept): `docker compose down`
- Stop and wipe the database: `docker compose down -v`
- Logs: `docker compose logs -f app`

## Mapping to the 5 project steps

| Step | Where |
|---|---|
| 1. Develop application | `app/server.js`, `app/public/index.html`, `db/init.sql` |
| 2. Create Dockerfile | `app/Dockerfile` (multi-stage, non-root, healthcheck) |
| 3. Build Docker image | `docker compose build` or `docker build -t <user>/cricket-dashboard app` |
| 4. Run container | `docker compose up -d` |
| 5. Deploy application | Docker Hub (CI) + AWS EC2, see below |

## What makes the Docker setup solid

- **Multi-stage build:** dependencies are installed in one stage, and only the result is copied into a small final image.
- **Non-root user:** the app runs as `node`, not root.
- **HEALTHCHECK:** Docker checks `/api/health`, which also tests the database connection.
- **Start order:** the app waits for a healthy database, and nginx waits for a healthy app.
- **Two networks:** the database is isolated from the outside.
- **Named volume:** data survives container restarts and re-creation.
- **Secrets from `.env`:** no passwords in the code.
- **Graceful shutdown:** the app handles `SIGTERM` from `docker stop`.
- **Restart policy:** containers come back after a crash or reboot.

## Deploy on AWS EC2

1. Launch an Ubuntu EC2 instance (t2/t3.micro). In the security group, allow inbound **22** (your IP) and **8080** (anywhere).
2. Install Docker: `curl -fsSL https://get.docker.com | sudo sh && sudo usermod -aG docker $USER`, then log out and back in.
3. `git clone <your-repo-url> && cd cricket-dashboard`
4. `cp .env.example .env`, set a strong `DB_PASSWORD`, then run `docker compose up -d --build`.
5. Open `http://<EC2-public-IP>:8080`.

## CI/CD (GitHub Actions to Docker Hub)

1. Create a Docker Hub access token.
2. In your GitHub repo, go to Settings > Secrets and variables > Actions, and add `DOCKERHUB_USERNAME` and `DOCKERHUB_TOKEN`.
3. Push to `main`. The workflow in `.github/workflows/docker.yml` builds the image and pushes `latest` plus a commit-tagged version.

## Updating the data

dckr_pat_fEGEdkq41UKW-HIJPDcvwGhxFOI
dckr_pat_fEGEdkq41UKW-HIJPDcvwGhxFOI
