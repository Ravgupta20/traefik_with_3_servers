# Traefik + 3 Local Node Apps (Windows Beginner Guide)

This project shows how to use Traefik as a reverse proxy on Windows.

Important: only Traefik runs in Docker.
Your app servers run directly on your computer (localhost) with Node.js.

## What You Are Building

You will run 3 Node.js servers on different ports:
- Node app 1 on port 3001
- Node app 2 on port 3002
- Node app 3 on port 3003

Traefik listens on port 80 and routes by hostname:
- http://localhost and http://node1.localhost -> Node app 1
- http://node2.localhost -> Node app 2
- http://node3.localhost -> Node app 3

## Why Traefik Is Useful

Without Traefik, you would visit each app by port:
- http://localhost:3001
- http://localhost:3002
- http://localhost:3003

With Traefik, you can use cleaner hostnames on a single port (80):
- http://node1.localhost
- http://node2.localhost
- http://node3.localhost

## Project Files

- docker-compose.yml: starts Traefik container and maps host port 80.
- traefik/traefik.yml: static Traefik config (entrypoint + provider).
- traefik/dynamic.yml: routing rules (hostnames -> backend URLs).
- start-servers.ps1: starts all 3 Node servers in separate PowerShell windows.
- node-app/server.js: Node app 1 (port 3001).
- node-app-2/server.js: Node app 2 (port 3002).
- node-app-3/server.js: Node app 3 (port 3003).

## Prerequisites (Windows)

1. Windows 10/11
2. Docker Desktop installed and running
3. Node.js 18+ installed (includes npm)
4. PowerShell

Check tools:

```powershell
docker --version
docker compose version
node --version
npm --version
```

## First-Time Setup

Open PowerShell in the project root and run:

```powershell
docker compose up -d
```

This starts Traefik in the background.

Then start all Node apps:

```powershell
.\start-servers.ps1
```

This opens 3 new PowerShell windows and runs npm start in each app folder.

## Test It

Open these URLs in your browser:

- http://localhost/
- http://node1.localhost/
- http://node2.localhost/
- http://node3.localhost/

Expected result: each page returns a short text response from its matching Node app.

## How Routing Works (Simple)

1. Browser sends request to port 80.
2. Traefik receives request.
3. Traefik checks hostname rule in traefik/dynamic.yml.
4. Traefik forwards request to backend URL.

Example:
- Hostname node2.localhost matches node2-router.
- node2-router uses node2-svc.
- node2-svc forwards to http://host.docker.internal:3002.

## Why host.docker.internal Is Used

Traefik runs inside Docker, but your Node apps run on Windows host.
Inside a container, localhost means the container itself, not your PC.

host.docker.internal is a special name that lets Docker containers reach services running on your Windows host.

## Start and Stop Commands

Start Traefik:

```powershell
docker compose up -d
```

Stop Traefik:

```powershell
docker compose down
```

Stop Node apps:
- Close the 3 PowerShell windows opened by start-servers.ps1
- or press Ctrl+C in each server window

## Common Problems

### 1) Port 80 already in use

Symptom: Traefik fails to start or localhost does not hit Traefik.

Check what is using port 80:

```powershell
netstat -ano | findstr :80
```

Stop the conflicting app/service, then run:

```powershell
docker compose up -d
```

### 2) 404 from Traefik

Meaning: Traefik is running, but no hostname rule matched.

Check:
- URL host is correct (node1.localhost, node2.localhost, node3.localhost, or localhost)
- traefik/dynamic.yml has expected rules
- Traefik is running: docker compose ps

### 3) Bad Gateway / service unavailable

Meaning: Traefik matched a route but cannot reach backend app.

Check:
- Node server is running on expected port 3001/3002/3003
- You started servers with .\start-servers.ps1
- In each server window, look for "listening on" log line

### 4) Script blocked by PowerShell policy

Run once in current shell:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
```

Then run:

```powershell
.\start-servers.ps1
```

## Editing Routes

To change where a hostname goes, edit traefik/dynamic.yml:
- router rule decides which hostname to match
- service URL decides which host port to forward to

After edits, Traefik auto-reloads because watch: true is enabled in traefik/traefik.yml.

## Quick Mental Model

- Router = "when request looks like this"
- Service = "send request to this backend URL"
- EntryPoint = "which incoming port Traefik listens on"
