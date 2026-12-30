package main

import (
	"encoding/json"
	"log"
	"net/http"
	"os"
	"strings"
	"time"
)

type response map[string]any

func writeJSON(w http.ResponseWriter, status int, body response) {
	w.Header().Set("Content-Type", "application/json; charset=utf-8")
	w.Header().Set("Cache-Control", "no-store")
	w.WriteHeader(status)
	_ = json.NewEncoder(w).Encode(body)
}

func method(method string, next http.HandlerFunc) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {
		if r.Method != method {
			w.Header().Set("Allow", method)
			writeJSON(w, http.StatusMethodNotAllowed, response{"error": "method_not_allowed"})
			return
		}
		next(w, r)
	}
}

func main() {
	mux := http.NewServeMux()

	mux.HandleFunc("/healthz", method(http.MethodGet, func(w http.ResponseWriter, r *http.Request) {
		writeJSON(w, http.StatusOK, response{"ok": true, "service": "aegis-api", "time": time.Now().UTC().Format(time.RFC3339)})
	}))

	mux.HandleFunc("/v1", method(http.MethodGet, func(w http.ResponseWriter, r *http.Request) {
		writeJSON(w, http.StatusOK, response{
			"name": "AEGIS API", "version": "0.1.0", "status": "early_access",
			"docs": "/v1/docs", "health": "/healthz",
		})
	}))

	mux.HandleFunc("/v1/status", method(http.MethodGet, func(w http.ResponseWriter, r *http.Request) {
		writeJSON(w, http.StatusOK, response{
			"project": "AEGIS", "api": "operational",
			"inspection_engine": "not_connected",
			"storage": "not_configured",
			"remediation": "disabled",
			"note": "The API control plane is online. Device inspection and persistent findings require their respective engines and storage to be configured.",
		})
	}))

	mux.HandleFunc("/v1/capabilities", method(http.MethodGet, func(w http.ResponseWriter, r *http.Request) {
		writeJSON(w, http.StatusOK, response{"capabilities": []response{
			{"id": "health", "available": true, "description": "Service health and readiness metadata."},
			{"id": "project_status", "available": true, "description": "Current AEGIS platform integration status."},
			{"id": "device_inspection", "available": false, "description": "Requires a supported inspection agent and explicit device authorization."},
			{"id": "threat_analysis", "available": false, "description": "Requires the offline analysis engine and a verified rule set."},
			{"id": "evidence_storage", "available": false, "description": "Requires configured persistent storage."},
			{"id": "remediation", "available": false, "description": "Disabled until reviewed, reversible, auditable workflows are implemented."},
		}})
	}))

	mux.HandleFunc("/v1/inspections", method(http.MethodPost, func(w http.ResponseWriter, r *http.Request) {
		var input struct {
			Target string `json:"target"`
			AuthorizationConfirmed bool `json:"authorization_confirmed"`
		}
		r.Body = http.MaxBytesReader(w, r.Body, 8<<10)
		if err := json.NewDecoder(r.Body).Decode(&input); err != nil {
			writeJSON(w, http.StatusBadRequest, response{"error": "invalid_json"})
			return
		}
		if strings.TrimSpace(input.Target) == "" || !input.AuthorizationConfirmed {
			writeJSON(w, http.StatusBadRequest, response{"error": "target_and_explicit_authorization_required"})
			return
		}
		writeJSON(w, http.StatusServiceUnavailable, response{
			"error": "inspection_engine_unavailable",
			"message": "The request was validated but no inspection was started. Connect a supported AEGIS inspection agent before enabling this endpoint.",
		})
	}))

	mux.HandleFunc("/v1/findings", method(http.MethodGet, func(w http.ResponseWriter, r *http.Request) {
		writeJSON(w, http.StatusServiceUnavailable, response{
			"error": "storage_not_configured",
			"message": "Findings are not persisted yet. Configure the AEGIS database before this endpoint is enabled.",
		})
	}))

	mux.HandleFunc("/v1/docs", method(http.MethodGet, func(w http.ResponseWriter, r *http.Request) {
		writeJSON(w, http.StatusOK, response{
			"openapi": "3.1.0", "title": "AEGIS API", "version": "0.1.0",
			"endpoints": []response{
				{"method": "GET", "path": "/healthz", "purpose": "Health check"},
				{"method": "GET", "path": "/v1", "purpose": "API information"},
				{"method": "GET", "path": "/v1/status", "purpose": "Integration status"},
				{"method": "GET", "path": "/v1/capabilities", "purpose": "Available capabilities"},
				{"method": "POST", "path": "/v1/inspections", "purpose": "Validate an authorized inspection request; execution remains disabled until an agent is connected"},
				{"method": "GET", "path": "/v1/findings", "purpose": "Findings endpoint; unavailable until persistent storage is configured"},
			},
		})
	}))

	port := os.Getenv("PORT")
	if port == "" { port = "10000" }
	server := &http.Server{Addr: ":" + port, Handler: mux, ReadHeaderTimeout: 5 * time.Second}
	log.Printf("AEGIS API listening on :%s", port)
	log.Fatal(server.ListenAndServe())
}
