// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $UsersTable extends Users with TableInfo<$UsersTable, UserRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _phoneNumberMeta = const VerificationMeta(
    'phoneNumber',
  );
  @override
  late final GeneratedColumn<String> phoneNumber = GeneratedColumn<String>(
    'phone_number',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<AccountStatus, String>
  accountStatus = GeneratedColumn<String>(
    'account_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<AccountStatus>($UsersTable.$converteraccountStatus);
  @override
  late final GeneratedColumnWithTypeConverter<AppLanguage, String> language =
      GeneratedColumn<String>(
        'language',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<AppLanguage>($UsersTable.$converterlanguage);
  static const VerificationMeta _safetyCheckTimeoutSecondsMeta =
      const VerificationMeta('safetyCheckTimeoutSeconds');
  @override
  late final GeneratedColumn<int> safetyCheckTimeoutSeconds =
      GeneratedColumn<int>(
        'safety_check_timeout_seconds',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _routeDeviationMetersMeta =
      const VerificationMeta('routeDeviationMeters');
  @override
  late final GeneratedColumn<int> routeDeviationMeters = GeneratedColumn<int>(
    'route_deviation_meters',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _delayThresholdMinutesMeta =
      const VerificationMeta('delayThresholdMinutes');
  @override
  late final GeneratedColumn<int> delayThresholdMinutes = GeneratedColumn<int>(
    'delay_threshold_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lowBatteryPercentMeta = const VerificationMeta(
    'lowBatteryPercent',
  );
  @override
  late final GeneratedColumn<int> lowBatteryPercent = GeneratedColumn<int>(
    'low_battery_percent',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DevicePlatform, String> platform =
      GeneratedColumn<String>(
        'platform',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DevicePlatform>($UsersTable.$converterplatform);
  static const VerificationMeta _appVersionMeta = const VerificationMeta(
    'appVersion',
  );
  @override
  late final GeneratedColumn<String> appVersion = GeneratedColumn<String>(
    'app_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _registeredAtMeta = const VerificationMeta(
    'registeredAt',
  );
  @override
  late final GeneratedColumn<DateTime> registeredAt = GeneratedColumn<DateTime>(
    'registered_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastActiveAtMeta = const VerificationMeta(
    'lastActiveAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastActiveAt = GeneratedColumn<DateTime>(
    'last_active_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    email,
    phoneNumber,
    accountStatus,
    language,
    safetyCheckTimeoutSeconds,
    routeDeviationMeters,
    delayThresholdMinutes,
    lowBatteryPercent,
    platform,
    appVersion,
    registeredAt,
    lastActiveAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'users';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    } else if (isInserting) {
      context.missing(_emailMeta);
    }
    if (data.containsKey('phone_number')) {
      context.handle(
        _phoneNumberMeta,
        phoneNumber.isAcceptableOrUnknown(
          data['phone_number']!,
          _phoneNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_phoneNumberMeta);
    }
    if (data.containsKey('safety_check_timeout_seconds')) {
      context.handle(
        _safetyCheckTimeoutSecondsMeta,
        safetyCheckTimeoutSeconds.isAcceptableOrUnknown(
          data['safety_check_timeout_seconds']!,
          _safetyCheckTimeoutSecondsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_safetyCheckTimeoutSecondsMeta);
    }
    if (data.containsKey('route_deviation_meters')) {
      context.handle(
        _routeDeviationMetersMeta,
        routeDeviationMeters.isAcceptableOrUnknown(
          data['route_deviation_meters']!,
          _routeDeviationMetersMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_routeDeviationMetersMeta);
    }
    if (data.containsKey('delay_threshold_minutes')) {
      context.handle(
        _delayThresholdMinutesMeta,
        delayThresholdMinutes.isAcceptableOrUnknown(
          data['delay_threshold_minutes']!,
          _delayThresholdMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_delayThresholdMinutesMeta);
    }
    if (data.containsKey('low_battery_percent')) {
      context.handle(
        _lowBatteryPercentMeta,
        lowBatteryPercent.isAcceptableOrUnknown(
          data['low_battery_percent']!,
          _lowBatteryPercentMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lowBatteryPercentMeta);
    }
    if (data.containsKey('app_version')) {
      context.handle(
        _appVersionMeta,
        appVersion.isAcceptableOrUnknown(data['app_version']!, _appVersionMeta),
      );
    } else if (isInserting) {
      context.missing(_appVersionMeta);
    }
    if (data.containsKey('registered_at')) {
      context.handle(
        _registeredAtMeta,
        registeredAt.isAcceptableOrUnknown(
          data['registered_at']!,
          _registeredAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_registeredAtMeta);
    }
    if (data.containsKey('last_active_at')) {
      context.handle(
        _lastActiveAtMeta,
        lastActiveAt.isAcceptableOrUnknown(
          data['last_active_at']!,
          _lastActiveAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastActiveAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      )!,
      phoneNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone_number'],
      )!,
      accountStatus: $UsersTable.$converteraccountStatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}account_status'],
        )!,
      ),
      language: $UsersTable.$converterlanguage.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}language'],
        )!,
      ),
      safetyCheckTimeoutSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}safety_check_timeout_seconds'],
      )!,
      routeDeviationMeters: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}route_deviation_meters'],
      )!,
      delayThresholdMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}delay_threshold_minutes'],
      )!,
      lowBatteryPercent: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}low_battery_percent'],
      )!,
      platform: $UsersTable.$converterplatform.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}platform'],
        )!,
      ),
      appVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}app_version'],
      )!,
      registeredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}registered_at'],
      )!,
      lastActiveAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_active_at'],
      )!,
    );
  }

  @override
  $UsersTable createAlias(String alias) {
    return $UsersTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<AccountStatus, String, String>
  $converteraccountStatus = const EnumNameConverter<AccountStatus>(
    AccountStatus.values,
  );
  static JsonTypeConverter2<AppLanguage, String, String> $converterlanguage =
      const EnumNameConverter<AppLanguage>(AppLanguage.values);
  static JsonTypeConverter2<DevicePlatform, String, String> $converterplatform =
      const EnumNameConverter<DevicePlatform>(DevicePlatform.values);
}

class UserRow extends DataClass implements Insertable<UserRow> {
  /// The Firebase UID.
  final String id;
  final String name;
  final String email;

