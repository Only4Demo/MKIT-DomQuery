import json, os, subprocess, sys
TOOLS = [
    {"name": "domq_check", "description": "Verfügbarkeit prüfen (RDAP/DNS)", "cmd": "domq-check"},
    {"name": "domq_de", "description": "DENIC- & DNS-Check (.de)", "cmd": "domq-de"},
    {"name": "domq_whois", "description": "RDAP/WHOIS-Abfrage", "cmd": "domq-whois"},
    {"name": "domq_dns", "description": "DNS-Records & DNSSEC", "cmd": "domq-dns"},
    {"name": "domq_ssl", "description": "TLS/SSL-Zertifikat prüfen", "cmd": "domq-ssl"},
    {"name": "domq_audit", "description": "360-Grad Domain- & Mail-Audit", "cmd": "domq-audit"},
    {"name": "domq_score", "description": "Domain- & Marken-Score (0-100)", "cmd": "domq-score"},
    {"name": "domq_dpma", "description": "Marken-Vorprüfung (DPMA/EUIPO/WIPO)", "cmd": "domq-dpma"},
    {"name": "domq_price", "description": "Registrar-Preisvergleich", "cmd": "domq-price"},
    {"name": "domq_expire", "description": "Ablauf- & Drop-Status", "cmd": "domq-expire"},
    {"name": "domq_caa", "description": "DNS-CAA-Policy (RFC 8659) & DANE", "cmd": "domq-caa"},
    {"name": "domq_mail", "description": "E-Mail-Security-Audit (MX/SPF/DMARC/DKIM)", "cmd": "domq-mail"},
    {"name": "domq_puny", "description": "IDN-Punycode & Homograph-Guard", "cmd": "domq-puny"},
    {"name": "domq_sub", "description": "CT-Log Subdomain-Discovery (crt.sh)", "cmd": "domq-sub"},
    {"name": "domq_tech", "description": "Web-Stack-, CDN- & Header-Fingerprint", "cmd": "domq-tech"},
    {"name": "domq_cache_status", "description": "RDAP-Cache-Status", "cmd": "domq-cache-status"},
]
for t in TOOLS:
    t["inputSchema"] = {"type": "object", "properties": {"target": {"type": "string"}, "args": {"type": "string"}}, "required": [] if t["name"] == "domq_cache_status" else ["target"]}
def run_tool(name, args):
    t = next((x for x in TOOLS if x["name"] == name), None)
    if not t: return {"isError": True, "content": [{"type": "text", "text": f"Unknown: {name}"}]}
    zf = os.path.expanduser("~/.domquery/domquery.zsh") if os.path.exists(os.path.expanduser("~/.domquery/domquery.zsh")) else os.path.abspath("domquery.zsh")
    tgt = "".join(c for c in str((args or {}).get("target", "")) if c not in '";|&')
    cmd = f'source "{zf}" >/dev/null 2>&1; _domq_rdap_cache_status json' if t["cmd"] == "domq-cache-status" else f'source "{zf}" >/dev/null 2>&1; {t["cmd"]} "{tgt}" --json'
    r = subprocess.run(["zsh", "-c", cmd], capture_output=True, text=True, timeout=25)
    return {"content": [{"type": "text", "text": (r.stdout or r.stderr or "").strip()}]}

if __name__ == "__main__":
    mode = sys.argv[1] if len(sys.argv) > 1 else "--serve"
    if mode == "--self-test": print(json.dumps({"status": "ok", "protocol": "2024-11-05", "tools": len(TOOLS)})); sys.exit(0)
    if mode == "--list-tools": print(json.dumps({"tools": [{k: v for k, v in t.items() if k != "cmd"} for t in TOOLS]}, indent=2)); sys.exit(0)
    if mode == "--config": print(json.dumps({"mcpServers": {"mkit-domquery": {"command": "python3", "args": [(os.path.expanduser("~/.domquery/mcp_server.py") if os.path.exists(os.path.expanduser("~/.domquery/mcp_server.py")) else os.path.abspath("mcp_server.py")), "--serve"]}}}, indent=2)); sys.exit(0)
    for line in sys.stdin:
        if not line.strip(): continue
        m = json.loads(line); mid = m.get("id"); meth = m.get("method", "")
        if meth == "initialize": res = {"protocolVersion": "2024-11-05", "capabilities": {"tools": {}}, "serverInfo": {"name": "mkit-domquery", "version": (open(os.path.expanduser("~/.domquery/VERSION")).read().strip() if os.path.exists(os.path.expanduser("~/.domquery/VERSION")) else (open("VERSION").read().strip() if os.path.exists("VERSION") else "4.59.1"))}}
        elif meth == "tools/list": res = {"tools": [{k: v for k, v in t.items() if k != "cmd"} for t in TOOLS]}
        elif meth == "tools/call": res = run_tool((m.get("params") or {}).get("name"), (m.get("params") or {}).get("arguments"))
        elif mid is None: continue
        else: sys.stdout.write(json.dumps({"jsonrpc": "2.0", "id": mid, "error": {"code": -32601, "message": meth}}) + "\n"); sys.stdout.flush(); continue
        sys.stdout.write(json.dumps({"jsonrpc": "2.0", "id": mid, "result": res}) + "\n"); sys.stdout.flush()
