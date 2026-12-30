# AEGIS API

A small Go HTTP control-plane API for the AEGIS project.

## Run locally

```sh
go run .
```

The server listens on `PORT` (default `10000`).

## Routes

| Method | Route | Purpose |
|---|---|---|
| GET | `/healthz` | Render health check |
| GET | `/v1` | API metadata |
| GET | `/v1/status` | Integration status |
| GET | `/v1/capabilities` | Honest capability availability |
| GET | `/v1/docs` | Compact endpoint reference |
| POST | `/v1/inspections` | Validate an explicitly authorized inspection request |
| GET | `/v1/findings` | Findings endpoint (503 until storage is configured) |

## Safety and current limitations

This service is a control-plane foundation, not a device scanner. It does not claim to inspect devices, detect malware, persist findings, or remediate systems. Inspection requests are validated but not executed until a supported AEGIS agent is connected. Findings remain unavailable until persistent storage is configured. Remediation is not exposed.

Only inspect devices and data you own or are explicitly authorized to assess. Do not put secrets, personal data, or device contents into API requests.
