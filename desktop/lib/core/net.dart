import 'dart:io';

/// Option « Forcer IPv4 » : certains fournisseurs répondent par une erreur (HTTP 520…) quand on les joint en IPv6
/// (réseau mobile, certaines box), alors que tout fonctionne en IPv4. Avec l'option, les connexions vers les
/// fournisseurs n'utilisent que des adresses IPv4 ; le chiffrement et le nom du site (SNI) restent normaux.
class Net {
  static bool forceIPv4 = false;

  /// Client HTTP pour joindre un fournisseur (listes, relais, téléchargements, enregistrements, guide).
  static HttpClient client() {
    final client = HttpClient();
    if (forceIPv4) {
      client.connectionFactory = (Uri uri, String? proxyHost, int? proxyPort) async {
        final host = proxyHost ?? uri.host;
        final port = proxyPort ?? (uri.hasPort ? uri.port : (uri.scheme == 'https' ? 443 : 80));
        List<InternetAddress> addresses;
        try {
          addresses = await InternetAddress.lookup(host, type: InternetAddressType.IPv4);
        } on SocketException {
          addresses = const [];
        }
        // Pas d'adresse IPv4 pour ce nom : on laisse la connexion normale plutôt que d'échouer.
        if (addresses.isEmpty) return Socket.startConnect(host, port);
        return Socket.startConnect(addresses.first, port);
      };
    }
    return client;
  }
}
