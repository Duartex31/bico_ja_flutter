import '../models/models.dart';

/// Prestadores de emergência mockados — porta fiel de `const EMG_PROVIDERS`.
final List<EmergencyProvider> mockEmergencyProviders = [
  const EmergencyProvider(id: 1, name: 'Rafael Torres', category: 'eletricista', rating: 4.8, reviews: 94, distKm: 1.2, etaMin: 8, priceCall: 'R\$ 120', photo: '1507003211169-0a1dd7228f2d', online: true, status: ProviderStatus.online, jobs: 203, phone: '+5511992200001'),
  const EmergencyProvider(id: 2, name: 'Marcos Lima', category: 'eletricista', rating: 4.6, reviews: 71, distKm: 2.8, etaMin: 14, priceCall: 'R\$ 100', photo: '1535713875002-d1d0cf377fde', online: true, status: ProviderStatus.online, jobs: 158, phone: '+5511992200002'),
  const EmergencyProvider(id: 3, name: 'Diego Costa', category: 'encanador', rating: 4.9, reviews: 112, distKm: 0.9, etaMin: 6, priceCall: 'R\$ 150', photo: '1472099645785-5658abf4ff4e', online: true, status: ProviderStatus.online, jobs: 267, phone: '+5511992200003'),
  const EmergencyProvider(id: 4, name: 'Paulo Mendes', category: 'encanador', rating: 4.5, reviews: 58, distKm: 3.2, etaMin: 18, priceCall: 'R\$ 130', photo: '1568602471122-7832951cc4c5', online: false, status: ProviderStatus.ausente, jobs: 124, phone: '+5511992200004'),
  const EmergencyProvider(id: 5, name: 'Lucas Ferreira', category: 'chaveiro', rating: 4.9, reviews: 187, distKm: 0.6, etaMin: 4, priceCall: 'R\$ 80', photo: '1500648767791-00dcc994a43e', online: true, status: ProviderStatus.online, jobs: 412, phone: '+5511992200005'),
  const EmergencyProvider(id: 6, name: 'André Rocha', category: 'chaveiro', rating: 4.7, reviews: 93, distKm: 1.8, etaMin: 10, priceCall: 'R\$ 90', photo: '1566492031773-4f4e44671857', online: true, status: ProviderStatus.online, jobs: 198, phone: '+5511992200006'),
  const EmergencyProvider(id: 7, name: 'Roberto Santos', category: 'guincho', rating: 4.8, reviews: 76, distKm: 1.5, etaMin: 8, priceCall: 'R\$ 200', photo: '1519085360753-af0119f7cbe7', online: true, status: ProviderStatus.online, jobs: 321, phone: '+5511992200007'),
  const EmergencyProvider(id: 8, name: 'Alex Nunes', category: 'guincho', rating: 4.4, reviews: 42, distKm: 4.0, etaMin: 22, priceCall: 'R\$ 180', photo: '1506794778202-cad84cf45f1d', online: false, status: ProviderStatus.offline, jobs: 89, phone: '+5511992200008'),
  const EmergencyProvider(id: 9, name: 'Gabriel Alves', category: 'vidraceiro', rating: 4.7, reviews: 61, distKm: 2.1, etaMin: 12, priceCall: 'R\$ 160', photo: '1599566150163-29194dcaad36', online: true, status: ProviderStatus.online, jobs: 143, phone: '+5511992200009'),
  const EmergencyProvider(id: 10, name: 'Bruno Cardoso', category: 'vidraceiro', rating: 4.5, reviews: 38, distKm: 3.5, etaMin: 20, priceCall: 'R\$ 140', photo: '1489980557514-251d17e84e71', online: false, status: ProviderStatus.ausente, jobs: 87, phone: '+5511992200010'),
];
