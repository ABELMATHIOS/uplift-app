import 'package:flutter/material.dart';

import '../../core/theme/app_tokens.dart';

enum StatusTone {
  success,
  warning,
  info,
  danger,
  solidDanger,
  mismatch,
  neutral,
}

class StatusPalette {
  const StatusPalette(this.background, this.foreground);

  final Color background;
  final Color foreground;
}

StatusPalette paletteFor(StatusTone tone) {
  return switch (tone) {
    StatusTone.success => const StatusPalette(
      AppTokens.successContainer,
      AppTokens.onSuccessContainer,
    ),
    StatusTone.warning => const StatusPalette(
      AppTokens.warningContainer,
      AppTokens.onWarningContainer,
    ),
    StatusTone.info => const StatusPalette(
      AppTokens.primaryContainer,
      AppTokens.onPrimaryContainer,
    ),
    StatusTone.danger => const StatusPalette(
      AppTokens.errorContainer,
      AppTokens.onErrorContainer,
    ),
    StatusTone.solidDanger => const StatusPalette(
      AppTokens.error,
      AppTokens.onError,
    ),
    StatusTone.mismatch => const StatusPalette(
      AppTokens.mismatchContainer,
      AppTokens.onMismatchContainer,
    ),
    StatusTone.neutral => const StatusPalette(
      AppTokens.neutralContainer,
      AppTokens.onNeutralContainer,
    ),
  };
}

enum AppStatus {
  requested('Pending', StatusTone.warning),
  accepted('Awaiting payment', StatusTone.warning),
  confirmed('Confirmed', StatusTone.success),
  needsConfirmation('Needs confirmation', StatusTone.warning),
  completed('Completed', StatusTone.success),
  rejected('Rejected', StatusTone.solidDanger),
  expired('Expired', StatusTone.neutral),
  cancelledByStudent('Cancelled', StatusTone.neutral),
  cancelledByTutor('Cancelled by tutor', StatusTone.solidDanger),
  cancellationUnderReview('Cancellation under review', StatusTone.warning),
  underReview('Under review', StatusTone.warning),
  paid('Paid', StatusTone.success),
  unpaid('Unpaid', StatusTone.neutral),
  paymentFailed('Failed', StatusTone.danger),
  paymentMismatch('Mismatch', StatusTone.mismatch),
  refundNotRequested('Not requested', StatusTone.neutral),
  refundPending('Pending', StatusTone.warning),
  refunded('Refunded', StatusTone.info),
  refundNotEligible('Not eligible', StatusTone.neutral),
  payoutScheduled('Scheduled', StatusTone.info),
  payoutPending('Pending', StatusTone.warning),
  paidOut('Paid', StatusTone.success),
  payoutOnHold('On hold', StatusTone.neutral),
  payoutNotEligible('Not eligible', StatusTone.neutral),
  active('Active', StatusTone.success),
  accountPending('Pending', StatusTone.warning),
  suspended('Suspended', StatusTone.danger);

  const AppStatus(this.label, this.tone);

  final String label;
  final StatusTone tone;
}
