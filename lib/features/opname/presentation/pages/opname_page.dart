import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/core_widgets.dart';
import '../../domain/entities/opname_record.dart';
import '../providers/opname_provider.dart';
import 'opname_form_page.dart';

class OpnamePage extends StatefulWidget {
  const OpnamePage({super.key});

  @override
  State<OpnamePage> createState() => _OpnamePageState();
}

class _OpnamePageState extends State<OpnamePage> {
  static const _filters = <(String, String)>[
    ('semua', 'Semua'),
    ('sesuai', 'Sesuai'),
    ('kurang', 'Kurang'),
    ('lebih', 'Lebih'),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<OpnameProvider>().loadRiwayat();
    });
  }

  Future<void> _openForm() async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const OpnameFormPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<OpnameProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Stock Opname')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openForm,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Input Opname'),
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: _filters.map((entry) {
                final (value, label) = entry;
                final isSelected = provider.selectedStatus == value;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(label),
                    selected: isSelected,
                    onSelected: (_) => provider.loadRiwayat(status: value),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: Builder(
              builder: (context) {
                if (provider.isLoading && provider.records.isEmpty) {
                  return const LoadingView(message: 'Memuat riwayat opname...');
                }

                if (provider.errorMessage != null && provider.records.isEmpty) {
                  return ErrorState(
                    message: provider.errorMessage!,
                    onRetry: () => provider.loadRiwayat(),
                  );
                }

                if (provider.records.isEmpty) {
                  return EmptyState(
                    icon: Icons.fact_check_outlined,
                    title: 'Belum Ada Riwayat Opname',
                    subtitle:
                        'Tekan tombol Input Opname untuk mulai mengecek stok fisik.',
                    actionLabel: 'Input Opname',
                    onAction: _openForm,
                  );
                }

                return RefreshIndicator(
                  onRefresh: () => provider.loadRiwayat(),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                    itemCount: provider.records.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, index) =>
                        _OpnameRecordCard(record: provider.records[index]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _OpnameRecordCard extends StatelessWidget {
  const _OpnameRecordCard({required this.record});

  final OpnameRecord record;

  @override
  Widget build(BuildContext context) {
    final selisihText =
        '${record.selisih > 0 ? '+' : ''}${record.selisih} pcs';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${record.namaBarang} (${record.namaKloter})',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                StatusBadge.fromOpnameStatus(record.status),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'SKU: ${record.sku} • Lokasi: ${record.lokasi.toUpperCase()} • ${AppFormatters.formatTanggal(record.tanggalOpname)}',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  'Sistem: ${record.stokSistem}  |  Fisik: ${record.stokFisik}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Text(
                  'Selisih: $selisihText',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            if (record.catatan != null && record.catatan!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                'Catatan: ${record.catatan}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
