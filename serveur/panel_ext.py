"""Gestion des revendeurs et clients du panel X-NET depuis Zéphyr.

Le panel fait foi pour les clients, UUID, quotas et statuts. Le champ
réel de création d'un client est `createdBy` (nom du compte panel).
"""
import os
from datetime import datetime, timedelta, timezone

G = 1073741824
OWNER = os.environ.get("ZEPHYR_OWNER", "spectre")
OWNER_KEYS = ("createdBy", "owner", "ownerUsername", "createdById", "ownerId", "adminId", "resellerId")


def _is_boss(z, account):
    try:
        return bool(z["_is_boss"](account))
    except Exception:
        return account["username"] == OWNER and account["role"] in ("admin", "superadmin")


def _managed_usernames(z, account):
    """None = tous les comptes. Sinon, ensemble des usernames gérés."""
    if _is_boss(z, account):
        return None
    if account["role"] == "admin":
        names = {account["username"]}
        try:
            owned = z["_owned_reseller_ids"](account) or set()
        except Exception:
            owned = set()
        if owned:
            placeholders = ",".join("?" for _ in owned)
            rows = z["DB"].execute(f"SELECT username FROM accounts WHERE id IN ({placeholders})", list(owned)).fetchall()
            names.update(str(r["username"]) for r in rows)
        return names
    if account["role"] == "reseller":
        return {account["username"]}
    return set()


def _client_owner(client, admins_by_name, admins_by_id):
    for key in OWNER_KEYS:
        value = client.get(key)
        if value in (None, ""):
            continue
        text = str(value)
        if text in admins_by_name:
            return text
        if text in admins_by_id:
            return admins_by_id[text]
        # createdBy réel du panel = username du créateur.
        return text
    return ""


