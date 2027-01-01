import 'package:flutter/material.dart';

enum StatusTone { success, warning, info, danger, neutral }

class StatusPalette {
  const StatusPalette(this.background, this.foreground);

  final Color background;
  final Color foreground;
}

StatusPalette paletteFor(StatusTone tone) {
  return switch (tone) {
    StatusTone.success => const StatusPalette(
      Color(0xFFE6F4EA),
      Color(0xFF1E6B3A),
    ),
    StatusTone.warning => const StatusPalette(
      Color(0xFFFFF4E0),
      Color(0xFF8A5A00),
    ),
    StatusTone.info => const StatusPalette(
      Color(0xFFE8F0FE),
      Color(0xFF1A4F9C),
    ),
    StatusTone.danger => const StatusPalette(
      Color(0xFFFDE8E8),
      Color(0xFF9B1C1C),
    ),
    StatusTone.neutral => const StatusPalette(
      Color(0xFFEEEEEE),
      Color(0xFF424242),
    ),
  };
}

enum AppStatus {
  requested('Requested', StatusTone.warning),
  accepted('Accepted', StatusTone.info),
  confirmed('Confirmed', StatusTone.success),
  completed('Completed', StatusTone.success),
  rejected('Rejected', StatusTone.danger),
  expired('Expired', StatusTone.neutral),
  cancelledByStudent('Cancelled by student', StatusTone.neutral),
  cancelledByTutor('Cancelled by tutor', StatusTone.neutral),
  paymentPending('Payment pending', StatusTone.warning),
  paid('Paid', StatusTone.success),
  paymentFailed('Payment failed', StatusTone.danger),
  refundRequested('Refund requested', StatusTone.warning),
  refundApproved('Refund approved', StatusTone.info),
  refundDeclined('Refund declined', StatusTone.danger),
  refundProcessed('Refund processed', StatusTone.success),
  earningEligible('Eligible', StatusTone.info),
  earningOnReview('On review', StatusTone.warning),
  paidOut('Paid out', StatusTone.success),
  active('Active', StatusTone.success),
  accountPending('Pending approval', StatusTone.warning),
  suspended('Suspended', StatusTone.danger),
  draft('Draft', StatusTone.neutral),
  submitted('Submitted', StatusTone.info),
  approved('Approved', StatusTone.success);

  const AppStatus(this.label, this.tone);

  final String label;
  final StatusTone tone;
}
