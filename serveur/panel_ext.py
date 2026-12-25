"""Gestion des revendeurs et clients du panel X-NET depuis Zéphyr."""
import os
from datetime import datetime, timedelta, timezone

G = 1073741824
OWNER = os.environ.get("ZEPHYR_OWNER", "spectre")  # seul super administrateur Zéphyr
OWNER_KEYS = ("owner", "ownerId", "ownerUsername", "createdBy", "createdById", "adminId", "resellerId", "operator")


def handle(z, route, method, body, headers):
    account = z["_account_from_token"](headers)
    boss = account["username"] == OWNER and account["role"] == "admin"
    if not boss and account["role"] != "reseller":
        raise z["ApiError"](403, "forbidden", "Réservé au super administrateur et aux revendeurs.")
    xnet = z["XNET"]
    try:
        admins = [a for a in xnet._request("GET", "/admins") if "reseller" in str(a.get("role", "")).lower()]
        clients = []
        for inbound in xnet._request("GET", "/inbounds"):
            for c in inbound.get("clients") or []:
                marks = {str(c.get(k)) for k in OWNER_KEYS if c.get(k)}
                owner = next((a["user"] for a in admins if a["user"] in marks or a["id"] in marks), "")
                clients.append((inbound["id"], owner, c))
        if not boss:
            clients = [x for x in clients if x[1] == account["username"]]

        if route == "/v1/panel/data" and method == "GET":
            return {
                "boss": boss,
                "resellers": [] if not boss else [{
                    "id": a["id"], "name": a["user"], "active": str(a.get("status", "")).upper() == "ACTIVE",
                    "limit": a.get("maxTrafficLimitBytes", 0), "used": a.get("consumedTrafficBytes", 0),
                    "clients": sum(1 for x in clients if x[1] == a["user"])} for a in admins],
                "clients": [{
                    "inbound": i, "id": c["id"], "name": c.get("username", ""), "owner": o,
                    "quota": c.get("trafficLimitBytes", 0),
                    "used": c.get("trafficUsedBytes", c.get("usedTrafficBytes", 0)),
                    "expires": c.get("expireDate"), "status": c.get("status", "")} for i, o, c in clients],
                # Noms des champs d'un client, pour vérifier le rattachement aux revendeurs
                "clientFields": sorted(clients[0][2]) if boss and clients else [],
            }

        if method != "POST":
            raise z["ApiError"](404, "not_found", "Route inconnue.")
        action, ident = str(body.get("action")), str(body.get("id"))
        size = 0
        if action in ("limit", "quota"):
            size = int(float(body.get("gigabytes") or 0) * G)
            if size <= 0:  # 0 signifie « illimité » dans le panel
                raise z["ApiError"](400, "bad_request", "Indique un nombre de Go supérieur à 0.")

        if route == "/v1/panel/reseller" and boss and any(a["id"] == ident for a in admins):
            if action == "limit":
                xnet._request("PUT", f"/admins/{ident}", {"maxTrafficLimitBytes": size})
            elif action == "delete":
                xnet._request("DELETE", f"/admins/{ident}")
            else:
                raise z["ApiError"](400, "bad_request", "Action inconnue.")
        elif route == "/v1/panel/client":
            found = next((x for x in clients if x[2]["id"] == ident and x[0] == body.get("inbound")), None)
            if not found:
                raise z["ApiError"](404, "not_found", "Client introuvable.")
            base, client = f"/inbounds/{found[0]}/clients/{ident}", found[2]
            if action == "quota":
                if not boss:
                    raise z["ApiError"](403, "forbidden", "Seul le super administrateur change un quota.")
                xnet._request("PUT", base, {**client, "trafficLimitBytes": size})
            elif action == "toggle":
                xnet._request("POST", base + "/toggle-status")
            elif action == "renew":
                until = datetime.now(timezone.utc) + timedelta(days=30)
                xnet._request("POST", base + "/renew",
                              {"expireDate": until.strftime("%Y-%m-%dT%H:%M:%SZ"), "resetTraffic": False})
            elif action == "delete":
                xnet._request("DELETE", base)
            else:
                raise z["ApiError"](400, "bad_request", "Action inconnue.")
        else:
            raise z["ApiError"](403, "forbidden", "Action non autorisée.")
    except z["XnetUnavailable"] as error:
        raise z["ApiError"](503, "vpn_unavailable", str(error)) from None
    z["audit"](account["username"], action, ident)
    return {"ok": True}
