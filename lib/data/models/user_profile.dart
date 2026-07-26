import 'certification.dart';
import 'enums.dart';

/// Perfil completo do usuário — dados editáveis na `EditProfileScreen` e
/// exibidos na `MyProfileScreen`. Cobre a Fase 1 (dados pessoais/
/// profissionais), a Fase 2 (cadastro completo do prestador: tipo de
/// pessoa, valores, atendimento, portfólio) e a Fase 10 (verificação de
/// identidade) da V2.
///
/// Persistido localmente via `UserProfileRepository` (SharedPreferences,
/// como todo o resto do app nesta fase mock). Fase futura (API real):
/// mesma forma pública, troca só a fonte de dados dentro do repositório.
class UserProfile {
  final String? photoPath; // caminho local da imagem (image_picker)
  final String firstName;
  final String lastName;
  final String phone;
  final String email;
  final String city;
  final String state;
  final String zipCode;
  final String bio;
  final List<String> specialties;
  final List<String> categories;
  final List<String> servicesOffered;
  final String workStartTime; // ex.: "08:00"
  final String workEndTime; // ex.: "18:00"
  final List<String> availableDays; // ex.: ["Seg","Ter",...]
  final String serviceArea;
  final String experience;

  /// Bairros atendidos (Sprint V3 — Módulo de Localização) — junto com
  /// `city` e `maxDistanceKm` (raio de atendimento, já existente),
  /// compõe a área de cobertura do prestador.
  final List<String> serviceNeighborhoods;

  // ── Fase 2 — Cadastro completo do prestador ──
  final ProviderPersonType personType;
  final double hourlyRate;
  final double minimumRate;
  final bool useCustomRate;
  final double customRate;
  final ProviderAttendanceMode attendanceMode;
  final double maxDistanceKm;
  final List<String> portfolioPaths; // caminhos locais (image_picker)
  final List<Certification> certifications; // certificados do prestador (nome/emissor/ano)
  final List<String> weeklyAvailability; // ex.: ["Seg","Ter",...] (mesmo formato de availableDays)

  /// "Disponível para urgências" — liga/desliga se o prestador aparece
  /// nas listagens de Emergências 24h (Módulo 3). Editável no perfil do
  /// prestador.
  final bool availableForEmergencies;

  // ── Reputação (Sprint V4 — Social) ──
  final double ratingAverage;
  final int reviewCount;
  final int completedJobs;
  final double responseRatePercent;
  final int avgResponseTimeMinutes;
  final int cancellations;

  // ── Fase 10 — Verificação de identidade ──
  final String? documentPhotoPath;
  final String? selfiePhotoPath;
  final VerificationStatus verificationStatus;

  // ── Dados bancários (obrigatórios para virar prestador) ──
  final String bankName;
  final String bankAgency;
  final String bankAccount;
  final String pixKey;

  /// `true` assim que o usuário toca em "Quero me tornar um Prestador"
  /// e começa/conclui o cadastro profissional — controla se o app
  /// mostra o convite ou já o status de análise/aprovação.
  final bool hasAppliedAsProvider;

  const UserProfile({
    this.photoPath,
    this.firstName = '',
    this.lastName = '',
    this.phone = '',
    this.email = '',
    this.city = '',
    this.state = '',
    this.zipCode = '',
    this.bio = '',
    this.specialties = const [],
    this.categories = const [],
    this.servicesOffered = const [],
    this.workStartTime = '08:00',
    this.workEndTime = '18:00',
    this.availableDays = const [],
    this.serviceArea = '',
    this.experience = '',
    this.serviceNeighborhoods = const [],
    this.personType = ProviderPersonType.pessoaFisica,
    this.hourlyRate = 0,
    this.minimumRate = 0,
    this.useCustomRate = false,
    this.customRate = 0,
    this.attendanceMode = ProviderAttendanceMode.presencial,
    this.maxDistanceKm = 10,
    this.portfolioPaths = const [],
    this.certifications = const [],
    this.weeklyAvailability = const [],
    this.availableForEmergencies = false,
    this.ratingAverage = 0,
    this.reviewCount = 0,
    this.completedJobs = 0,
    this.responseRatePercent = 0,
    this.avgResponseTimeMinutes = 60,
    this.cancellations = 0,
    this.documentPhotoPath,
    this.selfiePhotoPath,
    this.verificationStatus = VerificationStatus.pendente,
    this.bankName = '',
    this.bankAgency = '',
    this.bankAccount = '',
    this.pixKey = '',
    this.hasAppliedAsProvider = false,
  });