def handle(z, route, method, body, headers):
    account = z["_account_from_token"](headers)
    boss = _is_boss(z, account)
    if account["role"] not in ("superadmin", "admin", "reseller"):
        raise z["ApiError"](403, "forbidden", "Accès refusé.")
    managed = _managed_usernames(z, account)
    xnet = z["XNET"]
    action = ""
    ident = ""
    try:
        raw_admins = xnet._request("GET", "/admins")
        admins = [a for a in raw_admins if isinstance(a, dict)] if isinstance(raw_admins, list) else []
        admins_by_name = {str(a.get("user", "")): a for a in admins if a.get("user")}
        admins_by_id = {str(a.get("id", "")): str(a.get("user", "")) for a in admins if a.get("id") is not None}
        clients = []
        for inbound in xnet._request("GET", "/inbounds") or []:
            if not isinstance(inbound, dict):
                continue
            for c in inbound.get("clients") or []:
                if not isinstance(c, dict):
                    continue
                owner = _client_owner(c, admins_by_name, admins_by_id)
                clients.append((inbound["id"], owner, c))
        visible_clients = clients if managed is None else [x for x in clients if x[1] in managed]
        visible_admins = admins if managed is None else [a for a in admins if str(a.get("user", "")) in managed]

        if route == "/v1/panel/data" and method == "GET":
            def client_view(item):
                inbound_id, owner, c = item
                quota = int(c.get("trafficLimitBytes") or 0)
                used = int(c.get("trafficUsedBytes", c.get("usedTrafficBytes", 0)) or 0)
                return {
                    "inbound": inbound_id, "id": c["id"], "name": c.get("username", ""),
                    "remark": c.get("remark", ""), "owner": owner, "creator": owner,
                    "createdBy": c.get("createdBy", owner), "createdAt": c.get("createdAt"),
                    "quota": quota, "used": used, "remaining": max(0, quota - used) if quota else 0,
                    "unlimited": quota == 0, "expires": c.get("expireDate"), "status": c.get("status", ""),
                    "deviceLimit": c.get("deviceLimit"), "maxConnections": c.get("maxConnections"),
                    "activeSessions": c.get("activeSessions", 0),
                }
            return {
                "boss": boss,
                "role": account["role"],
                "roleLabel": z["_role_label"](account["role"]) if "_role_label" in z else account["role"],
                "resellers": [{
                    "id": a["id"], "name": a.get("user", ""), "role": a.get("role", ""),
                    "active": str(a.get("status", "")).upper() == "ACTIVE",
                    "status": a.get("status", ""),
                    "limit": a.get("maxTrafficLimitBytes", 0), "used": a.get("consumedTrafficBytes", 0),
                    "remaining": a.get("remainingTrafficBytes", max(0, int(a.get("maxTrafficLimitBytes", 0) or 0) - int(a.get("consumedTrafficBytes", 0) or 0))),
                    "clients": sum(1 for x in visible_clients if x[1] == a.get("user"))} for a in visible_admins],
                "clients": [client_view(x) for x in visible_clients],
                "clientFields": sorted(visible_clients[0][2]) if boss and visible_clients else [],
            }

        if method != "POST":
            raise z["ApiError"](404, "not_found", "Route inconnue.")
        action, ident = str(body.get("action")), str(body.get("id"))
        size = 0
        if action in ("limit", "quota"):
            size = int(float(body.get("gigabytes") or 0) * G)
            if size <= 0:
                raise z["ApiError"](400, "bad_request", "Indique un nombre de Go supérieur à 0.")

        if route == "/v1/panel/reseller":
            target = next((a for a in visible_admins if str(a.get("id")) == ident), None)
            if not target:
                raise z["ApiError"](403, "forbidden", "Compte hors de votre périmètre.")
            if action == "limit":
                if not boss and account["role"] != "admin":
                    raise z["ApiError"](403, "forbidden", "Action réservée à votre administrateur.")
                xnet._request("PUT", f"/admins/{ident}", {"maxTrafficLimitBytes": size})
            elif action == "suspend":
                xnet._request("PUT", f"/admins/{ident}", {"status": "DISABLED"})
            elif action == "activate":
                xnet._request("PUT", f"/admins/{ident}", {"status": "ACTIVE"})
            elif action == "delete":
                if not boss:
                    raise z["ApiError"](403, "forbidden", "Seul le super-administrateur supprime un compte panel.")
                xnet._request("DELETE", f"/admins/{ident}")
            else:
                raise z["ApiError"](400, "bad_request", "Action inconnue.")
        elif route == "/v1/panel/client":
            found = next((x for x in visible_clients if str(x[2]["id"]) == ident and str(x[0]) == str(body.get("inbound"))), None)
            if not found:
                raise z["ApiError"](404, "not_found", "Client introuvable dans votre périmètre.")
            base, client = f"/inbounds/{found[0]}/clients/{ident}", found[2]
            if action == "quota":
                if not boss and account["role"] != "admin":
                    raise z["ApiError"](403, "forbidden", "Seul un administrateur change un quota panel.")
                xnet._request("PUT", base, {**client, "trafficLimitBytes": size})
            elif action == "toggle":
                xnet._request("POST", base + "/toggle-status")
            elif action == "renew":
                # C2 : resetTraffic est réservé au principal ; un revendeur ne peut
                # pas remettre à zéro le trafic de son forfait.
                if bool(body.get("resetTraffic", False)) and not boss:
                    raise z["ApiError"](403, "forbidden", "La remise à zéro du trafic est réservée au principal.")
                try:
                    days = int(body.get("days") or 30)
                except (TypeError, ValueError):
                    days = 30
                until = datetime.now(timezone.utc) + timedelta(days=max(1, min(days, 3650)))
                xnet._request("POST", base + "/renew",
                              {"expireDate": until.strftime("%Y-%m-%dT%H:%M:%SZ"), "resetTraffic": bool(body.get("resetTraffic", False))})
            elif action == "delete":
                xnet._request("DELETE", base)
            else:
                raise z["ApiError"](400, "bad_request", "Action inconnue.")
        else:
            raise z["ApiError"](403, "forbidden", "Action non autorisée.")
        if route == "/v1/panel/client" and action == "delete":
            if action:
                z["audit"](account["username"], f"panel_{action}", ident)
            return {"ok": True, "deleted": True, "id": ident, "inbound": str(body.get("inbound"))}
        if route == "/v1/panel/client" and action in ("toggle", "renew", "quota"):
            # Relire l'inbound pour renvoyer la ligne à jour au web (mise à jour ciblée).
            fresh = None
            for inbound in xnet._request("GET", "/inbounds") or []:
                if not isinstance(inbound, dict):
                    continue
                for c in inbound.get("clients") or []:
                    if isinstance(c, dict) and str(c.get("id")) == ident and str(inbound.get("id")) == str(body.get("inbound")):
                        fresh = (inbound["id"], _client_owner(c, admins_by_name, admins_by_id), c)
                        break
                if fresh:
                    break
            if fresh:
                inbound_id, owner, c = fresh
                quota = int(c.get("trafficLimitBytes") or 0)
                used = int(c.get("trafficUsedBytes", c.get("usedTrafficBytes", 0)) or 0)
                if action:
                    z["audit"](account["username"], f"panel_{action}", ident)
                return {"ok": True, "client": {
                    "inbound": inbound_id, "id": c["id"], "name": c.get("username", ""),
                    "remark": c.get("remark", ""), "owner": owner, "creator": owner,
                    "createdBy": c.get("createdBy", owner), "createdAt": c.get("createdAt"),
                    "quota": quota, "used": used, "remaining": max(0, quota - used) if quota else 0,
                    "unlimited": quota == 0, "expires": c.get("expireDate"), "status": c.get("status", ""),
                    "deviceLimit": c.get("deviceLimit"), "maxConnections": c.get("maxConnections"),
                    "activeSessions": c.get("activeSessions", 0),
                }}
    except z["XnetUnavailable"] as error:
        raise z["ApiError"](503, "vpn_unavailable", str(error)) from None
    if action:
        z["audit"](account["username"], f"panel_{action}", ident)
    return {"ok": True}
