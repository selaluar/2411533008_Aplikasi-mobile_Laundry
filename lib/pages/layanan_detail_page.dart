import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:isihlaundry_3008/models/layanan.dart';
import 'package:isihlaundry_3008/models/pesanan.dart';
import 'package:isihlaundry_3008/providers/layanan_provider.dart';
import 'package:isihlaundry_3008/providers/pesanan_provider.dart';
import 'package:isihlaundry_3008/providers/settings_provider.dart';
import 'package:isihlaundry_3008/utils/format.dart';
import 'package:isihlaundry_3008/widgets/layanan_hero.dart';
import 'package:isihlaundry_3008/widgets/layanan_image.dart';
import 'package:provider/provider.dart';

/// Detail satu layanan dan form membuat pesanan.
/// Layanan dikirim dari halaman daftar lewat constructor.
class LayananDetailPage extends StatefulWidget {
  const LayananDetailPage({super.key, required this.layanan});

  final Layanan layanan;

  @override
  State<LayananDetailPage> createState() => _LayananDetailPageState();
}

class _LayananDetailPageState extends State<LayananDetailPage> {
  // Dipakai bila API tidak mengirim daftar durasi
  static const _durasiCadangan = [
    Durasi(id: 'reguler', nama: 'Reguler', jam: 48, biayaTambah: 0),
  ];

  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _hpController = TextEditingController();
  final _jumlahController = TextEditingController(text: '1');
  final _catatanController = TextEditingController();

  late String _durasiId;
  bool _lunas = true; // pilihan pembayaran: Lunas atau Bayar nanti
  bool _menyimpan = false;

  Layanan get layanan => widget.layanan;

  @override
  void initState() {
    super.initState();
    // Pilihan durasi awal diambil dari pengaturan (shared_preferences)
    _durasiId = context.read<SettingsProvider>().durasiBawaan;
  }

  @override
  void dispose() {
    _namaController.dispose();
    _hpController.dispose();
    _jumlahController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  double get _jumlah => parseAngka(_jumlahController.text) ?? 0;

  Durasi _durasiTerpilih(List<Durasi> daftar) {
    return daftar.firstWhere((d) => d.id == _durasiId,
        orElse: () => daftar.first);
  }

  void _ubahJumlah(double selisih) {
    final baru = (_jumlah + selisih).clamp(0, 999).toDouble();
    setState(() => _jumlahController.text = angka(baru));
  }

  String? _validasiJumlah(String? value) {
    final nilai = parseAngka(value ?? '');
    if (nilai == null) return 'Isi jumlah dengan angka';
    if (nilai <= 0) return 'Jumlah harus lebih dari 0';
    if (nilai > 999) return 'Jumlah terlalu besar';
    if (!layanan.bolehDesimal && nilai != nilai.roundToDouble()) {
      return 'Jumlah ${layanan.satuan} harus bilangan bulat';
    }
    return null;
  }

  String? _validasiHp(String? value) {
    final hp = (value ?? '').replaceAll(RegExp(r'[\s-]'), '');
    if (hp.isEmpty) return null; // nomor HP boleh kosong
    if (!RegExp(r'^(\+62|62|0)8\d{7,11}$').hasMatch(hp)) {
      return 'Contoh nomor yang benar: 081234567890';
    }
    return null;
  }

  Future<void> _simpan(Durasi durasi) async {
    if (!_formKey.currentState!.validate()) return;
    // Diambil sebelum await agar context tidak dipakai setelah await
    final pesananProvider = context.read<PesananProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    setState(() => _menyimpan = true);
    final pesanan = Pesanan.baru(
      layanan: layanan,
      durasi: durasi,
      jumlah: _jumlah,
      namaPelanggan: _namaController.text.trim(),
      noHp: _hpController.text.replaceAll(RegExp(r'[\s-]'), ''),
      catatan: _catatanController.text.trim(),
      lunas: _lunas,
    );
    try {
      await pesananProvider.tambah(pesanan); // tersimpan di SQLite
    } catch (e) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Pesanan gagal disimpan. Coba lagi.')),
      );
      if (mounted) setState(() => _menyimpan = false);
      return;
    }

