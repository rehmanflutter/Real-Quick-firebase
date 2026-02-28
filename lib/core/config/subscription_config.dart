/// Client requirement: Subscription plans and limits.
/// Free: 5 publishes/month, 4 AI voice options, standard captions.
/// Paid: 50 publishes/month, full AI voice library, stylized captions.
class SubscriptionConfig {
  // ── Publish limits (per month) ──
  static const int freePublishLimit = 5;
  static const int paidPublishLimit = 50;

  // ── AI voice options ──
  static const int freeAiVoiceCount = 4;
  /// Paid: full library (no app-side limit).

  // ── Captions ──
  static const bool freeStylizedCaptions = false;
  static const bool paidStylizedCaptions = true;

  static int publishLimit(bool isPremium) =>
      isPremium ? paidPublishLimit : freePublishLimit;
}
