import 'package:flutter/material.dart';
import '../models/quote.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';

enum _QuoteStatus { loading, success, error }

class QuoteBanner extends StatefulWidget {
  const QuoteBanner({super.key});

  @override
  State<QuoteBanner> createState() => _QuoteBannerState();
}

class _QuoteBannerState extends State<QuoteBanner> {
  final ApiService _apiService = ApiService();

  _QuoteStatus _status = _QuoteStatus.loading;
  Quote? _quote;
  final String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadQuote();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _loadQuote() async {
    setState(() => _status = _QuoteStatus.loading);
    try {
      final quote = await _apiService.fetchRandomQuote();
      setState(() {
        _quote = quote;
        _status = _QuoteStatus.success;
      });
    } catch (e) {
      // setState(() {
      //   _errorMessage = e.toString().replaceFirst('Exception: ', '');
      //   _status = _QuoteStatus.error;
      // });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(20, 14, 20, 6),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        child: _buildContent(),
      ),
    );
  }

  Widget _buildContent() {
    switch (_status) {
      case _QuoteStatus.loading:
        return const Row(
          key: ValueKey('loading'),
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.accent,
              ),
            ),
            SizedBox(width: 12),
            Text(
              'Đang tải trích dẫn...',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
          ],
        );

      case _QuoteStatus.error:
        return Row(
          key: const ValueKey('error'),
          children: [
            const Icon(Icons.cloud_off_rounded,
                color: AppColors.textTertiary, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                _errorMessage,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 12.5),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.refresh_rounded,
                  color: AppColors.accent, size: 18),
              onPressed: _loadQuote,
              splashRadius: 18,
            ),
          ],
        );

      case _QuoteStatus.success:
        return Column(
          key: const ValueKey('success'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 3,
                  height: 12,
                  color: AppColors.accent,
                ),
                const SizedBox(width: 8),
                const Text(
                  'TRÍCH DẪN HÔM NAY',
                  style: TextStyle(
                    color: AppColors.accent,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                  ),
                ),
                const Spacer(),
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: _loadQuote,
                  child: const Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(Icons.refresh_rounded,
                        color: AppColors.textTertiary, size: 17),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              _quote!.quote,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14.5,
                height: 1.45,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _quote!.author,
              style: const TextStyle(
                color: AppColors.textTertiary,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        );
    }
  }
}
