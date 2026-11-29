import 'dart:io';

/// Retrouve l'adresse MAC de CE téléphone à partir de son adresse IPv6
/// locale (fe80::…ff:fe…), qui est fabriquée à partir de la MAC.
/// Sert à ne jamais proposer de bloquer son propre téléphone.
Future<Set<String>> ownMacs() async {
  final result = <String>{};
  try {
    final ifaces = await NetworkInterface.list(
      type: InternetAddressType.IPv6,
      includeLinkLocal: true,
      includeLoopback: false,
    );
    for (final i in ifaces) {
      for (final a in i.addresses) {
        final mac = macFromLinkLocal(a.address);
        if (mac != null) result.add(mac);
      }
    }
  } catch (_) {}
  return result;
}

/// fe80::80a5:68ff:feb5:4710  ->  82:A5:68:B5:47:10
String? macFromLinkLocal(String ipv6) {
  final ip = ipv6.split('%').first.toLowerCase();
  if (!ip.startsWith('fe80')) return null;
  final parts = ip.split('::').last.split(':');
  if (parts.length < 4) return null;
  final last4 = parts.sublist(parts.length - 4).map((p) => p.padLeft(4, '0')).join();
  if (last4.length != 16 || last4.substring(6, 10) != 'fffe') return null;
  final b = <int>[];
  for (var i = 0; i < 16; i += 2) {
    b.add(int.parse(last4.substring(i, i + 2), radix: 16));
  }
  final mac = [b[0] ^ 0x02, b[1], b[2], b[5], b[6], b[7]];
  return mac.map((x) => x.toRadixString(16).padLeft(2, '0').toUpperCase()).join(':');
}
