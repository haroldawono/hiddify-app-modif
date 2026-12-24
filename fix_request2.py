import pathlib
p = pathlib.Path('serveur/zephyr_api.py')
s = p.read_text(encoding='utf-8')

# 1. Ajouter external_token a la signature de _request
s = s.replace(
    'def _request(self, method: str, path: str, data: dict | None = None, retry: bool = True) -> Any:',
    'def _request(self, method: str, path: str, data: dict | None = None, retry: bool = True, external_token: str | None = None) -> Any:'
)

# 2. Remplacer la ligne token = self._login() pour utiliser external_token
s = s.replace(
    '        token = self._login() if path != "/auth/login" else None',
    '        if external_token is not None:\n            token = external_token\n        elif path == "/auth/login":\n            token = None\n        else:\n            token = self._login()'
)

# 3. Dans _verify_reseller_with_panel, remplacer token=token par external_token=token pour l'appel GET /me
s = s.replace(
    'me = XNET._request("GET", path, token=token, retry=False)',
    'me = XNET._request("GET", path, external_token=token, retry=False)'
)

p.write_text(s, encoding='utf-8')
print('DONE')