  String get fullName => [firstName, lastName].where((s) => s.trim().isNotEmpty).join(' ');

  /// Selo "Conta Verificada" — só verdadeiro quando aprovado (Fase 10).
  bool get isVerified => verificationStatus == VerificationStatus.aprovado;

  /// Só quando o cadastro profissional foi aprovado o usuário pode
  /// alternar para o Modo Prestador (ver `UserModeNotifier`). Antes
  /// disso, "Quero me tornar um Prestador" continua visível no Perfil.
  bool get isApprovedProvider => hasAppliedAsProvider && verificationStatus == VerificationStatus.aprovado;

  /// Pontuação de reputação (Sprint V4 — Ranking). Mantida para
  /// telas que exibem um "score" informativo, mas o NÍVEL em si passou
  /// a ser definido pela quantidade de serviços concluídos (ver
  /// `level`), decisão da Sprint V4.1 para deixar a progressão clara e
  /// previsível ("quanto mais serviços, mais alto o nível").
  double get reputationScore {
    final jobsScore = completedJobs * 2.0;
    final ratingScore = ratingAverage * 20; // nota 0-5 → até 100 pontos
    final responseScore = responseRatePercent * 0.3; // 0-100% → até 30 pontos
    final speedBonus = avgResponseTimeMinutes <= 60 ? (60 - avgResponseTimeMinutes) * 0.3 : 0.0;
    final cancellationPenalty = cancellations * 15.0;
    final score = jobsScore + ratingScore + responseScore + speedBonus - cancellationPenalty;
    return score < 0 ? 0 : score;
  }

  /// Nível profissional (Bronze/Prata/Ouro/Diamante/Rubi) — definido
  /// pela quantidade de **serviços concluídos** (`completedJobs`).
  /// Faixas (Sprint V4.1):
  ///   Bronze   0–9
  ///   Prata    10–29
  ///   Ouro     30–79
  ///   Diamante 80–149
  ///   Rubi     150+
  ProfessionalLevel get level {
    if (completedJobs >= 150) return ProfessionalLevel.rubi;
    if (completedJobs >= 80) return ProfessionalLevel.diamante;
    if (completedJobs >= 30) return ProfessionalLevel.ouro;
    if (completedJobs >= 10) return ProfessionalLevel.prata;
    return ProfessionalLevel.bronze;
  }

