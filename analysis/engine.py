#!/usr/bin/env python3
"""AEGIS offline evidence normalizer: hashes supplied bytes; no malware verdicts."""
import base64, hashlib, hmac, json, os
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
TOKEN=os.environ.get("AEGIS_ENGINE_TOKEN","")
MAX_BYTES=8*1024*1024
class Handler(BaseHTTPRequestHandler):
 def reply(self,code,payload):
  body=json.dumps(payload).encode();self.send_response(code);self.send_header("Content-Type","application/json");self.send_header("Content-Length",str(len(body)));self.end_headers();self.wfile.write(body)
 def do_GET(self):
  if self.path=="/healthz":return self.reply(200,{"ok":True,"engine":"evidence-normalizer","detection":False})
  return self.reply(404,{"error":"not_found"})
 def do_POST(self):
  if self.path!="/v1/evidence/hash":return self.reply(404,{"error":"not_found"})
  if not TOKEN or not hmac.compare_digest(self.headers.get("Authorization",""),"Bearer "+TOKEN):return self.reply(401,{"error":"unauthorized"})
  try:
   size=int(self.headers.get("Content-Length","0"))
   if size<1 or size>MAX_BYTES:return self.reply(413,{"error":"payload_size_out_of_range"})
   data=json.loads(self.rfile.read(size));content=base64.b64decode(data.get("content_base64",""),validate=True)
   if len(content)>MAX_BYTES:return self.reply(413,{"error":"content_too_large"})
   return self.reply(200,{"sha256":hashlib.sha256(content).hexdigest(),"size_bytes":len(content),"analysis":"metadata_only","malware_detection":False,"remediation":False})
  except Exception:return self.reply(400,{"error":"invalid_payload"})
 def log_message(self,*args):return
if __name__=="__main__":
 if not TOKEN:raise SystemExit("AEGIS_ENGINE_TOKEN must be configured")
 ThreadingHTTPServer(("0.0.0.0",int(os.environ.get("PORT","8080"))),Handler).serve_forever()
