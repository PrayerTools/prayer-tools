// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $FollowedCampaignsTable extends FollowedCampaigns
    with TableInfo<$FollowedCampaignsTable, FollowedCampaign> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FollowedCampaignsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _siteSlugMeta = const VerificationMeta(
    'siteSlug',
  );
  @override
  late final GeneratedColumn<String> siteSlug = GeneratedColumn<String>(
    'site_slug',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _campaignSlugMeta = const VerificationMeta(
    'campaignSlug',
  );
  @override
  late final GeneratedColumn<String> campaignSlug = GeneratedColumn<String>(
    'campaign_slug',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _campaignIdMeta = const VerificationMeta(
    'campaignId',
  );
  @override
  late final GeneratedColumn<String> campaignId = GeneratedColumn<String>(
    'campaign_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _imageUrlMeta = const VerificationMeta(
    'imageUrl',
  );
  @override
  late final GeneratedColumn<String> imageUrl = GeneratedColumn<String>(
    'image_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _personalStartMeta = const VerificationMeta(
    'personalStart',
  );
  @override
  late final GeneratedColumn<bool> personalStart = GeneratedColumn<bool>(
    'personal_start',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("personal_start" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _languageMeta = const VerificationMeta(
    'language',
  );
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<CampaignServerState, String>
  serverState =
      GeneratedColumn<String>(
        'server_state',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('open'),
      ).withConverter<CampaignServerState>(
        $FollowedCampaignsTable.$converterserverState,
      );
  static const VerificationMeta _followedAtMeta = const VerificationMeta(
    'followedAt',
  );
  @override
  late final GeneratedColumn<DateTime> followedAt = GeneratedColumn<DateTime>(
    'followed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entriesDoneMeta = const VerificationMeta(
    'entriesDone',
  );
  @override
  late final GeneratedColumn<int> entriesDone = GeneratedColumn<int>(
    'entries_done',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _advancedOnMeta = const VerificationMeta(
    'advancedOn',
  );
  @override
  late final GeneratedColumn<String> advancedOn = GeneratedColumn<String>(
    'advanced_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    key,
    siteSlug,
    campaignSlug,
    campaignId,
    name,
    imageUrl,
    personalStart,
    language,
    serverState,
    followedAt,
    entriesDone,
    advancedOn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'followed_campaigns';
  @override
  VerificationContext validateIntegrity(
    Insertable<FollowedCampaign> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('site_slug')) {
      context.handle(
        _siteSlugMeta,
        siteSlug.isAcceptableOrUnknown(data['site_slug']!, _siteSlugMeta),
      );
    } else if (isInserting) {
      context.missing(_siteSlugMeta);
    }
    if (data.containsKey('campaign_slug')) {
      context.handle(
        _campaignSlugMeta,
        campaignSlug.isAcceptableOrUnknown(
          data['campaign_slug']!,
          _campaignSlugMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_campaignSlugMeta);
    }
    if (data.containsKey('campaign_id')) {
      context.handle(
        _campaignIdMeta,
        campaignId.isAcceptableOrUnknown(data['campaign_id']!, _campaignIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('image_url')) {
      context.handle(
        _imageUrlMeta,
        imageUrl.isAcceptableOrUnknown(data['image_url']!, _imageUrlMeta),
      );
    }
    if (data.containsKey('personal_start')) {
      context.handle(
        _personalStartMeta,
        personalStart.isAcceptableOrUnknown(
          data['personal_start']!,
          _personalStartMeta,
        ),
      );
    }
    if (data.containsKey('language')) {
      context.handle(
        _languageMeta,
        language.isAcceptableOrUnknown(data['language']!, _languageMeta),
      );
    }
    if (data.containsKey('followed_at')) {
      context.handle(
        _followedAtMeta,
        followedAt.isAcceptableOrUnknown(data['followed_at']!, _followedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_followedAtMeta);
    }
    if (data.containsKey('entries_done')) {
      context.handle(
        _entriesDoneMeta,
        entriesDone.isAcceptableOrUnknown(
          data['entries_done']!,
          _entriesDoneMeta,
        ),
      );
    }
    if (data.containsKey('advanced_on')) {
      context.handle(
        _advancedOnMeta,
        advancedOn.isAcceptableOrUnknown(data['advanced_on']!, _advancedOnMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  FollowedCampaign map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FollowedCampaign(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      siteSlug: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}site_slug'],
      )!,
      campaignSlug: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}campaign_slug'],
      )!,
      campaignId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}campaign_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      imageUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_url'],
      ),
      personalStart: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}personal_start'],
      )!,
      language: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language'],
      ),
      serverState: $FollowedCampaignsTable.$converterserverState.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}server_state'],
        )!,
      ),
      followedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}followed_at'],
      )!,
      entriesDone: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}entries_done'],
      )!,
      advancedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}advanced_on'],
      ),
    );
  }

  @override
  $FollowedCampaignsTable createAlias(String alias) {
    return $FollowedCampaignsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<CampaignServerState, String, String>
  $converterserverState = const EnumNameConverter<CampaignServerState>(
    CampaignServerState.values,
  );
}

