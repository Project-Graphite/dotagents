---
name: kubectl
description: "Saved kubectl technique for finding when a log pattern started by narrowing time windows without piping. Use when digging through pod logs."
---

# kubectl

Find when a log pattern started without piping: print only the first bytes of a window, then
narrow the window until the first line changes.

kubectl logs deploy/<name> -n <ns> --since-time=<YYYY-MM-DDTHH:MM:SSZ> --limit-bytes=2500 --context <ctx>
