class ApiEndpoints {
  // Production Base URL
  static const String baseUrl = 'https://kallisto-nexus-965386376567.asia-south1.run.app/api';

  // --- Auth Endpoints ---
  static const String register = '/auth/v1/register';
  static const String login = '/auth/v1/login';
  static const String verifyEmail = '/auth/v1/verify-email';
  static const String resendVerification = '/auth/v1/resend-verification-email';
  static const String refreshToken = '/auth/v1/refresh';
  static const String getMe = '/auth/v1/me';

  // --- Onboarding Endpoints (Service Providers) ---
  
  // Organisation (Firm)
  static const String onboardOrgIdentity = '/bridge/v1/onboarding/sp-organisation/identity';
  static const String onboardOrgAddress = '/bridge/v1/onboarding/sp-organisation/address';
  static const String onboardOrgServices = '/bridge/v1/onboarding/sp-organisation/services';
  static const String onboardOrgServiceAreas = '/bridge/v1/onboarding/sp-organisation/service-areas';
  static const String onboardOrgCredentials = '/bridge/v1/onboarding/sp-organisation/credentials';
  static const String onboardOrgRepresentative = '/bridge/v1/onboarding/sp-organisation/representative';

  // Professional (Individual)
  static const String onboardProfIdentity = '/bridge/v1/onboarding/sp-professional/identity';
  static const String onboardProfAddress = '/bridge/v1/onboarding/sp-professional/address';
  static const String onboardProfServices = '/bridge/v1/onboarding/sp-professional/services';
  static const String onboardProfServiceAreas = '/bridge/v1/onboarding/sp-professional/service-areas';
  static const String onboardProfCredentials = '/bridge/v1/onboarding/sp-professional/credentials';

  // Contractor (Labour Contractor)
  static const String onboardContractorIdentity = '/bridge/v1/onboarding/sp-contractor/identity';
  static const String onboardContractorAddress = '/bridge/v1/onboarding/sp-contractor/address';
  static const String onboardContractorServices = '/bridge/v1/onboarding/sp-contractor/services';
  static const String onboardContractorServiceAreas = '/bridge/v1/onboarding/sp-contractor/service-areas';
  static const String onboardContractorCredentials = '/bridge/v1/onboarding/sp-contractor/credentials';

  // --- Portfolio & Profile ---
  static const String portfolio = '/bridge/v1/portfolio';
  static const String portfolioProject = '/bridge/v1/portfolio/project';
  static const String profile = '/bridge/v1/profile';
  static const String healthCheck = '/bridge/v1/health';

  // --- Suppliers & Labors ---
  static const String suppliers = '/suppliers';
  static const String labors = '/labors';
  static const String projects = '/projects';
}
