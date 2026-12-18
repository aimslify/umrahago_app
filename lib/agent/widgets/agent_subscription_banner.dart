import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

/// Pure helper to evaluate an agency's live Trial / Subscription state from `/api/agent/profile`.
class AgentPlanState {
  final String rawStatus; // 'Trial' | 'Active' | 'Expired' | 'Inactive'
  final DateTime? expiryDate;
  final int? daysRemaining; // null if no expiry date set yet
  final double monthlyPriceInr; // 499 default, or custom_monthly_price_inr
  final bool enforcePaywall;

  const AgentPlanState({
    required this.rawStatus,
    required this.expiryDate,
    required this.daysRemaining,
    required this.monthlyPriceInr,
    required this.enforcePaywall,
  });

  factory AgentPlanState.fromAgencyJson(Map<String, dynamic>? data) {
    final map = data ?? const <String, dynamic>{};
    final status = (map['subscription_status'] ?? '').toString().trim();
    final enforce = map['enforce_subscription_paywall'] == true;

    // Resolve sticky custom negotiated rate -> fallback ₹499
    double price = 499.0;
    final rawCustom = map['custom_monthly_price_inr'] ?? map['effective_monthly_price_inr'];
    if (rawCustom != null && rawCustom.toString().trim().isNotEmpty) {
      final parsed = double.tryParse(rawCustom.toString());
      if (parsed != null && parsed > 0) {
        price = parsed;
      }
    }

    // Parse YYYY-MM-DD expiry date in local calendar days
    DateTime? expDate;
    int? daysLeft;
    final rawExp = (map['subscription_expiry'] ?? '').toString().trim();
    if (rawExp.length >= 10 && rawExp.toLowerCase() != 'null') {
      final isoPart = rawExp.substring(0, 10);
      final parts = isoPart.split('-');
      if (parts.length == 3) {
        final y = int.tryParse(parts[0]);
        final m = int.tryParse(parts[1]);
        final d = int.tryParse(parts[2]);
        if (y != null && m != null && d != null) {
          expDate = DateTime(y, m, d);
          final now = DateTime.now();
          final todayLocal = DateTime(now.year, now.month, now.day);
          daysLeft = expDate.difference(todayLocal).inDays;
        }
      }
    }

    return AgentPlanState(
      rawStatus: status,
      expiryDate: expDate,
      daysRemaining: daysLeft,
      monthlyPriceInr: price,
      enforcePaywall: enforce,
    );
  }

  bool get isTrial => rawStatus.toLowerCase() == 'trial';

  bool get isExpired =>
      (daysRemaining != null && daysRemaining! < 0) ||
          rawStatus.toLowerCase() == 'expired';

  /// True during the 7-day soft reminder window (0..7 days remaining)
  bool get isInSevenDayReminderWindow =>
      !isExpired && daysRemaining != null && daysRemaining! <= 7;

  /// Package creation/editing is ONLY locked if expired AND backend paywall enforcement is ON
  bool get isPackageCreationLocked => enforcePaywall && isExpired;

  String get formattedPrice {
    final isWhole = monthlyPriceInr == monthlyPriceInr.roundToDouble();
    return '₹${isWhole ? monthlyPriceInr.toInt() : monthlyPriceInr.toStringAsFixed(2)}';
  }

  String get formattedExpiryDate {
    if (expiryDate == null) return 'Launch Access';
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final dd = expiryDate!.day.toString().padLeft(2, '0');
    final mmm = months[expiryDate!.month - 1];
    return '$dd $mmm ${expiryDate!.year}';
  }
}

class AgentSubscriptionBanner extends StatelessWidget {
  final Map<String, dynamic>? agencyData;
  final VoidCallback? onRenewTap;

  const AgentSubscriptionBanner({
    super.key,
    required this.agencyData,
    this.onRenewTap,
  });

  @override
  Widget build(BuildContext context) {
    // Only show subscription/trial notices once KYC is Approved
    final kycStatus = (agencyData?['verification_status'] ?? '').toString();
    if (kycStatus != 'Approved') {
      return const SizedBox.shrink();
    }

    final plan = AgentPlanState.fromAgencyJson(agencyData);

    // 1. Healthy Trial or Active Plan (> 7 days left) OR Launch Mode with no date -> Show NOTHING!
    if (!plan.isExpired && !plan.isInSevenDayReminderWindow) {
      return const SizedBox.shrink();
    }

    // 2. Soft 7-Day Expiry Reminder (0 to 7 days left) -> Warm Amber Card, Create Package STILL OPEN
    if (plan.isInSevenDayReminderWindow) {
      final d = plan.daysRemaining ?? 0;
      final dayLabel = d == 0
          ? 'ends today'
          : (d == 1 ? 'ends tomorrow' : 'ends in $d days');
      final planWord = plan.isTrial ? 'Free Trial' : 'Partner Plan';

      return Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFBEB),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFF59E0B), width: 1.2),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.schedule_rounded,
                color: Color(0xFFB45309),
                size: 21,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Your $planWord $dayLabel (${plan.formattedExpiryDate})',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF92400E),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Renew early at ${plan.formattedPrice}/month — remaining days stack automatically so you lose zero days.',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: Color(0xFFB45309),
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            if (onRenewTap != null) ...[
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: onRenewTap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD97706),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(11),
                  ),
                ),
                child: Text(
                  'Renew ${plan.formattedPrice}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    }

    // 3. Expired Plan/Trial:
    //    - If Paywall Enforced -> Red Renewal Required Card (Create/Edit Package locked)
    //    - If Free Launch Mode -> Subtle Amber Grace Period Notice (Create Package still open)
    final locked = plan.isPackageCreationLocked;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: locked ? const Color(0xFFFEF2F2) : const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: locked ? const Color(0xFFF87171) : const Color(0xFFFCD34D),
          width: 1.2,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: locked ? const Color(0xFFFEE2E2) : const Color(0xFFFEF3C7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              locked ? Icons.lock_clock_rounded : Icons.verified_outlined,
              color: locked ? const Color(0xFFDC2626) : const Color(0xFFB45309),
              size: 21,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  locked
                      ? '${plan.isTrial ? "Free Trial" : "Subscription"} Expired (${plan.formattedExpiryDate})'
                      : 'Launch Grace Period Active (Expired ${plan.formattedExpiryDate})',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: locked ? const Color(0xFF991B1B) : const Color(0xFF92400E),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  locked
                      ? 'Existing packages & pilgrim enquiries remain live. Activate ${plan.formattedPrice}/mo to publish or edit packages.'
                      : 'Package publishing remains unlocked during UmrahaGo Free Launch Mode.',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: locked ? const Color(0xFFB91C1C) : const Color(0xFFB45309),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          if (locked && onRenewTap != null) ...[
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: onRenewTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
              child: Text(
                'Pay ${plan.formattedPrice}',
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}