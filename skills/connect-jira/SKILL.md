---
name: connect-jira
description: Ensure the Jira MCP Docker container is running and the Jira API is reachable
disable-model-invocation: true
allowed-tools:
  - Bash
---

# Connect Jira

<!-- CUSTOMIZE: Replace {MCP_DOCKER_IMAGE} with your Docker image name -->
<!-- CUSTOMIZE: Replace {JIRA_BASE_URL} with your Jira instance URL -->

Ensure the `{MCP_DOCKER_IMAGE}` Docker container is running and the Jira API is reachable. Follow every step below in order.

## Step 1: Verify Docker is Running

Run `docker info` (suppress verbose output with `> /dev/null 2>&1`). If it fails, tell the user to start Docker Desktop and stop.

## Step 2: Check for a Running Container

```bash
docker ps --filter ancestor={MCP_DOCKER_IMAGE} --format '{{.ID}} {{.Status}}'
```

- If a running container is found, skip to **Step 4**.
- If no running container is found, continue to **Step 3**.

## Step 3: Start or Create the Container

### 3a — Try restarting a stopped container

```bash
docker ps -a --filter ancestor={MCP_DOCKER_IMAGE} --format '{{.ID}}' | head -1
```

If a stopped container exists, restart it:

```bash
docker start <CONTAINER_ID>
```

### 3b — No container exists at all

Create a new one. First, check for the required `JIRA_TOKEN` environment variable:

```bash
echo "${JIRA_TOKEN:?JIRA_TOKEN is not set}"
```

If `JIRA_TOKEN` is not set, ask the user to provide it and stop.

Then run:

```bash
docker run -d -p 3000:3000 \
  -e JIRA_TOKEN="$JIRA_TOKEN" \
  -e MCP_TRANSPORT=sse \
  {MCP_DOCKER_IMAGE}
```

Wait a few seconds for the container to initialize.

## Step 4: Verify SSE Endpoint

```bash
curl -sf --max-time 5 http://localhost:3000/ > /dev/null 2>&1 && echo "SSE endpoint OK" || echo "SSE endpoint FAILED"
```

If the endpoint fails, check the container logs:

```bash
docker logs --tail 20 $(docker ps -q --filter ancestor={MCP_DOCKER_IMAGE})
```

## Step 5: Test Jira API Connectivity

Extract the token from the running container:

```bash
JIRA_TOKEN=$(docker exec $(docker ps -q --filter ancestor={MCP_DOCKER_IMAGE}) printenv JIRA_TOKEN)
```

Then test the Jira API:

```bash
curl -sf --max-time 10 \
  -H "Authorization: Bearer $JIRA_TOKEN" \
  "{JIRA_BASE_URL}/rest/api/2/myself" | python3 -m json.tool
```

This should return the authenticated user's display name and email.

## Step 6: Report Status Summary

Print a summary:

```
Jira Connection Status
──────────────────────
Docker:        ✓ Running
Container:     ✓ {MCP_DOCKER_IMAGE} (container ID)
SSE Endpoint:  ✓ localhost:3000
Jira API:      ✓ Connected as <displayName>
```

If any step failed, print `✗` for that item and the error.

## Troubleshooting

| Symptom | Cause | Fix |
|---------|-------|-----|
| Port 3000 already in use | Another process on port 3000 | Run `lsof -i :3000` to find it; stop the process or use a different port |
| `401 Unauthorized` from Jira API | Token expired or invalid | Generate a new Personal Access Token from Jira and re-run with updated `JIRA_TOKEN` |
| `curl: (7) Failed to connect` to Jira | VPN not connected | Connect to the corporate VPN and retry |
| Container exits immediately | Missing env vars or config error | Check `docker logs <container_id>` for startup errors |
| `docker: command not found` | Docker not installed or not in PATH | Install Docker Desktop or add it to PATH |
