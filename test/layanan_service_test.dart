// Unit test LayananService dan LayananProvider dengan MockClient
// (bukan jaringan asli).
import 'package:flutter_test/flutter_test.dart';
import 'package:isihlaundry_3008/providers/layanan_provider.dart';
import 'package:isihlaundry_3008/services/layanan_service.dart';

import 'fakes.dart';

void main() {
  group('LayananService', () {
    test('status 200: JSON diubah menjadi Katalog', () async {
      final service = LayananService(client: okClient());
      final katalog = await service.fetchKatalog();
      expect(katalog.layanan.map((l) => l.nama),
          ['Cuci Setrika', 'Cuci Sepatu', 'Karpet']);
      expect(katalog.layanan.last.satuan, 'm²'); // UTF-8 terbaca benar
    });

    test('status 500 dilempar sebagai LayananServiceException', () async {
      final service = LayananService(client: errorClient(status: 500));
      expect(
        service.fetchKatalog(),
        throwsA(isA<LayananServiceException>()
            .having((e) => e.message, 'message', contains('500'))),
      );
    });

    test('tanpa internet: pesan yang dimengerti pengguna', () async {
      final service = LayananService(client: errorClient());
      expect(
        service.fetchKatalog(),
        throwsA(isA<LayananServiceException>().having(
            (e) => e.message, 'message', 'Tidak ada koneksi internet.')),
      );
    });
  });

  group('LayananProvider', () {
    test('berhasil: status data dan daftar terisi', () async {
      final provider = LayananProvider(LayananService(client: okClient()));
      expect(provider.status, MuatStatus.loading);

      await provider.muat();
      expect(provider.status, MuatStatus.data);
      expect(provider.layanan, hasLength(3));
      expect(provider.durasi, hasLength(2));
    });

    test('gagal: status error dengan pesan', () async {
      final provider = LayananProvider(LayananService(client: errorClient()));
      await provider.muat();
      expect(provider.status, MuatStatus.error);
      expect(provider.errorMessage, 'Tidak ada koneksi internet.');
    });

    test('pencarian tanpa hasil: status kosong', () async {
      final provider = LayananProvider(
        LayananService(client: okClient()),
        jedaCari: Duration.zero,
      );
      await provider.muat();

      provider.cari('sepatu');
      await Future<void>.delayed(Duration.zero); // tunggu debounce
      expect(provider.layanan.single.nama, 'Cuci Sepatu');

      provider.cari('tidak ada');
      await Future<void>.delayed(Duration.zero);
      expect(provider.status, MuatStatus.kosong);
      expect(provider.kosongDariServer, isFalse);
    });

    test('filter kelompok', () async {
      final provider = LayananProvider(LayananService(client: okClient()));
      await provider.muat();
      provider.pilihKelompok('Kiloan');
      expect(provider.layanan.map((l) => l.nama), ['Cuci Setrika']);
      provider.resetFilter();
      expect(provider.layanan, hasLength(3));
    });
  });
}
