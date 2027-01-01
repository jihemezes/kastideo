import 'package:flutter_test/flutter_test.dart';
import 'package:kastideo/core/tv_setup.dart';

void main() {
  test('adresses classées : Wi-Fi/Ethernet, VPN et données mobiles écartés', () {
    final r = TvSetupServer.rankAddresses([
      (ip: '10.8.0.2', name: 'tun0'),
      (ip: '100.72.1.5', name: 'rmnet_data0'),
      (ip: '192.168.1.179', name: 'wlan0'),
      (ip: '192.168.0.12', name: 'eth0'),
      (ip: '169.254.3.4', name: 'eth1'),
    ]);
    expect(r.map((a) => a.ip), ['192.168.1.179', '192.168.0.12']);
  });

  test('si tout est écarté, on garde quand même une adresse', () {
    final r = TvSetupServer.rankAddresses([(ip: '10.8.0.2', name: 'tun0')]);
    expect(r.single.ip, '10.8.0.2');
  });
}