  /// E.164.
  final String phoneNumber;
  final AccountStatus accountStatus;
  final AppLanguage language;
  final int safetyCheckTimeoutSeconds;
  final int routeDeviationMeters;
  final int delayThresholdMinutes;
  final int lowBatteryPercent;
  final DevicePlatform platform;
  final String appVersion;
  final DateTime registeredAt;
  final DateTime lastActiveAt;
  const UserRow({
    required this.id,
    required this.name,
    required this.email,
    required this.phoneNumber,
    required this.accountStatus,
    required this.language,
    required this.safetyCheckTimeoutSeconds,
    required this.routeDeviationMeters,
    required this.delayThresholdMinutes,
    required this.lowBatteryPercent,
    required this.platform,
    required this.appVersion,
    required this.registeredAt,
    required this.lastActiveAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['email'] = Variable<String>(email);
    map['phone_number'] = Variable<String>(phoneNumber);
    {
      map['account_status'] = Variable<String>(
        $UsersTable.$converteraccountStatus.toSql(accountStatus),
      );
    }
    {
      map['language'] = Variable<String>(
        $UsersTable.$converterlanguage.toSql(language),
      );
    }
    map['safety_check_timeout_seconds'] = Variable<int>(
      safetyCheckTimeoutSeconds,
    );
    map['route_deviation_meters'] = Variable<int>(routeDeviationMeters);
    map['delay_threshold_minutes'] = Variable<int>(delayThresholdMinutes);
    map['low_battery_percent'] = Variable<int>(lowBatteryPercent);
    {
      map['platform'] = Variable<String>(
        $UsersTable.$converterplatform.toSql(platform),
      );
    }
    map['app_version'] = Variable<String>(appVersion);
    map['registered_at'] = Variable<DateTime>(registeredAt);
    map['last_active_at'] = Variable<DateTime>(lastActiveAt);
    return map;
  }

  UsersCompanion toCompanion(bool nullToAbsent) {
    return UsersCompanion(
      id: Value(id),
      name: Value(name),
      email: Value(email),
      phoneNumber: Value(phoneNumber),
      accountStatus: Value(accountStatus),
      language: Value(language),
      safetyCheckTimeoutSeconds: Value(safetyCheckTimeoutSeconds),
      routeDeviationMeters: Value(routeDeviationMeters),
      delayThresholdMinutes: Value(delayThresholdMinutes),
      lowBatteryPercent: Value(lowBatteryPercent),
      platform: Value(platform),
      appVersion: Value(appVersion),
      registeredAt: Value(registeredAt),
      lastActiveAt: Value(lastActiveAt),
    );
  }

  factory UserRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      email: serializer.fromJson<String>(json['email']),
      phoneNumber: serializer.fromJson<String>(json['phoneNumber']),
      accountStatus: $UsersTable.$converteraccountStatus.fromJson(
        serializer.fromJson<String>(json['accountStatus']),
      ),
      language: $UsersTable.$converterlanguage.fromJson(
        serializer.fromJson<String>(json['language']),
      ),
      safetyCheckTimeoutSeconds: serializer.fromJson<int>(
        json['safetyCheckTimeoutSeconds'],
      ),
      routeDeviationMeters: serializer.fromJson<int>(
        json['routeDeviationMeters'],
      ),
      delayThresholdMinutes: serializer.fromJson<int>(
        json['delayThresholdMinutes'],
      ),
      lowBatteryPercent: serializer.fromJson<int>(json['lowBatteryPercent']),
      platform: $UsersTable.$converterplatform.fromJson(
        serializer.fromJson<String>(json['platform']),
      ),
      appVersion: serializer.fromJson<String>(json['appVersion']),
      registeredAt: serializer.fromJson<DateTime>(json['registeredAt']),
      lastActiveAt: serializer.fromJson<DateTime>(json['lastActiveAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'email': serializer.toJson<String>(email),
      'phoneNumber': serializer.toJson<String>(phoneNumber),
      'accountStatus': serializer.toJson<String>(
        $UsersTable.$converteraccountStatus.toJson(accountStatus),
      ),
      'language': serializer.toJson<String>(
        $UsersTable.$converterlanguage.toJson(language),
      ),
      'safetyCheckTimeoutSeconds': serializer.toJson<int>(
        safetyCheckTimeoutSeconds,
      ),
      'routeDeviationMeters': serializer.toJson<int>(routeDeviationMeters),
      'delayThresholdMinutes': serializer.toJson<int>(delayThresholdMinutes),
      'lowBatteryPercent': serializer.toJson<int>(lowBatteryPercent),
      'platform': serializer.toJson<String>(
        $UsersTable.$converterplatform.toJson(platform),
      ),
      'appVersion': serializer.toJson<String>(appVersion),
      'registeredAt': serializer.toJson<DateTime>(registeredAt),
      'lastActiveAt': serializer.toJson<DateTime>(lastActiveAt),
    };
  }

  UserRow copyWith({
    String? id,
    String? name,
    String? email,
    String? phoneNumber,
    AccountStatus? accountStatus,
    AppLanguage? language,
    int? safetyCheckTimeoutSeconds,
    int? routeDeviationMeters,
    int? delayThresholdMinutes,
    int? lowBatteryPercent,
    DevicePlatform? platform,
    String? appVersion,
    DateTime? registeredAt,
    DateTime? lastActiveAt,
  }) => UserRow(
    id: id ?? this.id,
    name: name ?? this.name,
    email: email ?? this.email,
    phoneNumber: phoneNumber ?? this.phoneNumber,
    accountStatus: accountStatus ?? this.accountStatus,
    language: language ?? this.language,
    safetyCheckTimeoutSeconds:
        safetyCheckTimeoutSeconds ?? this.safetyCheckTimeoutSeconds,
    routeDeviationMeters: routeDeviationMeters ?? this.routeDeviationMeters,
    delayThresholdMinutes: delayThresholdMinutes ?? this.delayThresholdMinutes,
    lowBatteryPercent: lowBatteryPercent ?? this.lowBatteryPercent,
    platform: platform ?? this.platform,
    appVersion: appVersion ?? this.appVersion,
    registeredAt: registeredAt ?? this.registeredAt,
    lastActiveAt: lastActiveAt ?? this.lastActiveAt,
  );
  UserRow copyWithCompanion(UsersCompanion data) {
    return UserRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      email: data.email.present ? data.email.value : this.email,
      phoneNumber: data.phoneNumber.present
          ? data.phoneNumber.value
          : this.phoneNumber,
      accountStatus: data.accountStatus.present
          ? data.accountStatus.value
          : this.accountStatus,
      language: data.language.present ? data.language.value : this.language,
      safetyCheckTimeoutSeconds: data.safetyCheckTimeoutSeconds.present
          ? data.safetyCheckTimeoutSeconds.value
          : this.safetyCheckTimeoutSeconds,
      routeDeviationMeters: data.routeDeviationMeters.present
          ? data.routeDeviationMeters.value
          : this.routeDeviationMeters,
      delayThresholdMinutes: data.delayThresholdMinutes.present
          ? data.delayThresholdMinutes.value
          : this.delayThresholdMinutes,
      lowBatteryPercent: data.lowBatteryPercent.present
          ? data.lowBatteryPercent.value
          : this.lowBatteryPercent,
      platform: data.platform.present ? data.platform.value : this.platform,
      appVersion: data.appVersion.present
          ? data.appVersion.value
          : this.appVersion,
      registeredAt: data.registeredAt.present
          ? data.registeredAt.value
          : this.registeredAt,
      lastActiveAt: data.lastActiveAt.present
          ? data.lastActiveAt.value
          : this.lastActiveAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('email: $email, ')
          ..write('phoneNumber: $phoneNumber, ')
          ..write('accountStatus: $accountStatus, ')
          ..write('language: $language, ')
          ..write('safetyCheckTimeoutSeconds: $safetyCheckTimeoutSeconds, ')
          ..write('routeDeviationMeters: $routeDeviationMeters, ')
          ..write('delayThresholdMinutes: $delayThresholdMinutes, ')
          ..write('lowBatteryPercent: $lowBatteryPercent, ')
          ..write('platform: $platform, ')
          ..write('appVersion: $appVersion, ')
          ..write('registeredAt: $registeredAt, ')
          ..write('lastActiveAt: $lastActiveAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    email,
    phoneNumber,
    accountStatus,
    language,
    safetyCheckTimeoutSeconds,
    routeDeviationMeters,
    delayThresholdMinutes,
    lowBatteryPercent,
    platform,
    appVersion,
    registeredAt,
    lastActiveAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.email == this.email &&
          other.phoneNumber == this.phoneNumber &&
          other.accountStatus == this.accountStatus &&
          other.language == this.language &&
          other.safetyCheckTimeoutSeconds == this.safetyCheckTimeoutSeconds &&
          other.routeDeviationMeters == this.routeDeviationMeters &&
          other.delayThresholdMinutes == this.delayThresholdMinutes &&
          other.lowBatteryPercent == this.lowBatteryPercent &&
          other.platform == this.platform &&
          other.appVersion == this.appVersion &&
          other.registeredAt == this.registeredAt &&
          other.lastActiveAt == this.lastActiveAt);
}

class UsersCompanion extends UpdateCompanion<UserRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> email;
  final Value<String> phoneNumber;
  final Value<AccountStatus> accountStatus;
  final Value<AppLanguage> language;
  final Value<int> safetyCheckTimeoutSeconds;
  final Value<int> routeDeviationMeters;
  final Value<int> delayThresholdMinutes;
  final Value<int> lowBatteryPercent;
  final Value<DevicePlatform> platform;
  final Value<String> appVersion;
  final Value<DateTime> registeredAt;
  final Value<DateTime> lastActiveAt;
  final Value<int> rowid;
  const UsersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.email = const Value.absent(),
    this.phoneNumber = const Value.absent(),
    this.accountStatus = const Value.absent(),
    this.language = const Value.absent(),
    this.safetyCheckTimeoutSeconds = const Value.absent(),
    this.routeDeviationMeters = const Value.absent(),
    this.delayThresholdMinutes = const Value.absent(),
    this.lowBatteryPercent = const Value.absent(),
    this.platform = const Value.absent(),
    this.appVersion = const Value.absent(),
    this.registeredAt = const Value.absent(),
    this.lastActiveAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UsersCompanion.insert({
    required String id,
    required String name,
    required String email,
    required String phoneNumber,
    required AccountStatus accountStatus,
    required AppLanguage language,
    required int safetyCheckTimeoutSeconds,
    required int routeDeviationMeters,
    required int delayThresholdMinutes,
    required int lowBatteryPercent,
    required DevicePlatform platform,
    required String appVersion,
    required DateTime registeredAt,
    required DateTime lastActiveAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       email = Value(email),
       phoneNumber = Value(phoneNumber),
       accountStatus = Value(accountStatus),
       language = Value(language),
       safetyCheckTimeoutSeconds = Value(safetyCheckTimeoutSeconds),
       routeDeviationMeters = Value(routeDeviationMeters),
       delayThresholdMinutes = Value(delayThresholdMinutes),
       lowBatteryPercent = Value(lowBatteryPercent),
       platform = Value(platform),
       appVersion = Value(appVersion),
       registeredAt = Value(registeredAt),
       lastActiveAt = Value(lastActiveAt);
  static Insertable<UserRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? email,
    Expression<String>? phoneNumber,
    Expression<String>? accountStatus,
    Expression<String>? language,
    Expression<int>? safetyCheckTimeoutSeconds,
    Expression<int>? routeDeviationMeters,
    Expression<int>? delayThresholdMinutes,
    Expression<int>? lowBatteryPercent,
    Expression<String>? platform,
    Expression<String>? appVersion,
    Expression<DateTime>? registeredAt,
    Expression<DateTime>? lastActiveAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (email != null) 'email': email,
      if (phoneNumber != null) 'phone_number': phoneNumber,
      if (accountStatus != null) 'account_status': accountStatus,
      if (language != null) 'language': language,
      if (safetyCheckTimeoutSeconds != null)
        'safety_check_timeout_seconds': safetyCheckTimeoutSeconds,
      if (routeDeviationMeters != null)
        'route_deviation_meters': routeDeviationMeters,
      if (delayThresholdMinutes != null)
        'delay_threshold_minutes': delayThresholdMinutes,
      if (lowBatteryPercent != null) 'low_battery_percent': lowBatteryPercent,
      if (platform != null) 'platform': platform,
      if (appVersion != null) 'app_version': appVersion,
      if (registeredAt != null) 'registered_at': registeredAt,
      if (lastActiveAt != null) 'last_active_at': lastActiveAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UsersCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? email,
    Value<String>? phoneNumber,
    Value<AccountStatus>? accountStatus,
    Value<AppLanguage>? language,
    Value<int>? safetyCheckTimeoutSeconds,
    Value<int>? routeDeviationMeters,
    Value<int>? delayThresholdMinutes,
    Value<int>? lowBatteryPercent,
    Value<DevicePlatform>? platform,
    Value<String>? appVersion,
    Value<DateTime>? registeredAt,
    Value<DateTime>? lastActiveAt,
    Value<int>? rowid,
  }) {
    return UsersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      accountStatus: accountStatus ?? this.accountStatus,
      language: language ?? this.language,
      safetyCheckTimeoutSeconds:
          safetyCheckTimeoutSeconds ?? this.safetyCheckTimeoutSeconds,
      routeDeviationMeters: routeDeviationMeters ?? this.routeDeviationMeters,
      delayThresholdMinutes:
          delayThresholdMinutes ?? this.delayThresholdMinutes,
      lowBatteryPercent: lowBatteryPercent ?? this.lowBatteryPercent,
      platform: platform ?? this.platform,
      appVersion: appVersion ?? this.appVersion,
      registeredAt: registeredAt ?? this.registeredAt,
      lastActiveAt: lastActiveAt ?? this.lastActiveAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (phoneNumber.present) {
      map['phone_number'] = Variable<String>(phoneNumber.value);
    }
    if (accountStatus.present) {
      map['account_status'] = Variable<String>(
        $UsersTable.$converteraccountStatus.toSql(accountStatus.value),
      );
    }
    if (language.present) {
      map['language'] = Variable<String>(
        $UsersTable.$converterlanguage.toSql(language.value),
      );
    }
    if (safetyCheckTimeoutSeconds.present) {
      map['safety_check_timeout_seconds'] = Variable<int>(
        safetyCheckTimeoutSeconds.value,
      );
    }
    if (routeDeviationMeters.present) {
      map['route_deviation_meters'] = Variable<int>(routeDeviationMeters.value);
    }
    if (delayThresholdMinutes.present) {
      map['delay_threshold_minutes'] = Variable<int>(
        delayThresholdMinutes.value,
      );
    }
    if (lowBatteryPercent.present) {
      map['low_battery_percent'] = Variable<int>(lowBatteryPercent.value);
    }
    if (platform.present) {
      map['platform'] = Variable<String>(
        $UsersTable.$converterplatform.toSql(platform.value),
      );
    }
    if (appVersion.present) {
      map['app_version'] = Variable<String>(appVersion.value);
    }
    if (registeredAt.present) {
      map['registered_at'] = Variable<DateTime>(registeredAt.value);
    }
    if (lastActiveAt.present) {
      map['last_active_at'] = Variable<DateTime>(lastActiveAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('email: $email, ')
          ..write('phoneNumber: $phoneNumber, ')
          ..write('accountStatus: $accountStatus, ')
          ..write('language: $language, ')
          ..write('safetyCheckTimeoutSeconds: $safetyCheckTimeoutSeconds, ')
          ..write('routeDeviationMeters: $routeDeviationMeters, ')
          ..write('delayThresholdMinutes: $delayThresholdMinutes, ')
          ..write('lowBatteryPercent: $lowBatteryPercent, ')
          ..write('platform: $platform, ')
          ..write('appVersion: $appVersion, ')
          ..write('registeredAt: $registeredAt, ')
          ..write('lastActiveAt: $lastActiveAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ConsentsTable extends Consents
    with TableInfo<$ConsentsTable, ConsentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConsentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _onboardingConfirmedAtMeta =
      const VerificationMeta('onboardingConfirmedAt');
  @override
  late final GeneratedColumn<DateTime> onboardingConfirmedAt =
      GeneratedColumn<DateTime>(
        'onboarding_confirmed_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _profileBackupEnabledMeta =
      const VerificationMeta('profileBackupEnabled');
  @override
  late final GeneratedColumn<bool> profileBackupEnabled = GeneratedColumn<bool>(
    'profile_backup_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("profile_backup_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    userId,
    onboardingConfirmedAt,
    profileBackupEnabled,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'consents';
  @override
  VerificationContext validateIntegrity(
    Insertable<ConsentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('onboarding_confirmed_at')) {
      context.handle(
        _onboardingConfirmedAtMeta,
        onboardingConfirmedAt.isAcceptableOrUnknown(
          data['onboarding_confirmed_at']!,
          _onboardingConfirmedAtMeta,
        ),
      );
    }
    if (data.containsKey('profile_backup_enabled')) {
      context.handle(
        _profileBackupEnabledMeta,
        profileBackupEnabled.isAcceptableOrUnknown(
          data['profile_backup_enabled']!,
          _profileBackupEnabledMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId};
  @override
  ConsentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ConsentRow(
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      onboardingConfirmedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}onboarding_confirmed_at'],
      ),
      profileBackupEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}profile_backup_enabled'],
      )!,
    );
  }

  @override
  $ConsentsTable createAlias(String alias) {
    return $ConsentsTable(attachedDatabase, alias);
  }
}

class ConsentRow extends DataClass implements Insertable<ConsentRow> {
  final String userId;

  /// Null until the user confirms the mandatory onboarding.
  final DateTime? onboardingConfirmedAt;
  final bool profileBackupEnabled;
  const ConsentRow({
    required this.userId,
    this.onboardingConfirmedAt,
    required this.profileBackupEnabled,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<String>(userId);
    if (!nullToAbsent || onboardingConfirmedAt != null) {
      map['onboarding_confirmed_at'] = Variable<DateTime>(
        onboardingConfirmedAt,
      );
    }
    map['profile_backup_enabled'] = Variable<bool>(profileBackupEnabled);
    return map;
  }

  ConsentsCompanion toCompanion(bool nullToAbsent) {
    return ConsentsCompanion(
      userId: Value(userId),
      onboardingConfirmedAt: onboardingConfirmedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(onboardingConfirmedAt),
      profileBackupEnabled: Value(profileBackupEnabled),
    );
  }

  factory ConsentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ConsentRow(
      userId: serializer.fromJson<String>(json['userId']),
      onboardingConfirmedAt: serializer.fromJson<DateTime?>(
        json['onboardingConfirmedAt'],
      ),
      profileBackupEnabled: serializer.fromJson<bool>(
        json['profileBackupEnabled'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<String>(userId),
      'onboardingConfirmedAt': serializer.toJson<DateTime?>(
        onboardingConfirmedAt,
      ),
      'profileBackupEnabled': serializer.toJson<bool>(profileBackupEnabled),
    };
  }

  ConsentRow copyWith({
    String? userId,
    Value<DateTime?> onboardingConfirmedAt = const Value.absent(),
    bool? profileBackupEnabled,
  }) => ConsentRow(
    userId: userId ?? this.userId,
    onboardingConfirmedAt: onboardingConfirmedAt.present
        ? onboardingConfirmedAt.value
        : this.onboardingConfirmedAt,
    profileBackupEnabled: profileBackupEnabled ?? this.profileBackupEnabled,
  );
  ConsentRow copyWithCompanion(ConsentsCompanion data) {
    return ConsentRow(
      userId: data.userId.present ? data.userId.value : this.userId,
      onboardingConfirmedAt: data.onboardingConfirmedAt.present
          ? data.onboardingConfirmedAt.value
          : this.onboardingConfirmedAt,
      profileBackupEnabled: data.profileBackupEnabled.present
          ? data.profileBackupEnabled.value
          : this.profileBackupEnabled,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ConsentRow(')
          ..write('userId: $userId, ')
          ..write('onboardingConfirmedAt: $onboardingConfirmedAt, ')
          ..write('profileBackupEnabled: $profileBackupEnabled')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(userId, onboardingConfirmedAt, profileBackupEnabled);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ConsentRow &&
          other.userId == this.userId &&
          other.onboardingConfirmedAt == this.onboardingConfirmedAt &&
          other.profileBackupEnabled == this.profileBackupEnabled);
}

class ConsentsCompanion extends UpdateCompanion<ConsentRow> {
  final Value<String> userId;
  final Value<DateTime?> onboardingConfirmedAt;
  final Value<bool> profileBackupEnabled;
  final Value<int> rowid;
  const ConsentsCompanion({
    this.userId = const Value.absent(),
    this.onboardingConfirmedAt = const Value.absent(),
    this.profileBackupEnabled = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ConsentsCompanion.insert({
    required String userId,
    this.onboardingConfirmedAt = const Value.absent(),
    this.profileBackupEnabled = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : userId = Value(userId);
  static Insertable<ConsentRow> custom({
    Expression<String>? userId,
    Expression<DateTime>? onboardingConfirmedAt,
    Expression<bool>? profileBackupEnabled,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (onboardingConfirmedAt != null)
        'onboarding_confirmed_at': onboardingConfirmedAt,
      if (profileBackupEnabled != null)
        'profile_backup_enabled': profileBackupEnabled,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ConsentsCompanion copyWith({
    Value<String>? userId,
    Value<DateTime?>? onboardingConfirmedAt,
    Value<bool>? profileBackupEnabled,
    Value<int>? rowid,
  }) {
    return ConsentsCompanion(
      userId: userId ?? this.userId,
      onboardingConfirmedAt:
          onboardingConfirmedAt ?? this.onboardingConfirmedAt,
      profileBackupEnabled: profileBackupEnabled ?? this.profileBackupEnabled,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (onboardingConfirmedAt.present) {
      map['onboarding_confirmed_at'] = Variable<DateTime>(
        onboardingConfirmedAt.value,
      );
    }
    if (profileBackupEnabled.present) {
      map['profile_backup_enabled'] = Variable<bool>(
        profileBackupEnabled.value,
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConsentsCompanion(')
          ..write('userId: $userId, ')
          ..write('onboardingConfirmedAt: $onboardingConfirmedAt, ')
          ..write('profileBackupEnabled: $profileBackupEnabled, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TrustedContactsTable extends TrustedContacts
    with TableInfo<$TrustedContactsTable, TrustedContactRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrustedContactsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerUserIdMeta = const VerificationMeta(
    'ownerUserId',
  );
  @override
  late final GeneratedColumn<String> ownerUserId = GeneratedColumn<String>(
    'owner_user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contactUserIdMeta = const VerificationMeta(
    'contactUserId',
  );
  @override
  late final GeneratedColumn<String> contactUserId = GeneratedColumn<String>(
    'contact_user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _contactNameMeta = const VerificationMeta(
    'contactName',
  );
  @override
  late final GeneratedColumn<String> contactName = GeneratedColumn<String>(
    'contact_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _phoneNumberMeta = const VerificationMeta(
    'phoneNumber',
  );
  @override
  late final GeneratedColumn<String> phoneNumber = GeneratedColumn<String>(
    'phone_number',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ContactStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ContactStatus>($TrustedContactsTable.$converterstatus);
  static const VerificationMeta _sosSharingMeta = const VerificationMeta(
    'sosSharing',
  );
  @override
  late final GeneratedColumn<bool> sosSharing = GeneratedColumn<bool>(
    'sos_sharing',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("sos_sharing" IN (0, 1))',
    ),
  );
  static const VerificationMeta _voiceAuthorizedMeta = const VerificationMeta(
    'voiceAuthorized',
  );
  @override
  late final GeneratedColumn<bool> voiceAuthorized = GeneratedColumn<bool>(
    'voice_authorized',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("voice_authorized" IN (0, 1))',
    ),
  );
  static const VerificationMeta _inviteCodeMeta = const VerificationMeta(
    'inviteCode',
  );
  @override
  late final GeneratedColumn<String> inviteCode = GeneratedColumn<String>(
    'invite_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _invitedAtMeta = const VerificationMeta(
    'invitedAt',
  );
  @override
  late final GeneratedColumn<DateTime> invitedAt = GeneratedColumn<DateTime>(
    'invited_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _acceptedAtMeta = const VerificationMeta(
    'acceptedAt',
  );
  @override
  late final GeneratedColumn<DateTime> acceptedAt = GeneratedColumn<DateTime>(
    'accepted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerUserId,
    contactUserId,
    contactName,
    phoneNumber,
    status,
    sosSharing,
    voiceAuthorized,
    inviteCode,
    invitedAt,
    acceptedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'trusted_contacts';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrustedContactRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner_user_id')) {
      context.handle(
        _ownerUserIdMeta,
        ownerUserId.isAcceptableOrUnknown(
          data['owner_user_id']!,
          _ownerUserIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ownerUserIdMeta);
    }
    if (data.containsKey('contact_user_id')) {
      context.handle(
        _contactUserIdMeta,
        contactUserId.isAcceptableOrUnknown(
          data['contact_user_id']!,
          _contactUserIdMeta,
        ),
      );
    }
    if (data.containsKey('contact_name')) {
      context.handle(
        _contactNameMeta,
        contactName.isAcceptableOrUnknown(
          data['contact_name']!,
          _contactNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_contactNameMeta);
    }
    if (data.containsKey('phone_number')) {
      context.handle(
        _phoneNumberMeta,
        phoneNumber.isAcceptableOrUnknown(
          data['phone_number']!,
          _phoneNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_phoneNumberMeta);
    }
    if (data.containsKey('sos_sharing')) {
      context.handle(
        _sosSharingMeta,
        sosSharing.isAcceptableOrUnknown(data['sos_sharing']!, _sosSharingMeta),
      );
    } else if (isInserting) {
      context.missing(_sosSharingMeta);
    }
    if (data.containsKey('voice_authorized')) {
      context.handle(
        _voiceAuthorizedMeta,
        voiceAuthorized.isAcceptableOrUnknown(
          data['voice_authorized']!,
          _voiceAuthorizedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_voiceAuthorizedMeta);
    }
    if (data.containsKey('invite_code')) {
      context.handle(
        _inviteCodeMeta,
        inviteCode.isAcceptableOrUnknown(data['invite_code']!, _inviteCodeMeta),
      );
    }
    if (data.containsKey('invited_at')) {
      context.handle(
        _invitedAtMeta,
        invitedAt.isAcceptableOrUnknown(data['invited_at']!, _invitedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_invitedAtMeta);
    }
    if (data.containsKey('accepted_at')) {
      context.handle(
        _acceptedAtMeta,
        acceptedAt.isAcceptableOrUnknown(data['accepted_at']!, _acceptedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {ownerUserId, phoneNumber},
  ];
  @override
  TrustedContactRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrustedContactRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_user_id'],
      )!,
      contactUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contact_user_id'],
      ),
      contactName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contact_name'],
      )!,
      phoneNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone_number'],
      )!,
      status: $TrustedContactsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      sosSharing: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sos_sharing'],
      )!,
      voiceAuthorized: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}voice_authorized'],
      )!,
      inviteCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}invite_code'],
      ),
      invitedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}invited_at'],
      )!,
      acceptedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}accepted_at'],
      ),
    );
  }

  @override
  $TrustedContactsTable createAlias(String alias) {
    return $TrustedContactsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ContactStatus, String, String> $converterstatus =
      const EnumNameConverter<ContactStatus>(ContactStatus.values);
}

class TrustedContactRow extends DataClass
    implements Insertable<TrustedContactRow> {
  final String id;
  final String ownerUserId;

  /// Set when the contact accepts the invite.
  final String? contactUserId;
  final String contactName;

  /// E.164.
  final String phoneNumber;
  final ContactStatus status;
  final bool sosSharing;
  final bool voiceAuthorized;

  /// Single use; set by the backend while the invite is pending.
  final String? inviteCode;
  final DateTime invitedAt;
  final DateTime? acceptedAt;
  const TrustedContactRow({
    required this.id,
    required this.ownerUserId,
    this.contactUserId,
    required this.contactName,
    required this.phoneNumber,
    required this.status,
    required this.sosSharing,
    required this.voiceAuthorized,
    this.inviteCode,
    required this.invitedAt,
    this.acceptedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner_user_id'] = Variable<String>(ownerUserId);
    if (!nullToAbsent || contactUserId != null) {
      map['contact_user_id'] = Variable<String>(contactUserId);
    }
    map['contact_name'] = Variable<String>(contactName);
    map['phone_number'] = Variable<String>(phoneNumber);
    {
      map['status'] = Variable<String>(
        $TrustedContactsTable.$converterstatus.toSql(status),
      );
    }
    map['sos_sharing'] = Variable<bool>(sosSharing);
    map['voice_authorized'] = Variable<bool>(voiceAuthorized);
    if (!nullToAbsent || inviteCode != null) {
      map['invite_code'] = Variable<String>(inviteCode);
    }
    map['invited_at'] = Variable<DateTime>(invitedAt);
    if (!nullToAbsent || acceptedAt != null) {
      map['accepted_at'] = Variable<DateTime>(acceptedAt);
    }
    return map;
  }

  TrustedContactsCompanion toCompanion(bool nullToAbsent) {
    return TrustedContactsCompanion(
      id: Value(id),
      ownerUserId: Value(ownerUserId),
      contactUserId: contactUserId == null && nullToAbsent
          ? const Value.absent()
          : Value(contactUserId),
      contactName: Value(contactName),
      phoneNumber: Value(phoneNumber),
      status: Value(status),
      sosSharing: Value(sosSharing),
      voiceAuthorized: Value(voiceAuthorized),
      inviteCode: inviteCode == null && nullToAbsent
          ? const Value.absent()
          : Value(inviteCode),
      invitedAt: Value(invitedAt),
      acceptedAt: acceptedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(acceptedAt),
    );
  }

  factory TrustedContactRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrustedContactRow(
      id: serializer.fromJson<String>(json['id']),
      ownerUserId: serializer.fromJson<String>(json['ownerUserId']),
      contactUserId: serializer.fromJson<String?>(json['contactUserId']),
      contactName: serializer.fromJson<String>(json['contactName']),
      phoneNumber: serializer.fromJson<String>(json['phoneNumber']),
      status: $TrustedContactsTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      sosSharing: serializer.fromJson<bool>(json['sosSharing']),
      voiceAuthorized: serializer.fromJson<bool>(json['voiceAuthorized']),
      inviteCode: serializer.fromJson<String?>(json['inviteCode']),
      invitedAt: serializer.fromJson<DateTime>(json['invitedAt']),
      acceptedAt: serializer.fromJson<DateTime?>(json['acceptedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'ownerUserId': serializer.toJson<String>(ownerUserId),
      'contactUserId': serializer.toJson<String?>(contactUserId),
      'contactName': serializer.toJson<String>(contactName),
      'phoneNumber': serializer.toJson<String>(phoneNumber),
      'status': serializer.toJson<String>(
        $TrustedContactsTable.$converterstatus.toJson(status),
      ),
      'sosSharing': serializer.toJson<bool>(sosSharing),
      'voiceAuthorized': serializer.toJson<bool>(voiceAuthorized),
      'inviteCode': serializer.toJson<String?>(inviteCode),
      'invitedAt': serializer.toJson<DateTime>(invitedAt),
      'acceptedAt': serializer.toJson<DateTime?>(acceptedAt),
    };
  }

  TrustedContactRow copyWith({
    String? id,
    String? ownerUserId,
    Value<String?> contactUserId = const Value.absent(),
    String? contactName,
    String? phoneNumber,
    ContactStatus? status,
    bool? sosSharing,
    bool? voiceAuthorized,
    Value<String?> inviteCode = const Value.absent(),
    DateTime? invitedAt,
    Value<DateTime?> acceptedAt = const Value.absent(),
  }) => TrustedContactRow(
    id: id ?? this.id,
    ownerUserId: ownerUserId ?? this.ownerUserId,
    contactUserId: contactUserId.present
        ? contactUserId.value
        : this.contactUserId,
    contactName: contactName ?? this.contactName,
    phoneNumber: phoneNumber ?? this.phoneNumber,
    status: status ?? this.status,
    sosSharing: sosSharing ?? this.sosSharing,
    voiceAuthorized: voiceAuthorized ?? this.voiceAuthorized,
    inviteCode: inviteCode.present ? inviteCode.value : this.inviteCode,
    invitedAt: invitedAt ?? this.invitedAt,
    acceptedAt: acceptedAt.present ? acceptedAt.value : this.acceptedAt,
  );
  TrustedContactRow copyWithCompanion(TrustedContactsCompanion data) {
    return TrustedContactRow(
      id: data.id.present ? data.id.value : this.id,
      ownerUserId: data.ownerUserId.present
          ? data.ownerUserId.value
          : this.ownerUserId,
      contactUserId: data.contactUserId.present
          ? data.contactUserId.value
          : this.contactUserId,
      contactName: data.contactName.present
          ? data.contactName.value
          : this.contactName,
      phoneNumber: data.phoneNumber.present
          ? data.phoneNumber.value
          : this.phoneNumber,
      status: data.status.present ? data.status.value : this.status,
      sosSharing: data.sosSharing.present
          ? data.sosSharing.value
          : this.sosSharing,
      voiceAuthorized: data.voiceAuthorized.present
          ? data.voiceAuthorized.value
          : this.voiceAuthorized,
      inviteCode: data.inviteCode.present
          ? data.inviteCode.value
          : this.inviteCode,
      invitedAt: data.invitedAt.present ? data.invitedAt.value : this.invitedAt,
      acceptedAt: data.acceptedAt.present
          ? data.acceptedAt.value
          : this.acceptedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrustedContactRow(')
          ..write('id: $id, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('contactUserId: $contactUserId, ')
          ..write('contactName: $contactName, ')
          ..write('phoneNumber: $phoneNumber, ')
          ..write('status: $status, ')
          ..write('sosSharing: $sosSharing, ')
          ..write('voiceAuthorized: $voiceAuthorized, ')
          ..write('inviteCode: $inviteCode, ')
          ..write('invitedAt: $invitedAt, ')
          ..write('acceptedAt: $acceptedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    ownerUserId,
    contactUserId,
    contactName,
    phoneNumber,
    status,
    sosSharing,
    voiceAuthorized,
    inviteCode,
    invitedAt,
    acceptedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrustedContactRow &&
          other.id == this.id &&
          other.ownerUserId == this.ownerUserId &&
          other.contactUserId == this.contactUserId &&
          other.contactName == this.contactName &&
          other.phoneNumber == this.phoneNumber &&
          other.status == this.status &&
          other.sosSharing == this.sosSharing &&
          other.voiceAuthorized == this.voiceAuthorized &&
          other.inviteCode == this.inviteCode &&
          other.invitedAt == this.invitedAt &&
          other.acceptedAt == this.acceptedAt);
}

class TrustedContactsCompanion extends UpdateCompanion<TrustedContactRow> {
  final Value<String> id;
  final Value<String> ownerUserId;
  final Value<String?> contactUserId;
  final Value<String> contactName;
  final Value<String> phoneNumber;
  final Value<ContactStatus> status;
  final Value<bool> sosSharing;
  final Value<bool> voiceAuthorized;
  final Value<String?> inviteCode;
  final Value<DateTime> invitedAt;
  final Value<DateTime?> acceptedAt;
  final Value<int> rowid;
  const TrustedContactsCompanion({
    this.id = const Value.absent(),
    this.ownerUserId = const Value.absent(),
    this.contactUserId = const Value.absent(),
    this.contactName = const Value.absent(),
    this.phoneNumber = const Value.absent(),
    this.status = const Value.absent(),
    this.sosSharing = const Value.absent(),
    this.voiceAuthorized = const Value.absent(),
    this.inviteCode = const Value.absent(),
    this.invitedAt = const Value.absent(),
    this.acceptedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TrustedContactsCompanion.insert({
    required String id,
    required String ownerUserId,
    this.contactUserId = const Value.absent(),
    required String contactName,
    required String phoneNumber,
    required ContactStatus status,
    required bool sosSharing,
    required bool voiceAuthorized,
    this.inviteCode = const Value.absent(),
    required DateTime invitedAt,
    this.acceptedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       ownerUserId = Value(ownerUserId),
       contactName = Value(contactName),
       phoneNumber = Value(phoneNumber),
       status = Value(status),
       sosSharing = Value(sosSharing),
       voiceAuthorized = Value(voiceAuthorized),
       invitedAt = Value(invitedAt);
  static Insertable<TrustedContactRow> custom({
    Expression<String>? id,
    Expression<String>? ownerUserId,
    Expression<String>? contactUserId,
    Expression<String>? contactName,
    Expression<String>? phoneNumber,
    Expression<String>? status,
    Expression<bool>? sosSharing,
    Expression<bool>? voiceAuthorized,
    Expression<String>? inviteCode,
    Expression<DateTime>? invitedAt,
    Expression<DateTime>? acceptedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerUserId != null) 'owner_user_id': ownerUserId,
      if (contactUserId != null) 'contact_user_id': contactUserId,
      if (contactName != null) 'contact_name': contactName,
      if (phoneNumber != null) 'phone_number': phoneNumber,
      if (status != null) 'status': status,
      if (sosSharing != null) 'sos_sharing': sosSharing,
      if (voiceAuthorized != null) 'voice_authorized': voiceAuthorized,
      if (inviteCode != null) 'invite_code': inviteCode,
      if (invitedAt != null) 'invited_at': invitedAt,
      if (acceptedAt != null) 'accepted_at': acceptedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TrustedContactsCompanion copyWith({
    Value<String>? id,
    Value<String>? ownerUserId,
    Value<String?>? contactUserId,
    Value<String>? contactName,
    Value<String>? phoneNumber,
    Value<ContactStatus>? status,
    Value<bool>? sosSharing,
    Value<bool>? voiceAuthorized,
    Value<String?>? inviteCode,
    Value<DateTime>? invitedAt,
    Value<DateTime?>? acceptedAt,
    Value<int>? rowid,
  }) {
    return TrustedContactsCompanion(
      id: id ?? this.id,
      ownerUserId: ownerUserId ?? this.ownerUserId,
      contactUserId: contactUserId ?? this.contactUserId,
      contactName: contactName ?? this.contactName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      status: status ?? this.status,
      sosSharing: sosSharing ?? this.sosSharing,
      voiceAuthorized: voiceAuthorized ?? this.voiceAuthorized,
      inviteCode: inviteCode ?? this.inviteCode,
      invitedAt: invitedAt ?? this.invitedAt,
      acceptedAt: acceptedAt ?? this.acceptedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerUserId.present) {
      map['owner_user_id'] = Variable<String>(ownerUserId.value);
    }
    if (contactUserId.present) {
      map['contact_user_id'] = Variable<String>(contactUserId.value);
    }
    if (contactName.present) {
      map['contact_name'] = Variable<String>(contactName.value);
    }
    if (phoneNumber.present) {
      map['phone_number'] = Variable<String>(phoneNumber.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $TrustedContactsTable.$converterstatus.toSql(status.value),
      );
    }
    if (sosSharing.present) {
      map['sos_sharing'] = Variable<bool>(sosSharing.value);
    }
    if (voiceAuthorized.present) {
      map['voice_authorized'] = Variable<bool>(voiceAuthorized.value);
    }
    if (inviteCode.present) {
      map['invite_code'] = Variable<String>(inviteCode.value);
    }
    if (invitedAt.present) {
      map['invited_at'] = Variable<DateTime>(invitedAt.value);
    }
    if (acceptedAt.present) {
      map['accepted_at'] = Variable<DateTime>(acceptedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrustedContactsCompanion(')
          ..write('id: $id, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('contactUserId: $contactUserId, ')
          ..write('contactName: $contactName, ')
          ..write('phoneNumber: $phoneNumber, ')
          ..write('status: $status, ')
          ..write('sosSharing: $sosSharing, ')
          ..write('voiceAuthorized: $voiceAuthorized, ')
          ..write('inviteCode: $inviteCode, ')
          ..write('invitedAt: $invitedAt, ')
          ..write('acceptedAt: $acceptedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $JourneysTable extends Journeys
    with TableInfo<$JourneysTable, JourneyRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $JourneysTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _destinationNameMeta = const VerificationMeta(
    'destinationName',
  );
  @override
  late final GeneratedColumn<String> destinationName = GeneratedColumn<String>(
    'destination_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _destinationLatitudeMeta =
      const VerificationMeta('destinationLatitude');
  @override
  late final GeneratedColumn<double> destinationLatitude =
      GeneratedColumn<double>(
        'destination_latitude',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _destinationLongitudeMeta =
      const VerificationMeta('destinationLongitude');
  @override
  late final GeneratedColumn<double> destinationLongitude =
      GeneratedColumn<double>(
        'destination_longitude',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _plannedRouteMeta = const VerificationMeta(
    'plannedRoute',
  );
  @override
  late final GeneratedColumn<String> plannedRoute = GeneratedColumn<String>(
    'planned_route',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expectedArrivalAtMeta = const VerificationMeta(
    'expectedArrivalAt',
  );
  @override
  late final GeneratedColumn<DateTime> expectedArrivalAt =
      GeneratedColumn<DateTime>(
        'expected_arrival_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta(
    'endedAt',
  );
  @override
  late final GeneratedColumn<DateTime> endedAt = GeneratedColumn<DateTime>(
    'ended_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<JourneyStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<JourneyStatus>($JourneysTable.$converterstatus);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    destinationName,
    destinationLatitude,
    destinationLongitude,
    plannedRoute,
    expectedArrivalAt,
    startedAt,
    endedAt,
    status,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'journeys';
  @override
  VerificationContext validateIntegrity(
    Insertable<JourneyRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('destination_name')) {
      context.handle(
        _destinationNameMeta,
        destinationName.isAcceptableOrUnknown(
          data['destination_name']!,
          _destinationNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_destinationNameMeta);
    }
    if (data.containsKey('destination_latitude')) {
      context.handle(
        _destinationLatitudeMeta,
        destinationLatitude.isAcceptableOrUnknown(
          data['destination_latitude']!,
          _destinationLatitudeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_destinationLatitudeMeta);
    }
    if (data.containsKey('destination_longitude')) {
      context.handle(
        _destinationLongitudeMeta,
        destinationLongitude.isAcceptableOrUnknown(
          data['destination_longitude']!,
          _destinationLongitudeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_destinationLongitudeMeta);
    }
    if (data.containsKey('planned_route')) {
      context.handle(
        _plannedRouteMeta,
        plannedRoute.isAcceptableOrUnknown(
          data['planned_route']!,
          _plannedRouteMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_plannedRouteMeta);
    }
    if (data.containsKey('expected_arrival_at')) {
      context.handle(
        _expectedArrivalAtMeta,
        expectedArrivalAt.isAcceptableOrUnknown(
          data['expected_arrival_at']!,
          _expectedArrivalAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_expectedArrivalAtMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('ended_at')) {
      context.handle(
        _endedAtMeta,
        endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  JourneyRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return JourneyRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      destinationName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}destination_name'],
      )!,
      destinationLatitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}destination_latitude'],
      )!,
      destinationLongitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}destination_longitude'],
      )!,
      plannedRoute: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}planned_route'],
      )!,
      expectedArrivalAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}expected_arrival_at'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ended_at'],
      ),
      status: $JourneysTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
    );
  }

  @override
  $JourneysTable createAlias(String alias) {
    return $JourneysTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<JourneyStatus, String, String> $converterstatus =
      const EnumNameConverter<JourneyStatus>(JourneyStatus.values);
}

class JourneyRow extends DataClass implements Insertable<JourneyRow> {
  final String id;
  final String userId;
  final String destinationName;

  /// Degrees.
  final double destinationLatitude;
  final double destinationLongitude;

  /// The encoded driving route taken at the start (device only).
  final String plannedRoute;

  /// Device only.
  final DateTime expectedArrivalAt;
  final DateTime startedAt;
  final DateTime? endedAt;
  final JourneyStatus status;
  const JourneyRow({
    required this.id,
    required this.userId,
    required this.destinationName,
    required this.destinationLatitude,
    required this.destinationLongitude,
    required this.plannedRoute,
    required this.expectedArrivalAt,
    required this.startedAt,
    this.endedAt,
    required this.status,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['destination_name'] = Variable<String>(destinationName);
    map['destination_latitude'] = Variable<double>(destinationLatitude);
    map['destination_longitude'] = Variable<double>(destinationLongitude);
    map['planned_route'] = Variable<String>(plannedRoute);
    map['expected_arrival_at'] = Variable<DateTime>(expectedArrivalAt);
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || endedAt != null) {
      map['ended_at'] = Variable<DateTime>(endedAt);
    }
    {
      map['status'] = Variable<String>(
        $JourneysTable.$converterstatus.toSql(status),
      );
    }
    return map;
  }

  JourneysCompanion toCompanion(bool nullToAbsent) {
    return JourneysCompanion(
      id: Value(id),
      userId: Value(userId),
      destinationName: Value(destinationName),
      destinationLatitude: Value(destinationLatitude),
      destinationLongitude: Value(destinationLongitude),
      plannedRoute: Value(plannedRoute),
      expectedArrivalAt: Value(expectedArrivalAt),
      startedAt: Value(startedAt),
      endedAt: endedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endedAt),
      status: Value(status),
    );
  }

  factory JourneyRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return JourneyRow(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      destinationName: serializer.fromJson<String>(json['destinationName']),
      destinationLatitude: serializer.fromJson<double>(
        json['destinationLatitude'],
      ),
      destinationLongitude: serializer.fromJson<double>(
        json['destinationLongitude'],
      ),
      plannedRoute: serializer.fromJson<String>(json['plannedRoute']),
      expectedArrivalAt: serializer.fromJson<DateTime>(
        json['expectedArrivalAt'],
      ),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      endedAt: serializer.fromJson<DateTime?>(json['endedAt']),
      status: $JourneysTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'destinationName': serializer.toJson<String>(destinationName),
      'destinationLatitude': serializer.toJson<double>(destinationLatitude),
      'destinationLongitude': serializer.toJson<double>(destinationLongitude),
      'plannedRoute': serializer.toJson<String>(plannedRoute),
      'expectedArrivalAt': serializer.toJson<DateTime>(expectedArrivalAt),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'endedAt': serializer.toJson<DateTime?>(endedAt),
      'status': serializer.toJson<String>(
        $JourneysTable.$converterstatus.toJson(status),
      ),
    };
  }

  JourneyRow copyWith({
    String? id,
    String? userId,
    String? destinationName,
    double? destinationLatitude,
    double? destinationLongitude,
    String? plannedRoute,
    DateTime? expectedArrivalAt,
    DateTime? startedAt,
    Value<DateTime?> endedAt = const Value.absent(),
    JourneyStatus? status,
  }) => JourneyRow(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    destinationName: destinationName ?? this.destinationName,
    destinationLatitude: destinationLatitude ?? this.destinationLatitude,
    destinationLongitude: destinationLongitude ?? this.destinationLongitude,
    plannedRoute: plannedRoute ?? this.plannedRoute,
    expectedArrivalAt: expectedArrivalAt ?? this.expectedArrivalAt,
    startedAt: startedAt ?? this.startedAt,
    endedAt: endedAt.present ? endedAt.value : this.endedAt,
    status: status ?? this.status,
  );
  JourneyRow copyWithCompanion(JourneysCompanion data) {
    return JourneyRow(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      destinationName: data.destinationName.present
          ? data.destinationName.value
          : this.destinationName,
      destinationLatitude: data.destinationLatitude.present
          ? data.destinationLatitude.value
          : this.destinationLatitude,
      destinationLongitude: data.destinationLongitude.present
          ? data.destinationLongitude.value
          : this.destinationLongitude,
      plannedRoute: data.plannedRoute.present
          ? data.plannedRoute.value
          : this.plannedRoute,
      expectedArrivalAt: data.expectedArrivalAt.present
          ? data.expectedArrivalAt.value
          : this.expectedArrivalAt,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
      status: data.status.present ? data.status.value : this.status,
    );
  }

  @override
  String toString() {
    return (StringBuffer('JourneyRow(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('destinationName: $destinationName, ')
          ..write('destinationLatitude: $destinationLatitude, ')
          ..write('destinationLongitude: $destinationLongitude, ')
          ..write('plannedRoute: $plannedRoute, ')
          ..write('expectedArrivalAt: $expectedArrivalAt, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    destinationName,
    destinationLatitude,
    destinationLongitude,
    plannedRoute,
    expectedArrivalAt,
    startedAt,
    endedAt,
    status,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is JourneyRow &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.destinationName == this.destinationName &&
          other.destinationLatitude == this.destinationLatitude &&
          other.destinationLongitude == this.destinationLongitude &&
          other.plannedRoute == this.plannedRoute &&
          other.expectedArrivalAt == this.expectedArrivalAt &&
          other.startedAt == this.startedAt &&
          other.endedAt == this.endedAt &&
          other.status == this.status);
}

class JourneysCompanion extends UpdateCompanion<JourneyRow> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> destinationName;
  final Value<double> destinationLatitude;
  final Value<double> destinationLongitude;
  final Value<String> plannedRoute;
  final Value<DateTime> expectedArrivalAt;
  final Value<DateTime> startedAt;
  final Value<DateTime?> endedAt;
  final Value<JourneyStatus> status;
  final Value<int> rowid;
  const JourneysCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.destinationName = const Value.absent(),
    this.destinationLatitude = const Value.absent(),
    this.destinationLongitude = const Value.absent(),
    this.plannedRoute = const Value.absent(),
    this.expectedArrivalAt = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.status = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  JourneysCompanion.insert({
    required String id,
    required String userId,
    required String destinationName,
    required double destinationLatitude,
    required double destinationLongitude,
    required String plannedRoute,
    required DateTime expectedArrivalAt,
    required DateTime startedAt,
    this.endedAt = const Value.absent(),
    required JourneyStatus status,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       userId = Value(userId),
       destinationName = Value(destinationName),
       destinationLatitude = Value(destinationLatitude),
       destinationLongitude = Value(destinationLongitude),
       plannedRoute = Value(plannedRoute),
       expectedArrivalAt = Value(expectedArrivalAt),
       startedAt = Value(startedAt),
       status = Value(status);
  static Insertable<JourneyRow> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? destinationName,
    Expression<double>? destinationLatitude,
    Expression<double>? destinationLongitude,
    Expression<String>? plannedRoute,
    Expression<DateTime>? expectedArrivalAt,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? endedAt,
    Expression<String>? status,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (destinationName != null) 'destination_name': destinationName,
      if (destinationLatitude != null)
        'destination_latitude': destinationLatitude,
      if (destinationLongitude != null)
        'destination_longitude': destinationLongitude,
      if (plannedRoute != null) 'planned_route': plannedRoute,
      if (expectedArrivalAt != null) 'expected_arrival_at': expectedArrivalAt,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (status != null) 'status': status,
      if (rowid != null) 'rowid': rowid,
    });
  }

  JourneysCompanion copyWith({
    Value<String>? id,
    Value<String>? userId,
    Value<String>? destinationName,
    Value<double>? destinationLatitude,
    Value<double>? destinationLongitude,
    Value<String>? plannedRoute,
    Value<DateTime>? expectedArrivalAt,
    Value<DateTime>? startedAt,
    Value<DateTime?>? endedAt,
    Value<JourneyStatus>? status,
    Value<int>? rowid,
  }) {
    return JourneysCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      destinationName: destinationName ?? this.destinationName,
      destinationLatitude: destinationLatitude ?? this.destinationLatitude,
      destinationLongitude: destinationLongitude ?? this.destinationLongitude,
      plannedRoute: plannedRoute ?? this.plannedRoute,
      expectedArrivalAt: expectedArrivalAt ?? this.expectedArrivalAt,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      status: status ?? this.status,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (destinationName.present) {
      map['destination_name'] = Variable<String>(destinationName.value);
    }
    if (destinationLatitude.present) {
      map['destination_latitude'] = Variable<double>(destinationLatitude.value);
    }
    if (destinationLongitude.present) {
      map['destination_longitude'] = Variable<double>(
        destinationLongitude.value,
      );
    }
    if (plannedRoute.present) {
      map['planned_route'] = Variable<String>(plannedRoute.value);
    }
    if (expectedArrivalAt.present) {
      map['expected_arrival_at'] = Variable<DateTime>(expectedArrivalAt.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<DateTime>(endedAt.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $JourneysTable.$converterstatus.toSql(status.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('JourneysCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('destinationName: $destinationName, ')
          ..write('destinationLatitude: $destinationLatitude, ')
          ..write('destinationLongitude: $destinationLongitude, ')
          ..write('plannedRoute: $plannedRoute, ')
          ..write('expectedArrivalAt: $expectedArrivalAt, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('status: $status, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $JourneyLocationsTable extends JourneyLocations
    with TableInfo<$JourneyLocationsTable, JourneyLocationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $JourneyLocationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _journeyIdMeta = const VerificationMeta(
    'journeyId',
  );
  @override
  late final GeneratedColumn<String> journeyId = GeneratedColumn<String>(
    'journey_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES journeys (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accuracyMetersMeta = const VerificationMeta(
    'accuracyMeters',
  );
  @override
  late final GeneratedColumn<double> accuracyMeters = GeneratedColumn<double>(
    'accuracy_meters',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordedAtMeta = const VerificationMeta(
    'recordedAt',
  );
  @override
  late final GeneratedColumn<DateTime> recordedAt = GeneratedColumn<DateTime>(
    'recorded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    journeyId,
    latitude,
    longitude,
    accuracyMeters,
    recordedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'journey_locations';
  @override
  VerificationContext validateIntegrity(
    Insertable<JourneyLocationRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('journey_id')) {
      context.handle(
        _journeyIdMeta,
        journeyId.isAcceptableOrUnknown(data['journey_id']!, _journeyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_journeyIdMeta);
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_latitudeMeta);
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_longitudeMeta);
    }
    if (data.containsKey('accuracy_meters')) {
      context.handle(
        _accuracyMetersMeta,
        accuracyMeters.isAcceptableOrUnknown(
          data['accuracy_meters']!,
          _accuracyMetersMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_accuracyMetersMeta);
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
        _recordedAtMeta,
        recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_recordedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  JourneyLocationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return JourneyLocationRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      journeyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}journey_id'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      )!,
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      )!,
      accuracyMeters: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}accuracy_meters'],
      )!,
      recordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}recorded_at'],
      )!,
    );
  }

  @override
  $JourneyLocationsTable createAlias(String alias) {
    return $JourneyLocationsTable(attachedDatabase, alias);
  }
}

class JourneyLocationRow extends DataClass
    implements Insertable<JourneyLocationRow> {
  final String id;
  final String journeyId;

  /// Degrees.
  final double latitude;
  final double longitude;

  /// Metres.
  final double accuracyMeters;
  final DateTime recordedAt;
  const JourneyLocationRow({
    required this.id,
    required this.journeyId,
    required this.latitude,
    required this.longitude,
    required this.accuracyMeters,
    required this.recordedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['journey_id'] = Variable<String>(journeyId);
    map['latitude'] = Variable<double>(latitude);
    map['longitude'] = Variable<double>(longitude);
    map['accuracy_meters'] = Variable<double>(accuracyMeters);
    map['recorded_at'] = Variable<DateTime>(recordedAt);
    return map;
  }

  JourneyLocationsCompanion toCompanion(bool nullToAbsent) {
    return JourneyLocationsCompanion(
      id: Value(id),
      journeyId: Value(journeyId),
      latitude: Value(latitude),
      longitude: Value(longitude),
      accuracyMeters: Value(accuracyMeters),
      recordedAt: Value(recordedAt),
    );
  }

  factory JourneyLocationRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return JourneyLocationRow(
      id: serializer.fromJson<String>(json['id']),
      journeyId: serializer.fromJson<String>(json['journeyId']),
      latitude: serializer.fromJson<double>(json['latitude']),
      longitude: serializer.fromJson<double>(json['longitude']),
      accuracyMeters: serializer.fromJson<double>(json['accuracyMeters']),
      recordedAt: serializer.fromJson<DateTime>(json['recordedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'journeyId': serializer.toJson<String>(journeyId),
      'latitude': serializer.toJson<double>(latitude),
      'longitude': serializer.toJson<double>(longitude),
      'accuracyMeters': serializer.toJson<double>(accuracyMeters),
      'recordedAt': serializer.toJson<DateTime>(recordedAt),
    };
  }

  JourneyLocationRow copyWith({
    String? id,
    String? journeyId,
    double? latitude,
    double? longitude,
    double? accuracyMeters,
    DateTime? recordedAt,
  }) => JourneyLocationRow(
    id: id ?? this.id,
    journeyId: journeyId ?? this.journeyId,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    accuracyMeters: accuracyMeters ?? this.accuracyMeters,
    recordedAt: recordedAt ?? this.recordedAt,
  );
  JourneyLocationRow copyWithCompanion(JourneyLocationsCompanion data) {
    return JourneyLocationRow(
      id: data.id.present ? data.id.value : this.id,
      journeyId: data.journeyId.present ? data.journeyId.value : this.journeyId,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      accuracyMeters: data.accuracyMeters.present
          ? data.accuracyMeters.value
          : this.accuracyMeters,
      recordedAt: data.recordedAt.present
          ? data.recordedAt.value
          : this.recordedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('JourneyLocationRow(')
          ..write('id: $id, ')
          ..write('journeyId: $journeyId, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('accuracyMeters: $accuracyMeters, ')
          ..write('recordedAt: $recordedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    journeyId,
    latitude,
    longitude,
    accuracyMeters,
    recordedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is JourneyLocationRow &&
          other.id == this.id &&
          other.journeyId == this.journeyId &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.accuracyMeters == this.accuracyMeters &&
          other.recordedAt == this.recordedAt);
}

class JourneyLocationsCompanion extends UpdateCompanion<JourneyLocationRow> {
  final Value<String> id;
  final Value<String> journeyId;
  final Value<double> latitude;
  final Value<double> longitude;
  final Value<double> accuracyMeters;
  final Value<DateTime> recordedAt;
  final Value<int> rowid;
  const JourneyLocationsCompanion({
    this.id = const Value.absent(),
    this.journeyId = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.accuracyMeters = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  JourneyLocationsCompanion.insert({
    required String id,
    required String journeyId,
    required double latitude,
    required double longitude,
    required double accuracyMeters,
    required DateTime recordedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       journeyId = Value(journeyId),
       latitude = Value(latitude),
       longitude = Value(longitude),
       accuracyMeters = Value(accuracyMeters),
       recordedAt = Value(recordedAt);
  static Insertable<JourneyLocationRow> custom({
    Expression<String>? id,
    Expression<String>? journeyId,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<double>? accuracyMeters,
    Expression<DateTime>? recordedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (journeyId != null) 'journey_id': journeyId,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (accuracyMeters != null) 'accuracy_meters': accuracyMeters,
      if (recordedAt != null) 'recorded_at': recordedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  JourneyLocationsCompanion copyWith({
    Value<String>? id,
    Value<String>? journeyId,
    Value<double>? latitude,
    Value<double>? longitude,
    Value<double>? accuracyMeters,
    Value<DateTime>? recordedAt,
    Value<int>? rowid,
  }) {
    return JourneyLocationsCompanion(
      id: id ?? this.id,
      journeyId: journeyId ?? this.journeyId,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      accuracyMeters: accuracyMeters ?? this.accuracyMeters,
      recordedAt: recordedAt ?? this.recordedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (journeyId.present) {
      map['journey_id'] = Variable<String>(journeyId.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (accuracyMeters.present) {
      map['accuracy_meters'] = Variable<double>(accuracyMeters.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<DateTime>(recordedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('JourneyLocationsCompanion(')
          ..write('id: $id, ')
          ..write('journeyId: $journeyId, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('accuracyMeters: $accuracyMeters, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $IncidentsTable extends Incidents
    with TableInfo<$IncidentsTable, IncidentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $IncidentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<IncidentTrigger, String> trigger =
      GeneratedColumn<String>(
        'trigger',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<IncidentTrigger>($IncidentsTable.$convertertrigger);
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta(
    'endedAt',
  );
  @override
  late final GeneratedColumn<DateTime> endedAt = GeneratedColumn<DateTime>(
    'ended_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<SyncStatus, String> syncStatus =
      GeneratedColumn<String>(
        'sync_status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<SyncStatus>($IncidentsTable.$convertersyncStatus);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    trigger,
    startedAt,
    endedAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'incidents';
  @override
  VerificationContext validateIntegrity(
    Insertable<IncidentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('ended_at')) {
      context.handle(
        _endedAtMeta,
        endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  IncidentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return IncidentRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      trigger: $IncidentsTable.$convertertrigger.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}trigger'],
        )!,
      ),
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ended_at'],
      ),
      syncStatus: $IncidentsTable.$convertersyncStatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}sync_status'],
        )!,
      ),
    );
  }

  @override
  $IncidentsTable createAlias(String alias) {
    return $IncidentsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<IncidentTrigger, String, String> $convertertrigger =
      const EnumNameConverter<IncidentTrigger>(IncidentTrigger.values);
  static JsonTypeConverter2<SyncStatus, String, String> $convertersyncStatus =
      const EnumNameConverter<SyncStatus>(SyncStatus.values);
}

class IncidentRow extends DataClass implements Insertable<IncidentRow> {
  final String id;
  final String userId;
  final IncidentTrigger trigger;
  final DateTime startedAt;

  /// Null while the emergency is active; set once, when the user confirms
  /// "I'm safe".
  final DateTime? endedAt;
  final SyncStatus syncStatus;
  const IncidentRow({
    required this.id,
    required this.userId,
    required this.trigger,
    required this.startedAt,
    this.endedAt,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    {
      map['trigger'] = Variable<String>(
        $IncidentsTable.$convertertrigger.toSql(trigger),
      );
    }
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || endedAt != null) {
      map['ended_at'] = Variable<DateTime>(endedAt);
    }
    {
      map['sync_status'] = Variable<String>(
        $IncidentsTable.$convertersyncStatus.toSql(syncStatus),
      );
    }
    return map;
  }

  IncidentsCompanion toCompanion(bool nullToAbsent) {
    return IncidentsCompanion(
      id: Value(id),
      userId: Value(userId),
      trigger: Value(trigger),
      startedAt: Value(startedAt),
      endedAt: endedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory IncidentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return IncidentRow(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      trigger: $IncidentsTable.$convertertrigger.fromJson(
        serializer.fromJson<String>(json['trigger']),
      ),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      endedAt: serializer.fromJson<DateTime?>(json['endedAt']),
      syncStatus: $IncidentsTable.$convertersyncStatus.fromJson(
        serializer.fromJson<String>(json['syncStatus']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'trigger': serializer.toJson<String>(
        $IncidentsTable.$convertertrigger.toJson(trigger),
      ),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'endedAt': serializer.toJson<DateTime?>(endedAt),
      'syncStatus': serializer.toJson<String>(
        $IncidentsTable.$convertersyncStatus.toJson(syncStatus),
      ),
    };
  }

  IncidentRow copyWith({
    String? id,
    String? userId,
    IncidentTrigger? trigger,
    DateTime? startedAt,
    Value<DateTime?> endedAt = const Value.absent(),
    SyncStatus? syncStatus,
  }) => IncidentRow(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    trigger: trigger ?? this.trigger,
    startedAt: startedAt ?? this.startedAt,
    endedAt: endedAt.present ? endedAt.value : this.endedAt,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  IncidentRow copyWithCompanion(IncidentsCompanion data) {
    return IncidentRow(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      trigger: data.trigger.present ? data.trigger.value : this.trigger,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('IncidentRow(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('trigger: $trigger, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, userId, trigger, startedAt, endedAt, syncStatus);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is IncidentRow &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.trigger == this.trigger &&
          other.startedAt == this.startedAt &&
          other.endedAt == this.endedAt &&
          other.syncStatus == this.syncStatus);
}

class IncidentsCompanion extends UpdateCompanion<IncidentRow> {
  final Value<String> id;
  final Value<String> userId;
  final Value<IncidentTrigger> trigger;
  final Value<DateTime> startedAt;
  final Value<DateTime?> endedAt;
  final Value<SyncStatus> syncStatus;
  final Value<int> rowid;
  const IncidentsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.trigger = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  IncidentsCompanion.insert({
    required String id,
    required String userId,
    required IncidentTrigger trigger,
    required DateTime startedAt,
    this.endedAt = const Value.absent(),
    required SyncStatus syncStatus,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       userId = Value(userId),
       trigger = Value(trigger),
       startedAt = Value(startedAt),
       syncStatus = Value(syncStatus);
  static Insertable<IncidentRow> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? trigger,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? endedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (trigger != null) 'trigger': trigger,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  IncidentsCompanion copyWith({
    Value<String>? id,
    Value<String>? userId,
    Value<IncidentTrigger>? trigger,
    Value<DateTime>? startedAt,
    Value<DateTime?>? endedAt,
    Value<SyncStatus>? syncStatus,
    Value<int>? rowid,
  }) {
    return IncidentsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      trigger: trigger ?? this.trigger,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (trigger.present) {
      map['trigger'] = Variable<String>(
        $IncidentsTable.$convertertrigger.toSql(trigger.value),
      );
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<DateTime>(endedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(
        $IncidentsTable.$convertersyncStatus.toSql(syncStatus.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('IncidentsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('trigger: $trigger, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RiskEventsTable extends RiskEvents
    with TableInfo<$RiskEventsTable, RiskEventRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RiskEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _journeyIdMeta = const VerificationMeta(
    'journeyId',
  );
  @override
  late final GeneratedColumn<String> journeyId = GeneratedColumn<String>(
    'journey_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES journeys (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _incidentIdMeta = const VerificationMeta(
    'incidentId',
  );
  @override
  late final GeneratedColumn<String> incidentId = GeneratedColumn<String>(
    'incident_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES incidents (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<RiskEventReason, String> reason =
      GeneratedColumn<String>(
        'reason',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<RiskEventReason>($RiskEventsTable.$converterreason);
  static const VerificationMeta _occurredAtMeta = const VerificationMeta(
    'occurredAt',
  );
  @override
  late final GeneratedColumn<DateTime> occurredAt = GeneratedColumn<DateTime>(
    'occurred_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<SafetyCheckOutcome, String>
  outcome = GeneratedColumn<String>(
    'outcome',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<SafetyCheckOutcome>($RiskEventsTable.$converteroutcome);
  static const VerificationMeta _respondedAtMeta = const VerificationMeta(
    'respondedAt',
  );
  @override
  late final GeneratedColumn<DateTime> respondedAt = GeneratedColumn<DateTime>(
    'responded_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    journeyId,
    incidentId,
    reason,
    occurredAt,
    outcome,
    respondedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'risk_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<RiskEventRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('journey_id')) {
      context.handle(
        _journeyIdMeta,
        journeyId.isAcceptableOrUnknown(data['journey_id']!, _journeyIdMeta),
      );
    }
    if (data.containsKey('incident_id')) {
      context.handle(
        _incidentIdMeta,
        incidentId.isAcceptableOrUnknown(data['incident_id']!, _incidentIdMeta),
      );
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
        _occurredAtMeta,
        occurredAt.isAcceptableOrUnknown(data['occurred_at']!, _occurredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
    }
    if (data.containsKey('responded_at')) {
      context.handle(
        _respondedAtMeta,
        respondedAt.isAcceptableOrUnknown(
          data['responded_at']!,
          _respondedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RiskEventRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RiskEventRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      journeyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}journey_id'],
      ),
      incidentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}incident_id'],
      ),
      reason: $RiskEventsTable.$converterreason.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}reason'],
        )!,
      ),
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}occurred_at'],
      )!,
      outcome: $RiskEventsTable.$converteroutcome.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}outcome'],
        )!,
      ),
      respondedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}responded_at'],
      ),
    );
  }

  @override
  $RiskEventsTable createAlias(String alias) {
    return $RiskEventsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<RiskEventReason, String, String> $converterreason =
      const EnumNameConverter<RiskEventReason>(RiskEventReason.values);
  static JsonTypeConverter2<SafetyCheckOutcome, String, String>
  $converteroutcome = const EnumNameConverter<SafetyCheckOutcome>(
    SafetyCheckOutcome.values,
  );
}

class RiskEventRow extends DataClass implements Insertable<RiskEventRow> {
  final String id;
  final String userId;
  final String? journeyId;

  /// Set when the safety check led to an emergency.
  final String? incidentId;
  final RiskEventReason reason;
  final DateTime occurredAt;
  final SafetyCheckOutcome outcome;
  final DateTime? respondedAt;
  const RiskEventRow({
    required this.id,
    required this.userId,
    this.journeyId,
    this.incidentId,
    required this.reason,
    required this.occurredAt,
    required this.outcome,
    this.respondedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    if (!nullToAbsent || journeyId != null) {
      map['journey_id'] = Variable<String>(journeyId);
    }
    if (!nullToAbsent || incidentId != null) {
      map['incident_id'] = Variable<String>(incidentId);
    }
    {
      map['reason'] = Variable<String>(
        $RiskEventsTable.$converterreason.toSql(reason),
      );
    }
    map['occurred_at'] = Variable<DateTime>(occurredAt);
    {
      map['outcome'] = Variable<String>(
        $RiskEventsTable.$converteroutcome.toSql(outcome),
      );
    }
    if (!nullToAbsent || respondedAt != null) {
      map['responded_at'] = Variable<DateTime>(respondedAt);
    }
    return map;
  }

  RiskEventsCompanion toCompanion(bool nullToAbsent) {
    return RiskEventsCompanion(
      id: Value(id),
      userId: Value(userId),
      journeyId: journeyId == null && nullToAbsent
          ? const Value.absent()
          : Value(journeyId),
      incidentId: incidentId == null && nullToAbsent
          ? const Value.absent()
          : Value(incidentId),
      reason: Value(reason),
      occurredAt: Value(occurredAt),
      outcome: Value(outcome),
      respondedAt: respondedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(respondedAt),
    );
  }

  factory RiskEventRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RiskEventRow(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      journeyId: serializer.fromJson<String?>(json['journeyId']),
      incidentId: serializer.fromJson<String?>(json['incidentId']),
      reason: $RiskEventsTable.$converterreason.fromJson(
        serializer.fromJson<String>(json['reason']),
      ),
      occurredAt: serializer.fromJson<DateTime>(json['occurredAt']),
      outcome: $RiskEventsTable.$converteroutcome.fromJson(
        serializer.fromJson<String>(json['outcome']),
      ),
      respondedAt: serializer.fromJson<DateTime?>(json['respondedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'journeyId': serializer.toJson<String?>(journeyId),
      'incidentId': serializer.toJson<String?>(incidentId),
      'reason': serializer.toJson<String>(
        $RiskEventsTable.$converterreason.toJson(reason),
      ),
      'occurredAt': serializer.toJson<DateTime>(occurredAt),
      'outcome': serializer.toJson<String>(
        $RiskEventsTable.$converteroutcome.toJson(outcome),
      ),
      'respondedAt': serializer.toJson<DateTime?>(respondedAt),
    };
  }

  RiskEventRow copyWith({
    String? id,
    String? userId,
    Value<String?> journeyId = const Value.absent(),
    Value<String?> incidentId = const Value.absent(),
    RiskEventReason? reason,
    DateTime? occurredAt,
    SafetyCheckOutcome? outcome,
    Value<DateTime?> respondedAt = const Value.absent(),
  }) => RiskEventRow(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    journeyId: journeyId.present ? journeyId.value : this.journeyId,
    incidentId: incidentId.present ? incidentId.value : this.incidentId,
    reason: reason ?? this.reason,
    occurredAt: occurredAt ?? this.occurredAt,
    outcome: outcome ?? this.outcome,
    respondedAt: respondedAt.present ? respondedAt.value : this.respondedAt,
  );
  RiskEventRow copyWithCompanion(RiskEventsCompanion data) {
    return RiskEventRow(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      journeyId: data.journeyId.present ? data.journeyId.value : this.journeyId,
      incidentId: data.incidentId.present
          ? data.incidentId.value
          : this.incidentId,
      reason: data.reason.present ? data.reason.value : this.reason,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      outcome: data.outcome.present ? data.outcome.value : this.outcome,
      respondedAt: data.respondedAt.present
          ? data.respondedAt.value
          : this.respondedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RiskEventRow(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('journeyId: $journeyId, ')
          ..write('incidentId: $incidentId, ')
          ..write('reason: $reason, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('outcome: $outcome, ')
          ..write('respondedAt: $respondedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    journeyId,
    incidentId,
    reason,
    occurredAt,
    outcome,
    respondedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RiskEventRow &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.journeyId == this.journeyId &&
          other.incidentId == this.incidentId &&
          other.reason == this.reason &&
          other.occurredAt == this.occurredAt &&
          other.outcome == this.outcome &&
          other.respondedAt == this.respondedAt);
}

class RiskEventsCompanion extends UpdateCompanion<RiskEventRow> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String?> journeyId;
  final Value<String?> incidentId;
  final Value<RiskEventReason> reason;
  final Value<DateTime> occurredAt;
  final Value<SafetyCheckOutcome> outcome;
  final Value<DateTime?> respondedAt;
  final Value<int> rowid;
  const RiskEventsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.journeyId = const Value.absent(),
    this.incidentId = const Value.absent(),
    this.reason = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.outcome = const Value.absent(),
    this.respondedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RiskEventsCompanion.insert({
    required String id,
    required String userId,
    this.journeyId = const Value.absent(),
    this.incidentId = const Value.absent(),
    required RiskEventReason reason,
    required DateTime occurredAt,
    required SafetyCheckOutcome outcome,
    this.respondedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       userId = Value(userId),
       reason = Value(reason),
       occurredAt = Value(occurredAt),
       outcome = Value(outcome);
  static Insertable<RiskEventRow> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? journeyId,
    Expression<String>? incidentId,
    Expression<String>? reason,
    Expression<DateTime>? occurredAt,
    Expression<String>? outcome,
    Expression<DateTime>? respondedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (journeyId != null) 'journey_id': journeyId,
      if (incidentId != null) 'incident_id': incidentId,
      if (reason != null) 'reason': reason,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (outcome != null) 'outcome': outcome,
      if (respondedAt != null) 'responded_at': respondedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RiskEventsCompanion copyWith({
    Value<String>? id,
    Value<String>? userId,
    Value<String?>? journeyId,
    Value<String?>? incidentId,
    Value<RiskEventReason>? reason,
    Value<DateTime>? occurredAt,
    Value<SafetyCheckOutcome>? outcome,
    Value<DateTime?>? respondedAt,
    Value<int>? rowid,
  }) {
    return RiskEventsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      journeyId: journeyId ?? this.journeyId,
      incidentId: incidentId ?? this.incidentId,
      reason: reason ?? this.reason,
      occurredAt: occurredAt ?? this.occurredAt,
      outcome: outcome ?? this.outcome,
      respondedAt: respondedAt ?? this.respondedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (journeyId.present) {
      map['journey_id'] = Variable<String>(journeyId.value);
    }
    if (incidentId.present) {
      map['incident_id'] = Variable<String>(incidentId.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(
        $RiskEventsTable.$converterreason.toSql(reason.value),
      );
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<DateTime>(occurredAt.value);
    }
    if (outcome.present) {
      map['outcome'] = Variable<String>(
        $RiskEventsTable.$converteroutcome.toSql(outcome.value),
      );
    }
    if (respondedAt.present) {
      map['responded_at'] = Variable<DateTime>(respondedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RiskEventsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('journeyId: $journeyId, ')
          ..write('incidentId: $incidentId, ')
          ..write('reason: $reason, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('outcome: $outcome, ')
          ..write('respondedAt: $respondedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EvidenceTable extends Evidence
    with TableInfo<$EvidenceTable, EvidenceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EvidenceTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _incidentIdMeta = const VerificationMeta(
    'incidentId',
  );
  @override
  late final GeneratedColumn<String> incidentId = GeneratedColumn<String>(
    'incident_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES incidents (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<EvidenceType, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<EvidenceType>($EvidenceTable.$convertertype);
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _accuracyMetersMeta = const VerificationMeta(
    'accuracyMeters',
  );
  @override
  late final GeneratedColumn<double> accuracyMeters = GeneratedColumn<double>(
    'accuracy_meters',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _locationAvailableMeta = const VerificationMeta(
    'locationAvailable',
  );
  @override
  late final GeneratedColumn<bool> locationAvailable = GeneratedColumn<bool>(
    'location_available',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("location_available" IN (0, 1))',
    ),
  );
  static const VerificationMeta _detailTextMeta = const VerificationMeta(
    'detailText',
  );
  @override
  late final GeneratedColumn<String> detailText = GeneratedColumn<String>(
    'text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _recordedAtMeta = const VerificationMeta(
    'recordedAt',
  );
  @override
  late final GeneratedColumn<DateTime> recordedAt = GeneratedColumn<DateTime>(
    'recorded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    incidentId,
    type,
    latitude,
    longitude,
    accuracyMeters,
    locationAvailable,
    detailText,
    recordedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'evidence';
  @override
  VerificationContext validateIntegrity(
    Insertable<EvidenceRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('incident_id')) {
      context.handle(
        _incidentIdMeta,
        incidentId.isAcceptableOrUnknown(data['incident_id']!, _incidentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_incidentIdMeta);
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    }
    if (data.containsKey('accuracy_meters')) {
      context.handle(
        _accuracyMetersMeta,
        accuracyMeters.isAcceptableOrUnknown(
          data['accuracy_meters']!,
          _accuracyMetersMeta,
        ),
      );
    }
    if (data.containsKey('location_available')) {
      context.handle(
        _locationAvailableMeta,
        locationAvailable.isAcceptableOrUnknown(
          data['location_available']!,
          _locationAvailableMeta,
        ),
      );
    }
    if (data.containsKey('text')) {
      context.handle(
        _detailTextMeta,
        detailText.isAcceptableOrUnknown(data['text']!, _detailTextMeta),
      );
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
        _recordedAtMeta,
        recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_recordedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EvidenceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EvidenceRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      incidentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}incident_id'],
      )!,
      type: $EvidenceTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      ),
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      ),
      accuracyMeters: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}accuracy_meters'],
      ),
      locationAvailable: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}location_available'],
      ),
      detailText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text'],
      ),
      recordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}recorded_at'],
      )!,
    );
  }

  @override
  $EvidenceTable createAlias(String alias) {
    return $EvidenceTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<EvidenceType, String, String> $convertertype =
      const EnumNameConverter<EvidenceType>(EvidenceType.values);
}

class EvidenceRow extends DataClass implements Insertable<EvidenceRow> {
  final String id;
  final String incidentId;
  final EvidenceType type;

  /// Location evidence only, in degrees.
  final double? latitude;
  final double? longitude;

  /// Location evidence only, in metres.
  final double? accuracyMeters;
  final bool? locationAvailable;

  /// Text evidence only: the SRS 4.4 attribute `text`, named apart in Dart
  /// because drift's tables already have a `text()` method.
  final String? detailText;
  final DateTime recordedAt;
  const EvidenceRow({
    required this.id,
    required this.incidentId,
    required this.type,
    this.latitude,
    this.longitude,
    this.accuracyMeters,
    this.locationAvailable,
    this.detailText,
    required this.recordedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['incident_id'] = Variable<String>(incidentId);
    {
      map['type'] = Variable<String>($EvidenceTable.$convertertype.toSql(type));
    }
    if (!nullToAbsent || latitude != null) {
      map['latitude'] = Variable<double>(latitude);
    }
    if (!nullToAbsent || longitude != null) {
      map['longitude'] = Variable<double>(longitude);
    }
    if (!nullToAbsent || accuracyMeters != null) {
      map['accuracy_meters'] = Variable<double>(accuracyMeters);
    }
    if (!nullToAbsent || locationAvailable != null) {
      map['location_available'] = Variable<bool>(locationAvailable);
    }
    if (!nullToAbsent || detailText != null) {
      map['text'] = Variable<String>(detailText);
    }
    map['recorded_at'] = Variable<DateTime>(recordedAt);
    return map;
  }

  EvidenceCompanion toCompanion(bool nullToAbsent) {
    return EvidenceCompanion(
      id: Value(id),
      incidentId: Value(incidentId),
      type: Value(type),
      latitude: latitude == null && nullToAbsent
          ? const Value.absent()
          : Value(latitude),
      longitude: longitude == null && nullToAbsent
          ? const Value.absent()
          : Value(longitude),
      accuracyMeters: accuracyMeters == null && nullToAbsent
          ? const Value.absent()
          : Value(accuracyMeters),
      locationAvailable: locationAvailable == null && nullToAbsent
          ? const Value.absent()
          : Value(locationAvailable),
      detailText: detailText == null && nullToAbsent
          ? const Value.absent()
          : Value(detailText),
      recordedAt: Value(recordedAt),
    );
  }

  factory EvidenceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EvidenceRow(
      id: serializer.fromJson<String>(json['id']),
      incidentId: serializer.fromJson<String>(json['incidentId']),
      type: $EvidenceTable.$convertertype.fromJson(
        serializer.fromJson<String>(json['type']),
      ),
      latitude: serializer.fromJson<double?>(json['latitude']),
      longitude: serializer.fromJson<double?>(json['longitude']),
      accuracyMeters: serializer.fromJson<double?>(json['accuracyMeters']),
      locationAvailable: serializer.fromJson<bool?>(json['locationAvailable']),
      detailText: serializer.fromJson<String?>(json['detailText']),
      recordedAt: serializer.fromJson<DateTime>(json['recordedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'incidentId': serializer.toJson<String>(incidentId),
      'type': serializer.toJson<String>(
        $EvidenceTable.$convertertype.toJson(type),
      ),
      'latitude': serializer.toJson<double?>(latitude),
      'longitude': serializer.toJson<double?>(longitude),
      'accuracyMeters': serializer.toJson<double?>(accuracyMeters),
      'locationAvailable': serializer.toJson<bool?>(locationAvailable),
      'detailText': serializer.toJson<String?>(detailText),
      'recordedAt': serializer.toJson<DateTime>(recordedAt),
    };
  }

  EvidenceRow copyWith({
    String? id,
    String? incidentId,
    EvidenceType? type,
    Value<double?> latitude = const Value.absent(),
    Value<double?> longitude = const Value.absent(),
    Value<double?> accuracyMeters = const Value.absent(),
    Value<bool?> locationAvailable = const Value.absent(),
    Value<String?> detailText = const Value.absent(),
    DateTime? recordedAt,
  }) => EvidenceRow(
    id: id ?? this.id,
    incidentId: incidentId ?? this.incidentId,
    type: type ?? this.type,
    latitude: latitude.present ? latitude.value : this.latitude,
    longitude: longitude.present ? longitude.value : this.longitude,
    accuracyMeters: accuracyMeters.present
        ? accuracyMeters.value
        : this.accuracyMeters,
    locationAvailable: locationAvailable.present
        ? locationAvailable.value
        : this.locationAvailable,
    detailText: detailText.present ? detailText.value : this.detailText,
    recordedAt: recordedAt ?? this.recordedAt,
  );
  EvidenceRow copyWithCompanion(EvidenceCompanion data) {
    return EvidenceRow(
      id: data.id.present ? data.id.value : this.id,
      incidentId: data.incidentId.present
          ? data.incidentId.value
          : this.incidentId,
      type: data.type.present ? data.type.value : this.type,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      accuracyMeters: data.accuracyMeters.present
          ? data.accuracyMeters.value
          : this.accuracyMeters,
      locationAvailable: data.locationAvailable.present
          ? data.locationAvailable.value
          : this.locationAvailable,
      detailText: data.detailText.present
          ? data.detailText.value
          : this.detailText,
      recordedAt: data.recordedAt.present
          ? data.recordedAt.value
          : this.recordedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EvidenceRow(')
          ..write('id: $id, ')
          ..write('incidentId: $incidentId, ')
          ..write('type: $type, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('accuracyMeters: $accuracyMeters, ')
          ..write('locationAvailable: $locationAvailable, ')
          ..write('detailText: $detailText, ')
          ..write('recordedAt: $recordedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    incidentId,
    type,
    latitude,
    longitude,
    accuracyMeters,
    locationAvailable,
    detailText,
    recordedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EvidenceRow &&
          other.id == this.id &&
          other.incidentId == this.incidentId &&
          other.type == this.type &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.accuracyMeters == this.accuracyMeters &&
          other.locationAvailable == this.locationAvailable &&
          other.detailText == this.detailText &&
          other.recordedAt == this.recordedAt);
}

class EvidenceCompanion extends UpdateCompanion<EvidenceRow> {
  final Value<String> id;
  final Value<String> incidentId;
  final Value<EvidenceType> type;
  final Value<double?> latitude;
  final Value<double?> longitude;
  final Value<double?> accuracyMeters;
  final Value<bool?> locationAvailable;
  final Value<String?> detailText;
  final Value<DateTime> recordedAt;
  final Value<int> rowid;
  const EvidenceCompanion({
    this.id = const Value.absent(),
    this.incidentId = const Value.absent(),
    this.type = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.accuracyMeters = const Value.absent(),
    this.locationAvailable = const Value.absent(),
    this.detailText = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EvidenceCompanion.insert({
    required String id,
    required String incidentId,
    required EvidenceType type,
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.accuracyMeters = const Value.absent(),
    this.locationAvailable = const Value.absent(),
    this.detailText = const Value.absent(),
    required DateTime recordedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       incidentId = Value(incidentId),
       type = Value(type),
       recordedAt = Value(recordedAt);
  static Insertable<EvidenceRow> custom({
    Expression<String>? id,
    Expression<String>? incidentId,
    Expression<String>? type,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<double>? accuracyMeters,
    Expression<bool>? locationAvailable,
    Expression<String>? detailText,
    Expression<DateTime>? recordedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (incidentId != null) 'incident_id': incidentId,
      if (type != null) 'type': type,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (accuracyMeters != null) 'accuracy_meters': accuracyMeters,
      if (locationAvailable != null) 'location_available': locationAvailable,
      if (detailText != null) 'text': detailText,
      if (recordedAt != null) 'recorded_at': recordedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EvidenceCompanion copyWith({
    Value<String>? id,
    Value<String>? incidentId,
    Value<EvidenceType>? type,
    Value<double?>? latitude,
    Value<double?>? longitude,
    Value<double?>? accuracyMeters,
    Value<bool?>? locationAvailable,
    Value<String?>? detailText,
    Value<DateTime>? recordedAt,
    Value<int>? rowid,
  }) {
    return EvidenceCompanion(
      id: id ?? this.id,
      incidentId: incidentId ?? this.incidentId,
      type: type ?? this.type,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      accuracyMeters: accuracyMeters ?? this.accuracyMeters,
      locationAvailable: locationAvailable ?? this.locationAvailable,
      detailText: detailText ?? this.detailText,
      recordedAt: recordedAt ?? this.recordedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (incidentId.present) {
      map['incident_id'] = Variable<String>(incidentId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(
        $EvidenceTable.$convertertype.toSql(type.value),
      );
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (accuracyMeters.present) {
      map['accuracy_meters'] = Variable<double>(accuracyMeters.value);
    }
    if (locationAvailable.present) {
      map['location_available'] = Variable<bool>(locationAvailable.value);
    }
    if (detailText.present) {
      map['text'] = Variable<String>(detailText.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<DateTime>(recordedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EvidenceCompanion(')
          ..write('id: $id, ')
          ..write('incidentId: $incidentId, ')
          ..write('type: $type, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('accuracyMeters: $accuracyMeters, ')
          ..write('locationAvailable: $locationAvailable, ')
          ..write('detailText: $detailText, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $IncidentSharesTable extends IncidentShares
    with TableInfo<$IncidentSharesTable, IncidentShareRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $IncidentSharesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _incidentIdMeta = const VerificationMeta(
    'incidentId',
  );
  @override
  late final GeneratedColumn<String> incidentId = GeneratedColumn<String>(
    'incident_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES incidents (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _trustedContactIdMeta = const VerificationMeta(
    'trustedContactId',
  );
  @override
  late final GeneratedColumn<String> trustedContactId = GeneratedColumn<String>(
    'trusted_contact_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES trusted_contacts (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _sharedAtMeta = const VerificationMeta(
    'sharedAt',
  );
  @override
  late final GeneratedColumn<DateTime> sharedAt = GeneratedColumn<DateTime>(
    'shared_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    incidentId,
    trustedContactId,
    sharedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'incident_shares';
  @override
  VerificationContext validateIntegrity(
    Insertable<IncidentShareRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('incident_id')) {
      context.handle(
        _incidentIdMeta,
        incidentId.isAcceptableOrUnknown(data['incident_id']!, _incidentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_incidentIdMeta);
    }
    if (data.containsKey('trusted_contact_id')) {
      context.handle(
        _trustedContactIdMeta,
        trustedContactId.isAcceptableOrUnknown(
          data['trusted_contact_id']!,
          _trustedContactIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_trustedContactIdMeta);
    }
    if (data.containsKey('shared_at')) {
      context.handle(
        _sharedAtMeta,
        sharedAt.isAcceptableOrUnknown(data['shared_at']!, _sharedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_sharedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {incidentId, trustedContactId};
  @override
  IncidentShareRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return IncidentShareRow(
      incidentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}incident_id'],
      )!,
      trustedContactId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trusted_contact_id'],
      )!,
      sharedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}shared_at'],
      )!,
    );
  }

  @override
  $IncidentSharesTable createAlias(String alias) {
    return $IncidentSharesTable(attachedDatabase, alias);
  }
}

class IncidentShareRow extends DataClass
    implements Insertable<IncidentShareRow> {
  final String incidentId;
  final String trustedContactId;
  final DateTime sharedAt;
  const IncidentShareRow({
    required this.incidentId,
    required this.trustedContactId,
    required this.sharedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['incident_id'] = Variable<String>(incidentId);
    map['trusted_contact_id'] = Variable<String>(trustedContactId);
    map['shared_at'] = Variable<DateTime>(sharedAt);
    return map;
  }

  IncidentSharesCompanion toCompanion(bool nullToAbsent) {
    return IncidentSharesCompanion(
      incidentId: Value(incidentId),
      trustedContactId: Value(trustedContactId),
      sharedAt: Value(sharedAt),
    );
  }

  factory IncidentShareRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return IncidentShareRow(
      incidentId: serializer.fromJson<String>(json['incidentId']),
      trustedContactId: serializer.fromJson<String>(json['trustedContactId']),
      sharedAt: serializer.fromJson<DateTime>(json['sharedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'incidentId': serializer.toJson<String>(incidentId),
      'trustedContactId': serializer.toJson<String>(trustedContactId),
      'sharedAt': serializer.toJson<DateTime>(sharedAt),
    };
  }

  IncidentShareRow copyWith({
    String? incidentId,
    String? trustedContactId,
    DateTime? sharedAt,
  }) => IncidentShareRow(
    incidentId: incidentId ?? this.incidentId,
    trustedContactId: trustedContactId ?? this.trustedContactId,
    sharedAt: sharedAt ?? this.sharedAt,
  );
  IncidentShareRow copyWithCompanion(IncidentSharesCompanion data) {
    return IncidentShareRow(
      incidentId: data.incidentId.present
          ? data.incidentId.value
          : this.incidentId,
      trustedContactId: data.trustedContactId.present
          ? data.trustedContactId.value
          : this.trustedContactId,
      sharedAt: data.sharedAt.present ? data.sharedAt.value : this.sharedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('IncidentShareRow(')
          ..write('incidentId: $incidentId, ')
          ..write('trustedContactId: $trustedContactId, ')
          ..write('sharedAt: $sharedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(incidentId, trustedContactId, sharedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is IncidentShareRow &&
          other.incidentId == this.incidentId &&
          other.trustedContactId == this.trustedContactId &&
          other.sharedAt == this.sharedAt);
}

class IncidentSharesCompanion extends UpdateCompanion<IncidentShareRow> {
  final Value<String> incidentId;
  final Value<String> trustedContactId;
  final Value<DateTime> sharedAt;
  final Value<int> rowid;
  const IncidentSharesCompanion({
    this.incidentId = const Value.absent(),
    this.trustedContactId = const Value.absent(),
    this.sharedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  IncidentSharesCompanion.insert({
    required String incidentId,
    required String trustedContactId,
    required DateTime sharedAt,
    this.rowid = const Value.absent(),
  }) : incidentId = Value(incidentId),
       trustedContactId = Value(trustedContactId),
       sharedAt = Value(sharedAt);
  static Insertable<IncidentShareRow> custom({
    Expression<String>? incidentId,
    Expression<String>? trustedContactId,
    Expression<DateTime>? sharedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (incidentId != null) 'incident_id': incidentId,
      if (trustedContactId != null) 'trusted_contact_id': trustedContactId,
      if (sharedAt != null) 'shared_at': sharedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  IncidentSharesCompanion copyWith({
    Value<String>? incidentId,
    Value<String>? trustedContactId,
    Value<DateTime>? sharedAt,
    Value<int>? rowid,
  }) {
    return IncidentSharesCompanion(
      incidentId: incidentId ?? this.incidentId,
      trustedContactId: trustedContactId ?? this.trustedContactId,
      sharedAt: sharedAt ?? this.sharedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (incidentId.present) {
      map['incident_id'] = Variable<String>(incidentId.value);
    }
    if (trustedContactId.present) {
      map['trusted_contact_id'] = Variable<String>(trustedContactId.value);
    }
    if (sharedAt.present) {
      map['shared_at'] = Variable<DateTime>(sharedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('IncidentSharesCompanion(')
          ..write('incidentId: $incidentId, ')
          ..write('trustedContactId: $trustedContactId, ')
          ..write('sharedAt: $sharedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EmergencyAlertsTable extends EmergencyAlerts
    with TableInfo<$EmergencyAlertsTable, EmergencyAlertRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EmergencyAlertsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _incidentIdMeta = const VerificationMeta(
    'incidentId',
  );
  @override
  late final GeneratedColumn<String> incidentId = GeneratedColumn<String>(
    'incident_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES incidents (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _trustedContactIdMeta = const VerificationMeta(
    'trustedContactId',
  );
  @override
  late final GeneratedColumn<String> trustedContactId = GeneratedColumn<String>(
    'trusted_contact_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES trusted_contacts (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<AlertChannel, String> channel =
      GeneratedColumn<String>(
        'channel',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<AlertChannel>($EmergencyAlertsTable.$converterchannel);
  @override
  late final GeneratedColumnWithTypeConverter<AlertStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<AlertStatus>($EmergencyAlertsTable.$converterstatus);
  static const VerificationMeta _attemptCountMeta = const VerificationMeta(
    'attemptCount',
  );
  @override
  late final GeneratedColumn<int> attemptCount = GeneratedColumn<int>(
    'attempt_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastAttemptAtMeta = const VerificationMeta(
    'lastAttemptAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastAttemptAt =
      GeneratedColumn<DateTime>(
        'last_attempt_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _failureReasonMeta = const VerificationMeta(
    'failureReason',
  );
  @override
  late final GeneratedColumn<String> failureReason = GeneratedColumn<String>(
    'failure_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    incidentId,
    trustedContactId,
    channel,
    status,
    attemptCount,
    lastAttemptAt,
    failureReason,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'emergency_alerts';
  @override
  VerificationContext validateIntegrity(
    Insertable<EmergencyAlertRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('incident_id')) {
      context.handle(
        _incidentIdMeta,
        incidentId.isAcceptableOrUnknown(data['incident_id']!, _incidentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_incidentIdMeta);
    }
    if (data.containsKey('trusted_contact_id')) {
      context.handle(
        _trustedContactIdMeta,
        trustedContactId.isAcceptableOrUnknown(
          data['trusted_contact_id']!,
          _trustedContactIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_trustedContactIdMeta);
    }
    if (data.containsKey('attempt_count')) {
      context.handle(
        _attemptCountMeta,
        attemptCount.isAcceptableOrUnknown(
          data['attempt_count']!,
          _attemptCountMeta,
        ),
      );
    }
    if (data.containsKey('last_attempt_at')) {
      context.handle(
        _lastAttemptAtMeta,
        lastAttemptAt.isAcceptableOrUnknown(
          data['last_attempt_at']!,
          _lastAttemptAtMeta,
        ),
      );
    }
    if (data.containsKey('failure_reason')) {
      context.handle(
        _failureReasonMeta,
        failureReason.isAcceptableOrUnknown(
          data['failure_reason']!,
          _failureReasonMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {incidentId, trustedContactId},
  ];
  @override
  EmergencyAlertRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EmergencyAlertRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      incidentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}incident_id'],
      )!,
      trustedContactId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trusted_contact_id'],
      )!,
      channel: $EmergencyAlertsTable.$converterchannel.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}channel'],
        )!,
      ),
      status: $EmergencyAlertsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      attemptCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempt_count'],
      )!,
      lastAttemptAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_attempt_at'],
      ),
      failureReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}failure_reason'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $EmergencyAlertsTable createAlias(String alias) {
    return $EmergencyAlertsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<AlertChannel, String, String> $converterchannel =
      const EnumNameConverter<AlertChannel>(AlertChannel.values);
  static JsonTypeConverter2<AlertStatus, String, String> $converterstatus =
      const EnumNameConverter<AlertStatus>(AlertStatus.values);
}

class EmergencyAlertRow extends DataClass
    implements Insertable<EmergencyAlertRow> {
  final String id;
  final String incidentId;
  final String trustedContactId;
  final AlertChannel channel;
  final AlertStatus status;
  final int attemptCount;
  final DateTime? lastAttemptAt;
  final String? failureReason;
  final DateTime createdAt;
  const EmergencyAlertRow({
    required this.id,
    required this.incidentId,
    required this.trustedContactId,
    required this.channel,
    required this.status,
    required this.attemptCount,
    this.lastAttemptAt,
    this.failureReason,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['incident_id'] = Variable<String>(incidentId);
    map['trusted_contact_id'] = Variable<String>(trustedContactId);
    {
      map['channel'] = Variable<String>(
        $EmergencyAlertsTable.$converterchannel.toSql(channel),
      );
    }
    {
      map['status'] = Variable<String>(
        $EmergencyAlertsTable.$converterstatus.toSql(status),
      );
    }
    map['attempt_count'] = Variable<int>(attemptCount);
    if (!nullToAbsent || lastAttemptAt != null) {
      map['last_attempt_at'] = Variable<DateTime>(lastAttemptAt);
    }
    if (!nullToAbsent || failureReason != null) {
      map['failure_reason'] = Variable<String>(failureReason);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  EmergencyAlertsCompanion toCompanion(bool nullToAbsent) {
    return EmergencyAlertsCompanion(
      id: Value(id),
      incidentId: Value(incidentId),
      trustedContactId: Value(trustedContactId),
      channel: Value(channel),
      status: Value(status),
      attemptCount: Value(attemptCount),
      lastAttemptAt: lastAttemptAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastAttemptAt),
      failureReason: failureReason == null && nullToAbsent
          ? const Value.absent()
          : Value(failureReason),
      createdAt: Value(createdAt),
    );
  }

  factory EmergencyAlertRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EmergencyAlertRow(
      id: serializer.fromJson<String>(json['id']),
      incidentId: serializer.fromJson<String>(json['incidentId']),
      trustedContactId: serializer.fromJson<String>(json['trustedContactId']),
      channel: $EmergencyAlertsTable.$converterchannel.fromJson(
        serializer.fromJson<String>(json['channel']),
      ),
      status: $EmergencyAlertsTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      attemptCount: serializer.fromJson<int>(json['attemptCount']),
      lastAttemptAt: serializer.fromJson<DateTime?>(json['lastAttemptAt']),
      failureReason: serializer.fromJson<String?>(json['failureReason']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'incidentId': serializer.toJson<String>(incidentId),
      'trustedContactId': serializer.toJson<String>(trustedContactId),
      'channel': serializer.toJson<String>(
        $EmergencyAlertsTable.$converterchannel.toJson(channel),
      ),
      'status': serializer.toJson<String>(
        $EmergencyAlertsTable.$converterstatus.toJson(status),
      ),
      'attemptCount': serializer.toJson<int>(attemptCount),
      'lastAttemptAt': serializer.toJson<DateTime?>(lastAttemptAt),
      'failureReason': serializer.toJson<String?>(failureReason),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  EmergencyAlertRow copyWith({
    String? id,
    String? incidentId,
    String? trustedContactId,
    AlertChannel? channel,
    AlertStatus? status,
    int? attemptCount,
    Value<DateTime?> lastAttemptAt = const Value.absent(),
    Value<String?> failureReason = const Value.absent(),
    DateTime? createdAt,
  }) => EmergencyAlertRow(
    id: id ?? this.id,
    incidentId: incidentId ?? this.incidentId,
    trustedContactId: trustedContactId ?? this.trustedContactId,
    channel: channel ?? this.channel,
    status: status ?? this.status,
    attemptCount: attemptCount ?? this.attemptCount,
    lastAttemptAt: lastAttemptAt.present
        ? lastAttemptAt.value
        : this.lastAttemptAt,
    failureReason: failureReason.present
        ? failureReason.value
        : this.failureReason,
    createdAt: createdAt ?? this.createdAt,
  );
  EmergencyAlertRow copyWithCompanion(EmergencyAlertsCompanion data) {
    return EmergencyAlertRow(
      id: data.id.present ? data.id.value : this.id,
      incidentId: data.incidentId.present
          ? data.incidentId.value
          : this.incidentId,
      trustedContactId: data.trustedContactId.present
          ? data.trustedContactId.value
          : this.trustedContactId,
      channel: data.channel.present ? data.channel.value : this.channel,
      status: data.status.present ? data.status.value : this.status,
      attemptCount: data.attemptCount.present
          ? data.attemptCount.value
          : this.attemptCount,
      lastAttemptAt: data.lastAttemptAt.present
          ? data.lastAttemptAt.value
          : this.lastAttemptAt,
      failureReason: data.failureReason.present
          ? data.failureReason.value
          : this.failureReason,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EmergencyAlertRow(')
          ..write('id: $id, ')
          ..write('incidentId: $incidentId, ')
          ..write('trustedContactId: $trustedContactId, ')
          ..write('channel: $channel, ')
          ..write('status: $status, ')
          ..write('attemptCount: $attemptCount, ')
          ..write('lastAttemptAt: $lastAttemptAt, ')
          ..write('failureReason: $failureReason, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    incidentId,
    trustedContactId,
    channel,
    status,
    attemptCount,
    lastAttemptAt,
    failureReason,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EmergencyAlertRow &&
          other.id == this.id &&
          other.incidentId == this.incidentId &&
          other.trustedContactId == this.trustedContactId &&
          other.channel == this.channel &&
          other.status == this.status &&
          other.attemptCount == this.attemptCount &&
          other.lastAttemptAt == this.lastAttemptAt &&
          other.failureReason == this.failureReason &&
          other.createdAt == this.createdAt);
}

class EmergencyAlertsCompanion extends UpdateCompanion<EmergencyAlertRow> {
  final Value<String> id;
  final Value<String> incidentId;
  final Value<String> trustedContactId;
  final Value<AlertChannel> channel;
  final Value<AlertStatus> status;
  final Value<int> attemptCount;
  final Value<DateTime?> lastAttemptAt;
  final Value<String?> failureReason;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const EmergencyAlertsCompanion({
    this.id = const Value.absent(),
    this.incidentId = const Value.absent(),
    this.trustedContactId = const Value.absent(),
    this.channel = const Value.absent(),
    this.status = const Value.absent(),
    this.attemptCount = const Value.absent(),
    this.lastAttemptAt = const Value.absent(),
    this.failureReason = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EmergencyAlertsCompanion.insert({
    required String id,
    required String incidentId,
    required String trustedContactId,
    required AlertChannel channel,
    required AlertStatus status,
    this.attemptCount = const Value.absent(),
    this.lastAttemptAt = const Value.absent(),
    this.failureReason = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       incidentId = Value(incidentId),
       trustedContactId = Value(trustedContactId),
       channel = Value(channel),
       status = Value(status),
       createdAt = Value(createdAt);
  static Insertable<EmergencyAlertRow> custom({
    Expression<String>? id,
    Expression<String>? incidentId,
    Expression<String>? trustedContactId,
    Expression<String>? channel,
    Expression<String>? status,
    Expression<int>? attemptCount,
    Expression<DateTime>? lastAttemptAt,
    Expression<String>? failureReason,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (incidentId != null) 'incident_id': incidentId,
      if (trustedContactId != null) 'trusted_contact_id': trustedContactId,
      if (channel != null) 'channel': channel,
      if (status != null) 'status': status,
      if (attemptCount != null) 'attempt_count': attemptCount,
      if (lastAttemptAt != null) 'last_attempt_at': lastAttemptAt,
      if (failureReason != null) 'failure_reason': failureReason,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EmergencyAlertsCompanion copyWith({
    Value<String>? id,
    Value<String>? incidentId,
    Value<String>? trustedContactId,
    Value<AlertChannel>? channel,
    Value<AlertStatus>? status,
    Value<int>? attemptCount,
    Value<DateTime?>? lastAttemptAt,
    Value<String?>? failureReason,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return EmergencyAlertsCompanion(
      id: id ?? this.id,
      incidentId: incidentId ?? this.incidentId,
      trustedContactId: trustedContactId ?? this.trustedContactId,
      channel: channel ?? this.channel,
      status: status ?? this.status,
      attemptCount: attemptCount ?? this.attemptCount,
      lastAttemptAt: lastAttemptAt ?? this.lastAttemptAt,
      failureReason: failureReason ?? this.failureReason,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (incidentId.present) {
      map['incident_id'] = Variable<String>(incidentId.value);
    }
    if (trustedContactId.present) {
      map['trusted_contact_id'] = Variable<String>(trustedContactId.value);
    }
    if (channel.present) {
      map['channel'] = Variable<String>(
        $EmergencyAlertsTable.$converterchannel.toSql(channel.value),
      );
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $EmergencyAlertsTable.$converterstatus.toSql(status.value),
      );
    }
    if (attemptCount.present) {
      map['attempt_count'] = Variable<int>(attemptCount.value);
    }
    if (lastAttemptAt.present) {
      map['last_attempt_at'] = Variable<DateTime>(lastAttemptAt.value);
    }
    if (failureReason.present) {
      map['failure_reason'] = Variable<String>(failureReason.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EmergencyAlertsCompanion(')
          ..write('id: $id, ')
          ..write('incidentId: $incidentId, ')
          ..write('trustedContactId: $trustedContactId, ')
          ..write('channel: $channel, ')
          ..write('status: $status, ')
          ..write('attemptCount: $attemptCount, ')
          ..write('lastAttemptAt: $lastAttemptAt, ')
          ..write('failureReason: $failureReason, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $QueuedOperationsTable extends QueuedOperations
    with TableInfo<$QueuedOperationsTable, QueuedOperationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QueuedOperationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<OperationType, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<OperationType>($QueuedOperationsTable.$convertertype);
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<OperationPriority, String>
  priority = GeneratedColumn<String>(
    'priority',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<OperationPriority>($QueuedOperationsTable.$converterpriority);
  @override
  late final GeneratedColumnWithTypeConverter<OperationStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<OperationStatus>($QueuedOperationsTable.$converterstatus);
  static const VerificationMeta _attemptCountMeta = const VerificationMeta(
    'attemptCount',
  );
  @override
  late final GeneratedColumn<int> attemptCount = GeneratedColumn<int>(
    'attempt_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _nextAttemptAtMeta = const VerificationMeta(
    'nextAttemptAt',
  );
  @override
  late final GeneratedColumn<DateTime> nextAttemptAt =
      GeneratedColumn<DateTime>(
        'next_attempt_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    type,
    payload,
    priority,
    status,
    attemptCount,
    nextAttemptAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'queued_operations';
  @override
  VerificationContext validateIntegrity(
    Insertable<QueuedOperationRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('attempt_count')) {
      context.handle(
        _attemptCountMeta,
        attemptCount.isAcceptableOrUnknown(
          data['attempt_count']!,
          _attemptCountMeta,
        ),
      );
    }
    if (data.containsKey('next_attempt_at')) {
      context.handle(
        _nextAttemptAtMeta,
        nextAttemptAt.isAcceptableOrUnknown(
          data['next_attempt_at']!,
          _nextAttemptAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_nextAttemptAtMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  QueuedOperationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QueuedOperationRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      type: $QueuedOperationsTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      priority: $QueuedOperationsTable.$converterpriority.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}priority'],
        )!,
      ),
      status: $QueuedOperationsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      attemptCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempt_count'],
      )!,
      nextAttemptAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_attempt_at'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $QueuedOperationsTable createAlias(String alias) {
    return $QueuedOperationsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<OperationType, String, String> $convertertype =
      const EnumNameConverter<OperationType>(OperationType.values);
  static JsonTypeConverter2<OperationPriority, String, String>
  $converterpriority = const EnumNameConverter<OperationPriority>(
    OperationPriority.values,
  );
  static JsonTypeConverter2<OperationStatus, String, String> $converterstatus =
      const EnumNameConverter<OperationStatus>(OperationStatus.values);
}

class QueuedOperationRow extends DataClass
    implements Insertable<QueuedOperationRow> {
  final String id;
  final OperationType type;

  /// The request, as JSON (`ApiRequest.toJson`).
  final String payload;
  final OperationPriority priority;
  final OperationStatus status;
  final int attemptCount;
  final DateTime nextAttemptAt;
  final DateTime createdAt;
  const QueuedOperationRow({
    required this.id,
    required this.type,
    required this.payload,
    required this.priority,
    required this.status,
    required this.attemptCount,
    required this.nextAttemptAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['type'] = Variable<String>(
        $QueuedOperationsTable.$convertertype.toSql(type),
      );
    }
    map['payload'] = Variable<String>(payload);
    {
      map['priority'] = Variable<String>(
        $QueuedOperationsTable.$converterpriority.toSql(priority),
      );
    }
    {
      map['status'] = Variable<String>(
        $QueuedOperationsTable.$converterstatus.toSql(status),
      );
    }
    map['attempt_count'] = Variable<int>(attemptCount);
    map['next_attempt_at'] = Variable<DateTime>(nextAttemptAt);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  QueuedOperationsCompanion toCompanion(bool nullToAbsent) {
    return QueuedOperationsCompanion(
      id: Value(id),
      type: Value(type),
      payload: Value(payload),
      priority: Value(priority),
      status: Value(status),
      attemptCount: Value(attemptCount),
      nextAttemptAt: Value(nextAttemptAt),
      createdAt: Value(createdAt),
    );
  }

  factory QueuedOperationRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QueuedOperationRow(
      id: serializer.fromJson<String>(json['id']),
      type: $QueuedOperationsTable.$convertertype.fromJson(
        serializer.fromJson<String>(json['type']),
      ),
      payload: serializer.fromJson<String>(json['payload']),
      priority: $QueuedOperationsTable.$converterpriority.fromJson(
        serializer.fromJson<String>(json['priority']),
      ),
      status: $QueuedOperationsTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      attemptCount: serializer.fromJson<int>(json['attemptCount']),
      nextAttemptAt: serializer.fromJson<DateTime>(json['nextAttemptAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'type': serializer.toJson<String>(
        $QueuedOperationsTable.$convertertype.toJson(type),
      ),
      'payload': serializer.toJson<String>(payload),
      'priority': serializer.toJson<String>(
        $QueuedOperationsTable.$converterpriority.toJson(priority),
      ),
      'status': serializer.toJson<String>(
        $QueuedOperationsTable.$converterstatus.toJson(status),
      ),
      'attemptCount': serializer.toJson<int>(attemptCount),
      'nextAttemptAt': serializer.toJson<DateTime>(nextAttemptAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  QueuedOperationRow copyWith({
    String? id,
    OperationType? type,
    String? payload,
    OperationPriority? priority,
    OperationStatus? status,
    int? attemptCount,
    DateTime? nextAttemptAt,
    DateTime? createdAt,
  }) => QueuedOperationRow(
    id: id ?? this.id,
    type: type ?? this.type,
    payload: payload ?? this.payload,
    priority: priority ?? this.priority,
    status: status ?? this.status,
    attemptCount: attemptCount ?? this.attemptCount,
    nextAttemptAt: nextAttemptAt ?? this.nextAttemptAt,
    createdAt: createdAt ?? this.createdAt,
  );
  QueuedOperationRow copyWithCompanion(QueuedOperationsCompanion data) {
    return QueuedOperationRow(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      payload: data.payload.present ? data.payload.value : this.payload,
      priority: data.priority.present ? data.priority.value : this.priority,
      status: data.status.present ? data.status.value : this.status,
      attemptCount: data.attemptCount.present
          ? data.attemptCount.value
          : this.attemptCount,
      nextAttemptAt: data.nextAttemptAt.present
          ? data.nextAttemptAt.value
          : this.nextAttemptAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QueuedOperationRow(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('payload: $payload, ')
          ..write('priority: $priority, ')
          ..write('status: $status, ')
          ..write('attemptCount: $attemptCount, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    type,
    payload,
    priority,
    status,
    attemptCount,
    nextAttemptAt,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QueuedOperationRow &&
          other.id == this.id &&
          other.type == this.type &&
          other.payload == this.payload &&
          other.priority == this.priority &&
          other.status == this.status &&
          other.attemptCount == this.attemptCount &&
          other.nextAttemptAt == this.nextAttemptAt &&
          other.createdAt == this.createdAt);
}

class QueuedOperationsCompanion extends UpdateCompanion<QueuedOperationRow> {
  final Value<String> id;
  final Value<OperationType> type;
  final Value<String> payload;
  final Value<OperationPriority> priority;
  final Value<OperationStatus> status;
  final Value<int> attemptCount;
  final Value<DateTime> nextAttemptAt;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const QueuedOperationsCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.payload = const Value.absent(),
    this.priority = const Value.absent(),
    this.status = const Value.absent(),
    this.attemptCount = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  QueuedOperationsCompanion.insert({
    required String id,
    required OperationType type,
    required String payload,
    required OperationPriority priority,
    required OperationStatus status,
    this.attemptCount = const Value.absent(),
    required DateTime nextAttemptAt,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       type = Value(type),
       payload = Value(payload),
       priority = Value(priority),
       status = Value(status),
       nextAttemptAt = Value(nextAttemptAt),
       createdAt = Value(createdAt);
  static Insertable<QueuedOperationRow> custom({
    Expression<String>? id,
    Expression<String>? type,
    Expression<String>? payload,
    Expression<String>? priority,
    Expression<String>? status,
    Expression<int>? attemptCount,
    Expression<DateTime>? nextAttemptAt,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (payload != null) 'payload': payload,
      if (priority != null) 'priority': priority,
      if (status != null) 'status': status,
      if (attemptCount != null) 'attempt_count': attemptCount,
      if (nextAttemptAt != null) 'next_attempt_at': nextAttemptAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  QueuedOperationsCompanion copyWith({
    Value<String>? id,
    Value<OperationType>? type,
    Value<String>? payload,
    Value<OperationPriority>? priority,
    Value<OperationStatus>? status,
    Value<int>? attemptCount,
    Value<DateTime>? nextAttemptAt,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return QueuedOperationsCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      payload: payload ?? this.payload,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      attemptCount: attemptCount ?? this.attemptCount,
      nextAttemptAt: nextAttemptAt ?? this.nextAttemptAt,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(
        $QueuedOperationsTable.$convertertype.toSql(type.value),
      );
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (priority.present) {
      map['priority'] = Variable<String>(
        $QueuedOperationsTable.$converterpriority.toSql(priority.value),
      );
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $QueuedOperationsTable.$converterstatus.toSql(status.value),
      );
    }
    if (attemptCount.present) {
      map['attempt_count'] = Variable<int>(attemptCount.value);
    }
    if (nextAttemptAt.present) {
      map['next_attempt_at'] = Variable<DateTime>(nextAttemptAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QueuedOperationsCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('payload: $payload, ')
          ..write('priority: $priority, ')
          ..write('status: $status, ')
          ..write('attemptCount: $attemptCount, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LearnedProfilesTable extends LearnedProfiles
    with TableInfo<$LearnedProfilesTable, LearnedProfileRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LearnedProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _profileDataMeta = const VerificationMeta(
    'profileData',
  );
  @override
  late final GeneratedColumn<Uint8List> profileData =
      GeneratedColumn<Uint8List>(
        'profile_data',
        aliasedName,
        false,
        type: DriftSqlType.blob,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [userId, profileData, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'learned_profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<LearnedProfileRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('profile_data')) {
      context.handle(
        _profileDataMeta,
        profileData.isAcceptableOrUnknown(
          data['profile_data']!,
          _profileDataMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_profileDataMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId};
  @override
  LearnedProfileRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LearnedProfileRow(
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      profileData: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}profile_data'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $LearnedProfilesTable createAlias(String alias) {
    return $LearnedProfilesTable(attachedDatabase, alias);
  }
}

class LearnedProfileRow extends DataClass
    implements Insertable<LearnedProfileRow> {
  final String userId;
  final Uint8List profileData;
  final DateTime updatedAt;
  const LearnedProfileRow({
    required this.userId,
    required this.profileData,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<String>(userId);
    map['profile_data'] = Variable<Uint8List>(profileData);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  LearnedProfilesCompanion toCompanion(bool nullToAbsent) {
    return LearnedProfilesCompanion(
      userId: Value(userId),
      profileData: Value(profileData),
      updatedAt: Value(updatedAt),
    );
  }

  factory LearnedProfileRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LearnedProfileRow(
      userId: serializer.fromJson<String>(json['userId']),
      profileData: serializer.fromJson<Uint8List>(json['profileData']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<String>(userId),
      'profileData': serializer.toJson<Uint8List>(profileData),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  LearnedProfileRow copyWith({
    String? userId,
    Uint8List? profileData,
    DateTime? updatedAt,
  }) => LearnedProfileRow(
    userId: userId ?? this.userId,
    profileData: profileData ?? this.profileData,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  LearnedProfileRow copyWithCompanion(LearnedProfilesCompanion data) {
    return LearnedProfileRow(
      userId: data.userId.present ? data.userId.value : this.userId,
      profileData: data.profileData.present
          ? data.profileData.value
          : this.profileData,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LearnedProfileRow(')
          ..write('userId: $userId, ')
          ..write('profileData: $profileData, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(userId, $driftBlobEquality.hash(profileData), updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LearnedProfileRow &&
          other.userId == this.userId &&
          $driftBlobEquality.equals(other.profileData, this.profileData) &&
          other.updatedAt == this.updatedAt);
}

class LearnedProfilesCompanion extends UpdateCompanion<LearnedProfileRow> {
  final Value<String> userId;
  final Value<Uint8List> profileData;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const LearnedProfilesCompanion({
    this.userId = const Value.absent(),
    this.profileData = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LearnedProfilesCompanion.insert({
    required String userId,
    required Uint8List profileData,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : userId = Value(userId),
       profileData = Value(profileData),
       updatedAt = Value(updatedAt);
  static Insertable<LearnedProfileRow> custom({
    Expression<String>? userId,
    Expression<Uint8List>? profileData,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (profileData != null) 'profile_data': profileData,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LearnedProfilesCompanion copyWith({
    Value<String>? userId,
    Value<Uint8List>? profileData,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return LearnedProfilesCompanion(
      userId: userId ?? this.userId,
      profileData: profileData ?? this.profileData,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (profileData.present) {
      map['profile_data'] = Variable<Uint8List>(profileData.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LearnedProfilesCompanion(')
          ..write('userId: $userId, ')
          ..write('profileData: $profileData, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $UsersTable users = $UsersTable(this);
  late final $ConsentsTable consents = $ConsentsTable(this);
  late final $TrustedContactsTable trustedContacts = $TrustedContactsTable(
    this,
  );
  late final $JourneysTable journeys = $JourneysTable(this);
  late final $JourneyLocationsTable journeyLocations = $JourneyLocationsTable(
    this,
  );
  late final $IncidentsTable incidents = $IncidentsTable(this);
  late final $RiskEventsTable riskEvents = $RiskEventsTable(this);
  late final $EvidenceTable evidence = $EvidenceTable(this);
  late final $IncidentSharesTable incidentShares = $IncidentSharesTable(this);
  late final $EmergencyAlertsTable emergencyAlerts = $EmergencyAlertsTable(
    this,
  );
  late final $QueuedOperationsTable queuedOperations = $QueuedOperationsTable(
    this,
  );
  late final $LearnedProfilesTable learnedProfiles = $LearnedProfilesTable(
    this,
  );
  late final Index journeysStartedAtIndex = Index(
    'journeys_started_at_index',
    'CREATE INDEX journeys_started_at_index ON journeys (started_at)',
  );
  late final Index journeyLocationsJourneyIdIndex = Index(
    'journey_locations_journey_id_index',
    'CREATE INDEX journey_locations_journey_id_index ON journey_locations (journey_id)',
  );
  late final Index riskEventsJourneyIdIndex = Index(
    'risk_events_journey_id_index',
    'CREATE INDEX risk_events_journey_id_index ON risk_events (journey_id)',
  );
  late final Index riskEventsIncidentIdIndex = Index(
    'risk_events_incident_id_index',
    'CREATE INDEX risk_events_incident_id_index ON risk_events (incident_id)',
  );
  late final Index incidentsStartedAtIndex = Index(
    'incidents_started_at_index',
    'CREATE INDEX incidents_started_at_index ON incidents (started_at)',
  );
  late final Index evidenceIncidentIdIndex = Index(
    'evidence_incident_id_index',
    'CREATE INDEX evidence_incident_id_index ON evidence (incident_id)',
  );
  late final Index incidentSharesTrustedContactIdIndex = Index(
    'incident_shares_trusted_contact_id_index',
    'CREATE INDEX incident_shares_trusted_contact_id_index ON incident_shares (trusted_contact_id)',
  );
  late final Index emergencyAlertsIncidentIdIndex = Index(
    'emergency_alerts_incident_id_index',
    'CREATE INDEX emergency_alerts_incident_id_index ON emergency_alerts (incident_id)',
  );
  late final Index emergencyAlertsTrustedContactIdIndex = Index(
    'emergency_alerts_trusted_contact_id_index',
    'CREATE INDEX emergency_alerts_trusted_contact_id_index ON emergency_alerts (trusted_contact_id)',
  );
  late final Index emergencyAlertsStatusIndex = Index(
    'emergency_alerts_status_index',
    'CREATE INDEX emergency_alerts_status_index ON emergency_alerts (status)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    users,
    consents,
    trustedContacts,
    journeys,
    journeyLocations,
    incidents,
    riskEvents,
    evidence,
    incidentShares,
    emergencyAlerts,
    queuedOperations,
    learnedProfiles,
    journeysStartedAtIndex,
    journeyLocationsJourneyIdIndex,
    riskEventsJourneyIdIndex,
    riskEventsIncidentIdIndex,
    incidentsStartedAtIndex,
    evidenceIncidentIdIndex,
    incidentSharesTrustedContactIdIndex,
    emergencyAlertsIncidentIdIndex,
    emergencyAlertsTrustedContactIdIndex,
    emergencyAlertsStatusIndex,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'journeys',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('journey_locations', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'journeys',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('risk_events', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'incidents',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('risk_events', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'incidents',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('evidence', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'incidents',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('incident_shares', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'trusted_contacts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('incident_shares', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'incidents',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('emergency_alerts', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'trusted_contacts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('emergency_alerts', kind: UpdateKind.delete)],
    ),
  ]);
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$UsersTableCreateCompanionBuilder = UsersCompanion Function({
  required String id,
  required String name,
  required String email,
  required String phoneNumber,
  required AccountStatus accountStatus,
  required AppLanguage language,
  required int safetyCheckTimeoutSeconds,
  required int routeDeviationMeters,
  required int delayThresholdMinutes,
  required int lowBatteryPercent,
  required DevicePlatform platform,
  required String appVersion,
  required DateTime registeredAt,
  required DateTime lastActiveAt,
  Value<int> rowid,
});
typedef $$UsersTableUpdateCompanionBuilder = UsersCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> email,
  Value<String> phoneNumber,
  Value<AccountStatus> accountStatus,
  Value<AppLanguage> language,
  Value<int> safetyCheckTimeoutSeconds,
  Value<int> routeDeviationMeters,
  Value<int> delayThresholdMinutes,
  Value<int> lowBatteryPercent,
  Value<DevicePlatform> platform,
  Value<String> appVersion,
  Value<DateTime> registeredAt,
  Value<DateTime> lastActiveAt,
  Value<int> rowid,
});

class $$UsersTableFilterComposer extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phoneNumber => $composableBuilder(
    column: $table.phoneNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<AccountStatus, AccountStatus, String>
  get accountStatus => $composableBuilder(
    column: $table.accountStatus,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<AppLanguage, AppLanguage, String>
  get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get safetyCheckTimeoutSeconds => $composableBuilder(
    column: $table.safetyCheckTimeoutSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get routeDeviationMeters => $composableBuilder(
    column: $table.routeDeviationMeters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get delayThresholdMinutes => $composableBuilder(
    column: $table.delayThresholdMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lowBatteryPercent => $composableBuilder(
    column: $table.lowBatteryPercent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DevicePlatform, DevicePlatform, String>
  get platform => $composableBuilder(
    column: $table.platform,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get appVersion => $composableBuilder(
    column: $table.appVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get registeredAt => $composableBuilder(
    column: $table.registeredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastActiveAt => $composableBuilder(
    column: $table.lastActiveAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UsersTableOrderingComposer
    extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phoneNumber => $composableBuilder(
    column: $table.phoneNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountStatus => $composableBuilder(
    column: $table.accountStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get safetyCheckTimeoutSeconds => $composableBuilder(
    column: $table.safetyCheckTimeoutSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get routeDeviationMeters => $composableBuilder(
    column: $table.routeDeviationMeters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get delayThresholdMinutes => $composableBuilder(
    column: $table.delayThresholdMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lowBatteryPercent => $composableBuilder(
    column: $table.lowBatteryPercent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get platform => $composableBuilder(
    column: $table.platform,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get appVersion => $composableBuilder(
    column: $table.appVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get registeredAt => $composableBuilder(
    column: $table.registeredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastActiveAt => $composableBuilder(
    column: $table.lastActiveAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UsersTableAnnotationComposer
    extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get phoneNumber => $composableBuilder(
    column: $table.phoneNumber,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<AccountStatus, String> get accountStatus =>
      $composableBuilder(
        column: $table.accountStatus,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<AppLanguage, String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<int> get safetyCheckTimeoutSeconds => $composableBuilder(
    column: $table.safetyCheckTimeoutSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<int> get routeDeviationMeters => $composableBuilder(
    column: $table.routeDeviationMeters,
    builder: (column) => column,
  );

  GeneratedColumn<int> get delayThresholdMinutes => $composableBuilder(
    column: $table.delayThresholdMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lowBatteryPercent => $composableBuilder(
    column: $table.lowBatteryPercent,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DevicePlatform, String> get platform =>
      $composableBuilder(column: $table.platform, builder: (column) => column);

  GeneratedColumn<String> get appVersion => $composableBuilder(
    column: $table.appVersion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get registeredAt => $composableBuilder(
    column: $table.registeredAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastActiveAt => $composableBuilder(
    column: $table.lastActiveAt,
    builder: (column) => column,
  );
}

class $$UsersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UsersTable,
          UserRow,
          $$UsersTableFilterComposer,
          $$UsersTableOrderingComposer,
          $$UsersTableAnnotationComposer,
          $$UsersTableCreateCompanionBuilder,
          $$UsersTableUpdateCompanionBuilder,
          (UserRow, BaseReferences<_$AppDatabase, $UsersTable, UserRow>),
          UserRow,
          PrefetchHooks Function()
        > {
  $$UsersTableTableManager(_$AppDatabase db, $UsersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UsersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UsersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UsersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> email = const Value.absent(),
                Value<String> phoneNumber = const Value.absent(),
                Value<AccountStatus> accountStatus = const Value.absent(),
                Value<AppLanguage> language = const Value.absent(),
                Value<int> safetyCheckTimeoutSeconds = const Value.absent(),
                Value<int> routeDeviationMeters = const Value.absent(),
                Value<int> delayThresholdMinutes = const Value.absent(),
                Value<int> lowBatteryPercent = const Value.absent(),
                Value<DevicePlatform> platform = const Value.absent(),
                Value<String> appVersion = const Value.absent(),
                Value<DateTime> registeredAt = const Value.absent(),
                Value<DateTime> lastActiveAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UsersCompanion(
                id: id,
                name: name,
                email: email,
                phoneNumber: phoneNumber,
                accountStatus: accountStatus,
                language: language,
                safetyCheckTimeoutSeconds: safetyCheckTimeoutSeconds,
                routeDeviationMeters: routeDeviationMeters,
                delayThresholdMinutes: delayThresholdMinutes,
                lowBatteryPercent: lowBatteryPercent,
                platform: platform,
                appVersion: appVersion,
                registeredAt: registeredAt,
                lastActiveAt: lastActiveAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String email,
                required String phoneNumber,
                required AccountStatus accountStatus,
                required AppLanguage language,
                required int safetyCheckTimeoutSeconds,
                required int routeDeviationMeters,
                required int delayThresholdMinutes,
                required int lowBatteryPercent,
                required DevicePlatform platform,
                required String appVersion,
                required DateTime registeredAt,
                required DateTime lastActiveAt,
                Value<int> rowid = const Value.absent(),
              }) => UsersCompanion.insert(
                id: id,
                name: name,
                email: email,
                phoneNumber: phoneNumber,
                accountStatus: accountStatus,
                language: language,
                safetyCheckTimeoutSeconds: safetyCheckTimeoutSeconds,
                routeDeviationMeters: routeDeviationMeters,
                delayThresholdMinutes: delayThresholdMinutes,
                lowBatteryPercent: lowBatteryPercent,
                platform: platform,
                appVersion: appVersion,
                registeredAt: registeredAt,
                lastActiveAt: lastActiveAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UsersTable, UserRow>(table),
                  BaseReferences<_$AppDatabase, $UsersTable, UserRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UsersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UsersTable,
      UserRow,
      $$UsersTableFilterComposer,
      $$UsersTableOrderingComposer,
      $$UsersTableAnnotationComposer,
      $$UsersTableCreateCompanionBuilder,
      $$UsersTableUpdateCompanionBuilder,
      (UserRow, BaseReferences<_$AppDatabase, $UsersTable, UserRow>),
      UserRow,
      PrefetchHooks Function()
    >;
typedef $$ConsentsTableCreateCompanionBuilder = ConsentsCompanion Function({
  required String userId,
  Value<DateTime?> onboardingConfirmedAt,
  Value<bool> profileBackupEnabled,
  Value<int> rowid,
});
typedef $$ConsentsTableUpdateCompanionBuilder = ConsentsCompanion Function({
  Value<String> userId,
  Value<DateTime?> onboardingConfirmedAt,
  Value<bool> profileBackupEnabled,
  Value<int> rowid,
});

class $$ConsentsTableFilterComposer
    extends Composer<_$AppDatabase, $ConsentsTable> {
  $$ConsentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get onboardingConfirmedAt => $composableBuilder(
    column: $table.onboardingConfirmedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get profileBackupEnabled => $composableBuilder(
    column: $table.profileBackupEnabled,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ConsentsTableOrderingComposer
    extends Composer<_$AppDatabase, $ConsentsTable> {
  $$ConsentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get onboardingConfirmedAt => $composableBuilder(
    column: $table.onboardingConfirmedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get profileBackupEnabled => $composableBuilder(
    column: $table.profileBackupEnabled,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ConsentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ConsentsTable> {
  $$ConsentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<DateTime> get onboardingConfirmedAt => $composableBuilder(
    column: $table.onboardingConfirmedAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get profileBackupEnabled => $composableBuilder(
    column: $table.profileBackupEnabled,
    builder: (column) => column,
  );
}

class $$ConsentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ConsentsTable,
          ConsentRow,
          $$ConsentsTableFilterComposer,
          $$ConsentsTableOrderingComposer,
          $$ConsentsTableAnnotationComposer,
          $$ConsentsTableCreateCompanionBuilder,
          $$ConsentsTableUpdateCompanionBuilder,
          (
            ConsentRow,
            BaseReferences<_$AppDatabase, $ConsentsTable, ConsentRow>,
          ),
          ConsentRow,
          PrefetchHooks Function()
        > {
  $$ConsentsTableTableManager(_$AppDatabase db, $ConsentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ConsentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ConsentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ConsentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> userId = const Value.absent(),
                Value<DateTime?> onboardingConfirmedAt = const Value.absent(),
                Value<bool> profileBackupEnabled = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConsentsCompanion(
                userId: userId,
                onboardingConfirmedAt: onboardingConfirmedAt,
                profileBackupEnabled: profileBackupEnabled,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String userId,
                Value<DateTime?> onboardingConfirmedAt = const Value.absent(),
                Value<bool> profileBackupEnabled = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConsentsCompanion.insert(
                userId: userId,
                onboardingConfirmedAt: onboardingConfirmedAt,
                profileBackupEnabled: profileBackupEnabled,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ConsentsTable, ConsentRow>(table),
                  BaseReferences<_$AppDatabase, $ConsentsTable, ConsentRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ConsentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ConsentsTable,
      ConsentRow,
      $$ConsentsTableFilterComposer,
      $$ConsentsTableOrderingComposer,
      $$ConsentsTableAnnotationComposer,
      $$ConsentsTableCreateCompanionBuilder,
      $$ConsentsTableUpdateCompanionBuilder,
      (ConsentRow, BaseReferences<_$AppDatabase, $ConsentsTable, ConsentRow>),
      ConsentRow,
      PrefetchHooks Function()
    >;
typedef $$TrustedContactsTableCreateCompanionBuilder =
    TrustedContactsCompanion Function({
      required String id,
      required String ownerUserId,
      Value<String?> contactUserId,
      required String contactName,
      required String phoneNumber,
      required ContactStatus status,
      required bool sosSharing,
      required bool voiceAuthorized,
      Value<String?> inviteCode,
      required DateTime invitedAt,
      Value<DateTime?> acceptedAt,
      Value<int> rowid,
    });
typedef $$TrustedContactsTableUpdateCompanionBuilder =
    TrustedContactsCompanion Function({
      Value<String> id,
      Value<String> ownerUserId,
      Value<String?> contactUserId,
      Value<String> contactName,
      Value<String> phoneNumber,
      Value<ContactStatus> status,
      Value<bool> sosSharing,
      Value<bool> voiceAuthorized,
      Value<String?> inviteCode,
      Value<DateTime> invitedAt,
      Value<DateTime?> acceptedAt,
      Value<int> rowid,
    });

final class $$TrustedContactsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $TrustedContactsTable,
          TrustedContactRow
        > {
  $$TrustedContactsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$IncidentSharesTable, List<IncidentShareRow>>
  _incidentSharesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.incidentShares,
    aliasName: 'trusted_contacts__id__incident_shares__trusted_contact_id',
  );

  $$IncidentSharesTableProcessedTableManager get incidentSharesRefs {
    final manager = $$IncidentSharesTableTableManager($_db, $_db.incidentShares)
        .filter(
          (f) => f.trustedContactId.id.sqlEquals($_itemColumn<String>('id')!),
        );

    final cache = $_typedResult.readTableOrNull(_incidentSharesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$EmergencyAlertsTable, List<EmergencyAlertRow>>
  _emergencyAlertsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.emergencyAlerts,
    aliasName: 'trusted_contacts__id__emergency_alerts__trusted_contact_id',
  );

  $$EmergencyAlertsTableProcessedTableManager get emergencyAlertsRefs {
    final manager =
        $$EmergencyAlertsTableTableManager($_db, $_db.emergencyAlerts).filter(
          (f) => f.trustedContactId.id.sqlEquals($_itemColumn<String>('id')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _emergencyAlertsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TrustedContactsTableFilterComposer
    extends Composer<_$AppDatabase, $TrustedContactsTable> {
  $$TrustedContactsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contactUserId => $composableBuilder(
    column: $table.contactUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contactName => $composableBuilder(
    column: $table.contactName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phoneNumber => $composableBuilder(
    column: $table.phoneNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ContactStatus, ContactStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get sosSharing => $composableBuilder(
    column: $table.sosSharing,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get voiceAuthorized => $composableBuilder(
    column: $table.voiceAuthorized,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get inviteCode => $composableBuilder(
    column: $table.inviteCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get invitedAt => $composableBuilder(
    column: $table.invitedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get acceptedAt => $composableBuilder(
    column: $table.acceptedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> incidentSharesRefs(
    Expression<bool> Function($$IncidentSharesTableFilterComposer f) f,
  ) {
    final $$IncidentSharesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.incidentShares,
      getReferencedColumn: (t) => t.trustedContactId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IncidentSharesTableFilterComposer(
            $db: $db,
            $table: $db.incidentShares,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> emergencyAlertsRefs(
    Expression<bool> Function($$EmergencyAlertsTableFilterComposer f) f,
  ) {
    final $$EmergencyAlertsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.emergencyAlerts,
      getReferencedColumn: (t) => t.trustedContactId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EmergencyAlertsTableFilterComposer(
            $db: $db,
            $table: $db.emergencyAlerts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TrustedContactsTableOrderingComposer
    extends Composer<_$AppDatabase, $TrustedContactsTable> {
  $$TrustedContactsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contactUserId => $composableBuilder(
    column: $table.contactUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contactName => $composableBuilder(
    column: $table.contactName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phoneNumber => $composableBuilder(
    column: $table.phoneNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get sosSharing => $composableBuilder(
    column: $table.sosSharing,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get voiceAuthorized => $composableBuilder(
    column: $table.voiceAuthorized,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get inviteCode => $composableBuilder(
    column: $table.inviteCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get invitedAt => $composableBuilder(
    column: $table.invitedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get acceptedAt => $composableBuilder(
    column: $table.acceptedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TrustedContactsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TrustedContactsTable> {
  $$TrustedContactsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contactUserId => $composableBuilder(
    column: $table.contactUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contactName => $composableBuilder(
    column: $table.contactName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get phoneNumber => $composableBuilder(
    column: $table.phoneNumber,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<ContactStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<bool> get sosSharing => $composableBuilder(
    column: $table.sosSharing,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get voiceAuthorized => $composableBuilder(
    column: $table.voiceAuthorized,
    builder: (column) => column,
  );

  GeneratedColumn<String> get inviteCode => $composableBuilder(
    column: $table.inviteCode,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get invitedAt =>
      $composableBuilder(column: $table.invitedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get acceptedAt => $composableBuilder(
    column: $table.acceptedAt,
    builder: (column) => column,
  );

  Expression<T> incidentSharesRefs<T extends Object>(
    Expression<T> Function($$IncidentSharesTableAnnotationComposer a) f,
  ) {
    final $$IncidentSharesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.incidentShares,
      getReferencedColumn: (t) => t.trustedContactId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IncidentSharesTableAnnotationComposer(
            $db: $db,
            $table: $db.incidentShares,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> emergencyAlertsRefs<T extends Object>(
    Expression<T> Function($$EmergencyAlertsTableAnnotationComposer a) f,
  ) {
    final $$EmergencyAlertsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.emergencyAlerts,
      getReferencedColumn: (t) => t.trustedContactId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EmergencyAlertsTableAnnotationComposer(
            $db: $db,
            $table: $db.emergencyAlerts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TrustedContactsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TrustedContactsTable,
          TrustedContactRow,
          $$TrustedContactsTableFilterComposer,
          $$TrustedContactsTableOrderingComposer,
          $$TrustedContactsTableAnnotationComposer,
          $$TrustedContactsTableCreateCompanionBuilder,
          $$TrustedContactsTableUpdateCompanionBuilder,
          (TrustedContactRow, $$TrustedContactsTableReferences),
          TrustedContactRow,
          PrefetchHooks Function({
            bool incidentSharesRefs,
            bool emergencyAlertsRefs,
          })
        > {
  $$TrustedContactsTableTableManager(
    _$AppDatabase db,
    $TrustedContactsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TrustedContactsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TrustedContactsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TrustedContactsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> ownerUserId = const Value.absent(),
                Value<String?> contactUserId = const Value.absent(),
                Value<String> contactName = const Value.absent(),
                Value<String> phoneNumber = const Value.absent(),
                Value<ContactStatus> status = const Value.absent(),
                Value<bool> sosSharing = const Value.absent(),
                Value<bool> voiceAuthorized = const Value.absent(),
                Value<String?> inviteCode = const Value.absent(),
                Value<DateTime> invitedAt = const Value.absent(),
                Value<DateTime?> acceptedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrustedContactsCompanion(
                id: id,
                ownerUserId: ownerUserId,
                contactUserId: contactUserId,
                contactName: contactName,
                phoneNumber: phoneNumber,
                status: status,
                sosSharing: sosSharing,
                voiceAuthorized: voiceAuthorized,
                inviteCode: inviteCode,
                invitedAt: invitedAt,
                acceptedAt: acceptedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String ownerUserId,
                Value<String?> contactUserId = const Value.absent(),
                required String contactName,
                required String phoneNumber,
                required ContactStatus status,
                required bool sosSharing,
                required bool voiceAuthorized,
                Value<String?> inviteCode = const Value.absent(),
                required DateTime invitedAt,
                Value<DateTime?> acceptedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrustedContactsCompanion.insert(
                id: id,
                ownerUserId: ownerUserId,
                contactUserId: contactUserId,
                contactName: contactName,
                phoneNumber: phoneNumber,
                status: status,
                sosSharing: sosSharing,
                voiceAuthorized: voiceAuthorized,
                inviteCode: inviteCode,
                invitedAt: invitedAt,
                acceptedAt: acceptedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TrustedContactsTable, TrustedContactRow>(table),
                  $$TrustedContactsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({incidentSharesRefs = false, emergencyAlertsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (incidentSharesRefs) db.incidentShares,
                    if (emergencyAlertsRefs) db.emergencyAlerts,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (incidentSharesRefs)
                        await $_getPrefetchedDataByColumns<
                          TrustedContactRow,
                          $TrustedContactsTable,
                          IncidentShareRow,
                          $IncidentSharesTable
                        >(
                          currentTable: table,
                          referencedTable: $$TrustedContactsTableReferences
                              ._incidentSharesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TrustedContactsTableReferences(
                                db,
                                table,
                                p0,
                              ).incidentSharesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'trusted_contact_id',
                          typedResults: items,
                        ),
                      if (emergencyAlertsRefs)
                        await $_getPrefetchedDataByColumns<
                          TrustedContactRow,
                          $TrustedContactsTable,
                          EmergencyAlertRow,
                          $EmergencyAlertsTable
                        >(
                          currentTable: table,
                          referencedTable: $$TrustedContactsTableReferences
                              ._emergencyAlertsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TrustedContactsTableReferences(
                                db,
                                table,
                                p0,
                              ).emergencyAlertsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'trusted_contact_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$TrustedContactsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TrustedContactsTable,
      TrustedContactRow,
      $$TrustedContactsTableFilterComposer,
      $$TrustedContactsTableOrderingComposer,
      $$TrustedContactsTableAnnotationComposer,
      $$TrustedContactsTableCreateCompanionBuilder,
      $$TrustedContactsTableUpdateCompanionBuilder,
      (TrustedContactRow, $$TrustedContactsTableReferences),
      TrustedContactRow,
      PrefetchHooks Function({
        bool incidentSharesRefs,
        bool emergencyAlertsRefs,
      })
    >;
typedef $$JourneysTableCreateCompanionBuilder = JourneysCompanion Function({
  required String id,
  required String userId,
  required String destinationName,
  required double destinationLatitude,
  required double destinationLongitude,
  required String plannedRoute,
  required DateTime expectedArrivalAt,
  required DateTime startedAt,
  Value<DateTime?> endedAt,
  required JourneyStatus status,
  Value<int> rowid,
});
typedef $$JourneysTableUpdateCompanionBuilder = JourneysCompanion Function({
  Value<String> id,
  Value<String> userId,
  Value<String> destinationName,
  Value<double> destinationLatitude,
  Value<double> destinationLongitude,
  Value<String> plannedRoute,
  Value<DateTime> expectedArrivalAt,
  Value<DateTime> startedAt,
  Value<DateTime?> endedAt,
  Value<JourneyStatus> status,
  Value<int> rowid,
});

final class $$JourneysTableReferences
    extends BaseReferences<_$AppDatabase, $JourneysTable, JourneyRow> {
  $$JourneysTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$JourneyLocationsTable, List<JourneyLocationRow>>
  _journeyLocationsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.journeyLocations,
    aliasName: 'journeys__id__journey_locations__journey_id',
  );

  $$JourneyLocationsTableProcessedTableManager get journeyLocationsRefs {
    final manager = $$JourneyLocationsTableTableManager(
      $_db,
      $_db.journeyLocations,
    ).filter((f) => f.journeyId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _journeyLocationsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RiskEventsTable, List<RiskEventRow>>
  _riskEventsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.riskEvents,
    aliasName: 'journeys__id__risk_events__journey_id',
  );

  $$RiskEventsTableProcessedTableManager get riskEventsRefs {
    final manager = $$RiskEventsTableTableManager(
      $_db,
      $_db.riskEvents,
    ).filter((f) => f.journeyId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_riskEventsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$JourneysTableFilterComposer
    extends Composer<_$AppDatabase, $JourneysTable> {
  $$JourneysTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get destinationName => $composableBuilder(
    column: $table.destinationName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get destinationLatitude => $composableBuilder(
    column: $table.destinationLatitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get destinationLongitude => $composableBuilder(
    column: $table.destinationLongitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get plannedRoute => $composableBuilder(
    column: $table.plannedRoute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get expectedArrivalAt => $composableBuilder(
    column: $table.expectedArrivalAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<JourneyStatus, JourneyStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  Expression<bool> journeyLocationsRefs(
    Expression<bool> Function($$JourneyLocationsTableFilterComposer f) f,
  ) {
    final $$JourneyLocationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.journeyLocations,
      getReferencedColumn: (t) => t.journeyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JourneyLocationsTableFilterComposer(
            $db: $db,
            $table: $db.journeyLocations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> riskEventsRefs(
    Expression<bool> Function($$RiskEventsTableFilterComposer f) f,
  ) {
    final $$RiskEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.riskEvents,
      getReferencedColumn: (t) => t.journeyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RiskEventsTableFilterComposer(
            $db: $db,
            $table: $db.riskEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$JourneysTableOrderingComposer
    extends Composer<_$AppDatabase, $JourneysTable> {
  $$JourneysTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get destinationName => $composableBuilder(
    column: $table.destinationName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get destinationLatitude => $composableBuilder(
    column: $table.destinationLatitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get destinationLongitude => $composableBuilder(
    column: $table.destinationLongitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get plannedRoute => $composableBuilder(
    column: $table.plannedRoute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get expectedArrivalAt => $composableBuilder(
    column: $table.expectedArrivalAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$JourneysTableAnnotationComposer
    extends Composer<_$AppDatabase, $JourneysTable> {
  $$JourneysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get destinationName => $composableBuilder(
    column: $table.destinationName,
    builder: (column) => column,
  );

  GeneratedColumn<double> get destinationLatitude => $composableBuilder(
    column: $table.destinationLatitude,
    builder: (column) => column,
  );

  GeneratedColumn<double> get destinationLongitude => $composableBuilder(
    column: $table.destinationLongitude,
    builder: (column) => column,
  );

  GeneratedColumn<String> get plannedRoute => $composableBuilder(
    column: $table.plannedRoute,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get expectedArrivalAt => $composableBuilder(
    column: $table.expectedArrivalAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<JourneyStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  Expression<T> journeyLocationsRefs<T extends Object>(
    Expression<T> Function($$JourneyLocationsTableAnnotationComposer a) f,
  ) {
    final $$JourneyLocationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.journeyLocations,
      getReferencedColumn: (t) => t.journeyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JourneyLocationsTableAnnotationComposer(
            $db: $db,
            $table: $db.journeyLocations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> riskEventsRefs<T extends Object>(
    Expression<T> Function($$RiskEventsTableAnnotationComposer a) f,
  ) {
    final $$RiskEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.riskEvents,
      getReferencedColumn: (t) => t.journeyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RiskEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.riskEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$JourneysTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $JourneysTable,
          JourneyRow,
          $$JourneysTableFilterComposer,
          $$JourneysTableOrderingComposer,
          $$JourneysTableAnnotationComposer,
          $$JourneysTableCreateCompanionBuilder,
          $$JourneysTableUpdateCompanionBuilder,
          (JourneyRow, $$JourneysTableReferences),
          JourneyRow,
          PrefetchHooks Function({
            bool journeyLocationsRefs,
            bool riskEventsRefs,
          })
        > {
  $$JourneysTableTableManager(_$AppDatabase db, $JourneysTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$JourneysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$JourneysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$JourneysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> destinationName = const Value.absent(),
                Value<double> destinationLatitude = const Value.absent(),
                Value<double> destinationLongitude = const Value.absent(),
                Value<String> plannedRoute = const Value.absent(),
                Value<DateTime> expectedArrivalAt = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> endedAt = const Value.absent(),
                Value<JourneyStatus> status = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => JourneysCompanion(
                id: id,
                userId: userId,
                destinationName: destinationName,
                destinationLatitude: destinationLatitude,
                destinationLongitude: destinationLongitude,
                plannedRoute: plannedRoute,
                expectedArrivalAt: expectedArrivalAt,
                startedAt: startedAt,
                endedAt: endedAt,
                status: status,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String userId,
                required String destinationName,
                required double destinationLatitude,
                required double destinationLongitude,
                required String plannedRoute,
                required DateTime expectedArrivalAt,
                required DateTime startedAt,
                Value<DateTime?> endedAt = const Value.absent(),
                required JourneyStatus status,
                Value<int> rowid = const Value.absent(),
              }) => JourneysCompanion.insert(
                id: id,
                userId: userId,
                destinationName: destinationName,
                destinationLatitude: destinationLatitude,
                destinationLongitude: destinationLongitude,
                plannedRoute: plannedRoute,
                expectedArrivalAt: expectedArrivalAt,
                startedAt: startedAt,
                endedAt: endedAt,
                status: status,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$JourneysTable, JourneyRow>(table),
                  $$JourneysTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({journeyLocationsRefs = false, riskEventsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (journeyLocationsRefs) db.journeyLocations,
                    if (riskEventsRefs) db.riskEvents,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (journeyLocationsRefs)
                        await $_getPrefetchedDataByColumns<
                          JourneyRow,
                          $JourneysTable,
                          JourneyLocationRow,
                          $JourneyLocationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$JourneysTableReferences
                              ._journeyLocationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$JourneysTableReferences(
                                db,
                                table,
                                p0,
                              ).journeyLocationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'journey_id',
                          typedResults: items,
                        ),
                      if (riskEventsRefs)
                        await $_getPrefetchedDataByColumns<
                          JourneyRow,
                          $JourneysTable,
                          RiskEventRow,
                          $RiskEventsTable
                        >(
                          currentTable: table,
                          referencedTable: $$JourneysTableReferences
                              ._riskEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$JourneysTableReferences(
                                db,
                                table,
                                p0,
                              ).riskEventsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'journey_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$JourneysTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $JourneysTable,
      JourneyRow,
      $$JourneysTableFilterComposer,
      $$JourneysTableOrderingComposer,
      $$JourneysTableAnnotationComposer,
      $$JourneysTableCreateCompanionBuilder,
      $$JourneysTableUpdateCompanionBuilder,
      (JourneyRow, $$JourneysTableReferences),
      JourneyRow,
      PrefetchHooks Function({bool journeyLocationsRefs, bool riskEventsRefs})
    >;
typedef $$JourneyLocationsTableCreateCompanionBuilder =
    JourneyLocationsCompanion Function({
      required String id,
      required String journeyId,
      required double latitude,
      required double longitude,
      required double accuracyMeters,
      required DateTime recordedAt,
      Value<int> rowid,
    });
typedef $$JourneyLocationsTableUpdateCompanionBuilder =
    JourneyLocationsCompanion Function({
      Value<String> id,
      Value<String> journeyId,
      Value<double> latitude,
      Value<double> longitude,
      Value<double> accuracyMeters,
      Value<DateTime> recordedAt,
      Value<int> rowid,
    });

final class $$JourneyLocationsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $JourneyLocationsTable,
          JourneyLocationRow
        > {
  $$JourneyLocationsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $JourneysTable _journeyIdTable(_$AppDatabase db) =>
      db.journeys.createAlias('journey_locations__journey_id__journeys__id');

  $$JourneysTableProcessedTableManager get journeyId {
    final $_column = $_itemColumn<String>('journey_id')!;

    final manager = $$JourneysTableTableManager(
      $_db,
      $_db.journeys,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_journeyIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$JourneyLocationsTableFilterComposer
    extends Composer<_$AppDatabase, $JourneyLocationsTable> {
  $$JourneyLocationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get accuracyMeters => $composableBuilder(
    column: $table.accuracyMeters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$JourneysTableFilterComposer get journeyId {
    final $$JourneysTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.journeyId,
      referencedTable: $db.journeys,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JourneysTableFilterComposer(
            $db: $db,
            $table: $db.journeys,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$JourneyLocationsTableOrderingComposer
    extends Composer<_$AppDatabase, $JourneyLocationsTable> {
  $$JourneyLocationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get accuracyMeters => $composableBuilder(
    column: $table.accuracyMeters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$JourneysTableOrderingComposer get journeyId {
    final $$JourneysTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.journeyId,
      referencedTable: $db.journeys,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JourneysTableOrderingComposer(
            $db: $db,
            $table: $db.journeys,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$JourneyLocationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $JourneyLocationsTable> {
  $$JourneyLocationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<double> get accuracyMeters => $composableBuilder(
    column: $table.accuracyMeters,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => column,
  );

  $$JourneysTableAnnotationComposer get journeyId {
    final $$JourneysTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.journeyId,
      referencedTable: $db.journeys,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JourneysTableAnnotationComposer(
            $db: $db,
            $table: $db.journeys,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$JourneyLocationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $JourneyLocationsTable,
          JourneyLocationRow,
          $$JourneyLocationsTableFilterComposer,
          $$JourneyLocationsTableOrderingComposer,
          $$JourneyLocationsTableAnnotationComposer,
          $$JourneyLocationsTableCreateCompanionBuilder,
          $$JourneyLocationsTableUpdateCompanionBuilder,
          (JourneyLocationRow, $$JourneyLocationsTableReferences),
          JourneyLocationRow,
          PrefetchHooks Function({bool journeyId})
        > {
  $$JourneyLocationsTableTableManager(
    _$AppDatabase db,
    $JourneyLocationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$JourneyLocationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$JourneyLocationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$JourneyLocationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> journeyId = const Value.absent(),
                Value<double> latitude = const Value.absent(),
                Value<double> longitude = const Value.absent(),
                Value<double> accuracyMeters = const Value.absent(),
                Value<DateTime> recordedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => JourneyLocationsCompanion(
                id: id,
                journeyId: journeyId,
                latitude: latitude,
                longitude: longitude,
                accuracyMeters: accuracyMeters,
                recordedAt: recordedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String journeyId,
                required double latitude,
                required double longitude,
                required double accuracyMeters,
                required DateTime recordedAt,
                Value<int> rowid = const Value.absent(),
              }) => JourneyLocationsCompanion.insert(
                id: id,
                journeyId: journeyId,
                latitude: latitude,
                longitude: longitude,
                accuracyMeters: accuracyMeters,
                recordedAt: recordedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$JourneyLocationsTable, JourneyLocationRow>(
                    table,
                  ),
                  $$JourneyLocationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({journeyId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (journeyId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.journeyId,
                        referencedTable: $$JourneyLocationsTableReferences
                            ._journeyIdTable(db),
                        referencedColumn: $$JourneyLocationsTableReferences
                            ._journeyIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$JourneyLocationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $JourneyLocationsTable,
      JourneyLocationRow,
      $$JourneyLocationsTableFilterComposer,
      $$JourneyLocationsTableOrderingComposer,
      $$JourneyLocationsTableAnnotationComposer,
      $$JourneyLocationsTableCreateCompanionBuilder,
      $$JourneyLocationsTableUpdateCompanionBuilder,
      (JourneyLocationRow, $$JourneyLocationsTableReferences),
      JourneyLocationRow,
      PrefetchHooks Function({bool journeyId})
    >;
typedef $$IncidentsTableCreateCompanionBuilder = IncidentsCompanion Function({
  required String id,
  required String userId,
  required IncidentTrigger trigger,
  required DateTime startedAt,
  Value<DateTime?> endedAt,
  required SyncStatus syncStatus,
  Value<int> rowid,
});
typedef $$IncidentsTableUpdateCompanionBuilder = IncidentsCompanion Function({
  Value<String> id,
  Value<String> userId,
  Value<IncidentTrigger> trigger,
  Value<DateTime> startedAt,
  Value<DateTime?> endedAt,
  Value<SyncStatus> syncStatus,
  Value<int> rowid,
});

final class $$IncidentsTableReferences
    extends BaseReferences<_$AppDatabase, $IncidentsTable, IncidentRow> {
  $$IncidentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$RiskEventsTable, List<RiskEventRow>>
  _riskEventsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.riskEvents,
    aliasName: 'incidents__id__risk_events__incident_id',
  );

  $$RiskEventsTableProcessedTableManager get riskEventsRefs {
    final manager = $$RiskEventsTableTableManager(
      $_db,
      $_db.riskEvents,
    ).filter((f) => f.incidentId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_riskEventsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$EvidenceTable, List<EvidenceRow>>
  _evidenceRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.evidence,
    aliasName: 'incidents__id__evidence__incident_id',
  );

  $$EvidenceTableProcessedTableManager get evidenceRefs {
    final manager = $$EvidenceTableTableManager(
      $_db,
      $_db.evidence,
    ).filter((f) => f.incidentId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_evidenceRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$IncidentSharesTable, List<IncidentShareRow>>
  _incidentSharesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.incidentShares,
    aliasName: 'incidents__id__incident_shares__incident_id',
  );

  $$IncidentSharesTableProcessedTableManager get incidentSharesRefs {
    final manager = $$IncidentSharesTableTableManager(
      $_db,
      $_db.incidentShares,
    ).filter((f) => f.incidentId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_incidentSharesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$EmergencyAlertsTable, List<EmergencyAlertRow>>
  _emergencyAlertsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.emergencyAlerts,
    aliasName: 'incidents__id__emergency_alerts__incident_id',
  );

  $$EmergencyAlertsTableProcessedTableManager get emergencyAlertsRefs {
    final manager = $$EmergencyAlertsTableTableManager(
      $_db,
      $_db.emergencyAlerts,
    ).filter((f) => f.incidentId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _emergencyAlertsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$IncidentsTableFilterComposer
    extends Composer<_$AppDatabase, $IncidentsTable> {
  $$IncidentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<IncidentTrigger, IncidentTrigger, String>
  get trigger => $composableBuilder(
    column: $table.trigger,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SyncStatus, SyncStatus, String>
  get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  Expression<bool> riskEventsRefs(
    Expression<bool> Function($$RiskEventsTableFilterComposer f) f,
  ) {
    final $$RiskEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.riskEvents,
      getReferencedColumn: (t) => t.incidentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RiskEventsTableFilterComposer(
            $db: $db,
            $table: $db.riskEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> evidenceRefs(
    Expression<bool> Function($$EvidenceTableFilterComposer f) f,
  ) {
    final $$EvidenceTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.evidence,
      getReferencedColumn: (t) => t.incidentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EvidenceTableFilterComposer(
            $db: $db,
            $table: $db.evidence,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> incidentSharesRefs(
    Expression<bool> Function($$IncidentSharesTableFilterComposer f) f,
  ) {
    final $$IncidentSharesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.incidentShares,
      getReferencedColumn: (t) => t.incidentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IncidentSharesTableFilterComposer(
            $db: $db,
            $table: $db.incidentShares,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> emergencyAlertsRefs(
    Expression<bool> Function($$EmergencyAlertsTableFilterComposer f) f,
  ) {
    final $$EmergencyAlertsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.emergencyAlerts,
      getReferencedColumn: (t) => t.incidentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EmergencyAlertsTableFilterComposer(
            $db: $db,
            $table: $db.emergencyAlerts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$IncidentsTableOrderingComposer
    extends Composer<_$AppDatabase, $IncidentsTable> {
  $$IncidentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trigger => $composableBuilder(
    column: $table.trigger,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$IncidentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $IncidentsTable> {
  $$IncidentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<IncidentTrigger, String> get trigger =>
      $composableBuilder(column: $table.trigger, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SyncStatus, String> get syncStatus =>
      $composableBuilder(
        column: $table.syncStatus,
        builder: (column) => column,
      );

  Expression<T> riskEventsRefs<T extends Object>(
    Expression<T> Function($$RiskEventsTableAnnotationComposer a) f,
  ) {
    final $$RiskEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.riskEvents,
      getReferencedColumn: (t) => t.incidentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RiskEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.riskEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> evidenceRefs<T extends Object>(
    Expression<T> Function($$EvidenceTableAnnotationComposer a) f,
  ) {
    final $$EvidenceTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.evidence,
      getReferencedColumn: (t) => t.incidentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EvidenceTableAnnotationComposer(
            $db: $db,
            $table: $db.evidence,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> incidentSharesRefs<T extends Object>(
    Expression<T> Function($$IncidentSharesTableAnnotationComposer a) f,
  ) {
    final $$IncidentSharesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.incidentShares,
      getReferencedColumn: (t) => t.incidentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IncidentSharesTableAnnotationComposer(
            $db: $db,
            $table: $db.incidentShares,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> emergencyAlertsRefs<T extends Object>(
    Expression<T> Function($$EmergencyAlertsTableAnnotationComposer a) f,
  ) {
    final $$EmergencyAlertsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.emergencyAlerts,
      getReferencedColumn: (t) => t.incidentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EmergencyAlertsTableAnnotationComposer(
            $db: $db,
            $table: $db.emergencyAlerts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$IncidentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $IncidentsTable,
          IncidentRow,
          $$IncidentsTableFilterComposer,
          $$IncidentsTableOrderingComposer,
          $$IncidentsTableAnnotationComposer,
          $$IncidentsTableCreateCompanionBuilder,
          $$IncidentsTableUpdateCompanionBuilder,
          (IncidentRow, $$IncidentsTableReferences),
          IncidentRow,
          PrefetchHooks Function({
            bool riskEventsRefs,
            bool evidenceRefs,
            bool incidentSharesRefs,
            bool emergencyAlertsRefs,
          })
        > {
  $$IncidentsTableTableManager(_$AppDatabase db, $IncidentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$IncidentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$IncidentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$IncidentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<IncidentTrigger> trigger = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> endedAt = const Value.absent(),
                Value<SyncStatus> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => IncidentsCompanion(
                id: id,
                userId: userId,
                trigger: trigger,
                startedAt: startedAt,
                endedAt: endedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String userId,
                required IncidentTrigger trigger,
                required DateTime startedAt,
                Value<DateTime?> endedAt = const Value.absent(),
                required SyncStatus syncStatus,
                Value<int> rowid = const Value.absent(),
              }) => IncidentsCompanion.insert(
                id: id,
                userId: userId,
                trigger: trigger,
                startedAt: startedAt,
                endedAt: endedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$IncidentsTable, IncidentRow>(table),
                  $$IncidentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                riskEventsRefs = false,
                evidenceRefs = false,
                incidentSharesRefs = false,
                emergencyAlertsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (riskEventsRefs) db.riskEvents,
                    if (evidenceRefs) db.evidence,
                    if (incidentSharesRefs) db.incidentShares,
                    if (emergencyAlertsRefs) db.emergencyAlerts,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (riskEventsRefs)
                        await $_getPrefetchedDataByColumns<
                          IncidentRow,
                          $IncidentsTable,
                          RiskEventRow,
                          $RiskEventsTable
                        >(
                          currentTable: table,
                          referencedTable: $$IncidentsTableReferences
                              ._riskEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$IncidentsTableReferences(
                                db,
                                table,
                                p0,
                              ).riskEventsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'incident_id',
                          typedResults: items,
                        ),
                      if (evidenceRefs)
                        await $_getPrefetchedDataByColumns<
                          IncidentRow,
                          $IncidentsTable,
                          EvidenceRow,
                          $EvidenceTable
                        >(
                          currentTable: table,
                          referencedTable: $$IncidentsTableReferences
                              ._evidenceRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$IncidentsTableReferences(
                                db,
                                table,
                                p0,
                              ).evidenceRefs,
                          currentColumn: 'id',
                          referencedColumn: 'incident_id',
                          typedResults: items,
                        ),
                      if (incidentSharesRefs)
                        await $_getPrefetchedDataByColumns<
                          IncidentRow,
                          $IncidentsTable,
                          IncidentShareRow,
                          $IncidentSharesTable
                        >(
                          currentTable: table,
                          referencedTable: $$IncidentsTableReferences
                              ._incidentSharesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$IncidentsTableReferences(
                                db,
                                table,
                                p0,
                              ).incidentSharesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'incident_id',
                          typedResults: items,
                        ),
                      if (emergencyAlertsRefs)
                        await $_getPrefetchedDataByColumns<
                          IncidentRow,
                          $IncidentsTable,
                          EmergencyAlertRow,
                          $EmergencyAlertsTable
                        >(
                          currentTable: table,
                          referencedTable: $$IncidentsTableReferences
                              ._emergencyAlertsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$IncidentsTableReferences(
                                db,
                                table,
                                p0,
                              ).emergencyAlertsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'incident_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$IncidentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $IncidentsTable,
      IncidentRow,
      $$IncidentsTableFilterComposer,
      $$IncidentsTableOrderingComposer,
      $$IncidentsTableAnnotationComposer,
      $$IncidentsTableCreateCompanionBuilder,
      $$IncidentsTableUpdateCompanionBuilder,
      (IncidentRow, $$IncidentsTableReferences),
      IncidentRow,
      PrefetchHooks Function({
        bool riskEventsRefs,
        bool evidenceRefs,
        bool incidentSharesRefs,
        bool emergencyAlertsRefs,
      })
    >;
typedef $$RiskEventsTableCreateCompanionBuilder = RiskEventsCompanion Function({
  required String id,
  required String userId,
  Value<String?> journeyId,
  Value<String?> incidentId,
  required RiskEventReason reason,
  required DateTime occurredAt,
  required SafetyCheckOutcome outcome,
  Value<DateTime?> respondedAt,
  Value<int> rowid,
});
typedef $$RiskEventsTableUpdateCompanionBuilder = RiskEventsCompanion Function({
  Value<String> id,
  Value<String> userId,
  Value<String?> journeyId,
  Value<String?> incidentId,
  Value<RiskEventReason> reason,
  Value<DateTime> occurredAt,
  Value<SafetyCheckOutcome> outcome,
  Value<DateTime?> respondedAt,
  Value<int> rowid,
});

final class $$RiskEventsTableReferences
    extends BaseReferences<_$AppDatabase, $RiskEventsTable, RiskEventRow> {
  $$RiskEventsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $JourneysTable _journeyIdTable(_$AppDatabase db) =>
      db.journeys.createAlias('risk_events__journey_id__journeys__id');

  $$JourneysTableProcessedTableManager? get journeyId {
    final $_column = $_itemColumn<String>('journey_id');
    if ($_column == null) return null;
    final manager = $$JourneysTableTableManager(
      $_db,
      $_db.journeys,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_journeyIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $IncidentsTable _incidentIdTable(_$AppDatabase db) =>
      db.incidents.createAlias('risk_events__incident_id__incidents__id');

  $$IncidentsTableProcessedTableManager? get incidentId {
    final $_column = $_itemColumn<String>('incident_id');
    if ($_column == null) return null;
    final manager = $$IncidentsTableTableManager(
      $_db,
      $_db.incidents,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_incidentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RiskEventsTableFilterComposer
    extends Composer<_$AppDatabase, $RiskEventsTable> {
  $$RiskEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<RiskEventReason, RiskEventReason, String>
  get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SafetyCheckOutcome, SafetyCheckOutcome, String>
  get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get respondedAt => $composableBuilder(
    column: $table.respondedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$JourneysTableFilterComposer get journeyId {
    final $$JourneysTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.journeyId,
      referencedTable: $db.journeys,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JourneysTableFilterComposer(
            $db: $db,
            $table: $db.journeys,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$IncidentsTableFilterComposer get incidentId {
    final $$IncidentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.incidentId,
      referencedTable: $db.incidents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IncidentsTableFilterComposer(
            $db: $db,
            $table: $db.incidents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RiskEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $RiskEventsTable> {
  $$RiskEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get respondedAt => $composableBuilder(
    column: $table.respondedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$JourneysTableOrderingComposer get journeyId {
    final $$JourneysTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.journeyId,
      referencedTable: $db.journeys,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JourneysTableOrderingComposer(
            $db: $db,
            $table: $db.journeys,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$IncidentsTableOrderingComposer get incidentId {
    final $$IncidentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.incidentId,
      referencedTable: $db.incidents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IncidentsTableOrderingComposer(
            $db: $db,
            $table: $db.incidents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RiskEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RiskEventsTable> {
  $$RiskEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<RiskEventReason, String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<SafetyCheckOutcome, String> get outcome =>
      $composableBuilder(column: $table.outcome, builder: (column) => column);

  GeneratedColumn<DateTime> get respondedAt => $composableBuilder(
    column: $table.respondedAt,
    builder: (column) => column,
  );

  $$JourneysTableAnnotationComposer get journeyId {
    final $$JourneysTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.journeyId,
      referencedTable: $db.journeys,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JourneysTableAnnotationComposer(
            $db: $db,
            $table: $db.journeys,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$IncidentsTableAnnotationComposer get incidentId {
    final $$IncidentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.incidentId,
      referencedTable: $db.incidents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IncidentsTableAnnotationComposer(
            $db: $db,
            $table: $db.incidents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RiskEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RiskEventsTable,
          RiskEventRow,
          $$RiskEventsTableFilterComposer,
          $$RiskEventsTableOrderingComposer,
          $$RiskEventsTableAnnotationComposer,
          $$RiskEventsTableCreateCompanionBuilder,
          $$RiskEventsTableUpdateCompanionBuilder,
          (RiskEventRow, $$RiskEventsTableReferences),
          RiskEventRow,
          PrefetchHooks Function({bool journeyId, bool incidentId})
        > {
  $$RiskEventsTableTableManager(_$AppDatabase db, $RiskEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RiskEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RiskEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RiskEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String?> journeyId = const Value.absent(),
                Value<String?> incidentId = const Value.absent(),
                Value<RiskEventReason> reason = const Value.absent(),
                Value<DateTime> occurredAt = const Value.absent(),
                Value<SafetyCheckOutcome> outcome = const Value.absent(),
                Value<DateTime?> respondedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RiskEventsCompanion(
                id: id,
                userId: userId,
                journeyId: journeyId,
                incidentId: incidentId,
                reason: reason,
                occurredAt: occurredAt,
                outcome: outcome,
                respondedAt: respondedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String userId,
                Value<String?> journeyId = const Value.absent(),
                Value<String?> incidentId = const Value.absent(),
                required RiskEventReason reason,
                required DateTime occurredAt,
                required SafetyCheckOutcome outcome,
                Value<DateTime?> respondedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RiskEventsCompanion.insert(
                id: id,
                userId: userId,
                journeyId: journeyId,
                incidentId: incidentId,
                reason: reason,
                occurredAt: occurredAt,
                outcome: outcome,
                respondedAt: respondedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RiskEventsTable, RiskEventRow>(table),
                  $$RiskEventsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({journeyId = false, incidentId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (journeyId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.journeyId,
                        referencedTable: $$RiskEventsTableReferences
                            ._journeyIdTable(db),
                        referencedColumn: $$RiskEventsTableReferences
                            ._journeyIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (incidentId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.incidentId,
                        referencedTable: $$RiskEventsTableReferences
                            ._incidentIdTable(db),
                        referencedColumn: $$RiskEventsTableReferences
                            ._incidentIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$RiskEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RiskEventsTable,
      RiskEventRow,
      $$RiskEventsTableFilterComposer,
      $$RiskEventsTableOrderingComposer,
      $$RiskEventsTableAnnotationComposer,
      $$RiskEventsTableCreateCompanionBuilder,
      $$RiskEventsTableUpdateCompanionBuilder,
      (RiskEventRow, $$RiskEventsTableReferences),
      RiskEventRow,
      PrefetchHooks Function({bool journeyId, bool incidentId})
    >;
typedef $$EvidenceTableCreateCompanionBuilder = EvidenceCompanion Function({
  required String id,
  required String incidentId,
  required EvidenceType type,
  Value<double?> latitude,
  Value<double?> longitude,
  Value<double?> accuracyMeters,
  Value<bool?> locationAvailable,
  Value<String?> detailText,
  required DateTime recordedAt,
  Value<int> rowid,
});
typedef $$EvidenceTableUpdateCompanionBuilder = EvidenceCompanion Function({
  Value<String> id,
  Value<String> incidentId,
  Value<EvidenceType> type,
  Value<double?> latitude,
  Value<double?> longitude,
  Value<double?> accuracyMeters,
  Value<bool?> locationAvailable,
  Value<String?> detailText,
  Value<DateTime> recordedAt,
  Value<int> rowid,
});

final class $$EvidenceTableReferences
    extends BaseReferences<_$AppDatabase, $EvidenceTable, EvidenceRow> {
  $$EvidenceTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $IncidentsTable _incidentIdTable(_$AppDatabase db) =>
      db.incidents.createAlias('evidence__incident_id__incidents__id');

  $$IncidentsTableProcessedTableManager get incidentId {
    final $_column = $_itemColumn<String>('incident_id')!;

    final manager = $$IncidentsTableTableManager(
      $_db,
      $_db.incidents,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_incidentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$EvidenceTableFilterComposer
    extends Composer<_$AppDatabase, $EvidenceTable> {
  $$EvidenceTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<EvidenceType, EvidenceType, String> get type =>
      $composableBuilder(
        column: $table.type,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get accuracyMeters => $composableBuilder(
    column: $table.accuracyMeters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get locationAvailable => $composableBuilder(
    column: $table.locationAvailable,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get detailText => $composableBuilder(
    column: $table.detailText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$IncidentsTableFilterComposer get incidentId {
    final $$IncidentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.incidentId,
      referencedTable: $db.incidents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IncidentsTableFilterComposer(
            $db: $db,
            $table: $db.incidents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EvidenceTableOrderingComposer
    extends Composer<_$AppDatabase, $EvidenceTable> {
  $$EvidenceTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get accuracyMeters => $composableBuilder(
    column: $table.accuracyMeters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get locationAvailable => $composableBuilder(
    column: $table.locationAvailable,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detailText => $composableBuilder(
    column: $table.detailText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$IncidentsTableOrderingComposer get incidentId {
    final $$IncidentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.incidentId,
      referencedTable: $db.incidents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IncidentsTableOrderingComposer(
            $db: $db,
            $table: $db.incidents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EvidenceTableAnnotationComposer
    extends Composer<_$AppDatabase, $EvidenceTable> {
  $$EvidenceTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<EvidenceType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<double> get accuracyMeters => $composableBuilder(
    column: $table.accuracyMeters,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get locationAvailable => $composableBuilder(
    column: $table.locationAvailable,
    builder: (column) => column,
  );

  GeneratedColumn<String> get detailText => $composableBuilder(
    column: $table.detailText,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => column,
  );

  $$IncidentsTableAnnotationComposer get incidentId {
    final $$IncidentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.incidentId,
      referencedTable: $db.incidents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IncidentsTableAnnotationComposer(
            $db: $db,
            $table: $db.incidents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EvidenceTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EvidenceTable,
          EvidenceRow,
          $$EvidenceTableFilterComposer,
          $$EvidenceTableOrderingComposer,
          $$EvidenceTableAnnotationComposer,
          $$EvidenceTableCreateCompanionBuilder,
          $$EvidenceTableUpdateCompanionBuilder,
          (EvidenceRow, $$EvidenceTableReferences),
          EvidenceRow,
          PrefetchHooks Function({bool incidentId})
        > {
  $$EvidenceTableTableManager(_$AppDatabase db, $EvidenceTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EvidenceTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EvidenceTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EvidenceTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> incidentId = const Value.absent(),
                Value<EvidenceType> type = const Value.absent(),
                Value<double?> latitude = const Value.absent(),
                Value<double?> longitude = const Value.absent(),
                Value<double?> accuracyMeters = const Value.absent(),
                Value<bool?> locationAvailable = const Value.absent(),
                Value<String?> detailText = const Value.absent(),
                Value<DateTime> recordedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EvidenceCompanion(
                id: id,
                incidentId: incidentId,
                type: type,
                latitude: latitude,
                longitude: longitude,
                accuracyMeters: accuracyMeters,
                locationAvailable: locationAvailable,
                detailText: detailText,
                recordedAt: recordedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String incidentId,
                required EvidenceType type,
                Value<double?> latitude = const Value.absent(),
                Value<double?> longitude = const Value.absent(),
                Value<double?> accuracyMeters = const Value.absent(),
                Value<bool?> locationAvailable = const Value.absent(),
                Value<String?> detailText = const Value.absent(),
                required DateTime recordedAt,
                Value<int> rowid = const Value.absent(),
              }) => EvidenceCompanion.insert(
                id: id,
                incidentId: incidentId,
                type: type,
                latitude: latitude,
                longitude: longitude,
                accuracyMeters: accuracyMeters,
                locationAvailable: locationAvailable,
                detailText: detailText,
                recordedAt: recordedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EvidenceTable, EvidenceRow>(table),
                  $$EvidenceTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({incidentId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (incidentId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.incidentId,
                        referencedTable: $$EvidenceTableReferences
                            ._incidentIdTable(db),
                        referencedColumn: $$EvidenceTableReferences
                            ._incidentIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$EvidenceTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EvidenceTable,
      EvidenceRow,
      $$EvidenceTableFilterComposer,
      $$EvidenceTableOrderingComposer,
      $$EvidenceTableAnnotationComposer,
      $$EvidenceTableCreateCompanionBuilder,
      $$EvidenceTableUpdateCompanionBuilder,
      (EvidenceRow, $$EvidenceTableReferences),
      EvidenceRow,
      PrefetchHooks Function({bool incidentId})
    >;
typedef $$IncidentSharesTableCreateCompanionBuilder =
    IncidentSharesCompanion Function({
      required String incidentId,
      required String trustedContactId,
      required DateTime sharedAt,
      Value<int> rowid,
    });
typedef $$IncidentSharesTableUpdateCompanionBuilder =
    IncidentSharesCompanion Function({
      Value<String> incidentId,
      Value<String> trustedContactId,
      Value<DateTime> sharedAt,
      Value<int> rowid,
    });

final class $$IncidentSharesTableReferences
    extends
        BaseReferences<_$AppDatabase, $IncidentSharesTable, IncidentShareRow> {
  $$IncidentSharesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $IncidentsTable _incidentIdTable(_$AppDatabase db) =>
      db.incidents.createAlias('incident_shares__incident_id__incidents__id');

  $$IncidentsTableProcessedTableManager get incidentId {
    final $_column = $_itemColumn<String>('incident_id')!;

    final manager = $$IncidentsTableTableManager(
      $_db,
      $_db.incidents,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_incidentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $TrustedContactsTable _trustedContactIdTable(_$AppDatabase db) => db
      .trustedContacts
      .createAlias('incident_shares__trusted_contact_id__trusted_contacts__id');

  $$TrustedContactsTableProcessedTableManager get trustedContactId {
    final $_column = $_itemColumn<String>('trusted_contact_id')!;

    final manager = $$TrustedContactsTableTableManager(
      $_db,
      $_db.trustedContacts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_trustedContactIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$IncidentSharesTableFilterComposer
    extends Composer<_$AppDatabase, $IncidentSharesTable> {
  $$IncidentSharesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get sharedAt => $composableBuilder(
    column: $table.sharedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$IncidentsTableFilterComposer get incidentId {
    final $$IncidentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.incidentId,
      referencedTable: $db.incidents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IncidentsTableFilterComposer(
            $db: $db,
            $table: $db.incidents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TrustedContactsTableFilterComposer get trustedContactId {
    final $$TrustedContactsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trustedContactId,
      referencedTable: $db.trustedContacts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrustedContactsTableFilterComposer(
            $db: $db,
            $table: $db.trustedContacts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$IncidentSharesTableOrderingComposer
    extends Composer<_$AppDatabase, $IncidentSharesTable> {
  $$IncidentSharesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get sharedAt => $composableBuilder(
    column: $table.sharedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$IncidentsTableOrderingComposer get incidentId {
    final $$IncidentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.incidentId,
      referencedTable: $db.incidents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IncidentsTableOrderingComposer(
            $db: $db,
            $table: $db.incidents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TrustedContactsTableOrderingComposer get trustedContactId {
    final $$TrustedContactsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trustedContactId,
      referencedTable: $db.trustedContacts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrustedContactsTableOrderingComposer(
            $db: $db,
            $table: $db.trustedContacts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$IncidentSharesTableAnnotationComposer
    extends Composer<_$AppDatabase, $IncidentSharesTable> {
  $$IncidentSharesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get sharedAt =>
      $composableBuilder(column: $table.sharedAt, builder: (column) => column);

  $$IncidentsTableAnnotationComposer get incidentId {
    final $$IncidentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.incidentId,
      referencedTable: $db.incidents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IncidentsTableAnnotationComposer(
            $db: $db,
            $table: $db.incidents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TrustedContactsTableAnnotationComposer get trustedContactId {
    final $$TrustedContactsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trustedContactId,
      referencedTable: $db.trustedContacts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrustedContactsTableAnnotationComposer(
            $db: $db,
            $table: $db.trustedContacts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$IncidentSharesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $IncidentSharesTable,
          IncidentShareRow,
          $$IncidentSharesTableFilterComposer,
          $$IncidentSharesTableOrderingComposer,
          $$IncidentSharesTableAnnotationComposer,
          $$IncidentSharesTableCreateCompanionBuilder,
          $$IncidentSharesTableUpdateCompanionBuilder,
          (IncidentShareRow, $$IncidentSharesTableReferences),
          IncidentShareRow,
          PrefetchHooks Function({bool incidentId, bool trustedContactId})
        > {
  $$IncidentSharesTableTableManager(
    _$AppDatabase db,
    $IncidentSharesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$IncidentSharesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$IncidentSharesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$IncidentSharesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> incidentId = const Value.absent(),
                Value<String> trustedContactId = const Value.absent(),
                Value<DateTime> sharedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => IncidentSharesCompanion(
                incidentId: incidentId,
                trustedContactId: trustedContactId,
                sharedAt: sharedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String incidentId,
                required String trustedContactId,
                required DateTime sharedAt,
                Value<int> rowid = const Value.absent(),
              }) => IncidentSharesCompanion.insert(
                incidentId: incidentId,
                trustedContactId: trustedContactId,
                sharedAt: sharedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$IncidentSharesTable, IncidentShareRow>(table),
                  $$IncidentSharesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({incidentId = false, trustedContactId = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (incidentId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.incidentId,
                            referencedTable: $$IncidentSharesTableReferences
                                ._incidentIdTable(db),
                            referencedColumn: $$IncidentSharesTableReferences
                                ._incidentIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (trustedContactId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.trustedContactId,
                            referencedTable: $$IncidentSharesTableReferences
                                ._trustedContactIdTable(db),
                            referencedColumn: $$IncidentSharesTableReferences
                                ._trustedContactIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$IncidentSharesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $IncidentSharesTable,
      IncidentShareRow,
      $$IncidentSharesTableFilterComposer,
      $$IncidentSharesTableOrderingComposer,
      $$IncidentSharesTableAnnotationComposer,
      $$IncidentSharesTableCreateCompanionBuilder,
      $$IncidentSharesTableUpdateCompanionBuilder,
      (IncidentShareRow, $$IncidentSharesTableReferences),
      IncidentShareRow,
      PrefetchHooks Function({bool incidentId, bool trustedContactId})
    >;
typedef $$EmergencyAlertsTableCreateCompanionBuilder =
    EmergencyAlertsCompanion Function({
      required String id,
      required String incidentId,
      required String trustedContactId,
      required AlertChannel channel,
      required AlertStatus status,
      Value<int> attemptCount,
      Value<DateTime?> lastAttemptAt,
      Value<String?> failureReason,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$EmergencyAlertsTableUpdateCompanionBuilder =
    EmergencyAlertsCompanion Function({
      Value<String> id,
      Value<String> incidentId,
      Value<String> trustedContactId,
      Value<AlertChannel> channel,
      Value<AlertStatus> status,
      Value<int> attemptCount,
      Value<DateTime?> lastAttemptAt,
      Value<String?> failureReason,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$EmergencyAlertsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $EmergencyAlertsTable,
          EmergencyAlertRow
        > {
  $$EmergencyAlertsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $IncidentsTable _incidentIdTable(_$AppDatabase db) =>
      db.incidents.createAlias('emergency_alerts__incident_id__incidents__id');

  $$IncidentsTableProcessedTableManager get incidentId {
    final $_column = $_itemColumn<String>('incident_id')!;

    final manager = $$IncidentsTableTableManager(
      $_db,
      $_db.incidents,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_incidentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $TrustedContactsTable _trustedContactIdTable(_$AppDatabase db) =>
      db.trustedContacts.createAlias(
        'emergency_alerts__trusted_contact_id__trusted_contacts__id',
      );

  $$TrustedContactsTableProcessedTableManager get trustedContactId {
    final $_column = $_itemColumn<String>('trusted_contact_id')!;

    final manager = $$TrustedContactsTableTableManager(
      $_db,
      $_db.trustedContacts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_trustedContactIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$EmergencyAlertsTableFilterComposer
    extends Composer<_$AppDatabase, $EmergencyAlertsTable> {
  $$EmergencyAlertsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<AlertChannel, AlertChannel, String>
  get channel => $composableBuilder(
    column: $table.channel,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<AlertStatus, AlertStatus, String> get status =>
      $composableBuilder(
        column: $table.status,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get attemptCount => $composableBuilder(
    column: $table.attemptCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastAttemptAt => $composableBuilder(
    column: $table.lastAttemptAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get failureReason => $composableBuilder(
    column: $table.failureReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$IncidentsTableFilterComposer get incidentId {
    final $$IncidentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.incidentId,
      referencedTable: $db.incidents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IncidentsTableFilterComposer(
            $db: $db,
            $table: $db.incidents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TrustedContactsTableFilterComposer get trustedContactId {
    final $$TrustedContactsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trustedContactId,
      referencedTable: $db.trustedContacts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrustedContactsTableFilterComposer(
            $db: $db,
            $table: $db.trustedContacts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EmergencyAlertsTableOrderingComposer
    extends Composer<_$AppDatabase, $EmergencyAlertsTable> {
  $$EmergencyAlertsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get channel => $composableBuilder(
    column: $table.channel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attemptCount => $composableBuilder(
    column: $table.attemptCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastAttemptAt => $composableBuilder(
    column: $table.lastAttemptAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get failureReason => $composableBuilder(
    column: $table.failureReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$IncidentsTableOrderingComposer get incidentId {
    final $$IncidentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.incidentId,
      referencedTable: $db.incidents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IncidentsTableOrderingComposer(
            $db: $db,
            $table: $db.incidents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TrustedContactsTableOrderingComposer get trustedContactId {
    final $$TrustedContactsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trustedContactId,
      referencedTable: $db.trustedContacts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrustedContactsTableOrderingComposer(
            $db: $db,
            $table: $db.trustedContacts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EmergencyAlertsTableAnnotationComposer
    extends Composer<_$AppDatabase, $EmergencyAlertsTable> {
  $$EmergencyAlertsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<AlertChannel, String> get channel =>
      $composableBuilder(column: $table.channel, builder: (column) => column);

  GeneratedColumnWithTypeConverter<AlertStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get attemptCount => $composableBuilder(
    column: $table.attemptCount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastAttemptAt => $composableBuilder(
    column: $table.lastAttemptAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get failureReason => $composableBuilder(
    column: $table.failureReason,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$IncidentsTableAnnotationComposer get incidentId {
    final $$IncidentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.incidentId,
      referencedTable: $db.incidents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IncidentsTableAnnotationComposer(
            $db: $db,
            $table: $db.incidents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TrustedContactsTableAnnotationComposer get trustedContactId {
    final $$TrustedContactsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trustedContactId,
      referencedTable: $db.trustedContacts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrustedContactsTableAnnotationComposer(
            $db: $db,
            $table: $db.trustedContacts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EmergencyAlertsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EmergencyAlertsTable,
          EmergencyAlertRow,
          $$EmergencyAlertsTableFilterComposer,
          $$EmergencyAlertsTableOrderingComposer,
          $$EmergencyAlertsTableAnnotationComposer,
          $$EmergencyAlertsTableCreateCompanionBuilder,
          $$EmergencyAlertsTableUpdateCompanionBuilder,
          (EmergencyAlertRow, $$EmergencyAlertsTableReferences),
          EmergencyAlertRow,
          PrefetchHooks Function({bool incidentId, bool trustedContactId})
        > {
  $$EmergencyAlertsTableTableManager(
    _$AppDatabase db,
    $EmergencyAlertsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EmergencyAlertsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EmergencyAlertsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EmergencyAlertsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> incidentId = const Value.absent(),
                Value<String> trustedContactId = const Value.absent(),
                Value<AlertChannel> channel = const Value.absent(),
                Value<AlertStatus> status = const Value.absent(),
                Value<int> attemptCount = const Value.absent(),
                Value<DateTime?> lastAttemptAt = const Value.absent(),
                Value<String?> failureReason = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EmergencyAlertsCompanion(
                id: id,
                incidentId: incidentId,
                trustedContactId: trustedContactId,
                channel: channel,
                status: status,
                attemptCount: attemptCount,
                lastAttemptAt: lastAttemptAt,
                failureReason: failureReason,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String incidentId,
                required String trustedContactId,
                required AlertChannel channel,
                required AlertStatus status,
                Value<int> attemptCount = const Value.absent(),
                Value<DateTime?> lastAttemptAt = const Value.absent(),
                Value<String?> failureReason = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => EmergencyAlertsCompanion.insert(
                id: id,
                incidentId: incidentId,
                trustedContactId: trustedContactId,
                channel: channel,
                status: status,
                attemptCount: attemptCount,
                lastAttemptAt: lastAttemptAt,
                failureReason: failureReason,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EmergencyAlertsTable, EmergencyAlertRow>(table),
                  $$EmergencyAlertsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({incidentId = false, trustedContactId = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (incidentId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.incidentId,
                            referencedTable: $$EmergencyAlertsTableReferences
                                ._incidentIdTable(db),
                            referencedColumn: $$EmergencyAlertsTableReferences
                                ._incidentIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (trustedContactId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.trustedContactId,
                            referencedTable: $$EmergencyAlertsTableReferences
                                ._trustedContactIdTable(db),
                            referencedColumn: $$EmergencyAlertsTableReferences
                                ._trustedContactIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$EmergencyAlertsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EmergencyAlertsTable,
      EmergencyAlertRow,
      $$EmergencyAlertsTableFilterComposer,
      $$EmergencyAlertsTableOrderingComposer,
      $$EmergencyAlertsTableAnnotationComposer,
      $$EmergencyAlertsTableCreateCompanionBuilder,
      $$EmergencyAlertsTableUpdateCompanionBuilder,
      (EmergencyAlertRow, $$EmergencyAlertsTableReferences),
      EmergencyAlertRow,
      PrefetchHooks Function({bool incidentId, bool trustedContactId})
    >;
typedef $$QueuedOperationsTableCreateCompanionBuilder =
    QueuedOperationsCompanion Function({
      required String id,
      required OperationType type,
      required String payload,
      required OperationPriority priority,
      required OperationStatus status,
      Value<int> attemptCount,
      required DateTime nextAttemptAt,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$QueuedOperationsTableUpdateCompanionBuilder =
    QueuedOperationsCompanion Function({
      Value<String> id,
      Value<OperationType> type,
      Value<String> payload,
      Value<OperationPriority> priority,
      Value<OperationStatus> status,
      Value<int> attemptCount,
      Value<DateTime> nextAttemptAt,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$QueuedOperationsTableFilterComposer
    extends Composer<_$AppDatabase, $QueuedOperationsTable> {
  $$QueuedOperationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<OperationType, OperationType, String>
  get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<OperationPriority, OperationPriority, String>
  get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<OperationStatus, OperationStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get attemptCount => $composableBuilder(
    column: $table.attemptCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$QueuedOperationsTableOrderingComposer
    extends Composer<_$AppDatabase, $QueuedOperationsTable> {
  $$QueuedOperationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attemptCount => $composableBuilder(
    column: $table.attemptCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$QueuedOperationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $QueuedOperationsTable> {
  $$QueuedOperationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<OperationType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumnWithTypeConverter<OperationPriority, String> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumnWithTypeConverter<OperationStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get attemptCount => $composableBuilder(
    column: $table.attemptCount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$QueuedOperationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $QueuedOperationsTable,
          QueuedOperationRow,
          $$QueuedOperationsTableFilterComposer,
          $$QueuedOperationsTableOrderingComposer,
          $$QueuedOperationsTableAnnotationComposer,
          $$QueuedOperationsTableCreateCompanionBuilder,
          $$QueuedOperationsTableUpdateCompanionBuilder,
          (
            QueuedOperationRow,
            BaseReferences<
              _$AppDatabase,
              $QueuedOperationsTable,
              QueuedOperationRow
            >,
          ),
          QueuedOperationRow,
          PrefetchHooks Function()
        > {
  $$QueuedOperationsTableTableManager(
    _$AppDatabase db,
    $QueuedOperationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QueuedOperationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QueuedOperationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QueuedOperationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<OperationType> type = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<OperationPriority> priority = const Value.absent(),
                Value<OperationStatus> status = const Value.absent(),
                Value<int> attemptCount = const Value.absent(),
                Value<DateTime> nextAttemptAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => QueuedOperationsCompanion(
                id: id,
                type: type,
                payload: payload,
                priority: priority,
                status: status,
                attemptCount: attemptCount,
                nextAttemptAt: nextAttemptAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required OperationType type,
                required String payload,
                required OperationPriority priority,
                required OperationStatus status,
                Value<int> attemptCount = const Value.absent(),
                required DateTime nextAttemptAt,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => QueuedOperationsCompanion.insert(
                id: id,
                type: type,
                payload: payload,
                priority: priority,
                status: status,
                attemptCount: attemptCount,
                nextAttemptAt: nextAttemptAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$QueuedOperationsTable, QueuedOperationRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $QueuedOperationsTable,
                    QueuedOperationRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$QueuedOperationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $QueuedOperationsTable,
      QueuedOperationRow,
      $$QueuedOperationsTableFilterComposer,
      $$QueuedOperationsTableOrderingComposer,
      $$QueuedOperationsTableAnnotationComposer,
      $$QueuedOperationsTableCreateCompanionBuilder,
      $$QueuedOperationsTableUpdateCompanionBuilder,
      (
        QueuedOperationRow,
        BaseReferences<
          _$AppDatabase,
          $QueuedOperationsTable,
          QueuedOperationRow
        >,
      ),
      QueuedOperationRow,
      PrefetchHooks Function()
    >;
typedef $$LearnedProfilesTableCreateCompanionBuilder =
    LearnedProfilesCompanion Function({
      required String userId,
      required Uint8List profileData,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$LearnedProfilesTableUpdateCompanionBuilder =
    LearnedProfilesCompanion Function({
      Value<String> userId,
      Value<Uint8List> profileData,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$LearnedProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $LearnedProfilesTable> {
  $$LearnedProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get profileData => $composableBuilder(
    column: $table.profileData,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LearnedProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $LearnedProfilesTable> {
  $$LearnedProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get profileData => $composableBuilder(
    column: $table.profileData,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LearnedProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LearnedProfilesTable> {
  $$LearnedProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<Uint8List> get profileData => $composableBuilder(
    column: $table.profileData,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$LearnedProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LearnedProfilesTable,
          LearnedProfileRow,
          $$LearnedProfilesTableFilterComposer,
          $$LearnedProfilesTableOrderingComposer,
          $$LearnedProfilesTableAnnotationComposer,
          $$LearnedProfilesTableCreateCompanionBuilder,
          $$LearnedProfilesTableUpdateCompanionBuilder,
          (
            LearnedProfileRow,
            BaseReferences<
              _$AppDatabase,
              $LearnedProfilesTable,
              LearnedProfileRow
            >,
          ),
          LearnedProfileRow,
          PrefetchHooks Function()
        > {
  $$LearnedProfilesTableTableManager(
    _$AppDatabase db,
    $LearnedProfilesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LearnedProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LearnedProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LearnedProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> userId = const Value.absent(),
                Value<Uint8List> profileData = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LearnedProfilesCompanion(
                userId: userId,
                profileData: profileData,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String userId,
                required Uint8List profileData,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => LearnedProfilesCompanion.insert(
                userId: userId,
                profileData: profileData,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LearnedProfilesTable, LearnedProfileRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $LearnedProfilesTable,
                    LearnedProfileRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LearnedProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LearnedProfilesTable,
      LearnedProfileRow,
      $$LearnedProfilesTableFilterComposer,
      $$LearnedProfilesTableOrderingComposer,
      $$LearnedProfilesTableAnnotationComposer,
      $$LearnedProfilesTableCreateCompanionBuilder,
      $$LearnedProfilesTableUpdateCompanionBuilder,
      (
        LearnedProfileRow,
        BaseReferences<_$AppDatabase, $LearnedProfilesTable, LearnedProfileRow>,
      ),
      LearnedProfileRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$UsersTableTableManager get users =>
      $$UsersTableTableManager(_db, _db.users);
  $$ConsentsTableTableManager get consents =>
      $$ConsentsTableTableManager(_db, _db.consents);
  $$TrustedContactsTableTableManager get trustedContacts =>
      $$TrustedContactsTableTableManager(_db, _db.trustedContacts);
  $$JourneysTableTableManager get journeys =>
      $$JourneysTableTableManager(_db, _db.journeys);
  $$JourneyLocationsTableTableManager get journeyLocations =>
      $$JourneyLocationsTableTableManager(_db, _db.journeyLocations);
  $$IncidentsTableTableManager get incidents =>
      $$IncidentsTableTableManager(_db, _db.incidents);
  $$RiskEventsTableTableManager get riskEvents =>
      $$RiskEventsTableTableManager(_db, _db.riskEvents);
  $$EvidenceTableTableManager get evidence =>
      $$EvidenceTableTableManager(_db, _db.evidence);
  $$IncidentSharesTableTableManager get incidentShares =>
      $$IncidentSharesTableTableManager(_db, _db.incidentShares);
  $$EmergencyAlertsTableTableManager get emergencyAlerts =>
      $$EmergencyAlertsTableTableManager(_db, _db.emergencyAlerts);
  $$QueuedOperationsTableTableManager get queuedOperations =>
      $$QueuedOperationsTableTableManager(_db, _db.queuedOperations);
  $$LearnedProfilesTableTableManager get learnedProfiles =>
      $$LearnedProfilesTableTableManager(_db, _db.learnedProfiles);
}
