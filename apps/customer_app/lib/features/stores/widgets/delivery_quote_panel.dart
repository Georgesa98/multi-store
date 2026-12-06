import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/api/error_messages.dart';
import '../../../core/utils/money.dart';
import '../../addresses/repositories/address_repository.dart';
import '../../auth/controllers/session_controller.dart';
import '../models/delivery_quote.dart';
import '../repositories/store_repository.dart';

/// حساب رسوم التوصيل لعنوان (إحداثيات) داخل تغطية المتجر.
class DeliveryQuotePanel extends StatefulWidget {
  const DeliveryQuotePanel({
    super.key,
    required this.storeSlug,
    required this.currencyCode,
  });

  final String storeSlug;
  final String currencyCode;

  @override
  State<DeliveryQuotePanel> createState() => _DeliveryQuotePanelState();
}

class _DeliveryQuotePanelState extends State<DeliveryQuotePanel> {
  final _latController = TextEditingController(text: '33.510000');
  final _lngController = TextEditingController(text: '36.290000');

  DeliveryQuote? _quote;
  String? _error;
  bool _loading = false;

  String get _currencyLabel => currencyLabel(widget.currencyCode);

  @override
  void dispose() {
    _latController.dispose();
    _lngController.dispose();
    super.dispose();
  }

  Future<void> _useDefaultAddress() async {
    final session = Get.find<SessionController>();
    if (!session.isSignedIn) {
      setState(() => _error = 'سجّل الدخول أو أدخل الإحداثيات يدوياً.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await Get.find<AddressRepository>().list();
      final addresses = page.results;
      final pick = addresses.where((a) => a.isDefault).firstOrNull ??
          (addresses.isNotEmpty ? addresses.first : null);
      if (pick == null || !pick.hasCoordinates) {
        setState(() => _error = 'أضف عنواناً بإحداثيات من «عناوين التوصيل».');
        return;
      }
      _latController.text = pick.lat!;
      _lngController.text = pick.lng!;
      await _quoteNow();
    } catch (exception) {
      setState(() => _error = describeApiError(exception));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _quoteNow() async {
    setState(() {
      _loading = true;
      _error = null;
      _quote = null;
    });
    try {
      final quote = await Get.find<StoreRepository>().deliveryQuote(
        widget.storeSlug,
        lat: _latController.text.trim(),
        lng: _lngController.text.trim(),
      );
      setState(() => _quote = quote);
    } catch (exception) {
      setState(() => _error = describeApiError(exception));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'تقدير التوصيل',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _latController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                      signed: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'خط العرض',
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _lngController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                      signed: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'خط الطول',
                      isDense: true,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _loading ? null : _useDefaultAddress,
                    icon: const Icon(Icons.home_outlined, size: 18),
                    label: const Text('عنواني الافتراضي'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton(
                    onPressed: _loading ? null : _quoteNow,
                    child: _loading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('احسب'),
                  ),
                ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(
                _error!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
            if (_quote != null) ...[
              const SizedBox(height: 12),
              _QuoteResult(quote: _quote!, currency: _currencyLabel),
            ],
          ],
        ),
      ),
    );
  }
}

class _QuoteResult extends StatelessWidget {
  const _QuoteResult({required this.quote, required this.currency});

  final DeliveryQuote quote;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${quote.companyName} · ${quote.zoneName}',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'الرسوم: ${formatMoney(quote.fee, currency: currency)}',
          ),
          Text(
            'الحد الأدنى للطلب: ${formatMoney(quote.minOrderTotal, currency: currency)}',
          ),
          Text('الوقت التقريبي: ${quote.etaMinutes} دقيقة'),
        ],
      ),
    );
  }
}