class FollowedCampaign extends DataClass
    implements Insertable<FollowedCampaign> {
  final String key;
  final String siteSlug;
  final String campaignSlug;

  /// The server's campaign id, needed for amens and pings. Null until a
  /// campaign list or the pull has told us.
  final String? campaignId;
  final String name;
  final String? imageUrl;

  /// Each person starts the campaign when they join it (`start_mode` is
  /// `join`): one prayer time, and day 1 is the day they joined.
  final bool personalStart;

  /// The language picked for this campaign, or null to follow the app's
  /// prayer language (decision D13).
  final String? language;
  final CampaignServerState serverState;
  final DateTime followedAt;

  /// Personal-start campaigns: entries prayed, and the day (`YYYY-MM-DD`)
  /// the person last moved forward (`EntryProgress`).
  final int entriesDone;
  final String? advancedOn;
  const FollowedCampaign({
    required this.key,
    required this.siteSlug,
    required this.campaignSlug,
    this.campaignId,
    required this.name,
    this.imageUrl,
    required this.personalStart,
    this.language,
    required this.serverState,
    required this.followedAt,
    required this.entriesDone,
    this.advancedOn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['site_slug'] = Variable<String>(siteSlug);
    map['campaign_slug'] = Variable<String>(campaignSlug);
    if (!nullToAbsent || campaignId != null) {
      map['campaign_id'] = Variable<String>(campaignId);
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || imageUrl != null) {
      map['image_url'] = Variable<String>(imageUrl);
    }
    map['personal_start'] = Variable<bool>(personalStart);
    if (!nullToAbsent || language != null) {
      map['language'] = Variable<String>(language);
    }
    {
      map['server_state'] = Variable<String>(
        $FollowedCampaignsTable.$converterserverState.toSql(serverState),
      );
    }
    map['followed_at'] = Variable<DateTime>(followedAt);
    map['entries_done'] = Variable<int>(entriesDone);
    if (!nullToAbsent || advancedOn != null) {
      map['advanced_on'] = Variable<String>(advancedOn);
    }
    return map;
  }

  FollowedCampaignsCompanion toCompanion(bool nullToAbsent) {
    return FollowedCampaignsCompanion(
      key: Value(key),
      siteSlug: Value(siteSlug),
      campaignSlug: Value(campaignSlug),
      campaignId: campaignId == null && nullToAbsent
          ? const Value.absent()
          : Value(campaignId),
      name: Value(name),
      imageUrl: imageUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(imageUrl),
      personalStart: Value(personalStart),
      language: language == null && nullToAbsent
          ? const Value.absent()
          : Value(language),
      serverState: Value(serverState),
      followedAt: Value(followedAt),
      entriesDone: Value(entriesDone),
      advancedOn: advancedOn == null && nullToAbsent
          ? const Value.absent()
          : Value(advancedOn),
    );
  }

  factory FollowedCampaign.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FollowedCampaign(
      key: serializer.fromJson<String>(json['key']),
      siteSlug: serializer.fromJson<String>(json['siteSlug']),
      campaignSlug: serializer.fromJson<String>(json['campaignSlug']),
      campaignId: serializer.fromJson<String?>(json['campaignId']),
      name: serializer.fromJson<String>(json['name']),
      imageUrl: serializer.fromJson<String?>(json['imageUrl']),
      personalStart: serializer.fromJson<bool>(json['personalStart']),
      language: serializer.fromJson<String?>(json['language']),
      serverState: $FollowedCampaignsTable.$converterserverState.fromJson(
        serializer.fromJson<String>(json['serverState']),
      ),
      followedAt: serializer.fromJson<DateTime>(json['followedAt']),
      entriesDone: serializer.fromJson<int>(json['entriesDone']),
      advancedOn: serializer.fromJson<String?>(json['advancedOn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'siteSlug': serializer.toJson<String>(siteSlug),
      'campaignSlug': serializer.toJson<String>(campaignSlug),
      'campaignId': serializer.toJson<String?>(campaignId),
      'name': serializer.toJson<String>(name),
      'imageUrl': serializer.toJson<String?>(imageUrl),
      'personalStart': serializer.toJson<bool>(personalStart),
      'language': serializer.toJson<String?>(language),
      'serverState': serializer.toJson<String>(
        $FollowedCampaignsTable.$converterserverState.toJson(serverState),
      ),
      'followedAt': serializer.toJson<DateTime>(followedAt),
      'entriesDone': serializer.toJson<int>(entriesDone),
      'advancedOn': serializer.toJson<String?>(advancedOn),
    };
  }

  FollowedCampaign copyWith({
    String? key,
    String? siteSlug,
    String? campaignSlug,
    Value<String?> campaignId = const Value.absent(),
    String? name,
    Value<String?> imageUrl = const Value.absent(),
    bool? personalStart,
    Value<String?> language = const Value.absent(),
    CampaignServerState? serverState,
    DateTime? followedAt,
    int? entriesDone,
    Value<String?> advancedOn = const Value.absent(),
  }) => FollowedCampaign(
    key: key ?? this.key,
    siteSlug: siteSlug ?? this.siteSlug,
    campaignSlug: campaignSlug ?? this.campaignSlug,
    campaignId: campaignId.present ? campaignId.value : this.campaignId,
    name: name ?? this.name,
    imageUrl: imageUrl.present ? imageUrl.value : this.imageUrl,
    personalStart: personalStart ?? this.personalStart,
    language: language.present ? language.value : this.language,
    serverState: serverState ?? this.serverState,
    followedAt: followedAt ?? this.followedAt,
    entriesDone: entriesDone ?? this.entriesDone,
    advancedOn: advancedOn.present ? advancedOn.value : this.advancedOn,
  );
  FollowedCampaign copyWithCompanion(FollowedCampaignsCompanion data) {
    return FollowedCampaign(
      key: data.key.present ? data.key.value : this.key,
      siteSlug: data.siteSlug.present ? data.siteSlug.value : this.siteSlug,
      campaignSlug: data.campaignSlug.present
          ? data.campaignSlug.value
          : this.campaignSlug,
      campaignId: data.campaignId.present
          ? data.campaignId.value
          : this.campaignId,
      name: data.name.present ? data.name.value : this.name,
      imageUrl: data.imageUrl.present ? data.imageUrl.value : this.imageUrl,
      personalStart: data.personalStart.present
          ? data.personalStart.value
          : this.personalStart,
      language: data.language.present ? data.language.value : this.language,
      serverState: data.serverState.present
          ? data.serverState.value
          : this.serverState,
      followedAt: data.followedAt.present
          ? data.followedAt.value
          : this.followedAt,
      entriesDone: data.entriesDone.present
          ? data.entriesDone.value
          : this.entriesDone,
      advancedOn: data.advancedOn.present
          ? data.advancedOn.value
          : this.advancedOn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FollowedCampaign(')
          ..write('key: $key, ')
          ..write('siteSlug: $siteSlug, ')
          ..write('campaignSlug: $campaignSlug, ')
          ..write('campaignId: $campaignId, ')
          ..write('name: $name, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('personalStart: $personalStart, ')
          ..write('language: $language, ')
          ..write('serverState: $serverState, ')
          ..write('followedAt: $followedAt, ')
          ..write('entriesDone: $entriesDone, ')
          ..write('advancedOn: $advancedOn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    key,
    siteSlug,
    campaignSlug,
    campaignId,
    name,
    imageUrl,
    personalStart,
    language,
    serverState,
    followedAt,
    entriesDone,
    advancedOn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FollowedCampaign &&
          other.key == this.key &&
          other.siteSlug == this.siteSlug &&
          other.campaignSlug == this.campaignSlug &&
          other.campaignId == this.campaignId &&
          other.name == this.name &&
          other.imageUrl == this.imageUrl &&
          other.personalStart == this.personalStart &&
          other.language == this.language &&
          other.serverState == this.serverState &&
          other.followedAt == this.followedAt &&
          other.entriesDone == this.entriesDone &&
          other.advancedOn == this.advancedOn);
}

class FollowedCampaignsCompanion extends UpdateCompanion<FollowedCampaign> {
  final Value<String> key;
  final Value<String> siteSlug;
  final Value<String> campaignSlug;
  final Value<String?> campaignId;
  final Value<String> name;
  final Value<String?> imageUrl;
  final Value<bool> personalStart;
  final Value<String?> language;
  final Value<CampaignServerState> serverState;
  final Value<DateTime> followedAt;
  final Value<int> entriesDone;
  final Value<String?> advancedOn;
  final Value<int> rowid;
  const FollowedCampaignsCompanion({
    this.key = const Value.absent(),
    this.siteSlug = const Value.absent(),
    this.campaignSlug = const Value.absent(),
    this.campaignId = const Value.absent(),
    this.name = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.personalStart = const Value.absent(),
    this.language = const Value.absent(),
    this.serverState = const Value.absent(),
    this.followedAt = const Value.absent(),
    this.entriesDone = const Value.absent(),
    this.advancedOn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FollowedCampaignsCompanion.insert({
    required String key,
    required String siteSlug,
    required String campaignSlug,
    this.campaignId = const Value.absent(),
    required String name,
    this.imageUrl = const Value.absent(),
    this.personalStart = const Value.absent(),
    this.language = const Value.absent(),
    this.serverState = const Value.absent(),
    required DateTime followedAt,
    this.entriesDone = const Value.absent(),
    this.advancedOn = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       siteSlug = Value(siteSlug),
       campaignSlug = Value(campaignSlug),
       name = Value(name),
       followedAt = Value(followedAt);
  static Insertable<FollowedCampaign> custom({
    Expression<String>? key,
    Expression<String>? siteSlug,
    Expression<String>? campaignSlug,
    Expression<String>? campaignId,
    Expression<String>? name,
    Expression<String>? imageUrl,
    Expression<bool>? personalStart,
    Expression<String>? language,
    Expression<String>? serverState,
    Expression<DateTime>? followedAt,
    Expression<int>? entriesDone,
    Expression<String>? advancedOn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (siteSlug != null) 'site_slug': siteSlug,
      if (campaignSlug != null) 'campaign_slug': campaignSlug,
      if (campaignId != null) 'campaign_id': campaignId,
      if (name != null) 'name': name,
      if (imageUrl != null) 'image_url': imageUrl,
      if (personalStart != null) 'personal_start': personalStart,
      if (language != null) 'language': language,
      if (serverState != null) 'server_state': serverState,
      if (followedAt != null) 'followed_at': followedAt,
      if (entriesDone != null) 'entries_done': entriesDone,
      if (advancedOn != null) 'advanced_on': advancedOn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FollowedCampaignsCompanion copyWith({
    Value<String>? key,
    Value<String>? siteSlug,
    Value<String>? campaignSlug,
    Value<String?>? campaignId,
    Value<String>? name,
    Value<String?>? imageUrl,
    Value<bool>? personalStart,
    Value<String?>? language,
    Value<CampaignServerState>? serverState,
    Value<DateTime>? followedAt,
    Value<int>? entriesDone,
    Value<String?>? advancedOn,
    Value<int>? rowid,
  }) {
    return FollowedCampaignsCompanion(
      key: key ?? this.key,
      siteSlug: siteSlug ?? this.siteSlug,
      campaignSlug: campaignSlug ?? this.campaignSlug,
      campaignId: campaignId ?? this.campaignId,
      name: name ?? this.name,
      imageUrl: imageUrl ?? this.imageUrl,
      personalStart: personalStart ?? this.personalStart,
      language: language ?? this.language,
      serverState: serverState ?? this.serverState,
      followedAt: followedAt ?? this.followedAt,
      entriesDone: entriesDone ?? this.entriesDone,
      advancedOn: advancedOn ?? this.advancedOn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (siteSlug.present) {
      map['site_slug'] = Variable<String>(siteSlug.value);
    }
    if (campaignSlug.present) {
      map['campaign_slug'] = Variable<String>(campaignSlug.value);
    }
    if (campaignId.present) {
      map['campaign_id'] = Variable<String>(campaignId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (imageUrl.present) {
      map['image_url'] = Variable<String>(imageUrl.value);
    }
    if (personalStart.present) {
      map['personal_start'] = Variable<bool>(personalStart.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (serverState.present) {
      map['server_state'] = Variable<String>(
        $FollowedCampaignsTable.$converterserverState.toSql(serverState.value),
      );
    }
    if (followedAt.present) {
      map['followed_at'] = Variable<DateTime>(followedAt.value);
    }
    if (entriesDone.present) {
      map['entries_done'] = Variable<int>(entriesDone.value);
    }
    if (advancedOn.present) {
      map['advanced_on'] = Variable<String>(advancedOn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FollowedCampaignsCompanion(')
          ..write('key: $key, ')
          ..write('siteSlug: $siteSlug, ')
          ..write('campaignSlug: $campaignSlug, ')
          ..write('campaignId: $campaignId, ')
          ..write('name: $name, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('personalStart: $personalStart, ')
          ..write('language: $language, ')
          ..write('serverState: $serverState, ')
          ..write('followedAt: $followedAt, ')
          ..write('entriesDone: $entriesDone, ')
          ..write('advancedOn: $advancedOn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SiteSubscriptionsTable extends SiteSubscriptions
    with TableInfo<$SiteSubscriptionsTable, SiteSubscription> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SiteSubscriptionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _siteSlugMeta = const VerificationMeta(
    'siteSlug',
  );
  @override
  late final GeneratedColumn<String> siteSlug = GeneratedColumn<String>(
    'site_slug',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverIdMeta = const VerificationMeta(
    'serverId',
  );
  @override
  late final GeneratedColumn<String> serverId = GeneratedColumn<String>(
    'server_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<bool> email = GeneratedColumn<bool>(
    'email',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("email" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _emailConfirmedMeta = const VerificationMeta(
    'emailConfirmed',
  );
  @override
  late final GeneratedColumn<bool> emailConfirmed = GeneratedColumn<bool>(
    'email_confirmed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("email_confirmed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    siteSlug,
    serverId,
    status,
    email,
    emailConfirmed,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'site_subscriptions';
  @override
  VerificationContext validateIntegrity(
    Insertable<SiteSubscription> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('site_slug')) {
      context.handle(
        _siteSlugMeta,
        siteSlug.isAcceptableOrUnknown(data['site_slug']!, _siteSlugMeta),
      );
    } else if (isInserting) {
      context.missing(_siteSlugMeta);
    }
    if (data.containsKey('server_id')) {
      context.handle(
        _serverIdMeta,
        serverId.isAcceptableOrUnknown(data['server_id']!, _serverIdMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    }
    if (data.containsKey('email_confirmed')) {
      context.handle(
        _emailConfirmedMeta,
        emailConfirmed.isAcceptableOrUnknown(
          data['email_confirmed']!,
          _emailConfirmedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {siteSlug};
  @override
  SiteSubscription map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SiteSubscription(
      siteSlug: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}site_slug'],
      )!,
      serverId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_id'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      ),
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}email'],
      )!,
      emailConfirmed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}email_confirmed'],
      )!,
    );
  }

  @override
  $SiteSubscriptionsTable createAlias(String alias) {
    return $SiteSubscriptionsTable(attachedDatabase, alias);
  }
}

class SiteSubscription extends DataClass
    implements Insertable<SiteSubscription> {
  final String siteSlug;
  final String? serverId;

  /// `active`, `inactive`, `completed` or `unsubscribed`.
  final String? status;

  /// Whether the subscription's emails are on. One subscription per site,
  /// shared with the web: a web sign-up turns them on, the app's own start
  /// with them off.
  final bool email;

  /// Whether its address is confirmed: emails go out only once it is.
  final bool emailConfirmed;
  const SiteSubscription({
    required this.siteSlug,
    this.serverId,
    this.status,
    required this.email,
    required this.emailConfirmed,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['site_slug'] = Variable<String>(siteSlug);
    if (!nullToAbsent || serverId != null) {
      map['server_id'] = Variable<String>(serverId);
    }
    if (!nullToAbsent || status != null) {
      map['status'] = Variable<String>(status);
    }
    map['email'] = Variable<bool>(email);
    map['email_confirmed'] = Variable<bool>(emailConfirmed);
    return map;
  }

  SiteSubscriptionsCompanion toCompanion(bool nullToAbsent) {
    return SiteSubscriptionsCompanion(
      siteSlug: Value(siteSlug),
      serverId: serverId == null && nullToAbsent
          ? const Value.absent()
          : Value(serverId),
      status: status == null && nullToAbsent
          ? const Value.absent()
          : Value(status),
      email: Value(email),
      emailConfirmed: Value(emailConfirmed),
    );
  }

  factory SiteSubscription.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SiteSubscription(
      siteSlug: serializer.fromJson<String>(json['siteSlug']),
      serverId: serializer.fromJson<String?>(json['serverId']),
      status: serializer.fromJson<String?>(json['status']),
      email: serializer.fromJson<bool>(json['email']),
      emailConfirmed: serializer.fromJson<bool>(json['emailConfirmed']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'siteSlug': serializer.toJson<String>(siteSlug),
      'serverId': serializer.toJson<String?>(serverId),
      'status': serializer.toJson<String?>(status),
      'email': serializer.toJson<bool>(email),
      'emailConfirmed': serializer.toJson<bool>(emailConfirmed),
    };
  }

  SiteSubscription copyWith({
    String? siteSlug,
    Value<String?> serverId = const Value.absent(),
    Value<String?> status = const Value.absent(),
    bool? email,
    bool? emailConfirmed,
  }) => SiteSubscription(
    siteSlug: siteSlug ?? this.siteSlug,
    serverId: serverId.present ? serverId.value : this.serverId,
    status: status.present ? status.value : this.status,
    email: email ?? this.email,
    emailConfirmed: emailConfirmed ?? this.emailConfirmed,
  );
  SiteSubscription copyWithCompanion(SiteSubscriptionsCompanion data) {
    return SiteSubscription(
      siteSlug: data.siteSlug.present ? data.siteSlug.value : this.siteSlug,
      serverId: data.serverId.present ? data.serverId.value : this.serverId,
      status: data.status.present ? data.status.value : this.status,
      email: data.email.present ? data.email.value : this.email,
      emailConfirmed: data.emailConfirmed.present
          ? data.emailConfirmed.value
          : this.emailConfirmed,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SiteSubscription(')
          ..write('siteSlug: $siteSlug, ')
          ..write('serverId: $serverId, ')
          ..write('status: $status, ')
          ..write('email: $email, ')
          ..write('emailConfirmed: $emailConfirmed')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(siteSlug, serverId, status, email, emailConfirmed);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SiteSubscription &&
          other.siteSlug == this.siteSlug &&
          other.serverId == this.serverId &&
          other.status == this.status &&
          other.email == this.email &&
          other.emailConfirmed == this.emailConfirmed);
}

class SiteSubscriptionsCompanion extends UpdateCompanion<SiteSubscription> {
  final Value<String> siteSlug;
  final Value<String?> serverId;
  final Value<String?> status;
  final Value<bool> email;
  final Value<bool> emailConfirmed;
  final Value<int> rowid;
  const SiteSubscriptionsCompanion({
    this.siteSlug = const Value.absent(),
    this.serverId = const Value.absent(),
    this.status = const Value.absent(),
    this.email = const Value.absent(),
    this.emailConfirmed = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SiteSubscriptionsCompanion.insert({
    required String siteSlug,
    this.serverId = const Value.absent(),
    this.status = const Value.absent(),
    this.email = const Value.absent(),
    this.emailConfirmed = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : siteSlug = Value(siteSlug);
  static Insertable<SiteSubscription> custom({
    Expression<String>? siteSlug,
    Expression<String>? serverId,
    Expression<String>? status,
    Expression<bool>? email,
    Expression<bool>? emailConfirmed,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (siteSlug != null) 'site_slug': siteSlug,
      if (serverId != null) 'server_id': serverId,
      if (status != null) 'status': status,
      if (email != null) 'email': email,
      if (emailConfirmed != null) 'email_confirmed': emailConfirmed,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SiteSubscriptionsCompanion copyWith({
    Value<String>? siteSlug,
    Value<String?>? serverId,
    Value<String?>? status,
    Value<bool>? email,
    Value<bool>? emailConfirmed,
    Value<int>? rowid,
  }) {
    return SiteSubscriptionsCompanion(
      siteSlug: siteSlug ?? this.siteSlug,
      serverId: serverId ?? this.serverId,
      status: status ?? this.status,
      email: email ?? this.email,
      emailConfirmed: emailConfirmed ?? this.emailConfirmed,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (siteSlug.present) {
      map['site_slug'] = Variable<String>(siteSlug.value);
    }
    if (serverId.present) {
      map['server_id'] = Variable<String>(serverId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (email.present) {
      map['email'] = Variable<bool>(email.value);
    }
    if (emailConfirmed.present) {
      map['email_confirmed'] = Variable<bool>(emailConfirmed.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SiteSubscriptionsCompanion(')
          ..write('siteSlug: $siteSlug, ')
          ..write('serverId: $serverId, ')
          ..write('status: $status, ')
          ..write('email: $email, ')
          ..write('emailConfirmed: $emailConfirmed, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CommitmentsTable extends Commitments
    with TableInfo<$CommitmentsTable, Commitment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CommitmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverIdMeta = const VerificationMeta(
    'serverId',
  );
  @override
  late final GeneratedColumn<String> serverId = GeneratedColumn<String>(
    'server_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _campaignKeyMeta = const VerificationMeta(
    'campaignKey',
  );
  @override
  late final GeneratedColumn<String> campaignKey = GeneratedColumn<String>(
    'campaign_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _frequencyMeta = const VerificationMeta(
    'frequency',
  );
  @override
  late final GeneratedColumn<String> frequency = GeneratedColumn<String>(
    'frequency',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<int>, String> daysOfWeek =
      GeneratedColumn<String>(
        'days_of_week',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      ).withConverter<List<int>>($CommitmentsTable.$converterdaysOfWeek);
  static const VerificationMeta _dayOfMonthMeta = const VerificationMeta(
    'dayOfMonth',
  );
  @override
  late final GeneratedColumn<int> dayOfMonth = GeneratedColumn<int>(
    'day_of_month',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> dates =
      GeneratedColumn<String>(
        'dates',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      ).withConverter<List<String>>($CommitmentsTable.$converterdates);
  static const VerificationMeta _timeMeta = const VerificationMeta('time');
  @override
  late final GeneratedColumn<String> time = GeneratedColumn<String>(
    'time',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timezoneMeta = const VerificationMeta(
    'timezone',
  );
  @override
  late final GeneratedColumn<String> timezone = GeneratedColumn<String>(
    'timezone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationMinMeta = const VerificationMeta(
    'durationMin',
  );
  @override
  late final GeneratedColumn<int> durationMin = GeneratedColumn<int>(
    'duration_min',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pausedMeta = const VerificationMeta('paused');
  @override
  late final GeneratedColumn<bool> paused = GeneratedColumn<bool>(
    'paused',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("paused" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _remindMeta = const VerificationMeta('remind');
  @override
  late final GeneratedColumn<bool> remind = GeneratedColumn<bool>(
    'remind',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("remind" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _startsOnMeta = const VerificationMeta(
    'startsOn',
  );
  @override
  late final GeneratedColumn<String> startsOn = GeneratedColumn<String>(
    'starts_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endsOnMeta = const VerificationMeta('endsOn');
  @override
  late final GeneratedColumn<String> endsOn = GeneratedColumn<String>(
    'ends_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currentEntryMeta = const VerificationMeta(
    'currentEntry',
  );
  @override
  late final GeneratedColumn<int> currentEntry = GeneratedColumn<int>(
    'current_entry',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _advancedOnMeta = const VerificationMeta(
    'advancedOn',
  );
  @override
  late final GeneratedColumn<String> advancedOn = GeneratedColumn<String>(
    'advanced_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
    serverId,
    campaignKey,
    kind,
    frequency,
    daysOfWeek,
    dayOfMonth,
    dates,
    time,
    timezone,
    durationMin,
    paused,
    remind,
    startsOn,
    endsOn,
    currentEntry,
    advancedOn,
    deleted,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'commitments';
  @override
  VerificationContext validateIntegrity(
    Insertable<Commitment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('server_id')) {
      context.handle(
        _serverIdMeta,
        serverId.isAcceptableOrUnknown(data['server_id']!, _serverIdMeta),
      );
    }
    if (data.containsKey('campaign_key')) {
      context.handle(
        _campaignKeyMeta,
        campaignKey.isAcceptableOrUnknown(
          data['campaign_key']!,
          _campaignKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_campaignKeyMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('frequency')) {
      context.handle(
        _frequencyMeta,
        frequency.isAcceptableOrUnknown(data['frequency']!, _frequencyMeta),
      );
    }
    if (data.containsKey('day_of_month')) {
      context.handle(
        _dayOfMonthMeta,
        dayOfMonth.isAcceptableOrUnknown(
          data['day_of_month']!,
          _dayOfMonthMeta,
        ),
      );
    }
    if (data.containsKey('time')) {
      context.handle(
        _timeMeta,
        time.isAcceptableOrUnknown(data['time']!, _timeMeta),
      );
    } else if (isInserting) {
      context.missing(_timeMeta);
    }
    if (data.containsKey('timezone')) {
      context.handle(
        _timezoneMeta,
        timezone.isAcceptableOrUnknown(data['timezone']!, _timezoneMeta),
      );
    } else if (isInserting) {
      context.missing(_timezoneMeta);
    }
    if (data.containsKey('duration_min')) {
      context.handle(
        _durationMinMeta,
        durationMin.isAcceptableOrUnknown(
          data['duration_min']!,
          _durationMinMeta,
        ),
      );
    }
    if (data.containsKey('paused')) {
      context.handle(
        _pausedMeta,
        paused.isAcceptableOrUnknown(data['paused']!, _pausedMeta),
      );
    }
    if (data.containsKey('remind')) {
      context.handle(
        _remindMeta,
        remind.isAcceptableOrUnknown(data['remind']!, _remindMeta),
      );
    }
    if (data.containsKey('starts_on')) {
      context.handle(
        _startsOnMeta,
        startsOn.isAcceptableOrUnknown(data['starts_on']!, _startsOnMeta),
      );
    }
    if (data.containsKey('ends_on')) {
      context.handle(
        _endsOnMeta,
        endsOn.isAcceptableOrUnknown(data['ends_on']!, _endsOnMeta),
      );
    }
    if (data.containsKey('current_entry')) {
      context.handle(
        _currentEntryMeta,
        currentEntry.isAcceptableOrUnknown(
          data['current_entry']!,
          _currentEntryMeta,
        ),
      );
    }
    if (data.containsKey('advanced_on')) {
      context.handle(
        _advancedOnMeta,
        advancedOn.isAcceptableOrUnknown(data['advanced_on']!, _advancedOnMeta),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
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
  Commitment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Commitment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      serverId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_id'],
      ),
      campaignKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}campaign_key'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      frequency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}frequency'],
      ),
      daysOfWeek: $CommitmentsTable.$converterdaysOfWeek.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}days_of_week'],
        )!,
      ),
      dayOfMonth: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day_of_month'],
      ),
      dates: $CommitmentsTable.$converterdates.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}dates'],
        )!,
      ),
      time: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time'],
      )!,
      timezone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}timezone'],
      )!,
      durationMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_min'],
      ),
      paused: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}paused'],
      )!,
      remind: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}remind'],
      )!,
      startsOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}starts_on'],
      ),
      endsOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ends_on'],
      ),
      currentEntry: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_entry'],
      ),
      advancedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}advanced_on'],
      ),
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $CommitmentsTable createAlias(String alias) {
    return $CommitmentsTable(attachedDatabase, alias);
  }

  static TypeConverter<List<int>, String> $converterdaysOfWeek =
      const _IntListConverter();
  static TypeConverter<List<String>, String> $converterdates =
      const _StringListConverter();
}

class Commitment extends DataClass implements Insertable<Commitment> {
  /// Generated on the device; the server's id is [serverId].
  final String id;
  final String? serverId;
  final String campaignKey;

  /// `recurring` or `dates`.
  final String kind;

  /// `daily`, `weekly` or `monthly`; null for `dates`.
  final String? frequency;

  /// 0 = Sunday … 6 = Saturday, as the server counts them.
  final List<int> daysOfWeek;
  final int? dayOfMonth;
  final List<String> dates;

  /// `HH:MM`, in [timezone].
  final String time;
  final String timezone;
  final int? durationMin;

  /// Paused, in the app or on the web: no reminders, on the phone or by
  /// email, and out of coverage and stats.
  final bool paused;

  /// Schema 3 only: the phone's own reminder switch for this time, before
  /// pausing replaced it. A time switched off there is paused once, on the
  /// next launch (`PrayerTimesArea.load`), and this goes back to true.
  final bool remind;
  final String? startsOn;
  final String? endsOn;

  /// Personal-start campaigns: the entry the person is on, and the day
  /// (`YYYY-MM-DD`) they last moved forward, as the server last said.
  final int? currentEntry;
  final String? advancedOn;

  /// Removed by the person; kept until the server has been told, so the
  /// outbox can name its server id.
  final bool deleted;
  final DateTime createdAt;
  const Commitment({
    required this.id,
    this.serverId,
    required this.campaignKey,
    required this.kind,
    this.frequency,
    required this.daysOfWeek,
    this.dayOfMonth,
    required this.dates,
    required this.time,
    required this.timezone,
    this.durationMin,
    required this.paused,
    required this.remind,
    this.startsOn,
    this.endsOn,
    this.currentEntry,
    this.advancedOn,
    required this.deleted,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || serverId != null) {
      map['server_id'] = Variable<String>(serverId);
    }
    map['campaign_key'] = Variable<String>(campaignKey);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || frequency != null) {
      map['frequency'] = Variable<String>(frequency);
    }
    {
      map['days_of_week'] = Variable<String>(
        $CommitmentsTable.$converterdaysOfWeek.toSql(daysOfWeek),
      );
    }
    if (!nullToAbsent || dayOfMonth != null) {
      map['day_of_month'] = Variable<int>(dayOfMonth);
    }
    {
      map['dates'] = Variable<String>(
        $CommitmentsTable.$converterdates.toSql(dates),
      );
    }
    map['time'] = Variable<String>(time);
    map['timezone'] = Variable<String>(timezone);
    if (!nullToAbsent || durationMin != null) {
      map['duration_min'] = Variable<int>(durationMin);
    }
    map['paused'] = Variable<bool>(paused);
    map['remind'] = Variable<bool>(remind);
    if (!nullToAbsent || startsOn != null) {
      map['starts_on'] = Variable<String>(startsOn);
    }
    if (!nullToAbsent || endsOn != null) {
      map['ends_on'] = Variable<String>(endsOn);
    }
    if (!nullToAbsent || currentEntry != null) {
      map['current_entry'] = Variable<int>(currentEntry);
    }
    if (!nullToAbsent || advancedOn != null) {
      map['advanced_on'] = Variable<String>(advancedOn);
    }
    map['deleted'] = Variable<bool>(deleted);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  CommitmentsCompanion toCompanion(bool nullToAbsent) {
    return CommitmentsCompanion(
      id: Value(id),
      serverId: serverId == null && nullToAbsent
          ? const Value.absent()
          : Value(serverId),
      campaignKey: Value(campaignKey),
      kind: Value(kind),
      frequency: frequency == null && nullToAbsent
          ? const Value.absent()
          : Value(frequency),
      daysOfWeek: Value(daysOfWeek),
      dayOfMonth: dayOfMonth == null && nullToAbsent
          ? const Value.absent()
          : Value(dayOfMonth),
      dates: Value(dates),
      time: Value(time),
      timezone: Value(timezone),
      durationMin: durationMin == null && nullToAbsent
          ? const Value.absent()
          : Value(durationMin),
      paused: Value(paused),
      remind: Value(remind),
      startsOn: startsOn == null && nullToAbsent
          ? const Value.absent()
          : Value(startsOn),
      endsOn: endsOn == null && nullToAbsent
          ? const Value.absent()
          : Value(endsOn),
      currentEntry: currentEntry == null && nullToAbsent
          ? const Value.absent()
          : Value(currentEntry),
      advancedOn: advancedOn == null && nullToAbsent
          ? const Value.absent()
          : Value(advancedOn),
      deleted: Value(deleted),
      createdAt: Value(createdAt),
    );
  }

  factory Commitment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Commitment(
      id: serializer.fromJson<String>(json['id']),
      serverId: serializer.fromJson<String?>(json['serverId']),
      campaignKey: serializer.fromJson<String>(json['campaignKey']),
      kind: serializer.fromJson<String>(json['kind']),
      frequency: serializer.fromJson<String?>(json['frequency']),
      daysOfWeek: serializer.fromJson<List<int>>(json['daysOfWeek']),
      dayOfMonth: serializer.fromJson<int?>(json['dayOfMonth']),
      dates: serializer.fromJson<List<String>>(json['dates']),
      time: serializer.fromJson<String>(json['time']),
      timezone: serializer.fromJson<String>(json['timezone']),
      durationMin: serializer.fromJson<int?>(json['durationMin']),
      paused: serializer.fromJson<bool>(json['paused']),
      remind: serializer.fromJson<bool>(json['remind']),
      startsOn: serializer.fromJson<String?>(json['startsOn']),
      endsOn: serializer.fromJson<String?>(json['endsOn']),
      currentEntry: serializer.fromJson<int?>(json['currentEntry']),
      advancedOn: serializer.fromJson<String?>(json['advancedOn']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'serverId': serializer.toJson<String?>(serverId),
      'campaignKey': serializer.toJson<String>(campaignKey),
      'kind': serializer.toJson<String>(kind),
      'frequency': serializer.toJson<String?>(frequency),
      'daysOfWeek': serializer.toJson<List<int>>(daysOfWeek),
      'dayOfMonth': serializer.toJson<int?>(dayOfMonth),
      'dates': serializer.toJson<List<String>>(dates),
      'time': serializer.toJson<String>(time),
      'timezone': serializer.toJson<String>(timezone),
      'durationMin': serializer.toJson<int?>(durationMin),
      'paused': serializer.toJson<bool>(paused),
      'remind': serializer.toJson<bool>(remind),
      'startsOn': serializer.toJson<String?>(startsOn),
      'endsOn': serializer.toJson<String?>(endsOn),
      'currentEntry': serializer.toJson<int?>(currentEntry),
      'advancedOn': serializer.toJson<String?>(advancedOn),
      'deleted': serializer.toJson<bool>(deleted),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Commitment copyWith({
    String? id,
    Value<String?> serverId = const Value.absent(),
    String? campaignKey,
    String? kind,
    Value<String?> frequency = const Value.absent(),
    List<int>? daysOfWeek,
    Value<int?> dayOfMonth = const Value.absent(),
    List<String>? dates,
    String? time,
    String? timezone,
    Value<int?> durationMin = const Value.absent(),
    bool? paused,
    bool? remind,
    Value<String?> startsOn = const Value.absent(),
    Value<String?> endsOn = const Value.absent(),
    Value<int?> currentEntry = const Value.absent(),
    Value<String?> advancedOn = const Value.absent(),
    bool? deleted,
    DateTime? createdAt,
  }) => Commitment(
    id: id ?? this.id,
    serverId: serverId.present ? serverId.value : this.serverId,
    campaignKey: campaignKey ?? this.campaignKey,
    kind: kind ?? this.kind,
    frequency: frequency.present ? frequency.value : this.frequency,
    daysOfWeek: daysOfWeek ?? this.daysOfWeek,
    dayOfMonth: dayOfMonth.present ? dayOfMonth.value : this.dayOfMonth,
    dates: dates ?? this.dates,
    time: time ?? this.time,
    timezone: timezone ?? this.timezone,
    durationMin: durationMin.present ? durationMin.value : this.durationMin,
    paused: paused ?? this.paused,
    remind: remind ?? this.remind,
    startsOn: startsOn.present ? startsOn.value : this.startsOn,
    endsOn: endsOn.present ? endsOn.value : this.endsOn,
    currentEntry: currentEntry.present ? currentEntry.value : this.currentEntry,
    advancedOn: advancedOn.present ? advancedOn.value : this.advancedOn,
    deleted: deleted ?? this.deleted,
    createdAt: createdAt ?? this.createdAt,
  );
  Commitment copyWithCompanion(CommitmentsCompanion data) {
    return Commitment(
      id: data.id.present ? data.id.value : this.id,
      serverId: data.serverId.present ? data.serverId.value : this.serverId,
      campaignKey: data.campaignKey.present
          ? data.campaignKey.value
          : this.campaignKey,
      kind: data.kind.present ? data.kind.value : this.kind,
      frequency: data.frequency.present ? data.frequency.value : this.frequency,
      daysOfWeek: data.daysOfWeek.present
          ? data.daysOfWeek.value
          : this.daysOfWeek,
      dayOfMonth: data.dayOfMonth.present
          ? data.dayOfMonth.value
          : this.dayOfMonth,
      dates: data.dates.present ? data.dates.value : this.dates,
      time: data.time.present ? data.time.value : this.time,
      timezone: data.timezone.present ? data.timezone.value : this.timezone,
      durationMin: data.durationMin.present
          ? data.durationMin.value
          : this.durationMin,
      paused: data.paused.present ? data.paused.value : this.paused,
      remind: data.remind.present ? data.remind.value : this.remind,
      startsOn: data.startsOn.present ? data.startsOn.value : this.startsOn,
      endsOn: data.endsOn.present ? data.endsOn.value : this.endsOn,
      currentEntry: data.currentEntry.present
          ? data.currentEntry.value
          : this.currentEntry,
      advancedOn: data.advancedOn.present
          ? data.advancedOn.value
          : this.advancedOn,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Commitment(')
          ..write('id: $id, ')
          ..write('serverId: $serverId, ')
          ..write('campaignKey: $campaignKey, ')
          ..write('kind: $kind, ')
          ..write('frequency: $frequency, ')
          ..write('daysOfWeek: $daysOfWeek, ')
          ..write('dayOfMonth: $dayOfMonth, ')
          ..write('dates: $dates, ')
          ..write('time: $time, ')
          ..write('timezone: $timezone, ')
          ..write('durationMin: $durationMin, ')
          ..write('paused: $paused, ')
          ..write('remind: $remind, ')
          ..write('startsOn: $startsOn, ')
          ..write('endsOn: $endsOn, ')
          ..write('currentEntry: $currentEntry, ')
          ..write('advancedOn: $advancedOn, ')
          ..write('deleted: $deleted, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    serverId,
    campaignKey,
    kind,
    frequency,
    daysOfWeek,
    dayOfMonth,
    dates,
    time,
    timezone,
    durationMin,
    paused,
    remind,
    startsOn,
    endsOn,
    currentEntry,
    advancedOn,
    deleted,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Commitment &&
          other.id == this.id &&
          other.serverId == this.serverId &&
          other.campaignKey == this.campaignKey &&
          other.kind == this.kind &&
          other.frequency == this.frequency &&
          other.daysOfWeek == this.daysOfWeek &&
          other.dayOfMonth == this.dayOfMonth &&
          other.dates == this.dates &&
          other.time == this.time &&
          other.timezone == this.timezone &&
          other.durationMin == this.durationMin &&
          other.paused == this.paused &&
          other.remind == this.remind &&
          other.startsOn == this.startsOn &&
          other.endsOn == this.endsOn &&
          other.currentEntry == this.currentEntry &&
          other.advancedOn == this.advancedOn &&
          other.deleted == this.deleted &&
          other.createdAt == this.createdAt);
}

class CommitmentsCompanion extends UpdateCompanion<Commitment> {
  final Value<String> id;
  final Value<String?> serverId;
  final Value<String> campaignKey;
  final Value<String> kind;
  final Value<String?> frequency;
  final Value<List<int>> daysOfWeek;
  final Value<int?> dayOfMonth;
  final Value<List<String>> dates;
  final Value<String> time;
  final Value<String> timezone;
  final Value<int?> durationMin;
  final Value<bool> paused;
  final Value<bool> remind;
  final Value<String?> startsOn;
  final Value<String?> endsOn;
  final Value<int?> currentEntry;
  final Value<String?> advancedOn;
  final Value<bool> deleted;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const CommitmentsCompanion({
    this.id = const Value.absent(),
    this.serverId = const Value.absent(),
    this.campaignKey = const Value.absent(),
    this.kind = const Value.absent(),
    this.frequency = const Value.absent(),
    this.daysOfWeek = const Value.absent(),
    this.dayOfMonth = const Value.absent(),
    this.dates = const Value.absent(),
    this.time = const Value.absent(),
    this.timezone = const Value.absent(),
    this.durationMin = const Value.absent(),
    this.paused = const Value.absent(),
    this.remind = const Value.absent(),
    this.startsOn = const Value.absent(),
    this.endsOn = const Value.absent(),
    this.currentEntry = const Value.absent(),
    this.advancedOn = const Value.absent(),
    this.deleted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CommitmentsCompanion.insert({
    required String id,
    this.serverId = const Value.absent(),
    required String campaignKey,
    required String kind,
    this.frequency = const Value.absent(),
    this.daysOfWeek = const Value.absent(),
    this.dayOfMonth = const Value.absent(),
    this.dates = const Value.absent(),
    required String time,
    required String timezone,
    this.durationMin = const Value.absent(),
    this.paused = const Value.absent(),
    this.remind = const Value.absent(),
    this.startsOn = const Value.absent(),
    this.endsOn = const Value.absent(),
    this.currentEntry = const Value.absent(),
    this.advancedOn = const Value.absent(),
    this.deleted = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       campaignKey = Value(campaignKey),
       kind = Value(kind),
       time = Value(time),
       timezone = Value(timezone),
       createdAt = Value(createdAt);
  static Insertable<Commitment> custom({
    Expression<String>? id,
    Expression<String>? serverId,
    Expression<String>? campaignKey,
    Expression<String>? kind,
    Expression<String>? frequency,
    Expression<String>? daysOfWeek,
    Expression<int>? dayOfMonth,
    Expression<String>? dates,
    Expression<String>? time,
    Expression<String>? timezone,
    Expression<int>? durationMin,
    Expression<bool>? paused,
    Expression<bool>? remind,
    Expression<String>? startsOn,
    Expression<String>? endsOn,
    Expression<int>? currentEntry,
    Expression<String>? advancedOn,
    Expression<bool>? deleted,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (serverId != null) 'server_id': serverId,
      if (campaignKey != null) 'campaign_key': campaignKey,
      if (kind != null) 'kind': kind,
      if (frequency != null) 'frequency': frequency,
      if (daysOfWeek != null) 'days_of_week': daysOfWeek,
      if (dayOfMonth != null) 'day_of_month': dayOfMonth,
      if (dates != null) 'dates': dates,
      if (time != null) 'time': time,
      if (timezone != null) 'timezone': timezone,
      if (durationMin != null) 'duration_min': durationMin,
      if (paused != null) 'paused': paused,
      if (remind != null) 'remind': remind,
      if (startsOn != null) 'starts_on': startsOn,
      if (endsOn != null) 'ends_on': endsOn,
      if (currentEntry != null) 'current_entry': currentEntry,
      if (advancedOn != null) 'advanced_on': advancedOn,
      if (deleted != null) 'deleted': deleted,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CommitmentsCompanion copyWith({
    Value<String>? id,
    Value<String?>? serverId,
    Value<String>? campaignKey,
    Value<String>? kind,
    Value<String?>? frequency,
    Value<List<int>>? daysOfWeek,
    Value<int?>? dayOfMonth,
    Value<List<String>>? dates,
    Value<String>? time,
    Value<String>? timezone,
    Value<int?>? durationMin,
    Value<bool>? paused,
    Value<bool>? remind,
    Value<String?>? startsOn,
    Value<String?>? endsOn,
    Value<int?>? currentEntry,
    Value<String?>? advancedOn,
    Value<bool>? deleted,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return CommitmentsCompanion(
      id: id ?? this.id,
      serverId: serverId ?? this.serverId,
      campaignKey: campaignKey ?? this.campaignKey,
      kind: kind ?? this.kind,
      frequency: frequency ?? this.frequency,
      daysOfWeek: daysOfWeek ?? this.daysOfWeek,
      dayOfMonth: dayOfMonth ?? this.dayOfMonth,
      dates: dates ?? this.dates,
      time: time ?? this.time,
      timezone: timezone ?? this.timezone,
      durationMin: durationMin ?? this.durationMin,
      paused: paused ?? this.paused,
      remind: remind ?? this.remind,
      startsOn: startsOn ?? this.startsOn,
      endsOn: endsOn ?? this.endsOn,
      currentEntry: currentEntry ?? this.currentEntry,
      advancedOn: advancedOn ?? this.advancedOn,
      deleted: deleted ?? this.deleted,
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
    if (serverId.present) {
      map['server_id'] = Variable<String>(serverId.value);
    }
    if (campaignKey.present) {
      map['campaign_key'] = Variable<String>(campaignKey.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (frequency.present) {
      map['frequency'] = Variable<String>(frequency.value);
    }
    if (daysOfWeek.present) {
      map['days_of_week'] = Variable<String>(
        $CommitmentsTable.$converterdaysOfWeek.toSql(daysOfWeek.value),
      );
    }
    if (dayOfMonth.present) {
      map['day_of_month'] = Variable<int>(dayOfMonth.value);
    }
    if (dates.present) {
      map['dates'] = Variable<String>(
        $CommitmentsTable.$converterdates.toSql(dates.value),
      );
    }
    if (time.present) {
      map['time'] = Variable<String>(time.value);
    }
    if (timezone.present) {
      map['timezone'] = Variable<String>(timezone.value);
    }
    if (durationMin.present) {
      map['duration_min'] = Variable<int>(durationMin.value);
    }
    if (paused.present) {
      map['paused'] = Variable<bool>(paused.value);
    }
    if (remind.present) {
      map['remind'] = Variable<bool>(remind.value);
    }
    if (startsOn.present) {
      map['starts_on'] = Variable<String>(startsOn.value);
    }
    if (endsOn.present) {
      map['ends_on'] = Variable<String>(endsOn.value);
    }
    if (currentEntry.present) {
      map['current_entry'] = Variable<int>(currentEntry.value);
    }
    if (advancedOn.present) {
      map['advanced_on'] = Variable<String>(advancedOn.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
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
    return (StringBuffer('CommitmentsCompanion(')
          ..write('id: $id, ')
          ..write('serverId: $serverId, ')
          ..write('campaignKey: $campaignKey, ')
          ..write('kind: $kind, ')
          ..write('frequency: $frequency, ')
          ..write('daysOfWeek: $daysOfWeek, ')
          ..write('dayOfMonth: $dayOfMonth, ')
          ..write('dates: $dates, ')
          ..write('time: $time, ')
          ..write('timezone: $timezone, ')
          ..write('durationMin: $durationMin, ')
          ..write('paused: $paused, ')
          ..write('remind: $remind, ')
          ..write('startsOn: $startsOn, ')
          ..write('endsOn: $endsOn, ')
          ..write('currentEntry: $currentEntry, ')
          ..write('advancedOn: $advancedOn, ')
          ..write('deleted: $deleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutboxEntriesTable extends OutboxEntries
    with TableInfo<$OutboxEntriesTable, OutboxEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _queueMeta = const VerificationMeta('queue');
  @override
  late final GeneratedColumn<String> queue = GeneratedColumn<String>(
    'queue',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<OutboxKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<OutboxKind>($OutboxEntriesTable.$converterkind);
  static const VerificationMeta _subjectMeta = const VerificationMeta(
    'subject',
  );
  @override
  late final GeneratedColumn<String> subject = GeneratedColumn<String>(
    'subject',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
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
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _notBeforeMeta = const VerificationMeta(
    'notBefore',
  );
  @override
  late final GeneratedColumn<DateTime> notBefore = GeneratedColumn<DateTime>(
    'not_before',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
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
    queue,
    kind,
    subject,
    payload,
    attempts,
    notBefore,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutboxEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('queue')) {
      context.handle(
        _queueMeta,
        queue.isAcceptableOrUnknown(data['queue']!, _queueMeta),
      );
    } else if (isInserting) {
      context.missing(_queueMeta);
    }
    if (data.containsKey('subject')) {
      context.handle(
        _subjectMeta,
        subject.isAcceptableOrUnknown(data['subject']!, _subjectMeta),
      );
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('not_before')) {
      context.handle(
        _notBeforeMeta,
        notBefore.isAcceptableOrUnknown(data['not_before']!, _notBeforeMeta),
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
  OutboxEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      queue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}queue'],
      )!,
      kind: $OutboxEntriesTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      subject: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subject'],
      ),
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      notBefore: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}not_before'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $OutboxEntriesTable createAlias(String alias) {
    return $OutboxEntriesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<OutboxKind, String, String> $converterkind =
      const EnumNameConverter<OutboxKind>(OutboxKind.values);
}

class OutboxEntry extends DataClass implements Insertable<OutboxEntry> {
  final int id;

  /// The site slug the entry belongs to, or [deviceQueue] for the device's
  /// own requests. Each queue is sent in order, on its own (decision D23).
  final String queue;
  final OutboxKind kind;

  /// What the entry is about (a commitment id or a campaign key), so the
  /// merge can tell which local rows still have changes on their way.
  final String? subject;
  final String payload;
  final int attempts;
  final DateTime? notBefore;
  final DateTime createdAt;
  const OutboxEntry({
    required this.id,
    required this.queue,
    required this.kind,
    this.subject,
    required this.payload,
    required this.attempts,
    this.notBefore,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['queue'] = Variable<String>(queue);
    {
      map['kind'] = Variable<String>(
        $OutboxEntriesTable.$converterkind.toSql(kind),
      );
    }
    if (!nullToAbsent || subject != null) {
      map['subject'] = Variable<String>(subject);
    }
    map['payload'] = Variable<String>(payload);
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || notBefore != null) {
      map['not_before'] = Variable<DateTime>(notBefore);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  OutboxEntriesCompanion toCompanion(bool nullToAbsent) {
    return OutboxEntriesCompanion(
      id: Value(id),
      queue: Value(queue),
      kind: Value(kind),
      subject: subject == null && nullToAbsent
          ? const Value.absent()
          : Value(subject),
      payload: Value(payload),
      attempts: Value(attempts),
      notBefore: notBefore == null && nullToAbsent
          ? const Value.absent()
          : Value(notBefore),
      createdAt: Value(createdAt),
    );
  }

  factory OutboxEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxEntry(
      id: serializer.fromJson<int>(json['id']),
      queue: serializer.fromJson<String>(json['queue']),
      kind: $OutboxEntriesTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      subject: serializer.fromJson<String?>(json['subject']),
      payload: serializer.fromJson<String>(json['payload']),
      attempts: serializer.fromJson<int>(json['attempts']),
      notBefore: serializer.fromJson<DateTime?>(json['notBefore']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'queue': serializer.toJson<String>(queue),
      'kind': serializer.toJson<String>(
        $OutboxEntriesTable.$converterkind.toJson(kind),
      ),
      'subject': serializer.toJson<String?>(subject),
      'payload': serializer.toJson<String>(payload),
      'attempts': serializer.toJson<int>(attempts),
      'notBefore': serializer.toJson<DateTime?>(notBefore),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  OutboxEntry copyWith({
    int? id,
    String? queue,
    OutboxKind? kind,
    Value<String?> subject = const Value.absent(),
    String? payload,
    int? attempts,
    Value<DateTime?> notBefore = const Value.absent(),
    DateTime? createdAt,
  }) => OutboxEntry(
    id: id ?? this.id,
    queue: queue ?? this.queue,
    kind: kind ?? this.kind,
    subject: subject.present ? subject.value : this.subject,
    payload: payload ?? this.payload,
    attempts: attempts ?? this.attempts,
    notBefore: notBefore.present ? notBefore.value : this.notBefore,
    createdAt: createdAt ?? this.createdAt,
  );
  OutboxEntry copyWithCompanion(OutboxEntriesCompanion data) {
    return OutboxEntry(
      id: data.id.present ? data.id.value : this.id,
      queue: data.queue.present ? data.queue.value : this.queue,
      kind: data.kind.present ? data.kind.value : this.kind,
      subject: data.subject.present ? data.subject.value : this.subject,
      payload: data.payload.present ? data.payload.value : this.payload,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      notBefore: data.notBefore.present ? data.notBefore.value : this.notBefore,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxEntry(')
          ..write('id: $id, ')
          ..write('queue: $queue, ')
          ..write('kind: $kind, ')
          ..write('subject: $subject, ')
          ..write('payload: $payload, ')
          ..write('attempts: $attempts, ')
          ..write('notBefore: $notBefore, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    queue,
    kind,
    subject,
    payload,
    attempts,
    notBefore,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxEntry &&
          other.id == this.id &&
          other.queue == this.queue &&
          other.kind == this.kind &&
          other.subject == this.subject &&
          other.payload == this.payload &&
          other.attempts == this.attempts &&
          other.notBefore == this.notBefore &&
          other.createdAt == this.createdAt);
}

class OutboxEntriesCompanion extends UpdateCompanion<OutboxEntry> {
  final Value<int> id;
  final Value<String> queue;
  final Value<OutboxKind> kind;
  final Value<String?> subject;
  final Value<String> payload;
  final Value<int> attempts;
  final Value<DateTime?> notBefore;
  final Value<DateTime> createdAt;
  const OutboxEntriesCompanion({
    this.id = const Value.absent(),
    this.queue = const Value.absent(),
    this.kind = const Value.absent(),
    this.subject = const Value.absent(),
    this.payload = const Value.absent(),
    this.attempts = const Value.absent(),
    this.notBefore = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  OutboxEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String queue,
    required OutboxKind kind,
    this.subject = const Value.absent(),
    required String payload,
    this.attempts = const Value.absent(),
    this.notBefore = const Value.absent(),
    required DateTime createdAt,
  }) : queue = Value(queue),
       kind = Value(kind),
       payload = Value(payload),
       createdAt = Value(createdAt);
  static Insertable<OutboxEntry> custom({
    Expression<int>? id,
    Expression<String>? queue,
    Expression<String>? kind,
    Expression<String>? subject,
    Expression<String>? payload,
    Expression<int>? attempts,
    Expression<DateTime>? notBefore,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (queue != null) 'queue': queue,
      if (kind != null) 'kind': kind,
      if (subject != null) 'subject': subject,
      if (payload != null) 'payload': payload,
      if (attempts != null) 'attempts': attempts,
      if (notBefore != null) 'not_before': notBefore,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  OutboxEntriesCompanion copyWith({
    Value<int>? id,
    Value<String>? queue,
    Value<OutboxKind>? kind,
    Value<String?>? subject,
    Value<String>? payload,
    Value<int>? attempts,
    Value<DateTime?>? notBefore,
    Value<DateTime>? createdAt,
  }) {
    return OutboxEntriesCompanion(
      id: id ?? this.id,
      queue: queue ?? this.queue,
      kind: kind ?? this.kind,
      subject: subject ?? this.subject,
      payload: payload ?? this.payload,
      attempts: attempts ?? this.attempts,
      notBefore: notBefore ?? this.notBefore,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (queue.present) {
      map['queue'] = Variable<String>(queue.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $OutboxEntriesTable.$converterkind.toSql(kind.value),
      );
    }
    if (subject.present) {
      map['subject'] = Variable<String>(subject.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (notBefore.present) {
      map['not_before'] = Variable<DateTime>(notBefore.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxEntriesCompanion(')
          ..write('id: $id, ')
          ..write('queue: $queue, ')
          ..write('kind: $kind, ')
          ..write('subject: $subject, ')
          ..write('payload: $payload, ')
          ..write('attempts: $attempts, ')
          ..write('notBefore: $notBefore, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $PrayerRecordsTable extends PrayerRecords
    with TableInfo<$PrayerRecordsTable, PrayerRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PrayerRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _campaignKeyMeta = const VerificationMeta(
    'campaignKey',
  );
  @override
  late final GeneratedColumn<String> campaignKey = GeneratedColumn<String>(
    'campaign_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _secondsMeta = const VerificationMeta(
    'seconds',
  );
  @override
  late final GeneratedColumn<int> seconds = GeneratedColumn<int>(
    'seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _openedAtMeta = const VerificationMeta(
    'openedAt',
  );
  @override
  late final GeneratedColumn<DateTime> openedAt = GeneratedColumn<DateTime>(
    'opened_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _prayedAtMeta = const VerificationMeta(
    'prayedAt',
  );
  @override
  late final GeneratedColumn<DateTime> prayedAt = GeneratedColumn<DateTime>(
    'prayed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    campaignKey,
    seconds,
    openedAt,
    prayedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'prayer_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<PrayerRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('campaign_key')) {
      context.handle(
        _campaignKeyMeta,
        campaignKey.isAcceptableOrUnknown(
          data['campaign_key']!,
          _campaignKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_campaignKeyMeta);
    }
    if (data.containsKey('seconds')) {
      context.handle(
        _secondsMeta,
        seconds.isAcceptableOrUnknown(data['seconds']!, _secondsMeta),
      );
    } else if (isInserting) {
      context.missing(_secondsMeta);
    }
    if (data.containsKey('opened_at')) {
      context.handle(
        _openedAtMeta,
        openedAt.isAcceptableOrUnknown(data['opened_at']!, _openedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_openedAtMeta);
    }
    if (data.containsKey('prayed_at')) {
      context.handle(
        _prayedAtMeta,
        prayedAt.isAcceptableOrUnknown(data['prayed_at']!, _prayedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_prayedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PrayerRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PrayerRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      campaignKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}campaign_key'],
      )!,
      seconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seconds'],
      )!,
      openedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}opened_at'],
      )!,
      prayedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}prayed_at'],
      )!,
    );
  }

  @override
  $PrayerRecordsTable createAlias(String alias) {
    return $PrayerRecordsTable(attachedDatabase, alias);
  }
}

class PrayerRecord extends DataClass implements Insertable<PrayerRecord> {
  final String id;
  final String campaignKey;
  final int seconds;
  final DateTime openedAt;
  final DateTime prayedAt;
  const PrayerRecord({
    required this.id,
    required this.campaignKey,
    required this.seconds,
    required this.openedAt,
    required this.prayedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['campaign_key'] = Variable<String>(campaignKey);
    map['seconds'] = Variable<int>(seconds);
    map['opened_at'] = Variable<DateTime>(openedAt);
    map['prayed_at'] = Variable<DateTime>(prayedAt);
    return map;
  }

  PrayerRecordsCompanion toCompanion(bool nullToAbsent) {
    return PrayerRecordsCompanion(
      id: Value(id),
      campaignKey: Value(campaignKey),
      seconds: Value(seconds),
      openedAt: Value(openedAt),
      prayedAt: Value(prayedAt),
    );
  }

  factory PrayerRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PrayerRecord(
      id: serializer.fromJson<String>(json['id']),
      campaignKey: serializer.fromJson<String>(json['campaignKey']),
      seconds: serializer.fromJson<int>(json['seconds']),
      openedAt: serializer.fromJson<DateTime>(json['openedAt']),
      prayedAt: serializer.fromJson<DateTime>(json['prayedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'campaignKey': serializer.toJson<String>(campaignKey),
      'seconds': serializer.toJson<int>(seconds),
      'openedAt': serializer.toJson<DateTime>(openedAt),
      'prayedAt': serializer.toJson<DateTime>(prayedAt),
    };
  }

  PrayerRecord copyWith({
    String? id,
    String? campaignKey,
    int? seconds,
    DateTime? openedAt,
    DateTime? prayedAt,
  }) => PrayerRecord(
    id: id ?? this.id,
    campaignKey: campaignKey ?? this.campaignKey,
    seconds: seconds ?? this.seconds,
    openedAt: openedAt ?? this.openedAt,
    prayedAt: prayedAt ?? this.prayedAt,
  );
  PrayerRecord copyWithCompanion(PrayerRecordsCompanion data) {
    return PrayerRecord(
      id: data.id.present ? data.id.value : this.id,
      campaignKey: data.campaignKey.present
          ? data.campaignKey.value
          : this.campaignKey,
      seconds: data.seconds.present ? data.seconds.value : this.seconds,
      openedAt: data.openedAt.present ? data.openedAt.value : this.openedAt,
      prayedAt: data.prayedAt.present ? data.prayedAt.value : this.prayedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PrayerRecord(')
          ..write('id: $id, ')
          ..write('campaignKey: $campaignKey, ')
          ..write('seconds: $seconds, ')
          ..write('openedAt: $openedAt, ')
          ..write('prayedAt: $prayedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, campaignKey, seconds, openedAt, prayedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PrayerRecord &&
          other.id == this.id &&
          other.campaignKey == this.campaignKey &&
          other.seconds == this.seconds &&
          other.openedAt == this.openedAt &&
          other.prayedAt == this.prayedAt);
}

class PrayerRecordsCompanion extends UpdateCompanion<PrayerRecord> {
  final Value<String> id;
  final Value<String> campaignKey;
  final Value<int> seconds;
  final Value<DateTime> openedAt;
  final Value<DateTime> prayedAt;
  final Value<int> rowid;
  const PrayerRecordsCompanion({
    this.id = const Value.absent(),
    this.campaignKey = const Value.absent(),
    this.seconds = const Value.absent(),
    this.openedAt = const Value.absent(),
    this.prayedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PrayerRecordsCompanion.insert({
    required String id,
    required String campaignKey,
    required int seconds,
    required DateTime openedAt,
    required DateTime prayedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       campaignKey = Value(campaignKey),
       seconds = Value(seconds),
       openedAt = Value(openedAt),
       prayedAt = Value(prayedAt);
  static Insertable<PrayerRecord> custom({
    Expression<String>? id,
    Expression<String>? campaignKey,
    Expression<int>? seconds,
    Expression<DateTime>? openedAt,
    Expression<DateTime>? prayedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (campaignKey != null) 'campaign_key': campaignKey,
      if (seconds != null) 'seconds': seconds,
      if (openedAt != null) 'opened_at': openedAt,
      if (prayedAt != null) 'prayed_at': prayedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PrayerRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? campaignKey,
    Value<int>? seconds,
    Value<DateTime>? openedAt,
    Value<DateTime>? prayedAt,
    Value<int>? rowid,
  }) {
    return PrayerRecordsCompanion(
      id: id ?? this.id,
      campaignKey: campaignKey ?? this.campaignKey,
      seconds: seconds ?? this.seconds,
      openedAt: openedAt ?? this.openedAt,
      prayedAt: prayedAt ?? this.prayedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (campaignKey.present) {
      map['campaign_key'] = Variable<String>(campaignKey.value);
    }
    if (seconds.present) {
      map['seconds'] = Variable<int>(seconds.value);
    }
    if (openedAt.present) {
      map['opened_at'] = Variable<DateTime>(openedAt.value);
    }
    if (prayedAt.present) {
      map['prayed_at'] = Variable<DateTime>(prayedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PrayerRecordsCompanion(')
          ..write('id: $id, ')
          ..write('campaignKey: $campaignKey, ')
          ..write('seconds: $seconds, ')
          ..write('openedAt: $openedAt, ')
          ..write('prayedAt: $prayedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedResponsesTable extends CachedResponses
    with TableInfo<$CachedResponsesTable, CachedResponse> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedResponsesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta(
    'fetchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> fetchedAt = GeneratedColumn<DateTime>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [url, body, fetchedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_responses';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedResponse> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    } else if (isInserting) {
      context.missing(_urlMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('fetched_at')) {
      context.handle(
        _fetchedAtMeta,
        fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {url};
  @override
  CachedResponse map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedResponse(
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fetched_at'],
      )!,
    );
  }

  @override
  $CachedResponsesTable createAlias(String alias) {
    return $CachedResponsesTable(attachedDatabase, alias);
  }
}

class CachedResponse extends DataClass implements Insertable<CachedResponse> {
  final String url;
  final String body;
  final DateTime fetchedAt;
  const CachedResponse({
    required this.url,
    required this.body,
    required this.fetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['url'] = Variable<String>(url);
    map['body'] = Variable<String>(body);
    map['fetched_at'] = Variable<DateTime>(fetchedAt);
    return map;
  }

  CachedResponsesCompanion toCompanion(bool nullToAbsent) {
    return CachedResponsesCompanion(
      url: Value(url),
      body: Value(body),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory CachedResponse.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedResponse(
      url: serializer.fromJson<String>(json['url']),
      body: serializer.fromJson<String>(json['body']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'url': serializer.toJson<String>(url),
      'body': serializer.toJson<String>(body),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
    };
  }

  CachedResponse copyWith({String? url, String? body, DateTime? fetchedAt}) =>
      CachedResponse(
        url: url ?? this.url,
        body: body ?? this.body,
        fetchedAt: fetchedAt ?? this.fetchedAt,
      );
  CachedResponse copyWithCompanion(CachedResponsesCompanion data) {
    return CachedResponse(
      url: data.url.present ? data.url.value : this.url,
      body: data.body.present ? data.body.value : this.body,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedResponse(')
          ..write('url: $url, ')
          ..write('body: $body, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(url, body, fetchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedResponse &&
          other.url == this.url &&
          other.body == this.body &&
          other.fetchedAt == this.fetchedAt);
}

class CachedResponsesCompanion extends UpdateCompanion<CachedResponse> {
  final Value<String> url;
  final Value<String> body;
  final Value<DateTime> fetchedAt;
  final Value<int> rowid;
  const CachedResponsesCompanion({
    this.url = const Value.absent(),
    this.body = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedResponsesCompanion.insert({
    required String url,
    required String body,
    required DateTime fetchedAt,
    this.rowid = const Value.absent(),
  }) : url = Value(url),
       body = Value(body),
       fetchedAt = Value(fetchedAt);
  static Insertable<CachedResponse> custom({
    Expression<String>? url,
    Expression<String>? body,
    Expression<DateTime>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (url != null) 'url': url,
      if (body != null) 'body': body,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedResponsesCompanion copyWith({
    Value<String>? url,
    Value<String>? body,
    Value<DateTime>? fetchedAt,
    Value<int>? rowid,
  }) {
    return CachedResponsesCompanion(
      url: url ?? this.url,
      body: body ?? this.body,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedResponsesCompanion(')
          ..write('url: $url, ')
          ..write('body: $body, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $FollowedCampaignsTable followedCampaigns =
      $FollowedCampaignsTable(this);
  late final $SiteSubscriptionsTable siteSubscriptions =
      $SiteSubscriptionsTable(this);
  late final $CommitmentsTable commitments = $CommitmentsTable(this);
  late final $OutboxEntriesTable outboxEntries = $OutboxEntriesTable(this);
  late final $PrayerRecordsTable prayerRecords = $PrayerRecordsTable(this);
  late final $CachedResponsesTable cachedResponses = $CachedResponsesTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    followedCampaigns,
    siteSubscriptions,
    commitments,
    outboxEntries,
    prayerRecords,
    cachedResponses,
  ];
}

typedef $$FollowedCampaignsTableCreateCompanionBuilder =
    FollowedCampaignsCompanion Function({
      required String key,
      required String siteSlug,
      required String campaignSlug,
      Value<String?> campaignId,
      required String name,
      Value<String?> imageUrl,
      Value<bool> personalStart,
      Value<String?> language,
      Value<CampaignServerState> serverState,
      required DateTime followedAt,
      Value<int> entriesDone,
      Value<String?> advancedOn,
      Value<int> rowid,
    });
typedef $$FollowedCampaignsTableUpdateCompanionBuilder =
    FollowedCampaignsCompanion Function({
      Value<String> key,
      Value<String> siteSlug,
      Value<String> campaignSlug,
      Value<String?> campaignId,
      Value<String> name,
      Value<String?> imageUrl,
      Value<bool> personalStart,
      Value<String?> language,
      Value<CampaignServerState> serverState,
      Value<DateTime> followedAt,
      Value<int> entriesDone,
      Value<String?> advancedOn,
      Value<int> rowid,
    });

class $$FollowedCampaignsTableFilterComposer
    extends Composer<_$AppDatabase, $FollowedCampaignsTable> {
  $$FollowedCampaignsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get siteSlug => $composableBuilder(
    column: $table.siteSlug,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get campaignSlug => $composableBuilder(
    column: $table.campaignSlug,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get campaignId => $composableBuilder(
    column: $table.campaignId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get personalStart => $composableBuilder(
    column: $table.personalStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    CampaignServerState,
    CampaignServerState,
    String
  >
  get serverState => $composableBuilder(
    column: $table.serverState,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get followedAt => $composableBuilder(
    column: $table.followedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get entriesDone => $composableBuilder(
    column: $table.entriesDone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get advancedOn => $composableBuilder(
    column: $table.advancedOn,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FollowedCampaignsTableOrderingComposer
    extends Composer<_$AppDatabase, $FollowedCampaignsTable> {
  $$FollowedCampaignsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get siteSlug => $composableBuilder(
    column: $table.siteSlug,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get campaignSlug => $composableBuilder(
    column: $table.campaignSlug,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get campaignId => $composableBuilder(
    column: $table.campaignId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get personalStart => $composableBuilder(
    column: $table.personalStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverState => $composableBuilder(
    column: $table.serverState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get followedAt => $composableBuilder(
    column: $table.followedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get entriesDone => $composableBuilder(
    column: $table.entriesDone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get advancedOn => $composableBuilder(
    column: $table.advancedOn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FollowedCampaignsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FollowedCampaignsTable> {
  $$FollowedCampaignsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get siteSlug =>
      $composableBuilder(column: $table.siteSlug, builder: (column) => column);

  GeneratedColumn<String> get campaignSlug => $composableBuilder(
    column: $table.campaignSlug,
    builder: (column) => column,
  );

  GeneratedColumn<String> get campaignId => $composableBuilder(
    column: $table.campaignId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get imageUrl =>
      $composableBuilder(column: $table.imageUrl, builder: (column) => column);

  GeneratedColumn<bool> get personalStart => $composableBuilder(
    column: $table.personalStart,
    builder: (column) => column,
  );

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumnWithTypeConverter<CampaignServerState, String>
  get serverState => $composableBuilder(
    column: $table.serverState,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get followedAt => $composableBuilder(
    column: $table.followedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get entriesDone => $composableBuilder(
    column: $table.entriesDone,
    builder: (column) => column,
  );

  GeneratedColumn<String> get advancedOn => $composableBuilder(
    column: $table.advancedOn,
    builder: (column) => column,
  );
}

class $$FollowedCampaignsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FollowedCampaignsTable,
          FollowedCampaign,
          $$FollowedCampaignsTableFilterComposer,
          $$FollowedCampaignsTableOrderingComposer,
          $$FollowedCampaignsTableAnnotationComposer,
          $$FollowedCampaignsTableCreateCompanionBuilder,
          $$FollowedCampaignsTableUpdateCompanionBuilder,
          (
            FollowedCampaign,
            BaseReferences<
              _$AppDatabase,
              $FollowedCampaignsTable,
              FollowedCampaign
            >,
          ),
          FollowedCampaign,
          PrefetchHooks Function()
        > {
  $$FollowedCampaignsTableTableManager(
    _$AppDatabase db,
    $FollowedCampaignsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FollowedCampaignsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FollowedCampaignsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FollowedCampaignsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> siteSlug = const Value.absent(),
                Value<String> campaignSlug = const Value.absent(),
                Value<String?> campaignId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> imageUrl = const Value.absent(),
                Value<bool> personalStart = const Value.absent(),
                Value<String?> language = const Value.absent(),
                Value<CampaignServerState> serverState = const Value.absent(),
                Value<DateTime> followedAt = const Value.absent(),
                Value<int> entriesDone = const Value.absent(),
                Value<String?> advancedOn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FollowedCampaignsCompanion(
                key: key,
                siteSlug: siteSlug,
                campaignSlug: campaignSlug,
                campaignId: campaignId,
                name: name,
                imageUrl: imageUrl,
                personalStart: personalStart,
                language: language,
                serverState: serverState,
                followedAt: followedAt,
                entriesDone: entriesDone,
                advancedOn: advancedOn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String siteSlug,
                required String campaignSlug,
                Value<String?> campaignId = const Value.absent(),
                required String name,
                Value<String?> imageUrl = const Value.absent(),
                Value<bool> personalStart = const Value.absent(),
                Value<String?> language = const Value.absent(),
                Value<CampaignServerState> serverState = const Value.absent(),
                required DateTime followedAt,
                Value<int> entriesDone = const Value.absent(),
                Value<String?> advancedOn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FollowedCampaignsCompanion.insert(
                key: key,
                siteSlug: siteSlug,
                campaignSlug: campaignSlug,
                campaignId: campaignId,
                name: name,
                imageUrl: imageUrl,
                personalStart: personalStart,
                language: language,
                serverState: serverState,
                followedAt: followedAt,
                entriesDone: entriesDone,
                advancedOn: advancedOn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FollowedCampaignsTable, FollowedCampaign>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $FollowedCampaignsTable,
                    FollowedCampaign
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FollowedCampaignsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FollowedCampaignsTable,
      FollowedCampaign,
      $$FollowedCampaignsTableFilterComposer,
      $$FollowedCampaignsTableOrderingComposer,
      $$FollowedCampaignsTableAnnotationComposer,
      $$FollowedCampaignsTableCreateCompanionBuilder,
      $$FollowedCampaignsTableUpdateCompanionBuilder,
      (
        FollowedCampaign,
        BaseReferences<
          _$AppDatabase,
          $FollowedCampaignsTable,
          FollowedCampaign
        >,
      ),
      FollowedCampaign,
      PrefetchHooks Function()
    >;
typedef $$SiteSubscriptionsTableCreateCompanionBuilder =
    SiteSubscriptionsCompanion Function({
      required String siteSlug,
      Value<String?> serverId,
      Value<String?> status,
      Value<bool> email,
      Value<bool> emailConfirmed,
      Value<int> rowid,
    });
typedef $$SiteSubscriptionsTableUpdateCompanionBuilder =
    SiteSubscriptionsCompanion Function({
      Value<String> siteSlug,
      Value<String?> serverId,
      Value<String?> status,
      Value<bool> email,
      Value<bool> emailConfirmed,
      Value<int> rowid,
    });

class $$SiteSubscriptionsTableFilterComposer
    extends Composer<_$AppDatabase, $SiteSubscriptionsTable> {
  $$SiteSubscriptionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get siteSlug => $composableBuilder(
    column: $table.siteSlug,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get emailConfirmed => $composableBuilder(
    column: $table.emailConfirmed,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SiteSubscriptionsTableOrderingComposer
    extends Composer<_$AppDatabase, $SiteSubscriptionsTable> {
  $$SiteSubscriptionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get siteSlug => $composableBuilder(
    column: $table.siteSlug,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get emailConfirmed => $composableBuilder(
    column: $table.emailConfirmed,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SiteSubscriptionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SiteSubscriptionsTable> {
  $$SiteSubscriptionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get siteSlug =>
      $composableBuilder(column: $table.siteSlug, builder: (column) => column);

  GeneratedColumn<String> get serverId =>
      $composableBuilder(column: $table.serverId, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<bool> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<bool> get emailConfirmed => $composableBuilder(
    column: $table.emailConfirmed,
    builder: (column) => column,
  );
}

class $$SiteSubscriptionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SiteSubscriptionsTable,
          SiteSubscription,
          $$SiteSubscriptionsTableFilterComposer,
          $$SiteSubscriptionsTableOrderingComposer,
          $$SiteSubscriptionsTableAnnotationComposer,
          $$SiteSubscriptionsTableCreateCompanionBuilder,
          $$SiteSubscriptionsTableUpdateCompanionBuilder,
          (
            SiteSubscription,
            BaseReferences<
              _$AppDatabase,
              $SiteSubscriptionsTable,
              SiteSubscription
            >,
          ),
          SiteSubscription,
          PrefetchHooks Function()
        > {
  $$SiteSubscriptionsTableTableManager(
    _$AppDatabase db,
    $SiteSubscriptionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SiteSubscriptionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SiteSubscriptionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SiteSubscriptionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> siteSlug = const Value.absent(),
                Value<String?> serverId = const Value.absent(),
                Value<String?> status = const Value.absent(),
                Value<bool> email = const Value.absent(),
                Value<bool> emailConfirmed = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SiteSubscriptionsCompanion(
                siteSlug: siteSlug,
                serverId: serverId,
                status: status,
                email: email,
                emailConfirmed: emailConfirmed,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String siteSlug,
                Value<String?> serverId = const Value.absent(),
                Value<String?> status = const Value.absent(),
                Value<bool> email = const Value.absent(),
                Value<bool> emailConfirmed = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SiteSubscriptionsCompanion.insert(
                siteSlug: siteSlug,
                serverId: serverId,
                status: status,
                email: email,
                emailConfirmed: emailConfirmed,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SiteSubscriptionsTable, SiteSubscription>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SiteSubscriptionsTable,
                    SiteSubscription
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SiteSubscriptionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SiteSubscriptionsTable,
      SiteSubscription,
      $$SiteSubscriptionsTableFilterComposer,
      $$SiteSubscriptionsTableOrderingComposer,
      $$SiteSubscriptionsTableAnnotationComposer,
      $$SiteSubscriptionsTableCreateCompanionBuilder,
      $$SiteSubscriptionsTableUpdateCompanionBuilder,
      (
        SiteSubscription,
        BaseReferences<
          _$AppDatabase,
          $SiteSubscriptionsTable,
          SiteSubscription
        >,
      ),
      SiteSubscription,
      PrefetchHooks Function()
    >;
typedef $$CommitmentsTableCreateCompanionBuilder =
    CommitmentsCompanion Function({
      required String id,
      Value<String?> serverId,
      required String campaignKey,
      required String kind,
      Value<String?> frequency,
      Value<List<int>> daysOfWeek,
      Value<int?> dayOfMonth,
      Value<List<String>> dates,
      required String time,
      required String timezone,
      Value<int?> durationMin,
      Value<bool> paused,
      Value<bool> remind,
      Value<String?> startsOn,
      Value<String?> endsOn,
      Value<int?> currentEntry,
      Value<String?> advancedOn,
      Value<bool> deleted,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$CommitmentsTableUpdateCompanionBuilder =
    CommitmentsCompanion Function({
      Value<String> id,
      Value<String?> serverId,
      Value<String> campaignKey,
      Value<String> kind,
      Value<String?> frequency,
      Value<List<int>> daysOfWeek,
      Value<int?> dayOfMonth,
      Value<List<String>> dates,
      Value<String> time,
      Value<String> timezone,
      Value<int?> durationMin,
      Value<bool> paused,
      Value<bool> remind,
      Value<String?> startsOn,
      Value<String?> endsOn,
      Value<int?> currentEntry,
      Value<String?> advancedOn,
      Value<bool> deleted,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$CommitmentsTableFilterComposer
    extends Composer<_$AppDatabase, $CommitmentsTable> {
  $$CommitmentsTableFilterComposer({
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

  ColumnFilters<String> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get campaignKey => $composableBuilder(
    column: $table.campaignKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get frequency => $composableBuilder(
    column: $table.frequency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<int>, List<int>, String> get daysOfWeek =>
      $composableBuilder(
        column: $table.daysOfWeek,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get dayOfMonth => $composableBuilder(
    column: $table.dayOfMonth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get dates => $composableBuilder(
    column: $table.dates,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get time => $composableBuilder(
    column: $table.time,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMin => $composableBuilder(
    column: $table.durationMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get paused => $composableBuilder(
    column: $table.paused,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get remind => $composableBuilder(
    column: $table.remind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startsOn => $composableBuilder(
    column: $table.startsOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endsOn => $composableBuilder(
    column: $table.endsOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get currentEntry => $composableBuilder(
    column: $table.currentEntry,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get advancedOn => $composableBuilder(
    column: $table.advancedOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CommitmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $CommitmentsTable> {
  $$CommitmentsTableOrderingComposer({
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

  ColumnOrderings<String> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get campaignKey => $composableBuilder(
    column: $table.campaignKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get frequency => $composableBuilder(
    column: $table.frequency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get daysOfWeek => $composableBuilder(
    column: $table.daysOfWeek,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dayOfMonth => $composableBuilder(
    column: $table.dayOfMonth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dates => $composableBuilder(
    column: $table.dates,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get time => $composableBuilder(
    column: $table.time,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMin => $composableBuilder(
    column: $table.durationMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get paused => $composableBuilder(
    column: $table.paused,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get remind => $composableBuilder(
    column: $table.remind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startsOn => $composableBuilder(
    column: $table.startsOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endsOn => $composableBuilder(
    column: $table.endsOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get currentEntry => $composableBuilder(
    column: $table.currentEntry,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get advancedOn => $composableBuilder(
    column: $table.advancedOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CommitmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CommitmentsTable> {
  $$CommitmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get serverId =>
      $composableBuilder(column: $table.serverId, builder: (column) => column);

  GeneratedColumn<String> get campaignKey => $composableBuilder(
    column: $table.campaignKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get frequency =>
      $composableBuilder(column: $table.frequency, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<int>, String> get daysOfWeek =>
      $composableBuilder(
        column: $table.daysOfWeek,
        builder: (column) => column,
      );

  GeneratedColumn<int> get dayOfMonth => $composableBuilder(
    column: $table.dayOfMonth,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<List<String>, String> get dates =>
      $composableBuilder(column: $table.dates, builder: (column) => column);

  GeneratedColumn<String> get time =>
      $composableBuilder(column: $table.time, builder: (column) => column);

  GeneratedColumn<String> get timezone =>
      $composableBuilder(column: $table.timezone, builder: (column) => column);

  GeneratedColumn<int> get durationMin => $composableBuilder(
    column: $table.durationMin,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get paused =>
      $composableBuilder(column: $table.paused, builder: (column) => column);

  GeneratedColumn<bool> get remind =>
      $composableBuilder(column: $table.remind, builder: (column) => column);

  GeneratedColumn<String> get startsOn =>
      $composableBuilder(column: $table.startsOn, builder: (column) => column);

  GeneratedColumn<String> get endsOn =>
      $composableBuilder(column: $table.endsOn, builder: (column) => column);

  GeneratedColumn<int> get currentEntry => $composableBuilder(
    column: $table.currentEntry,
    builder: (column) => column,
  );

  GeneratedColumn<String> get advancedOn => $composableBuilder(
    column: $table.advancedOn,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$CommitmentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CommitmentsTable,
          Commitment,
          $$CommitmentsTableFilterComposer,
          $$CommitmentsTableOrderingComposer,
          $$CommitmentsTableAnnotationComposer,
          $$CommitmentsTableCreateCompanionBuilder,
          $$CommitmentsTableUpdateCompanionBuilder,
          (
            Commitment,
            BaseReferences<_$AppDatabase, $CommitmentsTable, Commitment>,
          ),
          Commitment,
          PrefetchHooks Function()
        > {
  $$CommitmentsTableTableManager(_$AppDatabase db, $CommitmentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CommitmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CommitmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CommitmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> serverId = const Value.absent(),
                Value<String> campaignKey = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String?> frequency = const Value.absent(),
                Value<List<int>> daysOfWeek = const Value.absent(),
                Value<int?> dayOfMonth = const Value.absent(),
                Value<List<String>> dates = const Value.absent(),
                Value<String> time = const Value.absent(),
                Value<String> timezone = const Value.absent(),
                Value<int?> durationMin = const Value.absent(),
                Value<bool> paused = const Value.absent(),
                Value<bool> remind = const Value.absent(),
                Value<String?> startsOn = const Value.absent(),
                Value<String?> endsOn = const Value.absent(),
                Value<int?> currentEntry = const Value.absent(),
                Value<String?> advancedOn = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CommitmentsCompanion(
                id: id,
                serverId: serverId,
                campaignKey: campaignKey,
                kind: kind,
                frequency: frequency,
                daysOfWeek: daysOfWeek,
                dayOfMonth: dayOfMonth,
                dates: dates,
                time: time,
                timezone: timezone,
                durationMin: durationMin,
                paused: paused,
                remind: remind,
                startsOn: startsOn,
                endsOn: endsOn,
                currentEntry: currentEntry,
                advancedOn: advancedOn,
                deleted: deleted,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> serverId = const Value.absent(),
                required String campaignKey,
                required String kind,
                Value<String?> frequency = const Value.absent(),
                Value<List<int>> daysOfWeek = const Value.absent(),
                Value<int?> dayOfMonth = const Value.absent(),
                Value<List<String>> dates = const Value.absent(),
                required String time,
                required String timezone,
                Value<int?> durationMin = const Value.absent(),
                Value<bool> paused = const Value.absent(),
                Value<bool> remind = const Value.absent(),
                Value<String?> startsOn = const Value.absent(),
                Value<String?> endsOn = const Value.absent(),
                Value<int?> currentEntry = const Value.absent(),
                Value<String?> advancedOn = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => CommitmentsCompanion.insert(
                id: id,
                serverId: serverId,
                campaignKey: campaignKey,
                kind: kind,
                frequency: frequency,
                daysOfWeek: daysOfWeek,
                dayOfMonth: dayOfMonth,
                dates: dates,
                time: time,
                timezone: timezone,
                durationMin: durationMin,
                paused: paused,
                remind: remind,
                startsOn: startsOn,
                endsOn: endsOn,
                currentEntry: currentEntry,
                advancedOn: advancedOn,
                deleted: deleted,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CommitmentsTable, Commitment>(table),
                  BaseReferences<_$AppDatabase, $CommitmentsTable, Commitment>(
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

typedef $$CommitmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CommitmentsTable,
      Commitment,
      $$CommitmentsTableFilterComposer,
      $$CommitmentsTableOrderingComposer,
      $$CommitmentsTableAnnotationComposer,
      $$CommitmentsTableCreateCompanionBuilder,
      $$CommitmentsTableUpdateCompanionBuilder,
      (
        Commitment,
        BaseReferences<_$AppDatabase, $CommitmentsTable, Commitment>,
      ),
      Commitment,
      PrefetchHooks Function()
    >;
typedef $$OutboxEntriesTableCreateCompanionBuilder =
    OutboxEntriesCompanion Function({
      Value<int> id,
      required String queue,
      required OutboxKind kind,
      Value<String?> subject,
      required String payload,
      Value<int> attempts,
      Value<DateTime?> notBefore,
      required DateTime createdAt,
    });
typedef $$OutboxEntriesTableUpdateCompanionBuilder =
    OutboxEntriesCompanion Function({
      Value<int> id,
      Value<String> queue,
      Value<OutboxKind> kind,
      Value<String?> subject,
      Value<String> payload,
      Value<int> attempts,
      Value<DateTime?> notBefore,
      Value<DateTime> createdAt,
    });

class $$OutboxEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $OutboxEntriesTable> {
  $$OutboxEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get queue => $composableBuilder(
    column: $table.queue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<OutboxKind, OutboxKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get subject => $composableBuilder(
    column: $table.subject,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get notBefore => $composableBuilder(
    column: $table.notBefore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OutboxEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $OutboxEntriesTable> {
  $$OutboxEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get queue => $composableBuilder(
    column: $table.queue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subject => $composableBuilder(
    column: $table.subject,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get notBefore => $composableBuilder(
    column: $table.notBefore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OutboxEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $OutboxEntriesTable> {
  $$OutboxEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get queue =>
      $composableBuilder(column: $table.queue, builder: (column) => column);

  GeneratedColumnWithTypeConverter<OutboxKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get subject =>
      $composableBuilder(column: $table.subject, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<DateTime> get notBefore =>
      $composableBuilder(column: $table.notBefore, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$OutboxEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OutboxEntriesTable,
          OutboxEntry,
          $$OutboxEntriesTableFilterComposer,
          $$OutboxEntriesTableOrderingComposer,
          $$OutboxEntriesTableAnnotationComposer,
          $$OutboxEntriesTableCreateCompanionBuilder,
          $$OutboxEntriesTableUpdateCompanionBuilder,
          (
            OutboxEntry,
            BaseReferences<_$AppDatabase, $OutboxEntriesTable, OutboxEntry>,
          ),
          OutboxEntry,
          PrefetchHooks Function()
        > {
  $$OutboxEntriesTableTableManager(_$AppDatabase db, $OutboxEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutboxEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutboxEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> queue = const Value.absent(),
                Value<OutboxKind> kind = const Value.absent(),
                Value<String?> subject = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<DateTime?> notBefore = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => OutboxEntriesCompanion(
                id: id,
                queue: queue,
                kind: kind,
                subject: subject,
                payload: payload,
                attempts: attempts,
                notBefore: notBefore,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String queue,
                required OutboxKind kind,
                Value<String?> subject = const Value.absent(),
                required String payload,
                Value<int> attempts = const Value.absent(),
                Value<DateTime?> notBefore = const Value.absent(),
                required DateTime createdAt,
              }) => OutboxEntriesCompanion.insert(
                id: id,
                queue: queue,
                kind: kind,
                subject: subject,
                payload: payload,
                attempts: attempts,
                notBefore: notBefore,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutboxEntriesTable, OutboxEntry>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $OutboxEntriesTable,
                    OutboxEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OutboxEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OutboxEntriesTable,
      OutboxEntry,
      $$OutboxEntriesTableFilterComposer,
      $$OutboxEntriesTableOrderingComposer,
      $$OutboxEntriesTableAnnotationComposer,
      $$OutboxEntriesTableCreateCompanionBuilder,
      $$OutboxEntriesTableUpdateCompanionBuilder,
      (
        OutboxEntry,
        BaseReferences<_$AppDatabase, $OutboxEntriesTable, OutboxEntry>,
      ),
      OutboxEntry,
      PrefetchHooks Function()
    >;
typedef $$PrayerRecordsTableCreateCompanionBuilder =
    PrayerRecordsCompanion Function({
      required String id,
      required String campaignKey,
      required int seconds,
      required DateTime openedAt,
      required DateTime prayedAt,
      Value<int> rowid,
    });
typedef $$PrayerRecordsTableUpdateCompanionBuilder =
    PrayerRecordsCompanion Function({
      Value<String> id,
      Value<String> campaignKey,
      Value<int> seconds,
      Value<DateTime> openedAt,
      Value<DateTime> prayedAt,
      Value<int> rowid,
    });

class $$PrayerRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $PrayerRecordsTable> {
  $$PrayerRecordsTableFilterComposer({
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

  ColumnFilters<String> get campaignKey => $composableBuilder(
    column: $table.campaignKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seconds => $composableBuilder(
    column: $table.seconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get openedAt => $composableBuilder(
    column: $table.openedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get prayedAt => $composableBuilder(
    column: $table.prayedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PrayerRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $PrayerRecordsTable> {
  $$PrayerRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get campaignKey => $composableBuilder(
    column: $table.campaignKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seconds => $composableBuilder(
    column: $table.seconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get openedAt => $composableBuilder(
    column: $table.openedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get prayedAt => $composableBuilder(
    column: $table.prayedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PrayerRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PrayerRecordsTable> {
  $$PrayerRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get campaignKey => $composableBuilder(
    column: $table.campaignKey,
    builder: (column) => column,
  );

  GeneratedColumn<int> get seconds =>
      $composableBuilder(column: $table.seconds, builder: (column) => column);

  GeneratedColumn<DateTime> get openedAt =>
      $composableBuilder(column: $table.openedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get prayedAt =>
      $composableBuilder(column: $table.prayedAt, builder: (column) => column);
}

class $$PrayerRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PrayerRecordsTable,
          PrayerRecord,
          $$PrayerRecordsTableFilterComposer,
          $$PrayerRecordsTableOrderingComposer,
          $$PrayerRecordsTableAnnotationComposer,
          $$PrayerRecordsTableCreateCompanionBuilder,
          $$PrayerRecordsTableUpdateCompanionBuilder,
          (
            PrayerRecord,
            BaseReferences<_$AppDatabase, $PrayerRecordsTable, PrayerRecord>,
          ),
          PrayerRecord,
          PrefetchHooks Function()
        > {
  $$PrayerRecordsTableTableManager(_$AppDatabase db, $PrayerRecordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PrayerRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PrayerRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PrayerRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> campaignKey = const Value.absent(),
                Value<int> seconds = const Value.absent(),
                Value<DateTime> openedAt = const Value.absent(),
                Value<DateTime> prayedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PrayerRecordsCompanion(
                id: id,
                campaignKey: campaignKey,
                seconds: seconds,
                openedAt: openedAt,
                prayedAt: prayedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String campaignKey,
                required int seconds,
                required DateTime openedAt,
                required DateTime prayedAt,
                Value<int> rowid = const Value.absent(),
              }) => PrayerRecordsCompanion.insert(
                id: id,
                campaignKey: campaignKey,
                seconds: seconds,
                openedAt: openedAt,
                prayedAt: prayedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PrayerRecordsTable, PrayerRecord>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PrayerRecordsTable,
                    PrayerRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PrayerRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PrayerRecordsTable,
      PrayerRecord,
      $$PrayerRecordsTableFilterComposer,
      $$PrayerRecordsTableOrderingComposer,
      $$PrayerRecordsTableAnnotationComposer,
      $$PrayerRecordsTableCreateCompanionBuilder,
      $$PrayerRecordsTableUpdateCompanionBuilder,
      (
        PrayerRecord,
        BaseReferences<_$AppDatabase, $PrayerRecordsTable, PrayerRecord>,
      ),
      PrayerRecord,
      PrefetchHooks Function()
    >;
typedef $$CachedResponsesTableCreateCompanionBuilder =
    CachedResponsesCompanion Function({
      required String url,
      required String body,
      required DateTime fetchedAt,
      Value<int> rowid,
    });
typedef $$CachedResponsesTableUpdateCompanionBuilder =
    CachedResponsesCompanion Function({
      Value<String> url,
      Value<String> body,
      Value<DateTime> fetchedAt,
      Value<int> rowid,
    });

class $$CachedResponsesTableFilterComposer
    extends Composer<_$AppDatabase, $CachedResponsesTable> {
  $$CachedResponsesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedResponsesTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedResponsesTable> {
  $$CachedResponsesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedResponsesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedResponsesTable> {
  $$CachedResponsesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$CachedResponsesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedResponsesTable,
          CachedResponse,
          $$CachedResponsesTableFilterComposer,
          $$CachedResponsesTableOrderingComposer,
          $$CachedResponsesTableAnnotationComposer,
          $$CachedResponsesTableCreateCompanionBuilder,
          $$CachedResponsesTableUpdateCompanionBuilder,
          (
            CachedResponse,
            BaseReferences<
              _$AppDatabase,
              $CachedResponsesTable,
              CachedResponse
            >,
          ),
          CachedResponse,
          PrefetchHooks Function()
        > {
  $$CachedResponsesTableTableManager(
    _$AppDatabase db,
    $CachedResponsesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedResponsesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedResponsesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedResponsesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> url = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<DateTime> fetchedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedResponsesCompanion(
                url: url,
                body: body,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String url,
                required String body,
                required DateTime fetchedAt,
                Value<int> rowid = const Value.absent(),
              }) => CachedResponsesCompanion.insert(
                url: url,
                body: body,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedResponsesTable, CachedResponse>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CachedResponsesTable,
                    CachedResponse
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedResponsesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedResponsesTable,
      CachedResponse,
      $$CachedResponsesTableFilterComposer,
      $$CachedResponsesTableOrderingComposer,
      $$CachedResponsesTableAnnotationComposer,
      $$CachedResponsesTableCreateCompanionBuilder,
      $$CachedResponsesTableUpdateCompanionBuilder,
      (
        CachedResponse,
        BaseReferences<_$AppDatabase, $CachedResponsesTable, CachedResponse>,
      ),
      CachedResponse,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$FollowedCampaignsTableTableManager get followedCampaigns =>
      $$FollowedCampaignsTableTableManager(_db, _db.followedCampaigns);
  $$SiteSubscriptionsTableTableManager get siteSubscriptions =>
      $$SiteSubscriptionsTableTableManager(_db, _db.siteSubscriptions);
  $$CommitmentsTableTableManager get commitments =>
      $$CommitmentsTableTableManager(_db, _db.commitments);
  $$OutboxEntriesTableTableManager get outboxEntries =>
      $$OutboxEntriesTableTableManager(_db, _db.outboxEntries);
  $$PrayerRecordsTableTableManager get prayerRecords =>
      $$PrayerRecordsTableTableManager(_db, _db.prayerRecords);
  $$CachedResponsesTableTableManager get cachedResponses =>
      $$CachedResponsesTableTableManager(_db, _db.cachedResponses);
}
