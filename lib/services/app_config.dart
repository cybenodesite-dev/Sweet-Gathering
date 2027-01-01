/// Build-time public configuration. Only Supabase anon key belongs here;
/// never put service_role or any server secret in the APK.
class AppConfig {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static const supabaseBucket = String.fromEnvironment(
    'SUPABASE_BUCKET',
    defaultValue: 'sweet-gathering-media',
  );
  static const mediaUploadEndpoint = String.fromEnvironment('MEDIA_UPLOAD_ENDPOINT');
  static const agoraAppId = String.fromEnvironment('AGORA_APP_ID');
  static const agoraTokenEndpoint = String.fromEnvironment('AGORA_TOKEN_ENDPOINT');
  static bool get agoraConfigured => agoraAppId.isNotEmpty && agoraTokenEndpoint.startsWith('https://');
  static bool get supabaseConfigured =>
      supabaseUrl.startsWith('https://') && supabaseAnonKey.isNotEmpty;
}