  UserProfile copyWith({
    String? photoPath,
    String? firstName,
    String? lastName,
    String? phone,
    String? email,
    String? city,
    String? state,
    String? zipCode,
    String? bio,
    List<String>? specialties,
    List<String>? categories,
    List<String>? servicesOffered,
    String? workStartTime,
    String? workEndTime,
    List<String>? availableDays,
    String? serviceArea,
    String? experience,
    List<String>? serviceNeighborhoods,
    ProviderPersonType? personType,
    double? hourlyRate,
    double? minimumRate,
    bool? useCustomRate,
    double? customRate,
    ProviderAttendanceMode? attendanceMode,
    double? maxDistanceKm,
    List<String>? portfolioPaths,
    List<Certification>? certifications,
    List<String>? weeklyAvailability,
    bool? availableForEmergencies,
    double? ratingAverage,
    int? reviewCount,
    int? completedJobs,
    double? responseRatePercent,
    int? avgResponseTimeMinutes,
    int? cancellations,
    String? documentPhotoPath,
    String? selfiePhotoPath,
    VerificationStatus? verificationStatus,
    String? bankName,
    String? bankAgency,
    String? bankAccount,
    String? pixKey,
    bool? hasAppliedAsProvider,
  }) {
    return UserProfile(
      photoPath: photoPath ?? this.photoPath,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      city: city ?? this.city,
      state: state ?? this.state,
      zipCode: zipCode ?? this.zipCode,
      bio: bio ?? this.bio,
      specialties: specialties ?? this.specialties,
      categories: categories ?? this.categories,
      servicesOffered: servicesOffered ?? this.servicesOffered,
      workStartTime: workStartTime ?? this.workStartTime,
      workEndTime: workEndTime ?? this.workEndTime,
      availableDays: availableDays ?? this.availableDays,
      serviceArea: serviceArea ?? this.serviceArea,
      experience: experience ?? this.experience,
      serviceNeighborhoods: serviceNeighborhoods ?? this.serviceNeighborhoods,
      personType: personType ?? this.personType,
      hourlyRate: hourlyRate ?? this.hourlyRate,
      minimumRate: minimumRate ?? this.minimumRate,
      useCustomRate: useCustomRate ?? this.useCustomRate,
      customRate: customRate ?? this.customRate,
      attendanceMode: attendanceMode ?? this.attendanceMode,
      maxDistanceKm: maxDistanceKm ?? this.maxDistanceKm,
      portfolioPaths: portfolioPaths ?? this.portfolioPaths,
      certifications: certifications ?? this.certifications,
      weeklyAvailability: weeklyAvailability ?? this.weeklyAvailability,
      availableForEmergencies: availableForEmergencies ?? this.availableForEmergencies,
      ratingAverage: ratingAverage ?? this.ratingAverage,
      reviewCount: reviewCount ?? this.reviewCount,
      completedJobs: completedJobs ?? this.completedJobs,
      responseRatePercent: responseRatePercent ?? this.responseRatePercent,
      avgResponseTimeMinutes: avgResponseTimeMinutes ?? this.avgResponseTimeMinutes,
      cancellations: cancellations ?? this.cancellations,
      documentPhotoPath: documentPhotoPath ?? this.documentPhotoPath,
      selfiePhotoPath: selfiePhotoPath ?? this.selfiePhotoPath,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      bankName: bankName ?? this.bankName,
      bankAgency: bankAgency ?? this.bankAgency,
      bankAccount: bankAccount ?? this.bankAccount,
      pixKey: pixKey ?? this.pixKey,
      hasAppliedAsProvider: hasAppliedAsProvider ?? this.hasAppliedAsProvider,
    );
  }

