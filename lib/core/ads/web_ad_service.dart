import 'ad_service.dart';

/// Placeholder for the future Flutter Web version.
///
/// `google_mobile_ads` does NOT support Flutter Web. A web build must use a
/// separate, web-policy compliant integration (e.g. Google AdSense / Ad
/// Manager for web via a platform view or HTML element) with its own consent
/// management (Google-certified CMP). Rewarded web ads have different rules
/// (Ad Manager "rewarded web" format), therefore web currently runs without
/// ads and without rewarded credits – nothing is simulated.
class WebAdService extends DisabledAdService {
  WebAdService(super.config);
}
