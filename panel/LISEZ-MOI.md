# Panel X-NET : à lire avant l'analyse

Le VPS ne contient PAS le code source du panel : `xnet-server` est un programme compilé (Go) et
`dist/` une interface compilée. Le panel ne se modifie donc pas ; l'API Zéphyr l'appelle en HTTP.

## Appels vérifiés sur un banc d'essai (xnet-server 1.4.7), préfixe `/api`
- POST /auth/login {username,password} -> {token,username,role} ; ensuite `Authorization: Bearer <token>`
- GET /auth/me -> {id,username,role}  (role : "Super Admin" ou "Reseller / Agent")
- GET /admins -> liste avec user, role, maxTrafficLimitBytes, allocatedTrafficBytes, remainingTrafficBytes
- POST /admins {user,pass,role,maxSubscriptionsLimit,maxTrafficLimitBytes,allowedInbounds,canDeleteOwnAccounts}
- GET /inbounds -> entrées, chacune avec `clients`
- POST /inbounds/{entrée}/clients {username,status,trafficLimitBytes,expireDate,deviceLimit,maxConnections,
  autoDisableOnTrafficExhaust,autoDisableOnExpiration}
- PUT /inbounds/{entrée}/clients/{id} (objet client complet) ; DELETE sur la même adresse
- POST /inbounds/{entrée}/clients/{id}/renew {expireDate,status:"active",resetTraffic:false}
- GET /traffic/singbox/clients/{id}/devices -> {deviceCount} ; POST /traffic/singbox/clients/{id}/kick
- GET /online-users ; GET /core/apply-status -> {running,pending}

## Comportements observés
- Un client créé par l'API a les deux coupures automatiques désactivées : les activer.
- Une désactivation met quelques secondes à couper ; la consommation est relevée par intervalles.
- Les comptes `_xnet_guard_*` sont techniques : ne pas les afficher.
- Les messages d'erreur du panel sont en persan : se fier au code HTTP et au champ `code`.
