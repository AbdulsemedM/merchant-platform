import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/localization/app_settings.dart';
import '../../app/session/session_providers.dart';
import '../../core/sales/sales.dart';
import '../../core/utils/money.dart';
import '../../l10n/app_localizations.dart';
import '../admin/admin_common.dart';
import 'receipt.dart';
import 'sales_providers.dart';

/// Hands a receipt to Android's share sheet. Tests replace it.
class ReceiptSharer {
  const ReceiptSharer();

  Future<void> image(Uint8List png, String name) => SharePlus.instance.share(
    ShareParams(files: [XFile.fromData(png, mimeType: 'image/png', name: '$name.png')], fileNameOverrides: ['$name.png']),
  );

  Future<void> text(String text) => SharePlus.instance.share(ShareParams(text: text));
}

final receiptSharerProvider = Provider<ReceiptSharer>((ref) => const ReceiptSharer());

/// A sale made on this phone, again each time it changes.
final localSaleProvider = StreamProvider.autoDispose.family<Sale?, String>((ref, id) => ref.read(salesStoreProvider).watchSale(id));

/// The receipt right after a sale (slice 5 spec §3.1, step 7): the change to
/// give, the receipt, **Share** and **New sale**.
class ReceiptScreen extends ConsumerStatefulWidget {
  const ReceiptScreen({super.key, required this.saleId});

  final String saleId;

  @override
  ConsumerState<ReceiptScreen> createState() => _ReceiptScreenState();
}

class _ReceiptScreenState extends ConsumerState<ReceiptScreen> {
  final _picture = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final sale = ref.watch(localSaleProvider(widget.saleId)).value;
    final business = ref.watch(selectedBusinessProvider);
    if (sale == null || business == null) {
      return Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator()));
    }
    final receipt = Receipt.of(
      sale,
      business: business,
      location: ref.watch(locationsProvider).value?.where((l) => l.id == sale.locationId).firstOrNull?.name ?? '',
      l10n: l10n,
      dates: ref.watch(appSettingsProvider).dateDisplay,
    );
    final change = sale.payments.fold(0, (sum, p) => sum + p.changeSantim);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.saleDone)),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  key: const ValueKey('receipt-share'),
                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                  icon: const Icon(Icons.share_outlined),
                  label: Text(l10n.shareAction),
                  onPressed: () => shareReceipt(context, ref, receipt.text, sale.number, _picture),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  key: const ValueKey('receipt-new-sale'),
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.newSaleAction),
                ),
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (change > 0) ...[
              Text(l10n.payChange, textAlign: TextAlign.center, style: theme.textTheme.titleMedium),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  l10n.moneyAmount(Money.format(change)),
                  key: const ValueKey('receipt-change'),
                  style: theme.textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w800, color: theme.colorScheme.primary),
                ),
              ),
              const SizedBox(height: 16),
            ],
            RepaintBoundary(key: _picture, child: ReceiptView(receipt)),
          ],
        ),
      ),
    );
  }
}

/// Asks for a picture or text, and shares a receipt or a statement: [text],
/// or the boundary with the key [picture], as a file called [name]. Without
/// a [picture] it shares the text at once.
Future<void> shareReceipt(BuildContext context, WidgetRef ref, String text, String name, GlobalKey? picture) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final sharer = ref.read(receiptSharerProvider);
  final asImage = picture == null ? false : await showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            key: const ValueKey('share-image'),
            leading: const Icon(Icons.image_outlined),
            title: Text(l10n.shareImage),
            onTap: () => Navigator.of(context).pop(true),
          ),
          ListTile(
            key: const ValueKey('share-text'),
            leading: const Icon(Icons.notes),
            title: Text(l10n.shareText),
            onTap: () => Navigator.of(context).pop(false),
          ),
        ],
      ),
    ),
  );
  if (asImage == null) return;
  try {
    if (asImage) {
      await sharer.image(await receiptPicture(picture), name);
    } else {
      await sharer.text(text);
    }
  } on Object catch (e, stack) {
    FlutterError.reportError(FlutterErrorDetails(exception: e, stack: stack, library: 'sales'));
    messenger.showSnackBar(SnackBar(content: Text(l10n.shareFailed)));
  }
}

/// The PNG of the boundary with [key], sharp enough to read; a very long
/// receipt is made smaller, as phones can't draw pictures of any height.
Future<Uint8List> receiptPicture(GlobalKey key) async {
  final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image = await boundary.toImage(pixelRatio: math.min(3, 8000 / boundary.size.height));
  try {
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    return bytes!.buffer.asUint8List();
  } finally {
    image.dispose();
  }
}
