/// Environment configuration for the app.
/// 
/// TODO: Replace the placeholder values with your actual API keys and URLs.
/// Ideally, these should be loaded from a .env file or build environment variables
/// for better security in a production app.
class EnvConfig {
  // Supabase Configuration
  static const String supabaseUrl = 'YOUR_SUPABASE_URL';
  static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';

  // Gemini AI Configuration
  static const String geminiApiKey = 'YOUR_GEMINI_API_KEY';

  // Stripe Configuration
  static const String stripePublishableKey = 'pk_test_YOUR_STRIPE_PUBLISHABLE_KEY';
  static const String stripeMerchantId = 'merchant.com.yourcompany.matrixexpense';
  static const String stripeUrlScheme = 'flutterstripe';
}
