# Configuration Zéphyr — numéros, WhatsApp et liens

Les coordonnées publiques ne sont pas des secrets. Elles sont injectées au build Android avec `--dart-define`. Ne mets jamais de mot de passe, jeton d'administration, clé X-Net ou configuration VPN dans ces variables.

## Variables disponibles

| Variable | Valeur attendue | Utilisation |
|---|---|---|
| `ZEPHYR_API_BASE_URL` | URL HTTPS de l'API, sans `/` final | API d'activation et espaces professionnels |
| `ZEPHYR_SUPPORT_WHATSAPP` | numéro international, chiffres seuls (ex. `2376XXXXXXXX`), ou URL `https://wa.me/...` | Contact WhatsApp du support |
| `ZEPHYR_SUPPORT_PHONE` | numéro international au format `+237...` | Bouton Appeler |
| `ZEPHYR_WHATSAPP_GROUP` | URL d'invitation `https://chat.whatsapp.com/...` | Groupe communautaire |
| `ZEPHYR_TELEGRAM_GROUP` | URL `https://t.me/...` | Groupe Telegram |
| `ZEPHYR_IPHONE_PORTAL_URL` | URL HTTPS de la page iPhone | Lien remis aux utilisateurs iPhone |
| `ZEPHYR_PUBLIC_WEBSITE` | URL HTTPS | Site public |

Exemple PowerShell (remplacer les valeurs par les coordonnées officielles avant de compiler) :

```powershell
flutter build apk --release `
  --dart-define=ZEPHYR_API_BASE_URL=https://zephyr.spectrezones.top `
  --dart-define=ZEPHYR_SUPPORT_WHATSAPP=2376XXXXXXXX `
  --dart-define=ZEPHYR_SUPPORT_PHONE=+2376XXXXXXXX `
  --dart-define=ZEPHYR_WHATSAPP_GROUP=https://chat.whatsapp.com/LIEN_INVITATION `
  --dart-define=ZEPHYR_IPHONE_PORTAL_URL=https://zephyr.spectrezones.top/iphone
```

Ne laisse pas les valeurs d'exemple dans une version publiée. Les valeurs vides masquent automatiquement les boutons correspondants.

## Numéros de paiement du vendeur

Les numéros Orange Money et MTN MoMo du vendeur ne sont pas des variables globales de l'application. Ils doivent être enregistrés dans les informations de boutique du compte revendeur côté API et affichés au client depuis la réponse serveur. Ne mets pas le numéro personnel d'un revendeur dans `ZEPHYR_SUPPORT_WHATSAPP`. Les champs d'un revendeur sont isolés de ceux des autres revendeurs.

## Notification VPN Android

Le service VPN natif utilise le libellé `Zéphyr` défini dans `android/app/src/main/res/values/strings.xml`. Android affiche cette notification persistante pendant que le tunnel est actif. Elle est distincte des notifications marketing ou annonces de la plateforme, qui nécessitent un service de notification dédié.
