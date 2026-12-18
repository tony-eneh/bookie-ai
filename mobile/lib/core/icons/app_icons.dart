import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// The one place that turns stored icon values into real icons.
///
/// Categories store an icon NAME (e.g. `utensils`). Rows created before
/// names were introduced still hold an emoji (e.g. `🍔`), so both are
/// accepted here; anything unknown falls back to a generic category icon.
abstract final class AppIcons {
  static const IconData categoryFallback = Icons.category_outlined;

  static const Map<String, IconData> _categoryByName = {
    'utensils': Icons.restaurant_outlined,
    'shopping-cart': Icons.shopping_cart_outlined,
    'car': Icons.directions_car_outlined,
    'fuel': Icons.local_gas_station_outlined,
    'house': Icons.home_outlined,
    'home': Icons.home_outlined,
    'lightbulb': Icons.lightbulb_outline,
    'wifi': Icons.wifi,
    'globe': Icons.language,
    'smartphone': Icons.smartphone_outlined,
    'heart-pulse': Icons.medical_services_outlined,
    'graduation-cap': Icons.school_outlined,
    'book': Icons.menu_book_outlined,
    'shopping-bag': Icons.shopping_bag_outlined,
    'clapperboard': Icons.movie_outlined,
    'tv': Icons.subscriptions_outlined,
    'piggy-bank': Icons.savings_outlined,
    'credit-card': Icons.credit_card_outlined,
    'gift': Icons.card_giftcard_outlined,
    'users': Icons.family_restroom,
    'briefcase': Icons.business_center_outlined,
    'plane': Icons.flight_outlined,
    'package': Icons.inventory_2_outlined,
    'banknote': Icons.payments_outlined,
    'laptop': Icons.laptop_outlined,
    'building': Icons.business_outlined,
    'hand-heart': Icons.volunteer_activism_outlined,
    'undo': Icons.undo,
    'landmark': Icons.account_balance_outlined,
    'handshake': Icons.handshake_outlined,
    'trending-up': Icons.trending_up,
    'circle-plus': Icons.add_circle_outline,
    'repeat': Icons.swap_horiz,
    'wallet': Icons.account_balance_wallet_outlined,
    'building-2': Icons.account_balance_outlined,
    'coffee': Icons.local_cafe_outlined,
    'dumbbell': Icons.fitness_center_outlined,
    'baby': Icons.child_care_outlined,
    'paw-print': Icons.pets_outlined,
    'shirt': Icons.checkroom_outlined,
    'receipt': Icons.receipt_long_outlined,
  };

  /// Emoji stored by older default categories (and common user picks),
  /// mapped to the icon names above.
  static const Map<String, String> _nameByEmoji = {
    '🍔': 'utensils',
    '🍽': 'utensils',
    '🍕': 'utensils',
    '🛒': 'shopping-cart',
    '🚗': 'car',
    '🚕': 'car',
    '🚌': 'car',
    '⛽': 'fuel',
    '🏠': 'house',
    '🏡': 'house',
    '💡': 'lightbulb',
    '🌐': 'wifi',
    '📱': 'smartphone',
    '🏥': 'heart-pulse',
    '💊': 'heart-pulse',
    '📚': 'graduation-cap',
    '🎓': 'graduation-cap',
    '🛍': 'shopping-bag',
    '🎬': 'clapperboard',
    '🎮': 'clapperboard',
    '📺': 'tv',
    '💰': 'piggy-bank',
    '🐷': 'piggy-bank',
    '💳': 'credit-card',
    '🎁': 'gift',
    '👨‍👩‍👧': 'users',
    '👨‍👩‍👧‍👦': 'users',
    '👪': 'users',
    '💼': 'briefcase',
    '✈': 'plane',
    '📦': 'package',
    '💵': 'banknote',
    '💸': 'banknote',
    '💻': 'laptop',
    '🏢': 'building',
    '🎀': 'hand-heart',
    '↩': 'undo',
    '🏦': 'landmark',
    '🤝': 'handshake',
    '📈': 'trending-up',
    '💫': 'circle-plus',
    '🔄': 'repeat',
    '📲': 'wallet',
    '👛': 'wallet',
    '🏛': 'building-2',
    '☕': 'coffee',
    '👕': 'shirt',
    '🧾': 'receipt',
  };

  /// Icon for a stored category icon value (name or legacy emoji).
  static IconData category(String? stored) {
    if (stored == null) return categoryFallback;
    final value = stored.trim();
    if (value.isEmpty) return categoryFallback;
    final byName = _categoryByName[value.toLowerCase()];
    if (byName != null) return byName;
    // Variation selectors (U+FE0F) and skin tones vary between keyboards.
    final emoji = value
        .replaceAll('\uFE0F', '')
        .replaceAll(RegExp('[\u{1F3FB}-\u{1F3FF}]', unicode: true), '');
    final name = _nameByEmoji[emoji];
    return name == null
        ? categoryFallback
        : _categoryByName[name] ?? categoryFallback;
  }

  /// Icon for an account type (BANK, WALLET, CASH, SAVINGS, BUSINESS).
  static IconData accountType(String? type) => switch (type) {
        'BANK' => Icons.account_balance_outlined,
        'WALLET' => Icons.account_balance_wallet_outlined,
        'CASH' => Icons.payments_outlined,
        'SAVINGS' => Icons.savings_outlined,
        'BUSINESS' => Icons.business_center_outlined,
        _ => Icons.account_balance_wallet_outlined,
      };

  /// Icon for a balance confidence level (HIGH, MEDIUM, LOW).
  static IconData confidence(String? level) => switch (level) {
        'MEDIUM' => Icons.warning_amber_rounded,
        'LOW' => Icons.error_outline,
        _ => Icons.check_circle_outline,
      };

  /// Icon for a transaction source (SMS, EMAIL, VOICE, MANUAL, AI_IMPORT).
  static IconData transactionSource(String? source) => switch (source) {
        'SMS' => Icons.sms_outlined,
        'EMAIL' => Icons.email_outlined,
        'VOICE' => Icons.mic_none_outlined,
        'MANUAL' => Icons.edit_outlined,
        'AI_IMPORT' => Icons.upload_file_outlined,
        _ => Icons.source_outlined,
      };
}

/// A category icon inside a tinted chip. Pass [size] for the chip; the glyph
/// is sized to about half of it so it sits with adjacent text.
class CategoryIcon extends StatelessWidget {
  const CategoryIcon(
    this.stored, {
    super.key,
    this.size = 44,
    this.color,
    this.background,
    this.shape = BoxShape.circle,
  });

  /// Stored icon value from the API (icon name or legacy emoji).
  final String? stored;
  final double size;
  final Color? color;
  final Color? background;
  final BoxShape shape;

  @override
  Widget build(BuildContext context) {
    final fg = color ?? AppColors.accent;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background ?? fg.withValues(alpha: 0.14),
        shape: shape,
        borderRadius:
            shape == BoxShape.rectangle ? BorderRadius.circular(size * 0.27) : null,
      ),
      alignment: Alignment.center,
      child: Icon(AppIcons.category(stored), size: size * 0.5, color: fg),
    );
  }
}