  Map<String, dynamic> toJson() => {
        'photoPath': photoPath,
        'firstName': firstName,
        'lastName': lastName,
        'phone': phone,
        'email': email,
        'city': city,
        'state': state,
        'zipCode': zipCode,
        'bio': bio,
        'specialties': specialties,
        'categories': categories,
        'servicesOffered': servicesOffered,
        'workStartTime': workStartTime,
        'workEndTime': workEndTime,
        'availableDays': availableDays,
        'serviceArea': serviceArea,
        'experience': experience,
        'serviceNeighborhoods': serviceNeighborhoods,
        'personType': personType.name,
        'hourlyRate': hourlyRate,
        'minimumRate': minimumRate,
        'useCustomRate': useCustomRate,
        'customRate': customRate,
        'attendanceMode': attendanceMode.name,
        'maxDistanceKm': maxDistanceKm,
        'portfolioPaths': portfolioPaths,
        'certifications': certifications.map((c) => c.toJson()).toList(),
        'weeklyAvailability': weeklyAvailability,
        'availableForEmergencies': availableForEmergencies,
        'ratingAverage': ratingAverage,
        'reviewCount': reviewCount,
        'completedJobs': completedJobs,
        'responseRatePercent': responseRatePercent,
        'avgResponseTimeMinutes': avgResponseTimeMinutes,
        'cancellations': cancellations,
        'documentPhotoPath': documentPhotoPath,
        'selfiePhotoPath': selfiePhotoPath,
        'verificationStatus': verificationStatus.name,
        'bankName': bankName,
        'bankAgency': bankAgency,
        'bankAccount': bankAccount,
        'pixKey': pixKey,
        'hasAppliedAsProvider': hasAppliedAsProvider,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        photoPath: json['photoPath'] as String?,
        firstName: json['firstName'] as String? ?? '',
        lastName: json['lastName'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        email: json['email'] as String? ?? '',
        city: json['city'] as String? ?? '',
        state: json['state'] as String? ?? '',
        zipCode: json['zipCode'] as String? ?? '',
        bio: json['bio'] as String? ?? '',
        specialties: (json['specialties'] as List?)?.cast<String>() ?? const [],
        categories: (json['categories'] as List?)?.cast<String>() ?? const [],
        servicesOffered: (json['servicesOffered'] as List?)?.cast<String>() ?? const [],
        workStartTime: json['workStartTime'] as String? ?? '08:00',
        workEndTime: json['workEndTime'] as String? ?? '18:00',
        availableDays: (json['availableDays'] as List?)?.cast<String>() ?? const [],
        serviceArea: json['serviceArea'] as String? ?? '',
        experience: json['experience'] as String? ?? '',
        serviceNeighborhoods: (json['serviceNeighborhoods'] as List?)?.cast<String>() ?? const [],
        personType: _enumFrom(ProviderPersonType.values, json['personType'] as String?) ?? ProviderPersonType.pessoaFisica,
        hourlyRate: (json['hourlyRate'] as num?)?.toDouble() ?? 0,
        minimumRate: (json['minimumRate'] as num?)?.toDouble() ?? 0,
        useCustomRate: json['useCustomRate'] as bool? ?? false,
        customRate: (json['customRate'] as num?)?.toDouble() ?? 0,
        attendanceMode: _enumFrom(ProviderAttendanceMode.values, json['attendanceMode'] as String?) ?? ProviderAttendanceMode.presencial,
        maxDistanceKm: (json['maxDistanceKm'] as num?)?.toDouble() ?? 10,
        portfolioPaths: (json['portfolioPaths'] as List?)?.cast<String>() ?? const [],
        certifications: (json['certifications'] as List?)?.map((e) => Certification.fromJson(Map<String, dynamic>.from(e as Map))).toList() ?? const [],
        weeklyAvailability: (json['weeklyAvailability'] as List?)?.cast<String>() ?? const [],
        availableForEmergencies: json['availableForEmergencies'] as bool? ?? false,
        ratingAverage: (json['ratingAverage'] as num?)?.toDouble() ?? 0,
        reviewCount: json['reviewCount'] as int? ?? 0,
        completedJobs: json['completedJobs'] as int? ?? 0,
        responseRatePercent: (json['responseRatePercent'] as num?)?.toDouble() ?? 0,
        avgResponseTimeMinutes: json['avgResponseTimeMinutes'] as int? ?? 60,
        cancellations: json['cancellations'] as int? ?? 0,
        documentPhotoPath: json['documentPhotoPath'] as String?,
        selfiePhotoPath: json['selfiePhotoPath'] as String?,
        verificationStatus: _enumFrom(VerificationStatus.values, json['verificationStatus'] as String?) ?? VerificationStatus.pendente,
        bankName: json['bankName'] as String? ?? '',
        bankAgency: json['bankAgency'] as String? ?? '',
        bankAccount: json['bankAccount'] as String? ?? '',
        pixKey: json['pixKey'] as String? ?? '',
        hasAppliedAsProvider: json['hasAppliedAsProvider'] as bool? ?? false,
      );

  static T? _enumFrom<T extends Enum>(List<T> values, String? name) {
    if (name == null) return null;
    for (final v in values) {
      if (v.name == name) return v;
    }
    return null;
  }

  static const empty = UserProfile();
}
