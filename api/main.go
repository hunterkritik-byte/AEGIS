package main

import (
 "context"
 "database/sql"
 "encoding/json"
 "errors"
 "fmt"
 "io"
 "log"
 "net/http"
 "os"
 "strings"
 "time"
 _ "github.com/jackc/pgx/v5/stdlib"
)
type ctxKey string
const userKey ctxKey = "user"
type User struct{ ID, Role string }
type App struct{ db *sql.DB; supabaseURL, anonKey string; http *http.Client }
type response map[string]any
func writeJSON(w http.ResponseWriter,status int,body response){w.Header().Set("Content-Type","application/json; charset=utf-8");w.Header().Set("Cache-Control","no-store");w.WriteHeader(status);_=json.NewEncoder(w).Encode(body)}
func(a *App)authenticate(next http.HandlerFunc,roles ...string)http.HandlerFunc{return func(w http.ResponseWriter,r *http.Request){
 h:=r.Header.Get("Authorization");if !strings.HasPrefix(h,"Bearer "){writeJSON(w,401,response{"error":"bearer_token_required"});return}
 req,_:=http.NewRequestWithContext(r.Context(),http.MethodGet,strings.TrimRight(a.supabaseURL,"/")+"/auth/v1/user",nil);req.Header.Set("Authorization",h);req.Header.Set("apikey",a.anonKey)
 res,err:=a.http.Do(req);if err!=nil{writeJSON(w,503,response{"error":"auth_provider_unavailable"});return};defer res.Body.Close();if res.StatusCode!=200{writeJSON(w,401,response{"error":"invalid_or_expired_session"});return}
 var ident struct{ID string `json:"id"`};if json.NewDecoder(io.LimitReader(res.Body,1<<20)).Decode(&ident)!=nil||ident.ID==""{writeJSON(w,401,response{"error":"invalid_identity"});return}
 role:="viewer";err=a.db.QueryRowContext(r.Context(),"select role from aegis.memberships where user_id=$1",ident.ID).Scan(&role);if errors.Is(err,sql.ErrNoRows){role="viewer"}else if err!=nil{writeJSON(w,503,response{"error":"role_lookup_failed"});return}
 allowed:=len(roles)==0;for _,v:=range roles{if role==v{allowed=true}};if !allowed{writeJSON(w,403,response{"error":"insufficient_role"});return}
 next(w,r.WithContext(context.WithValue(r.Context(),userKey,User{ident.ID,role})))
}}
func user(r *http.Request)User{v,_:=r.Context().Value(userKey).(User);return v}
func(a *App)audit(r *http.Request,actor,action,resource,id string){_,_=a.db.ExecContext(r.Context(),"insert into aegis.audit_events(actor_id,action,resource_type,resource_id) values($1,$2,$3,$4)",actor,action,resource,id)}
func main(){
 dbURL,supa,anon:=os.Getenv("DATABASE_URL"),os.Getenv("SUPABASE_URL"),os.Getenv("SUPABASE_ANON_KEY");if dbURL==""||supa==""||anon==""{log.Fatal("DATABASE_URL, SUPABASE_URL and SUPABASE_ANON_KEY are required")}
 db,err:=sql.Open("pgx",dbURL);if err!=nil{log.Fatal(err)};defer db.Close();db.SetMaxOpenConns(10);db.SetMaxIdleConns(3);db.SetConnMaxLifetime(30*time.Minute)
 ctx,cancel:=context.WithTimeout(context.Background(),10*time.Second);defer cancel();if err=db.PingContext(ctx);err!=nil{log.Fatal("database connection failed: ",err)}
 a:=&App{db:db,supabaseURL:supa,anonKey:anon,http:&http.Client{Timeout:8*time.Second}};mux:=http.NewServeMux()
 mux.HandleFunc("GET /healthz",func(w http.ResponseWriter,r *http.Request){writeJSON(w,200,response{"ok":true,"service":"aegis-api"})})
 mux.HandleFunc("GET /v1/status",func(w http.ResponseWriter,r *http.Request){writeJSON(w,200,response{"api":"operational","storage":"connected","authentication":"supabase_auth","rbac":"database_memberships","inspection_agent":"not_connected","analysis_engine":"not_connected","remediation":"disabled"})})
 mux.HandleFunc("GET /v1/me",a.authenticate(func(w http.ResponseWriter,r *http.Request){u:=user(r);writeJSON(w,200,response{"user_id":u.ID,"role":u.Role})}))
 mux.HandleFunc("POST /v1/inspections",a.authenticate(func(w http.ResponseWriter,r *http.Request){
  var in struct{Target string `json:"target"`;AuthorizationConfirmed bool `json:"authorization_confirmed"`};r.Body=http.MaxBytesReader(w,r.Body,8192);if json.NewDecoder(r.Body).Decode(&in)!=nil{writeJSON(w,400,response{"error":"invalid_json"});return}
  in.Target=strings.TrimSpace(in.Target);if in.Target==""||len(in.Target)>200||!in.AuthorizationConfirmed{writeJSON(w,400,response{"error":"valid_target_and_explicit_authorization_required"});return}
  u:=user(r);var id string;err:=a.db.QueryRowContext(r.Context(),"insert into aegis.inspections(owner_id,target_label,authorization_confirmed) values($1,$2,true) returning id",u.ID,in.Target).Scan(&id);if err!=nil{writeJSON(w,503,response{"error":"inspection_persistence_failed"});return};a.audit(r,u.ID,"inspection.requested","inspection",id)
  writeJSON(w,202,response{"id":id,"status":"queued","message":"Request saved. No device inspection starts until a supported, paired agent is configured."})
 },"analyst","operator","admin"))
 mux.HandleFunc("GET /v1/inspections",a.authenticate(func(w http.ResponseWriter,r *http.Request){u:=user(r);rows,err:=a.db.QueryContext(r.Context(),"select id,target_label,status,created_at from aegis.inspections where owner_id=$1 order by created_at desc limit 100",u.ID);if err!=nil{writeJSON(w,503,response{"error":"query_failed"});return};defer rows.Close();out:=[]map[string]any{};for rows.Next(){var id,target,status string;var at time.Time;if rows.Scan(&id,&target,&status,&at)==nil{out=append(out,map[string]any{"id":id,"target":target,"status":status,"created_at":at})}};writeJSON(w,200,response{"inspections":out})}))
 mux.HandleFunc("GET /v1/findings",a.authenticate(func(w http.ResponseWriter,r *http.Request){u:=user(r);rows,err:=a.db.QueryContext(r.Context(),"select id,inspection_id,severity,title,evidence,rule_id,sha256,created_at from aegis.findings where owner_id=$1 order by created_at desc limit 200",u.ID);if err!=nil{writeJSON(w,503,response{"error":"query_failed"});return};defer rows.Close();out:=[]map[string]any{};for rows.Next(){var id,iid,sev,title string;var evidence []byte;var rule,hash sql.NullString;var at time.Time;if rows.Scan(&id,&iid,&sev,&title,&evidence,&rule,&hash,&at)==nil{var ev any;_=json.Unmarshal(evidence,&ev);out=append(out,map[string]any{"id":id,"inspection_id":iid,"severity":sev,"title":title,"evidence":ev,"rule_id":rule.String,"sha256":hash.String,"created_at":at})}};writeJSON(w,200,response{"findings":out})}))
 mux.HandleFunc("GET /v1/docs",func(w http.ResponseWriter,r *http.Request){writeJSON(w,200,response{"version":"0.2.0","auth":"Supabase access token in Authorization: Bearer","roles":"viewer, analyst, operator, admin","routes":[]string{"GET /healthz","GET /v1/status","GET /v1/me","POST /v1/inspections (analyst+)","GET /v1/inspections","GET /v1/findings"}})})
 port:=os.Getenv("PORT");if port==""{port="10000"};srv:=&http.Server{Addr:":"+port,Handler:mux,ReadHeaderTimeout:5*time.Second};fmt.Println("AEGIS API listening on :"+port);log.Fatal(srv.ListenAndServe())
}

// Handler is the lightweight Vercel entry point for the /api route.
// Dependency checksums are maintained by go-module-tidy.yml.
// The full authenticated API server runs separately on Render.
func Handler(w http.ResponseWriter, r *http.Request) {
 writeJSON(w, http.StatusOK, response{
  "service": "aegis-api",
  "status": "available",
  "api_base": "https://aegis-api-6ess.onrender.com",
  "message": "Use api_base for authenticated AEGIS API endpoints.",
 })
}
