import pathlib
p = pathlib.Path('serveur/zephyr_api.py')
s = p.read_text(encoding='utf-8')

# 1. Remplacer la signature et le debut de _request
old_request = '''    def _request(self, method: str, path: str, data: dict | None = None, retry: bool = True) -> Any:
        if not self.configured and path not in ("/auth/login", "/me"):
            raise XnetUnavailable("La liaison au panneau VPN nâ\u20ac\u201aest pas configurÃ©e.")
        token = self._login() if path != "/auth/login" else None
        headers = {"Accept": "application/json", "Content-Type": "application/json"}
        if token:
            headers["Authorization"] = "Bearer " + token'''

new_request = '''    def _request(self, method: str, path: str, data: dict | None = None, retry: bool = True, external_token: str | None = None) -> Any:
        if not self.configured and path not in ("/auth/login", "/me"):
            raise XnetUnavailable("La liaison au panneau VPN n'est pas configuree.")
        if external_token is not None:
            token = external_token
        elif path == "/auth/login":
            token = None
        else:
            token = self._login()
        headers = {"Accept": "application/json", "Content-Type": "application/json"}
        if token:
            headers["Authorization"] = "Bearer " + token'''

if old_request not in s:
    print('OLD_REQUEST NOT FOUND - trying fallback')
    # Afficher la zone autour pour debug
    idx = s.find('def _request(self, method')
    if idx >= 0:
        print(repr(s[idx:idx+400]))
else:
    s = s.replace(old_request, new_request, 1)

# 2. Remplacer _verify_reseller_with_panel
old_verify = '''def _verify_reseller_with_panel(username: str, password: str) -> dict | None:
    """Verifie les identifiants auprès du panel X-NET. Retourne les infos du compte si succès, sinon None."""
    if not XNET.configured_for_auth:
        return None
    auth_paths = [PANEL_AUTH_PATH] if PANEL_AUTH_PATH else []
    for extra in ("/auth/login", "/api/auth/login", "/login", "/api/login"):
        if extra not in auth_paths:
            auth_paths.append(extra)
    token = None
    for path in auth_paths:
        try:
            response = XNET._request("POST", path, {"username": username, "password": password}, retry=False)
        except XnetUnavailable:
            continue
        if isinstance(response, dict) and response.get("token"):
            token = str(response["token"])
            break
    if not token:
        return None
    me_paths = ["/me", "/api/me", "/user/me", "/api/user/me"]
    me = None
    for path in me_paths:
        try:
            me = XNET._request("GET", path, token=token, retry=False)
        except XnetUnavailable:
            continue
        if isinstance(me, dict):
            break
    if not isinstance(me, dict):
        return None
    role = str(me.get("role", "")).strip().lower()
    if role not in ("reseller", "agent", "admin"):
        return None
    return {"id": me.get("id"), "username": username, "role": role}'''

new_verify = '''def _verify_reseller_with_panel(username: str, password: str) -> dict | None:
    """Verifie les identifiants auprès du panel X-NET. Retourne les infos du compte si succès, sinon None."""
    if not XNET.configured_for_auth:
        return None
    auth_paths = [PANEL_AUTH_PATH] if PANEL_AUTH_PATH else []
    for extra in ("/auth/login", "/api/auth/login", "/login", "/api/login"):
        if extra not in auth_paths:
            auth_paths.append(extra)
    token = None
    for path in auth_paths:
        try:
            response = XNET._request("POST", path, {"username": username, "password": password}, retry=False)
        except XnetUnavailable:
            continue
        if isinstance(response, dict) and response.get("token"):
            token = str(response["token"])
            break
    if not token:
        return None
    me_paths = ["/me", "/api/me", "/user/me", "/api/user/me"]
    me = None
    for path in me_paths:
        try:
            me = XNET._request("GET", path, external_token=token, retry=False)
        except XnetUnavailable:
            continue
        if isinstance(me, dict):
            break
    if not isinstance(me, dict):
        return None
    role = str(me.get("role", "")).strip().lower()
    if role not in ("reseller", "agent", "admin"):
        return None
    return {"id": me.get("id"), "username": username, "role": role}'''

if old_verify not in s:
    print('OLD_VERIFY NOT FOUND')
else:
    s = s.replace(old_verify, new_verify, 1)

p.write_text(s, encoding='utf-8')
print('DONE')
