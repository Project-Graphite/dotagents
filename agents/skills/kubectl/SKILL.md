---
name: kubectl
description: "Saved kubectl techniques for finding when a log pattern started by narrowing time windows without piping, and for reading older logs from Loki without a port-forward. Use when digging through pod logs."
---

# kubectl

Find when a log pattern started without piping: print only the first bytes of a window, then
narrow the window until the first line changes.

```powershell
kubectl logs deploy/<name> -n <ns> --since-time=<YYYY-MM-DDTHH:MM:SSZ> --limit-bytes=2500 --context <ctx>
```

Read logs older than the running pod from Loki, read-only, through the API server proxy (no port-forward, no exec). Set the namespace, service and port to where Loki runs; `limit` is capped by Loki's `max_entries_limit_per_query`, 5000 by default:

```powershell
$base = '/api/v1/namespaces/<loki-ns>/services/<loki-service>:3100/proxy/loki/api/v1'; $q = [uri]::EscapeDataString('{app="<app>"} |= "<text>"'); $end = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds(); $start = $end - 7*86400; kubectl get --raw "$base/query_range?query=$q&start=${start}000000000&end=${end}000000000&limit=5000&direction=forward" --context <ctx> | Out-File -Encoding utf8 logs.json
```

Count instead of fetching, with a LogQL metric query on the instant endpoint:

```powershell
kubectl get --raw "$base/query?query=$([uri]::EscapeDataString('sum(count_over_time({app="<app>"} |= "<text>" [7d]))'))" --context <ctx>
```
