import 'package:flutter/material.dart';
import 'package:isihlaundry_3008/models/layanan.dart';
import 'package:isihlaundry_3008/providers/layanan_provider.dart';
import 'package:isihlaundry_3008/providers/settings_provider.dart';
import 'package:isihlaundry_3008/widgets/layanan_card.dart';
import 'package:isihlaundry_3008/widgets/state_views.dart';
import 'package:provider/provider.dart';

/// Tab Layanan: daftar layanan dari REST API dalam grid atau list.
class LayananPage extends StatefulWidget {
  const LayananPage({super.key});

  @override
  State<LayananPage> createState() => _LayananPageState();
}

class _LayananPageState extends State<LayananPage> {
  final _cariController = TextEditingController();

  @override
  void dispose() {
    _cariController.dispose();
    super.dispose();
  }

  void _resetFilter() {
    _cariController.clear();
    context.read<LayananProvider>().resetFilter();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LayananProvider>();
    final settings = context.watch<SettingsProvider>();
    final isGrid = settings.isGrid;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset('assets/images/logo.png', height: 32),
            const SizedBox(width: 8),
            const Flexible(
              child: Text('Isih Laundry', overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: isGrid ? 'Tampilan list' : 'Tampilan grid',
            icon: Icon(isGrid ? Icons.view_list : Icons.grid_view),
            // tidak perlu setState: setGrid memanggil notifyListeners
            onPressed: () =>
                context.read<SettingsProvider>().setGrid(!isGrid),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
            child: TextField(
              controller: _cariController,
              // debounce ada di provider: query dipakai setelah berhenti mengetik
              onChanged: (teks) {
                setState(() {});
                context.read<LayananProvider>().cari(teks);
              },
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Cari layanan, misalnya sepatu',
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(28)),
                ),
                isDense: true,
                suffixIcon: _cariController.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Hapus pencarian',
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _cariController.clear();
                          setState(() {});
                          context.read<LayananProvider>().cari('');
                        },
                      ),
              ),
            ),
          ),
          if (provider.daftarKelompok.isNotEmpty) _buildKelompok(provider),
          Expanded(child: _buildIsi(provider, isGrid)),
        ],
      ),
    );
  }

  /// Chip filter kelompok. ListView horizontal wajib diberi tinggi.
  Widget _buildKelompok(LayananProvider provider) {
    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        children: [
          for (final kelompok in <String?>[null, ...provider.daftarKelompok])
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Center(
                child: ChoiceChip(
                  label: Text(kelompok ?? 'Semua'),
                  selected: provider.kelompok == kelompok,
                  onSelected: (_) =>
                      context.read<LayananProvider>().pilihKelompok(kelompok),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Empat keadaan data: loading, error, kosong, dan data.
  Widget _buildIsi(LayananProvider provider, bool isGrid) {
    switch (provider.status) {
      case MuatStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case MuatStatus.error:
        return ErrorView(
          message: provider.errorMessage ?? 'Terjadi kesalahan.',
          onRetry: provider.muat,
        );
      case MuatStatus.kosong:
        return RefreshIndicator(
          onRefresh: () => provider.muat(refresh: true),
          // ListView agar empty state tetap bisa ditarik untuk refresh
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              const SizedBox(height: 48),
              provider.kosongDariServer
                  ? const EmptyView(
                      icon: Icons.inbox_outlined,
                      title: 'Belum ada layanan',
                      message: 'Server belum mengirim daftar layanan.',
                    )
                  : EmptyView(
                      icon: Icons.search_off,
                      title: 'Layanan tidak ditemukan',
                      message: 'Coba kata kunci atau kelompok lain.',
                      action: OutlinedButton(
                        onPressed: _resetFilter,
                        child: const Text('Tampilkan semua layanan'),
                      ),
                    ),
            ],
          ),
        );
      case MuatStatus.data:
        final layanan = provider.layanan;
        return RefreshIndicator(
          // Gesture pull-to-refresh: ambil ulang data dari API
          onRefresh: () => provider.muat(refresh: true),
          child: isGrid ? _buildGrid(layanan) : _buildList(layanan),
        );
    }
  }

  Widget _buildList(List<Layanan> layanan) {
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 16),
      itemCount: layanan.length,
      itemBuilder: (context, index) => LayananTile(layanan: layanan[index]),
    );
  }

  Widget _buildGrid(List<Layanan> layanan) {
    // LayoutBuilder: jumlah kolom menyesuaikan lebar layar (HP/tablet)
    return LayoutBuilder(
      builder: (context, constraints) {
        final kolom = (constraints.maxWidth / 190).floor().clamp(2, 5);
        return GridView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(12),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: kolom,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.82, // lebar : tinggi
          ),
          itemCount: layanan.length,
          itemBuilder: (context, index) =>
              LayananGridCard(layanan: layanan[index]),
        );
      },
    );
  }
}
