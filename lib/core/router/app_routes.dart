/// Nomes de rota centralizados — evita strings mágicas espalhadas pelo app.
/// Fica em arquivo próprio (separado de `app_router.dart`) para que tanto o
/// router quanto as telas possam importá-lo sem criar dependência circular.
abstract class AppRoutes {
  static const splash = '/splash';
  static const onboarding = '/onboarding';
  static const auth = '/auth';
  static const modeSelect = '/mode-select';

  // Abas da bottom nav (branches do StatefulShellRoute).
  static const home = '/home';
  static const search = '/search';
  static const chats = '/chats';
  static const wallet = '/wallet';
  static const profile = '/profile';

  // Telas empilhadas por cima da bottom nav (fora do shell).
  static const providerDetail = '/provider-detail';
  static const serviceRequest = '/service-request';
  static const editProfile = '/edit-profile';
  static const history = '/history';
  static const myReviews = '/my-reviews';
  static const ranking = '/ranking';
  static const guarantee = '/guarantee';
  static const rateService = '/rate-service';
  static const settings = '/settings';
  static const notifications = '/notifications';
  static const myRequests = '/my-requests';

  // Sprint V2 — Módulos 1-4.
  static const chatDetail = '/chat-detail';
  static const emergencies = '/emergencies';
  static const ongoingServices = '/ongoing-services';

  // Carteira/Termos/Erros — Sprint atual (Sacar, Pagar Prestador,
  // bloqueio de conta, Termo de Uso, telas de erro, tema).
  static const providerBlocked = '/provider-blocked';
  static const termsOfUse = '/terms-of-use';
  static const privacyPolicy = '/privacy-policy';
  static const noInternet = '/no-internet';
  static const notFound = '/not-found';
  static const agenda = '/agenda';
  static const allCategories = '/all-categories';
  static const categoryResults = '/category-results';
  static const social = '/social';
  static const postOpportunity = '/post-opportunity';
  static const opportunityDetail = '/opportunity-detail';
  static const sendProposal = '/send-proposal';
  static const map = '/map';
  static const changeLocation = '/change-location';
}