    messenger.showSnackBar(
      SnackBar(
        content: Text(
            'Pesanan ${pesanan.namaPelanggan} tersimpan (${rupiah(pesanan.total)})'),
      ),
    );
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final daftarDurasi = context.watch<LayananProvider>().durasi;
    final durasiList = daftarDurasi.isEmpty ? _durasiCadangan : daftarDurasi;
    final durasi = _durasiTerpilih(durasiList);
    final total = Pesanan.hitungTotal(layanan.harga, durasi.biayaTambah, _jumlah);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 240,
            title: Text(layanan.nama),
            flexibleSpace: FlexibleSpaceBar(
              background: LayananHero(
                layananId: layanan.id,
                child: LayananImage(
                  url: layanan.gambar,
                  semanticLabel: 'Gambar ${layanan.nama}',
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Form(
              key: _formKey,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(layanan.kelompok,
                        style: theme.textTheme.labelLarge
                            ?.copyWith(color: theme.colorScheme.primary)),
                    Text(layanan.nama, style: theme.textTheme.headlineSmall),
                    const SizedBox(height: 4),
                    Text('${rupiah(layanan.harga)} per ${layanan.satuan}',
                        style: theme.textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Text(layanan.deskripsi),
                    if (layanan.tips.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      for (final tip in layanan.tips)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.lightbulb_outline,
                                  size: 18, color: theme.colorScheme.primary),
                              const SizedBox(width: 6),
                              Expanded(child: Text(tip)),
                            ],
                          ),
                        ),
                    ],
                    const Divider(height: 32),
                    Text('Lama pengerjaan', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        for (final d in durasiList)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: _DurasiOption(
                                durasi: d,
                                dipilih: d.id == durasi.id,
                                onTap: () => setState(() => _durasiId = d.id),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text('Data pesanan', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _namaController,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Nama pelanggan',
                        prefixIcon: Icon(Icons.person_outline),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) => (value ?? '').trim().length < 2
                          ? 'Nama pelanggan wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _hpController,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Nomor HP (opsional)',
                        prefixIcon: Icon(Icons.phone_outlined),
                        border: OutlineInputBorder(),
                      ),
                      validator: _validasiHp,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        IconButton.filledTonal(
                          tooltip: 'Kurangi jumlah',
                          onPressed: () =>
                              _ubahJumlah(layanan.bolehDesimal ? -0.5 : -1),
                          icon: const Icon(Icons.remove),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextFormField(
                            controller: _jumlahController,
                            textAlign: TextAlign.center,
                            keyboardType: TextInputType.numberWithOptions(
                                decimal: layanan.bolehDesimal),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                  RegExp(r'[0-9.,]')),
                            ],
                            decoration: InputDecoration(
                              labelText: 'Jumlah (${layanan.satuan})',
                              border: const OutlineInputBorder(),
                            ),
                            validator: _validasiJumlah,
                            // setState agar total ikut berubah
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filledTonal(
                          tooltip: 'Tambah jumlah',
                          onPressed: () =>
                              _ubahJumlah(layanan.bolehDesimal ? 0.5 : 1),
                          icon: const Icon(Icons.add),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _catatanController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Catatan (opsional)',
                        hintText: 'Misalnya: jangan pakai pewangi',
                        prefixIcon: Icon(Icons.notes),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text('Pembayaran', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 8),
                    // SegmentedButton: pilih salah satu, Lunas atau Bayar nanti
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<bool>(
                        segments: const [
                          ButtonSegment(
                            value: true,
                            label: Text('Lunas'),
                            icon: Icon(Icons.check_circle_outline),
                          ),
                          ButtonSegment(
                            value: false,
                            label: Text('Bayar nanti'),
                            icon: Icon(Icons.schedule),
                          ),
                        ],
                        selected: {_lunas},
                        onSelectionChanged: (pilihan) =>
                            setState(() => _lunas = pilihan.first),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      // Bilah bawah putih bergaris atas: Total di kiri, tombol simpan di kanan
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          border: Border(
            top: BorderSide(color: theme.colorScheme.outlineVariant),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Total', style: theme.textTheme.bodySmall),
                      // Animasi implicit: angka total berganti dengan efek geser
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        transitionBuilder: (child, animation) => SlideTransition(
                          position: Tween(
                            begin: const Offset(0, 0.5),
                            end: Offset.zero,
                          ).animate(animation),
                          child: FadeTransition(opacity: animation, child: child),
                        ),
                        child: Text(
                          rupiah(total),
                          // key berbeda setiap total berubah -> animasi jalan
                          key: ValueKey(total),
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                FilledButton.icon(
                  onPressed: _menyimpan ? null : () => _simpan(durasi),
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('Simpan pesanan'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Kartu pilihan durasi. AnimatedContainer menganimasikan warna dan
/// tebal border setiap kali pilihan berubah (animasi implicit).
class _DurasiOption extends StatelessWidget {
  const _DurasiOption({
    required this.durasi,
    required this.dipilih,
    required this.onTap,
  });

  final Durasi durasi;
  final bool dipilih;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hari = durasi.jam ~/ 24;
    final tambahan =
        durasi.biayaTambah == 0 ? 'Tanpa biaya tambah' : '+${rupiah(durasi.biayaTambah)}';

    return Semantics(
      button: true,
      selected: dipilih,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: dipilih ? scheme.primaryContainer : scheme.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: dipilih ? scheme.primary : scheme.outlineVariant,
              width: dipilih ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    dipilih ? Icons.check_circle : Icons.circle_outlined,
                    size: 18,
                    color: dipilih ? scheme.primary : scheme.outline,
                  ),
                  const SizedBox(width: 6),
                  Text(durasi.nama,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                ],
              ),
              const SizedBox(height: 4),
              Text('$hari hari', style: const TextStyle(fontSize: 13)),
              Text(tambahan, style: const TextStyle(fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}
