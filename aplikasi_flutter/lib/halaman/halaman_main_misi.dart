import 'dart:async';

import 'package:flutter/material.dart';

import '../data/layanan_api.dart';
import '../model/pengguna_aktif.dart';
import 'halaman_hasil.dart';

class HalamanMainMisi extends StatefulWidget {
  const HalamanMainMisi({
    super.key,
    required this.misi,
    this.daftarMisi = const [],
    this.indexMisi = 0,
  });

  final Map<String, dynamic> misi;
  final List<dynamic> daftarMisi;
  final int indexMisi;

  @override
  State<HalamanMainMisi> createState() => _HalamanMainMisiState();
}

class _HalamanMainMisiState extends State<HalamanMainMisi> {
  final Set<int> _pilihan = {};
  late List<dynamic> _urutan;
  late int _sisaDetik;
  Timer? _timer;
  bool _mengirim = false;
  int? _attemptId;
  String? _error;

  bool get _misiUrutan => widget.misi['tipe_misi'] == 'urutan';

  @override
  void initState() {
    super.initState();
    _urutan = List<dynamic>.from(widget.misi['opsi']);
    _sisaDetik = widget.misi['timer'];
    _mulai();
  }

  Future<void> _mulai() async {
    try {
      final id = await LayananApi().mulaiMisi(widget.misi['id']);
      if (!mounted) return;
      setState(() { _attemptId = id; _error = null; });
    } catch (_) {
      if (mounted) setState(() => _error = 'Misi belum bisa dimulai. Periksa koneksi.');
      return;
    }
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_sisaDetik <= 0) {
        _timer?.cancel();
        _kirimJawaban();
      } else if (mounted) {
        setState(() => _sisaDetik--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _kirimJawaban() async {
    if (_mengirim || _attemptId == null) {
      return;
    }
    setState(() => _mengirim = true);
    final jawaban = _misiUrutan
        ? _urutan.map<int>((opsi) => opsi['id'] as int).toList()
        : _pilihan.toList();
    try {
      final hasil = await LayananApi().submitJawaban(
        userId: PenggunaAktif.id,
        missionId: widget.misi['id'],
        attemptId: _attemptId!,
        jawaban: jawaban,
        waktuPengerjaan: (widget.misi['timer'] as int) - _sisaDetik,
      );
      if (!mounted) {
        return;
      }
      _timer?.cancel();
      _tampilkanHasilSingkat(hasil);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) {
        setState(() => _mengirim = false);
      }
    }
  }

  Future<void> _tampilkanHasilSingkat(Map<String, dynamic> hasil) async {
    final benar = hasil['is_correct'] == true;
    final adaBerikutnya = widget.indexMisi + 1 < widget.daftarMisi.length;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        icon: Icon(
          benar ? Icons.check_circle : Icons.cancel,
          color: benar ? Colors.teal : Colors.orange,
          size: 54,
        ),
        title: Text(benar ? 'Benar!' : 'Belum tepat'),
        content: Text(
          'Skor misi: ${hasil['nilai']['total_score']}\n${adaBerikutnya ? 'Lanjut ke pertanyaan berikutnya.' : 'Semua pertanyaan level ini selesai.'}',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: Text(adaBerikutnya ? 'Lanjut' : 'Lihat Hasil'),
          ),
        ],
      ),
    );

    if (!mounted) {
      return;
    }
    if (!adaBerikutnya) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => HalamanHasil(hasil: hasil)),
      );
      return;
    }

    final misiBerikutnya = widget.daftarMisi[widget.indexMisi + 1];
    try {
      final detail = await LayananApi().mission(misiBerikutnya['id']);
      if (!mounted) {
        return;
      }
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => HalamanMainMisi(
            misi: detail,
            daftarMisi: widget.daftarMisi,
            indexMisi: widget.indexMisi + 1,
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_attemptId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Menyiapkan misi')),
        body: Center(child: _error == null
            ? const CircularProgressIndicator()
            : TextButton(onPressed: _mulai, child: Text('$_error Coba lagi'))),
      );
    }
    final timer = widget.misi['timer'] as int;
    final progress = timer <= 0 ? 0.0 : _sisaDetik / timer;
    return Scaffold(
      appBar: AppBar(title: Text(widget.misi['nama_misi'])),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(18),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (widget.daftarMisi.isNotEmpty)
                      Text(
                        'Pertanyaan ${widget.indexMisi + 1} dari ${widget.daftarMisi.length}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: Color(0xFFB94919),
                        ),
                      ),
                    const SizedBox(height: 6),
                    Text(
                      'Timer: $_sisaDetik detik',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    LinearProgressIndicator(
                      value: progress.clamp(0, 1),
                      minHeight: 10,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _misiUrutan
                          ? 'Geser kartu untuk menyusun urutan benar.'
                          : 'Pilih semua opsi yang benar.',
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(child: _misiUrutan ? _daftarUrutan() : _daftarPilihan()),
          Padding(
            padding: const EdgeInsets.all(18),
            child: FilledButton.icon(
              onPressed: _mengirim ? null : _kirimJawaban,
              icon: const Icon(Icons.send),
              label: Text(_mengirim ? 'Mengirim...' : 'Submit & Lanjut'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _daftarPilihan() {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      children: List.generate(widget.misi['opsi'].length, (index) {
        final opsi = widget.misi['opsi'][index];
        return Card(
          child: CheckboxListTile(
            title: Text(opsi['nama_opsi']),
            value: _pilihan.contains(opsi['id']),
            onChanged: (terpilih) {
              setState(() {
                terpilih == true
                    ? _pilihan.add(opsi['id'])
                    : _pilihan.remove(opsi['id']);
              });
            },
          ),
        );
      }),
    );
  }

  Widget _daftarUrutan() {
    return ReorderableListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      itemCount: _urutan.length,
      onReorderItem: (lama, baru) {
        setState(() {
          final item = _urutan.removeAt(lama);
          _urutan.insert(baru, item);
        });
      },
      itemBuilder: (context, index) {
        final opsi = _urutan[index];
        return Card(
          key: ValueKey(opsi['id']),
          child: ListTile(
            leading: CircleAvatar(child: Text('${index + 1}')),
            title: Text(opsi['nama_opsi']),
            trailing: const Icon(Icons.drag_handle),
          ),
        );
      },
    );
  }
}
