// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $MatchesTable extends Matches with TableInfo<$MatchesTable, MatchRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MatchesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _homeNameMeta = const VerificationMeta(
    'homeName',
  );
  @override
  late final GeneratedColumn<String> homeName = GeneratedColumn<String>(
    'home_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _opponentNameMeta = const VerificationMeta(
    'opponentName',
  );
  @override
  late final GeneratedColumn<String> opponentName = GeneratedColumn<String>(
    'opponent_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _videoUriMeta = const VerificationMeta(
    'videoUri',
  );
  @override
  late final GeneratedColumn<String> videoUri = GeneratedColumn<String>(
    'video_uri',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kickoffOffsetMsMeta = const VerificationMeta(
    'kickoffOffsetMs',
  );
  @override
  late final GeneratedColumn<int> kickoffOffsetMs = GeneratedColumn<int>(
    'kickoff_offset_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _halfMeta = const VerificationMeta('half');
  @override
  late final GeneratedColumn<int> half = GeneratedColumn<int>(
    'half',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _homeScoreMeta = const VerificationMeta(
    'homeScore',
  );
  @override
  late final GeneratedColumn<int> homeScore = GeneratedColumn<int>(
    'home_score',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _opponentScoreMeta = const VerificationMeta(
    'opponentScore',
  );
  @override
  late final GeneratedColumn<int> opponentScore = GeneratedColumn<int>(
    'opponent_score',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    homeName,
    opponentName,
    videoUri,
    kickoffOffsetMs,
    half,
    homeScore,
    opponentScore,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'matches';
  @override
  VerificationContext validateIntegrity(
    Insertable<MatchRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('home_name')) {
      context.handle(
        _homeNameMeta,
        homeName.isAcceptableOrUnknown(data['home_name']!, _homeNameMeta),
      );
    } else if (isInserting) {
      context.missing(_homeNameMeta);
    }
    if (data.containsKey('opponent_name')) {
      context.handle(
        _opponentNameMeta,
        opponentName.isAcceptableOrUnknown(
          data['opponent_name']!,
          _opponentNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_opponentNameMeta);
    }
    if (data.containsKey('video_uri')) {
      context.handle(
        _videoUriMeta,
        videoUri.isAcceptableOrUnknown(data['video_uri']!, _videoUriMeta),
      );
    }
    if (data.containsKey('kickoff_offset_ms')) {
      context.handle(
        _kickoffOffsetMsMeta,
        kickoffOffsetMs.isAcceptableOrUnknown(
          data['kickoff_offset_ms']!,
          _kickoffOffsetMsMeta,
        ),
      );
    }
    if (data.containsKey('half')) {
      context.handle(
        _halfMeta,
        half.isAcceptableOrUnknown(data['half']!, _halfMeta),
      );
    }
    if (data.containsKey('home_score')) {
      context.handle(
        _homeScoreMeta,
        homeScore.isAcceptableOrUnknown(data['home_score']!, _homeScoreMeta),
      );
    }
    if (data.containsKey('opponent_score')) {
      context.handle(
        _opponentScoreMeta,
        opponentScore.isAcceptableOrUnknown(
          data['opponent_score']!,
          _opponentScoreMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MatchRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MatchRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      homeName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}home_name'],
      )!,
      opponentName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}opponent_name'],
      )!,
      videoUri: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}video_uri'],
      ),
      kickoffOffsetMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}kickoff_offset_ms'],
      )!,
      half: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}half'],
      )!,
      homeScore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}home_score'],
      )!,
      opponentScore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}opponent_score'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $MatchesTable createAlias(String alias) {
    return $MatchesTable(attachedDatabase, alias);
  }
}

class MatchRecord extends DataClass implements Insertable<MatchRecord> {
  final String id;
  final String homeName;
  final String opponentName;
  final String? videoUri;
  final int kickoffOffsetMs;
  final int half;
  final int homeScore;
  final int opponentScore;
  final DateTime createdAt;
  const MatchRecord({
    required this.id,
    required this.homeName,
    required this.opponentName,
    this.videoUri,
    required this.kickoffOffsetMs,
    required this.half,
    required this.homeScore,
    required this.opponentScore,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['home_name'] = Variable<String>(homeName);
    map['opponent_name'] = Variable<String>(opponentName);
    if (!nullToAbsent || videoUri != null) {
      map['video_uri'] = Variable<String>(videoUri);
    }
    map['kickoff_offset_ms'] = Variable<int>(kickoffOffsetMs);
    map['half'] = Variable<int>(half);
    map['home_score'] = Variable<int>(homeScore);
    map['opponent_score'] = Variable<int>(opponentScore);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  MatchesCompanion toCompanion(bool nullToAbsent) {
    return MatchesCompanion(
      id: Value(id),
      homeName: Value(homeName),
      opponentName: Value(opponentName),
      videoUri: videoUri == null && nullToAbsent
          ? const Value.absent()
          : Value(videoUri),
      kickoffOffsetMs: Value(kickoffOffsetMs),
      half: Value(half),
      homeScore: Value(homeScore),
      opponentScore: Value(opponentScore),
      createdAt: Value(createdAt),
    );
  }

  factory MatchRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MatchRecord(
      id: serializer.fromJson<String>(json['id']),
      homeName: serializer.fromJson<String>(json['homeName']),
      opponentName: serializer.fromJson<String>(json['opponentName']),
      videoUri: serializer.fromJson<String?>(json['videoUri']),
      kickoffOffsetMs: serializer.fromJson<int>(json['kickoffOffsetMs']),
      half: serializer.fromJson<int>(json['half']),
      homeScore: serializer.fromJson<int>(json['homeScore']),
      opponentScore: serializer.fromJson<int>(json['opponentScore']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'homeName': serializer.toJson<String>(homeName),
      'opponentName': serializer.toJson<String>(opponentName),
      'videoUri': serializer.toJson<String?>(videoUri),
      'kickoffOffsetMs': serializer.toJson<int>(kickoffOffsetMs),
      'half': serializer.toJson<int>(half),
      'homeScore': serializer.toJson<int>(homeScore),
      'opponentScore': serializer.toJson<int>(opponentScore),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  MatchRecord copyWith({
    String? id,
    String? homeName,
    String? opponentName,
    Value<String?> videoUri = const Value.absent(),
    int? kickoffOffsetMs,
    int? half,
    int? homeScore,
    int? opponentScore,
    DateTime? createdAt,
  }) => MatchRecord(
    id: id ?? this.id,
    homeName: homeName ?? this.homeName,
    opponentName: opponentName ?? this.opponentName,
    videoUri: videoUri.present ? videoUri.value : this.videoUri,
    kickoffOffsetMs: kickoffOffsetMs ?? this.kickoffOffsetMs,
    half: half ?? this.half,
    homeScore: homeScore ?? this.homeScore,
    opponentScore: opponentScore ?? this.opponentScore,
    createdAt: createdAt ?? this.createdAt,
  );
  MatchRecord copyWithCompanion(MatchesCompanion data) {
    return MatchRecord(
      id: data.id.present ? data.id.value : this.id,
      homeName: data.homeName.present ? data.homeName.value : this.homeName,
      opponentName: data.opponentName.present
          ? data.opponentName.value
          : this.opponentName,
      videoUri: data.videoUri.present ? data.videoUri.value : this.videoUri,
      kickoffOffsetMs: data.kickoffOffsetMs.present
          ? data.kickoffOffsetMs.value
          : this.kickoffOffsetMs,
      half: data.half.present ? data.half.value : this.half,
      homeScore: data.homeScore.present ? data.homeScore.value : this.homeScore,
      opponentScore: data.opponentScore.present
          ? data.opponentScore.value
          : this.opponentScore,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MatchRecord(')
          ..write('id: $id, ')
          ..write('homeName: $homeName, ')
          ..write('opponentName: $opponentName, ')
          ..write('videoUri: $videoUri, ')
          ..write('kickoffOffsetMs: $kickoffOffsetMs, ')
          ..write('half: $half, ')
          ..write('homeScore: $homeScore, ')
          ..write('opponentScore: $opponentScore, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    homeName,
    opponentName,
    videoUri,
    kickoffOffsetMs,
    half,
    homeScore,
    opponentScore,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MatchRecord &&
          other.id == this.id &&
          other.homeName == this.homeName &&
          other.opponentName == this.opponentName &&
          other.videoUri == this.videoUri &&
          other.kickoffOffsetMs == this.kickoffOffsetMs &&
          other.half == this.half &&
          other.homeScore == this.homeScore &&
          other.opponentScore == this.opponentScore &&
          other.createdAt == this.createdAt);
}

class MatchesCompanion extends UpdateCompanion<MatchRecord> {
  final Value<String> id;
  final Value<String> homeName;
  final Value<String> opponentName;
  final Value<String?> videoUri;
  final Value<int> kickoffOffsetMs;
  final Value<int> half;
  final Value<int> homeScore;
  final Value<int> opponentScore;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const MatchesCompanion({
    this.id = const Value.absent(),
    this.homeName = const Value.absent(),
    this.opponentName = const Value.absent(),
    this.videoUri = const Value.absent(),
    this.kickoffOffsetMs = const Value.absent(),
    this.half = const Value.absent(),
    this.homeScore = const Value.absent(),
    this.opponentScore = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MatchesCompanion.insert({
    required String id,
    required String homeName,
    required String opponentName,
    this.videoUri = const Value.absent(),
    this.kickoffOffsetMs = const Value.absent(),
    this.half = const Value.absent(),
    this.homeScore = const Value.absent(),
    this.opponentScore = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       homeName = Value(homeName),
       opponentName = Value(opponentName);
  static Insertable<MatchRecord> custom({
    Expression<String>? id,
    Expression<String>? homeName,
    Expression<String>? opponentName,
    Expression<String>? videoUri,
    Expression<int>? kickoffOffsetMs,
    Expression<int>? half,
    Expression<int>? homeScore,
    Expression<int>? opponentScore,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (homeName != null) 'home_name': homeName,
      if (opponentName != null) 'opponent_name': opponentName,
      if (videoUri != null) 'video_uri': videoUri,
      if (kickoffOffsetMs != null) 'kickoff_offset_ms': kickoffOffsetMs,
      if (half != null) 'half': half,
      if (homeScore != null) 'home_score': homeScore,
      if (opponentScore != null) 'opponent_score': opponentScore,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MatchesCompanion copyWith({
    Value<String>? id,
    Value<String>? homeName,
    Value<String>? opponentName,
    Value<String?>? videoUri,
    Value<int>? kickoffOffsetMs,
    Value<int>? half,
    Value<int>? homeScore,
    Value<int>? opponentScore,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return MatchesCompanion(
      id: id ?? this.id,
      homeName: homeName ?? this.homeName,
      opponentName: opponentName ?? this.opponentName,
      videoUri: videoUri ?? this.videoUri,
      kickoffOffsetMs: kickoffOffsetMs ?? this.kickoffOffsetMs,
      half: half ?? this.half,
      homeScore: homeScore ?? this.homeScore,
      opponentScore: opponentScore ?? this.opponentScore,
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
    if (homeName.present) {
      map['home_name'] = Variable<String>(homeName.value);
    }
    if (opponentName.present) {
      map['opponent_name'] = Variable<String>(opponentName.value);
    }
    if (videoUri.present) {
      map['video_uri'] = Variable<String>(videoUri.value);
    }
    if (kickoffOffsetMs.present) {
      map['kickoff_offset_ms'] = Variable<int>(kickoffOffsetMs.value);
    }
    if (half.present) {
      map['half'] = Variable<int>(half.value);
    }
    if (homeScore.present) {
      map['home_score'] = Variable<int>(homeScore.value);
    }
    if (opponentScore.present) {
      map['opponent_score'] = Variable<int>(opponentScore.value);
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
    return (StringBuffer('MatchesCompanion(')
          ..write('id: $id, ')
          ..write('homeName: $homeName, ')
          ..write('opponentName: $opponentName, ')
          ..write('videoUri: $videoUri, ')
          ..write('kickoffOffsetMs: $kickoffOffsetMs, ')
          ..write('half: $half, ')
          ..write('homeScore: $homeScore, ')
          ..write('opponentScore: $opponentScore, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TagPresetsTable extends TagPresets
    with TableInfo<$TagPresetsTable, TagPresetRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TagPresetsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _matchIdMeta = const VerificationMeta(
    'matchId',
  );
  @override
  late final GeneratedColumn<String> matchId = GeneratedColumn<String>(
    'match_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _buttonKeyMeta = const VerificationMeta(
    'buttonKey',
  );
  @override
  late final GeneratedColumn<String> buttonKey = GeneratedColumn<String>(
    'button_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    matchId,
    buttonKey,
    sortOrder,
    category,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tag_presets';
  @override
  VerificationContext validateIntegrity(
    Insertable<TagPresetRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('match_id')) {
      context.handle(
        _matchIdMeta,
        matchId.isAcceptableOrUnknown(data['match_id']!, _matchIdMeta),
      );
    }
    if (data.containsKey('button_key')) {
      context.handle(
        _buttonKeyMeta,
        buttonKey.isAcceptableOrUnknown(data['button_key']!, _buttonKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_buttonKeyMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TagPresetRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TagPresetRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      matchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}match_id'],
      ),
      buttonKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}button_key'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
    );
  }

  @override
  $TagPresetsTable createAlias(String alias) {
    return $TagPresetsTable(attachedDatabase, alias);
  }
}

class TagPresetRecord extends DataClass implements Insertable<TagPresetRecord> {
  final int id;
  final String? matchId;
  final String buttonKey;
  final int sortOrder;
  final String category;
  const TagPresetRecord({
    required this.id,
    this.matchId,
    required this.buttonKey,
    required this.sortOrder,
    required this.category,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || matchId != null) {
      map['match_id'] = Variable<String>(matchId);
    }
    map['button_key'] = Variable<String>(buttonKey);
    map['sort_order'] = Variable<int>(sortOrder);
    map['category'] = Variable<String>(category);
    return map;
  }

  TagPresetsCompanion toCompanion(bool nullToAbsent) {
    return TagPresetsCompanion(
      id: Value(id),
      matchId: matchId == null && nullToAbsent
          ? const Value.absent()
          : Value(matchId),
      buttonKey: Value(buttonKey),
      sortOrder: Value(sortOrder),
      category: Value(category),
    );
  }

  factory TagPresetRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TagPresetRecord(
      id: serializer.fromJson<int>(json['id']),
      matchId: serializer.fromJson<String?>(json['matchId']),
      buttonKey: serializer.fromJson<String>(json['buttonKey']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      category: serializer.fromJson<String>(json['category']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'matchId': serializer.toJson<String?>(matchId),
      'buttonKey': serializer.toJson<String>(buttonKey),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'category': serializer.toJson<String>(category),
    };
  }

  TagPresetRecord copyWith({
    int? id,
    Value<String?> matchId = const Value.absent(),
    String? buttonKey,
    int? sortOrder,
    String? category,
  }) => TagPresetRecord(
    id: id ?? this.id,
    matchId: matchId.present ? matchId.value : this.matchId,
    buttonKey: buttonKey ?? this.buttonKey,
    sortOrder: sortOrder ?? this.sortOrder,
    category: category ?? this.category,
  );
  TagPresetRecord copyWithCompanion(TagPresetsCompanion data) {
    return TagPresetRecord(
      id: data.id.present ? data.id.value : this.id,
      matchId: data.matchId.present ? data.matchId.value : this.matchId,
      buttonKey: data.buttonKey.present ? data.buttonKey.value : this.buttonKey,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      category: data.category.present ? data.category.value : this.category,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TagPresetRecord(')
          ..write('id: $id, ')
          ..write('matchId: $matchId, ')
          ..write('buttonKey: $buttonKey, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('category: $category')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, matchId, buttonKey, sortOrder, category);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TagPresetRecord &&
          other.id == this.id &&
          other.matchId == this.matchId &&
          other.buttonKey == this.buttonKey &&
          other.sortOrder == this.sortOrder &&
          other.category == this.category);
}

class TagPresetsCompanion extends UpdateCompanion<TagPresetRecord> {
  final Value<int> id;
  final Value<String?> matchId;
  final Value<String> buttonKey;
  final Value<int> sortOrder;
  final Value<String> category;
  const TagPresetsCompanion({
    this.id = const Value.absent(),
    this.matchId = const Value.absent(),
    this.buttonKey = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.category = const Value.absent(),
  });
  TagPresetsCompanion.insert({
    this.id = const Value.absent(),
    this.matchId = const Value.absent(),
    required String buttonKey,
    required int sortOrder,
    required String category,
  }) : buttonKey = Value(buttonKey),
       sortOrder = Value(sortOrder),
       category = Value(category);
  static Insertable<TagPresetRecord> custom({
    Expression<int>? id,
    Expression<String>? matchId,
    Expression<String>? buttonKey,
    Expression<int>? sortOrder,
    Expression<String>? category,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (matchId != null) 'match_id': matchId,
      if (buttonKey != null) 'button_key': buttonKey,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (category != null) 'category': category,
    });
  }

  TagPresetsCompanion copyWith({
    Value<int>? id,
    Value<String?>? matchId,
    Value<String>? buttonKey,
    Value<int>? sortOrder,
    Value<String>? category,
  }) {
    return TagPresetsCompanion(
      id: id ?? this.id,
      matchId: matchId ?? this.matchId,
      buttonKey: buttonKey ?? this.buttonKey,
      sortOrder: sortOrder ?? this.sortOrder,
      category: category ?? this.category,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (matchId.present) {
      map['match_id'] = Variable<String>(matchId.value);
    }
    if (buttonKey.present) {
      map['button_key'] = Variable<String>(buttonKey.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TagPresetsCompanion(')
          ..write('id: $id, ')
          ..write('matchId: $matchId, ')
          ..write('buttonKey: $buttonKey, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('category: $category')
          ..write(')'))
        .toString();
  }
}

class $MatchEventsTable extends MatchEvents
    with TableInfo<$MatchEventsTable, MatchEventRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MatchEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _matchIdMeta = const VerificationMeta(
    'matchId',
  );
  @override
  late final GeneratedColumn<String> matchId = GeneratedColumn<String>(
    'match_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _halfMeta = const VerificationMeta('half');
  @override
  late final GeneratedColumn<int> half = GeneratedColumn<int>(
    'half',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _clockMsMeta = const VerificationMeta(
    'clockMs',
  );
  @override
  late final GeneratedColumn<int> clockMs = GeneratedColumn<int>(
    'clock_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _videoMsMeta = const VerificationMeta(
    'videoMs',
  );
  @override
  late final GeneratedColumn<int> videoMs = GeneratedColumn<int>(
    'video_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _teamMeta = const VerificationMeta('team');
  @override
  late final GeneratedColumn<String> team = GeneratedColumn<String>(
    'team',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _buttonKeyMeta = const VerificationMeta(
    'buttonKey',
  );
  @override
  late final GeneratedColumn<String> buttonKey = GeneratedColumn<String>(
    'button_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _clipStartMsMeta = const VerificationMeta(
    'clipStartMs',
  );
  @override
  late final GeneratedColumn<int> clipStartMs = GeneratedColumn<int>(
    'clip_start_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _clipEndMsMeta = const VerificationMeta(
    'clipEndMs',
  );
  @override
  late final GeneratedColumn<int> clipEndMs = GeneratedColumn<int>(
    'clip_end_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _courtXMeta = const VerificationMeta('courtX');
  @override
  late final GeneratedColumn<double> courtX = GeneratedColumn<double>(
    'court_x',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _courtYMeta = const VerificationMeta('courtY');
  @override
  late final GeneratedColumn<double> courtY = GeneratedColumn<double>(
    'court_y',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isStarredMeta = const VerificationMeta(
    'isStarred',
  );
  @override
  late final GeneratedColumn<bool> isStarred = GeneratedColumn<bool>(
    'is_starred',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_starred" IN (0, 1))',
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    matchId,
    half,
    clockMs,
    videoMs,
    team,
    buttonKey,
    label,
    clipStartMs,
    clipEndMs,
    courtX,
    courtY,
    isStarred,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'match_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<MatchEventRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('match_id')) {
      context.handle(
        _matchIdMeta,
        matchId.isAcceptableOrUnknown(data['match_id']!, _matchIdMeta),
      );
    } else if (isInserting) {
      context.missing(_matchIdMeta);
    }
    if (data.containsKey('half')) {
      context.handle(
        _halfMeta,
        half.isAcceptableOrUnknown(data['half']!, _halfMeta),
      );
    } else if (isInserting) {
      context.missing(_halfMeta);
    }
    if (data.containsKey('clock_ms')) {
      context.handle(
        _clockMsMeta,
        clockMs.isAcceptableOrUnknown(data['clock_ms']!, _clockMsMeta),
      );
    } else if (isInserting) {
      context.missing(_clockMsMeta);
    }
    if (data.containsKey('video_ms')) {
      context.handle(
        _videoMsMeta,
        videoMs.isAcceptableOrUnknown(data['video_ms']!, _videoMsMeta),
      );
    }
    if (data.containsKey('team')) {
      context.handle(
        _teamMeta,
        team.isAcceptableOrUnknown(data['team']!, _teamMeta),
      );
    } else if (isInserting) {
      context.missing(_teamMeta);
    }
    if (data.containsKey('button_key')) {
      context.handle(
        _buttonKeyMeta,
        buttonKey.isAcceptableOrUnknown(data['button_key']!, _buttonKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_buttonKeyMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('clip_start_ms')) {
      context.handle(
        _clipStartMsMeta,
        clipStartMs.isAcceptableOrUnknown(
          data['clip_start_ms']!,
          _clipStartMsMeta,
        ),
      );
    }
    if (data.containsKey('clip_end_ms')) {
      context.handle(
        _clipEndMsMeta,
        clipEndMs.isAcceptableOrUnknown(data['clip_end_ms']!, _clipEndMsMeta),
      );
    }
    if (data.containsKey('court_x')) {
      context.handle(
        _courtXMeta,
        courtX.isAcceptableOrUnknown(data['court_x']!, _courtXMeta),
      );
    }
    if (data.containsKey('court_y')) {
      context.handle(
        _courtYMeta,
        courtY.isAcceptableOrUnknown(data['court_y']!, _courtYMeta),
      );
    }
    if (data.containsKey('is_starred')) {
      context.handle(
        _isStarredMeta,
        isStarred.isAcceptableOrUnknown(data['is_starred']!, _isStarredMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MatchEventRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MatchEventRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      matchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}match_id'],
      )!,
      half: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}half'],
      )!,
      clockMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}clock_ms'],
      )!,
      videoMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}video_ms'],
      ),
      team: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}team'],
      )!,
      buttonKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}button_key'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      clipStartMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}clip_start_ms'],
      ),
      clipEndMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}clip_end_ms'],
      ),
      courtX: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}court_x'],
      ),
      courtY: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}court_y'],
      ),
      isStarred: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_starred'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $MatchEventsTable createAlias(String alias) {
    return $MatchEventsTable(attachedDatabase, alias);
  }
}

class MatchEventRecord extends DataClass
    implements Insertable<MatchEventRecord> {
  final String id;
  final String matchId;
  final int half;
  final int clockMs;
  final int? videoMs;
  final String team;
  final String buttonKey;
  final String label;
  final int? clipStartMs;
  final int? clipEndMs;
  final double? courtX;
  final double? courtY;
  final bool isStarred;
  final DateTime createdAt;
  const MatchEventRecord({
    required this.id,
    required this.matchId,
    required this.half,
    required this.clockMs,
    this.videoMs,
    required this.team,
    required this.buttonKey,
    required this.label,
    this.clipStartMs,
    this.clipEndMs,
    this.courtX,
    this.courtY,
    required this.isStarred,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['match_id'] = Variable<String>(matchId);
    map['half'] = Variable<int>(half);
    map['clock_ms'] = Variable<int>(clockMs);
    if (!nullToAbsent || videoMs != null) {
      map['video_ms'] = Variable<int>(videoMs);
    }
    map['team'] = Variable<String>(team);
    map['button_key'] = Variable<String>(buttonKey);
    map['label'] = Variable<String>(label);
    if (!nullToAbsent || clipStartMs != null) {
      map['clip_start_ms'] = Variable<int>(clipStartMs);
    }
    if (!nullToAbsent || clipEndMs != null) {
      map['clip_end_ms'] = Variable<int>(clipEndMs);
    }
    if (!nullToAbsent || courtX != null) {
      map['court_x'] = Variable<double>(courtX);
    }
    if (!nullToAbsent || courtY != null) {
      map['court_y'] = Variable<double>(courtY);
    }
    map['is_starred'] = Variable<bool>(isStarred);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  MatchEventsCompanion toCompanion(bool nullToAbsent) {
    return MatchEventsCompanion(
      id: Value(id),
      matchId: Value(matchId),
      half: Value(half),
      clockMs: Value(clockMs),
      videoMs: videoMs == null && nullToAbsent
          ? const Value.absent()
          : Value(videoMs),
      team: Value(team),
      buttonKey: Value(buttonKey),
      label: Value(label),
      clipStartMs: clipStartMs == null && nullToAbsent
          ? const Value.absent()
          : Value(clipStartMs),
      clipEndMs: clipEndMs == null && nullToAbsent
          ? const Value.absent()
          : Value(clipEndMs),
      courtX: courtX == null && nullToAbsent
          ? const Value.absent()
          : Value(courtX),
      courtY: courtY == null && nullToAbsent
          ? const Value.absent()
          : Value(courtY),
      isStarred: Value(isStarred),
      createdAt: Value(createdAt),
    );
  }

  factory MatchEventRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MatchEventRecord(
      id: serializer.fromJson<String>(json['id']),
      matchId: serializer.fromJson<String>(json['matchId']),
      half: serializer.fromJson<int>(json['half']),
      clockMs: serializer.fromJson<int>(json['clockMs']),
      videoMs: serializer.fromJson<int?>(json['videoMs']),
      team: serializer.fromJson<String>(json['team']),
      buttonKey: serializer.fromJson<String>(json['buttonKey']),
      label: serializer.fromJson<String>(json['label']),
      clipStartMs: serializer.fromJson<int?>(json['clipStartMs']),
      clipEndMs: serializer.fromJson<int?>(json['clipEndMs']),
      courtX: serializer.fromJson<double?>(json['courtX']),
      courtY: serializer.fromJson<double?>(json['courtY']),
      isStarred: serializer.fromJson<bool>(json['isStarred']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'matchId': serializer.toJson<String>(matchId),
      'half': serializer.toJson<int>(half),
      'clockMs': serializer.toJson<int>(clockMs),
      'videoMs': serializer.toJson<int?>(videoMs),
      'team': serializer.toJson<String>(team),
      'buttonKey': serializer.toJson<String>(buttonKey),
      'label': serializer.toJson<String>(label),
      'clipStartMs': serializer.toJson<int?>(clipStartMs),
      'clipEndMs': serializer.toJson<int?>(clipEndMs),
      'courtX': serializer.toJson<double?>(courtX),
      'courtY': serializer.toJson<double?>(courtY),
      'isStarred': serializer.toJson<bool>(isStarred),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  MatchEventRecord copyWith({
    String? id,
    String? matchId,
    int? half,
    int? clockMs,
    Value<int?> videoMs = const Value.absent(),
    String? team,
    String? buttonKey,
    String? label,
    Value<int?> clipStartMs = const Value.absent(),
    Value<int?> clipEndMs = const Value.absent(),
    Value<double?> courtX = const Value.absent(),
    Value<double?> courtY = const Value.absent(),
    bool? isStarred,
    DateTime? createdAt,
  }) => MatchEventRecord(
    id: id ?? this.id,
    matchId: matchId ?? this.matchId,
    half: half ?? this.half,
    clockMs: clockMs ?? this.clockMs,
    videoMs: videoMs.present ? videoMs.value : this.videoMs,
    team: team ?? this.team,
    buttonKey: buttonKey ?? this.buttonKey,
    label: label ?? this.label,
    clipStartMs: clipStartMs.present ? clipStartMs.value : this.clipStartMs,
    clipEndMs: clipEndMs.present ? clipEndMs.value : this.clipEndMs,
    courtX: courtX.present ? courtX.value : this.courtX,
    courtY: courtY.present ? courtY.value : this.courtY,
    isStarred: isStarred ?? this.isStarred,
    createdAt: createdAt ?? this.createdAt,
  );
  MatchEventRecord copyWithCompanion(MatchEventsCompanion data) {
    return MatchEventRecord(
      id: data.id.present ? data.id.value : this.id,
      matchId: data.matchId.present ? data.matchId.value : this.matchId,
      half: data.half.present ? data.half.value : this.half,
      clockMs: data.clockMs.present ? data.clockMs.value : this.clockMs,
      videoMs: data.videoMs.present ? data.videoMs.value : this.videoMs,
      team: data.team.present ? data.team.value : this.team,
      buttonKey: data.buttonKey.present ? data.buttonKey.value : this.buttonKey,
      label: data.label.present ? data.label.value : this.label,
      clipStartMs: data.clipStartMs.present
          ? data.clipStartMs.value
          : this.clipStartMs,
      clipEndMs: data.clipEndMs.present ? data.clipEndMs.value : this.clipEndMs,
      courtX: data.courtX.present ? data.courtX.value : this.courtX,
      courtY: data.courtY.present ? data.courtY.value : this.courtY,
      isStarred: data.isStarred.present ? data.isStarred.value : this.isStarred,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MatchEventRecord(')
          ..write('id: $id, ')
          ..write('matchId: $matchId, ')
          ..write('half: $half, ')
          ..write('clockMs: $clockMs, ')
          ..write('videoMs: $videoMs, ')
          ..write('team: $team, ')
          ..write('buttonKey: $buttonKey, ')
          ..write('label: $label, ')
          ..write('clipStartMs: $clipStartMs, ')
          ..write('clipEndMs: $clipEndMs, ')
          ..write('courtX: $courtX, ')
          ..write('courtY: $courtY, ')
          ..write('isStarred: $isStarred, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    matchId,
    half,
    clockMs,
    videoMs,
    team,
    buttonKey,
    label,
    clipStartMs,
    clipEndMs,
    courtX,
    courtY,
    isStarred,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MatchEventRecord &&
          other.id == this.id &&
          other.matchId == this.matchId &&
          other.half == this.half &&
          other.clockMs == this.clockMs &&
          other.videoMs == this.videoMs &&
          other.team == this.team &&
          other.buttonKey == this.buttonKey &&
          other.label == this.label &&
          other.clipStartMs == this.clipStartMs &&
          other.clipEndMs == this.clipEndMs &&
          other.courtX == this.courtX &&
          other.courtY == this.courtY &&
          other.isStarred == this.isStarred &&
          other.createdAt == this.createdAt);
}

class MatchEventsCompanion extends UpdateCompanion<MatchEventRecord> {
  final Value<String> id;
  final Value<String> matchId;
  final Value<int> half;
  final Value<int> clockMs;
  final Value<int?> videoMs;
  final Value<String> team;
  final Value<String> buttonKey;
  final Value<String> label;
  final Value<int?> clipStartMs;
  final Value<int?> clipEndMs;
  final Value<double?> courtX;
  final Value<double?> courtY;
  final Value<bool> isStarred;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const MatchEventsCompanion({
    this.id = const Value.absent(),
    this.matchId = const Value.absent(),
    this.half = const Value.absent(),
    this.clockMs = const Value.absent(),
    this.videoMs = const Value.absent(),
    this.team = const Value.absent(),
    this.buttonKey = const Value.absent(),
    this.label = const Value.absent(),
    this.clipStartMs = const Value.absent(),
    this.clipEndMs = const Value.absent(),
    this.courtX = const Value.absent(),
    this.courtY = const Value.absent(),
    this.isStarred = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MatchEventsCompanion.insert({
    required String id,
    required String matchId,
    required int half,
    required int clockMs,
    this.videoMs = const Value.absent(),
    required String team,
    required String buttonKey,
    required String label,
    this.clipStartMs = const Value.absent(),
    this.clipEndMs = const Value.absent(),
    this.courtX = const Value.absent(),
    this.courtY = const Value.absent(),
    this.isStarred = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       matchId = Value(matchId),
       half = Value(half),
       clockMs = Value(clockMs),
       team = Value(team),
       buttonKey = Value(buttonKey),
       label = Value(label);
  static Insertable<MatchEventRecord> custom({
    Expression<String>? id,
    Expression<String>? matchId,
    Expression<int>? half,
    Expression<int>? clockMs,
    Expression<int>? videoMs,
    Expression<String>? team,
    Expression<String>? buttonKey,
    Expression<String>? label,
    Expression<int>? clipStartMs,
    Expression<int>? clipEndMs,
    Expression<double>? courtX,
    Expression<double>? courtY,
    Expression<bool>? isStarred,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (matchId != null) 'match_id': matchId,
      if (half != null) 'half': half,
      if (clockMs != null) 'clock_ms': clockMs,
      if (videoMs != null) 'video_ms': videoMs,
      if (team != null) 'team': team,
      if (buttonKey != null) 'button_key': buttonKey,
      if (label != null) 'label': label,
      if (clipStartMs != null) 'clip_start_ms': clipStartMs,
      if (clipEndMs != null) 'clip_end_ms': clipEndMs,
      if (courtX != null) 'court_x': courtX,
      if (courtY != null) 'court_y': courtY,
      if (isStarred != null) 'is_starred': isStarred,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MatchEventsCompanion copyWith({
    Value<String>? id,
    Value<String>? matchId,
    Value<int>? half,
    Value<int>? clockMs,
    Value<int?>? videoMs,
    Value<String>? team,
    Value<String>? buttonKey,
    Value<String>? label,
    Value<int?>? clipStartMs,
    Value<int?>? clipEndMs,
    Value<double?>? courtX,
    Value<double?>? courtY,
    Value<bool>? isStarred,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return MatchEventsCompanion(
      id: id ?? this.id,
      matchId: matchId ?? this.matchId,
      half: half ?? this.half,
      clockMs: clockMs ?? this.clockMs,
      videoMs: videoMs ?? this.videoMs,
      team: team ?? this.team,
      buttonKey: buttonKey ?? this.buttonKey,
      label: label ?? this.label,
      clipStartMs: clipStartMs ?? this.clipStartMs,
      clipEndMs: clipEndMs ?? this.clipEndMs,
      courtX: courtX ?? this.courtX,
      courtY: courtY ?? this.courtY,
      isStarred: isStarred ?? this.isStarred,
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
    if (matchId.present) {
      map['match_id'] = Variable<String>(matchId.value);
    }
    if (half.present) {
      map['half'] = Variable<int>(half.value);
    }
    if (clockMs.present) {
      map['clock_ms'] = Variable<int>(clockMs.value);
    }
    if (videoMs.present) {
      map['video_ms'] = Variable<int>(videoMs.value);
    }
    if (team.present) {
      map['team'] = Variable<String>(team.value);
    }
    if (buttonKey.present) {
      map['button_key'] = Variable<String>(buttonKey.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (clipStartMs.present) {
      map['clip_start_ms'] = Variable<int>(clipStartMs.value);
    }
    if (clipEndMs.present) {
      map['clip_end_ms'] = Variable<int>(clipEndMs.value);
    }
    if (courtX.present) {
      map['court_x'] = Variable<double>(courtX.value);
    }
    if (courtY.present) {
      map['court_y'] = Variable<double>(courtY.value);
    }
    if (isStarred.present) {
      map['is_starred'] = Variable<bool>(isStarred.value);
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
    return (StringBuffer('MatchEventsCompanion(')
          ..write('id: $id, ')
          ..write('matchId: $matchId, ')
          ..write('half: $half, ')
          ..write('clockMs: $clockMs, ')
          ..write('videoMs: $videoMs, ')
          ..write('team: $team, ')
          ..write('buttonKey: $buttonKey, ')
          ..write('label: $label, ')
          ..write('clipStartMs: $clipStartMs, ')
          ..write('clipEndMs: $clipEndMs, ')
          ..write('courtX: $courtX, ')
          ..write('courtY: $courtY, ')
          ..write('isStarred: $isStarred, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EventDrawingsTable extends EventDrawings
    with TableInfo<$EventDrawingsTable, EventDrawingRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EventDrawingsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _videoMsMeta = const VerificationMeta(
    'videoMs',
  );
  @override
  late final GeneratedColumn<int> videoMs = GeneratedColumn<int>(
    'video_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _toolMeta = const VerificationMeta('tool');
  @override
  late final GeneratedColumn<String> tool = GeneratedColumn<String>(
    'tool',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorHexMeta = const VerificationMeta(
    'colorHex',
  );
  @override
  late final GeneratedColumn<String> colorHex = GeneratedColumn<String>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _strokeWidthMeta = const VerificationMeta(
    'strokeWidth',
  );
  @override
  late final GeneratedColumn<double> strokeWidth = GeneratedColumn<double>(
    'stroke_width',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(4.0),
  );
  static const VerificationMeta _pointsJsonMeta = const VerificationMeta(
    'pointsJson',
  );
  @override
  late final GeneratedColumn<String> pointsJson = GeneratedColumn<String>(
    'points',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    eventId,
    videoMs,
    tool,
    colorHex,
    strokeWidth,
    pointsJson,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'event_drawings';
  @override
  VerificationContext validateIntegrity(
    Insertable<EventDrawingRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    } else if (isInserting) {
      context.missing(_eventIdMeta);
    }
    if (data.containsKey('video_ms')) {
      context.handle(
        _videoMsMeta,
        videoMs.isAcceptableOrUnknown(data['video_ms']!, _videoMsMeta),
      );
    } else if (isInserting) {
      context.missing(_videoMsMeta);
    }
    if (data.containsKey('tool')) {
      context.handle(
        _toolMeta,
        tool.isAcceptableOrUnknown(data['tool']!, _toolMeta),
      );
    } else if (isInserting) {
      context.missing(_toolMeta);
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorHexMeta,
        colorHex.isAcceptableOrUnknown(data['color']!, _colorHexMeta),
      );
    } else if (isInserting) {
      context.missing(_colorHexMeta);
    }
    if (data.containsKey('stroke_width')) {
      context.handle(
        _strokeWidthMeta,
        strokeWidth.isAcceptableOrUnknown(
          data['stroke_width']!,
          _strokeWidthMeta,
        ),
      );
    }
    if (data.containsKey('points')) {
      context.handle(
        _pointsJsonMeta,
        pointsJson.isAcceptableOrUnknown(data['points']!, _pointsJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_pointsJsonMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EventDrawingRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EventDrawingRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      )!,
      videoMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}video_ms'],
      )!,
      tool: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tool'],
      )!,
      colorHex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color'],
      )!,
      strokeWidth: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}stroke_width'],
      )!,
      pointsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}points'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $EventDrawingsTable createAlias(String alias) {
    return $EventDrawingsTable(attachedDatabase, alias);
  }
}

class EventDrawingRecord extends DataClass
    implements Insertable<EventDrawingRecord> {
  final int id;
  final String eventId;
  final int videoMs;
  final String tool;
  final String colorHex;
  final double strokeWidth;
  final String pointsJson;
  final DateTime createdAt;
  const EventDrawingRecord({
    required this.id,
    required this.eventId,
    required this.videoMs,
    required this.tool,
    required this.colorHex,
    required this.strokeWidth,
    required this.pointsJson,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['event_id'] = Variable<String>(eventId);
    map['video_ms'] = Variable<int>(videoMs);
    map['tool'] = Variable<String>(tool);
    map['color'] = Variable<String>(colorHex);
    map['stroke_width'] = Variable<double>(strokeWidth);
    map['points'] = Variable<String>(pointsJson);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  EventDrawingsCompanion toCompanion(bool nullToAbsent) {
    return EventDrawingsCompanion(
      id: Value(id),
      eventId: Value(eventId),
      videoMs: Value(videoMs),
      tool: Value(tool),
      colorHex: Value(colorHex),
      strokeWidth: Value(strokeWidth),
      pointsJson: Value(pointsJson),
      createdAt: Value(createdAt),
    );
  }

  factory EventDrawingRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EventDrawingRecord(
      id: serializer.fromJson<int>(json['id']),
      eventId: serializer.fromJson<String>(json['eventId']),
      videoMs: serializer.fromJson<int>(json['videoMs']),
      tool: serializer.fromJson<String>(json['tool']),
      colorHex: serializer.fromJson<String>(json['colorHex']),
      strokeWidth: serializer.fromJson<double>(json['strokeWidth']),
      pointsJson: serializer.fromJson<String>(json['pointsJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'eventId': serializer.toJson<String>(eventId),
      'videoMs': serializer.toJson<int>(videoMs),
      'tool': serializer.toJson<String>(tool),
      'colorHex': serializer.toJson<String>(colorHex),
      'strokeWidth': serializer.toJson<double>(strokeWidth),
      'pointsJson': serializer.toJson<String>(pointsJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  EventDrawingRecord copyWith({
    int? id,
    String? eventId,
    int? videoMs,
    String? tool,
    String? colorHex,
    double? strokeWidth,
    String? pointsJson,
    DateTime? createdAt,
  }) => EventDrawingRecord(
    id: id ?? this.id,
    eventId: eventId ?? this.eventId,
    videoMs: videoMs ?? this.videoMs,
    tool: tool ?? this.tool,
    colorHex: colorHex ?? this.colorHex,
    strokeWidth: strokeWidth ?? this.strokeWidth,
    pointsJson: pointsJson ?? this.pointsJson,
    createdAt: createdAt ?? this.createdAt,
  );
  EventDrawingRecord copyWithCompanion(EventDrawingsCompanion data) {
    return EventDrawingRecord(
      id: data.id.present ? data.id.value : this.id,
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      videoMs: data.videoMs.present ? data.videoMs.value : this.videoMs,
      tool: data.tool.present ? data.tool.value : this.tool,
      colorHex: data.colorHex.present ? data.colorHex.value : this.colorHex,
      strokeWidth: data.strokeWidth.present
          ? data.strokeWidth.value
          : this.strokeWidth,
      pointsJson: data.pointsJson.present
          ? data.pointsJson.value
          : this.pointsJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EventDrawingRecord(')
          ..write('id: $id, ')
          ..write('eventId: $eventId, ')
          ..write('videoMs: $videoMs, ')
          ..write('tool: $tool, ')
          ..write('colorHex: $colorHex, ')
          ..write('strokeWidth: $strokeWidth, ')
          ..write('pointsJson: $pointsJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    eventId,
    videoMs,
    tool,
    colorHex,
    strokeWidth,
    pointsJson,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EventDrawingRecord &&
          other.id == this.id &&
          other.eventId == this.eventId &&
          other.videoMs == this.videoMs &&
          other.tool == this.tool &&
          other.colorHex == this.colorHex &&
          other.strokeWidth == this.strokeWidth &&
          other.pointsJson == this.pointsJson &&
          other.createdAt == this.createdAt);
}

class EventDrawingsCompanion extends UpdateCompanion<EventDrawingRecord> {
  final Value<int> id;
  final Value<String> eventId;
  final Value<int> videoMs;
  final Value<String> tool;
  final Value<String> colorHex;
  final Value<double> strokeWidth;
  final Value<String> pointsJson;
  final Value<DateTime> createdAt;
  const EventDrawingsCompanion({
    this.id = const Value.absent(),
    this.eventId = const Value.absent(),
    this.videoMs = const Value.absent(),
    this.tool = const Value.absent(),
    this.colorHex = const Value.absent(),
    this.strokeWidth = const Value.absent(),
    this.pointsJson = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  EventDrawingsCompanion.insert({
    this.id = const Value.absent(),
    required String eventId,
    required int videoMs,
    required String tool,
    required String colorHex,
    this.strokeWidth = const Value.absent(),
    required String pointsJson,
    this.createdAt = const Value.absent(),
  }) : eventId = Value(eventId),
       videoMs = Value(videoMs),
       tool = Value(tool),
       colorHex = Value(colorHex),
       pointsJson = Value(pointsJson);
  static Insertable<EventDrawingRecord> custom({
    Expression<int>? id,
    Expression<String>? eventId,
    Expression<int>? videoMs,
    Expression<String>? tool,
    Expression<String>? colorHex,
    Expression<double>? strokeWidth,
    Expression<String>? pointsJson,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (eventId != null) 'event_id': eventId,
      if (videoMs != null) 'video_ms': videoMs,
      if (tool != null) 'tool': tool,
      if (colorHex != null) 'color': colorHex,
      if (strokeWidth != null) 'stroke_width': strokeWidth,
      if (pointsJson != null) 'points': pointsJson,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  EventDrawingsCompanion copyWith({
    Value<int>? id,
    Value<String>? eventId,
    Value<int>? videoMs,
    Value<String>? tool,
    Value<String>? colorHex,
    Value<double>? strokeWidth,
    Value<String>? pointsJson,
    Value<DateTime>? createdAt,
  }) {
    return EventDrawingsCompanion(
      id: id ?? this.id,
      eventId: eventId ?? this.eventId,
      videoMs: videoMs ?? this.videoMs,
      tool: tool ?? this.tool,
      colorHex: colorHex ?? this.colorHex,
      strokeWidth: strokeWidth ?? this.strokeWidth,
      pointsJson: pointsJson ?? this.pointsJson,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (videoMs.present) {
      map['video_ms'] = Variable<int>(videoMs.value);
    }
    if (tool.present) {
      map['tool'] = Variable<String>(tool.value);
    }
    if (colorHex.present) {
      map['color'] = Variable<String>(colorHex.value);
    }
    if (strokeWidth.present) {
      map['stroke_width'] = Variable<double>(strokeWidth.value);
    }
    if (pointsJson.present) {
      map['points'] = Variable<String>(pointsJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EventDrawingsCompanion(')
          ..write('id: $id, ')
          ..write('eventId: $eventId, ')
          ..write('videoMs: $videoMs, ')
          ..write('tool: $tool, ')
          ..write('colorHex: $colorHex, ')
          ..write('strokeWidth: $strokeWidth, ')
          ..write('pointsJson: $pointsJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $MatchesTable matches = $MatchesTable(this);
  late final $TagPresetsTable tagPresets = $TagPresetsTable(this);
  late final $MatchEventsTable matchEvents = $MatchEventsTable(this);
  late final $EventDrawingsTable eventDrawings = $EventDrawingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    matches,
    tagPresets,
    matchEvents,
    eventDrawings,
  ];
}

typedef $$MatchesTableCreateCompanionBuilder =
    MatchesCompanion Function({
      required String id,
      required String homeName,
      required String opponentName,
      Value<String?> videoUri,
      Value<int> kickoffOffsetMs,
      Value<int> half,
      Value<int> homeScore,
      Value<int> opponentScore,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$MatchesTableUpdateCompanionBuilder =
    MatchesCompanion Function({
      Value<String> id,
      Value<String> homeName,
      Value<String> opponentName,
      Value<String?> videoUri,
      Value<int> kickoffOffsetMs,
      Value<int> half,
      Value<int> homeScore,
      Value<int> opponentScore,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$MatchesTableFilterComposer
    extends Composer<_$AppDatabase, $MatchesTable> {
  $$MatchesTableFilterComposer({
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

  ColumnFilters<String> get homeName => $composableBuilder(
    column: $table.homeName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get opponentName => $composableBuilder(
    column: $table.opponentName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get videoUri => $composableBuilder(
    column: $table.videoUri,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get kickoffOffsetMs => $composableBuilder(
    column: $table.kickoffOffsetMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get half => $composableBuilder(
    column: $table.half,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get homeScore => $composableBuilder(
    column: $table.homeScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get opponentScore => $composableBuilder(
    column: $table.opponentScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MatchesTableOrderingComposer
    extends Composer<_$AppDatabase, $MatchesTable> {
  $$MatchesTableOrderingComposer({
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

  ColumnOrderings<String> get homeName => $composableBuilder(
    column: $table.homeName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get opponentName => $composableBuilder(
    column: $table.opponentName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get videoUri => $composableBuilder(
    column: $table.videoUri,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get kickoffOffsetMs => $composableBuilder(
    column: $table.kickoffOffsetMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get half => $composableBuilder(
    column: $table.half,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get homeScore => $composableBuilder(
    column: $table.homeScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get opponentScore => $composableBuilder(
    column: $table.opponentScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MatchesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MatchesTable> {
  $$MatchesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get homeName =>
      $composableBuilder(column: $table.homeName, builder: (column) => column);

  GeneratedColumn<String> get opponentName => $composableBuilder(
    column: $table.opponentName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get videoUri =>
      $composableBuilder(column: $table.videoUri, builder: (column) => column);

  GeneratedColumn<int> get kickoffOffsetMs => $composableBuilder(
    column: $table.kickoffOffsetMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get half =>
      $composableBuilder(column: $table.half, builder: (column) => column);

  GeneratedColumn<int> get homeScore =>
      $composableBuilder(column: $table.homeScore, builder: (column) => column);

  GeneratedColumn<int> get opponentScore => $composableBuilder(
    column: $table.opponentScore,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$MatchesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MatchesTable,
          MatchRecord,
          $$MatchesTableFilterComposer,
          $$MatchesTableOrderingComposer,
          $$MatchesTableAnnotationComposer,
          $$MatchesTableCreateCompanionBuilder,
          $$MatchesTableUpdateCompanionBuilder,
          (
            MatchRecord,
            BaseReferences<_$AppDatabase, $MatchesTable, MatchRecord>,
          ),
          MatchRecord,
          PrefetchHooks Function()
        > {
  $$MatchesTableTableManager(_$AppDatabase db, $MatchesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MatchesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MatchesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MatchesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> homeName = const Value.absent(),
                Value<String> opponentName = const Value.absent(),
                Value<String?> videoUri = const Value.absent(),
                Value<int> kickoffOffsetMs = const Value.absent(),
                Value<int> half = const Value.absent(),
                Value<int> homeScore = const Value.absent(),
                Value<int> opponentScore = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MatchesCompanion(
                id: id,
                homeName: homeName,
                opponentName: opponentName,
                videoUri: videoUri,
                kickoffOffsetMs: kickoffOffsetMs,
                half: half,
                homeScore: homeScore,
                opponentScore: opponentScore,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String homeName,
                required String opponentName,
                Value<String?> videoUri = const Value.absent(),
                Value<int> kickoffOffsetMs = const Value.absent(),
                Value<int> half = const Value.absent(),
                Value<int> homeScore = const Value.absent(),
                Value<int> opponentScore = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MatchesCompanion.insert(
                id: id,
                homeName: homeName,
                opponentName: opponentName,
                videoUri: videoUri,
                kickoffOffsetMs: kickoffOffsetMs,
                half: half,
                homeScore: homeScore,
                opponentScore: opponentScore,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MatchesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MatchesTable,
      MatchRecord,
      $$MatchesTableFilterComposer,
      $$MatchesTableOrderingComposer,
      $$MatchesTableAnnotationComposer,
      $$MatchesTableCreateCompanionBuilder,
      $$MatchesTableUpdateCompanionBuilder,
      (MatchRecord, BaseReferences<_$AppDatabase, $MatchesTable, MatchRecord>),
      MatchRecord,
      PrefetchHooks Function()
    >;
typedef $$TagPresetsTableCreateCompanionBuilder =
    TagPresetsCompanion Function({
      Value<int> id,
      Value<String?> matchId,
      required String buttonKey,
      required int sortOrder,
      required String category,
    });
typedef $$TagPresetsTableUpdateCompanionBuilder =
    TagPresetsCompanion Function({
      Value<int> id,
      Value<String?> matchId,
      Value<String> buttonKey,
      Value<int> sortOrder,
      Value<String> category,
    });

class $$TagPresetsTableFilterComposer
    extends Composer<_$AppDatabase, $TagPresetsTable> {
  $$TagPresetsTableFilterComposer({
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

  ColumnFilters<String> get matchId => $composableBuilder(
    column: $table.matchId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get buttonKey => $composableBuilder(
    column: $table.buttonKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TagPresetsTableOrderingComposer
    extends Composer<_$AppDatabase, $TagPresetsTable> {
  $$TagPresetsTableOrderingComposer({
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

  ColumnOrderings<String> get matchId => $composableBuilder(
    column: $table.matchId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get buttonKey => $composableBuilder(
    column: $table.buttonKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TagPresetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TagPresetsTable> {
  $$TagPresetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get matchId =>
      $composableBuilder(column: $table.matchId, builder: (column) => column);

  GeneratedColumn<String> get buttonKey =>
      $composableBuilder(column: $table.buttonKey, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);
}

class $$TagPresetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TagPresetsTable,
          TagPresetRecord,
          $$TagPresetsTableFilterComposer,
          $$TagPresetsTableOrderingComposer,
          $$TagPresetsTableAnnotationComposer,
          $$TagPresetsTableCreateCompanionBuilder,
          $$TagPresetsTableUpdateCompanionBuilder,
          (
            TagPresetRecord,
            BaseReferences<_$AppDatabase, $TagPresetsTable, TagPresetRecord>,
          ),
          TagPresetRecord,
          PrefetchHooks Function()
        > {
  $$TagPresetsTableTableManager(_$AppDatabase db, $TagPresetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TagPresetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TagPresetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TagPresetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> matchId = const Value.absent(),
                Value<String> buttonKey = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<String> category = const Value.absent(),
              }) => TagPresetsCompanion(
                id: id,
                matchId: matchId,
                buttonKey: buttonKey,
                sortOrder: sortOrder,
                category: category,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> matchId = const Value.absent(),
                required String buttonKey,
                required int sortOrder,
                required String category,
              }) => TagPresetsCompanion.insert(
                id: id,
                matchId: matchId,
                buttonKey: buttonKey,
                sortOrder: sortOrder,
                category: category,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TagPresetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TagPresetsTable,
      TagPresetRecord,
      $$TagPresetsTableFilterComposer,
      $$TagPresetsTableOrderingComposer,
      $$TagPresetsTableAnnotationComposer,
      $$TagPresetsTableCreateCompanionBuilder,
      $$TagPresetsTableUpdateCompanionBuilder,
      (
        TagPresetRecord,
        BaseReferences<_$AppDatabase, $TagPresetsTable, TagPresetRecord>,
      ),
      TagPresetRecord,
      PrefetchHooks Function()
    >;
typedef $$MatchEventsTableCreateCompanionBuilder =
    MatchEventsCompanion Function({
      required String id,
      required String matchId,
      required int half,
      required int clockMs,
      Value<int?> videoMs,
      required String team,
      required String buttonKey,
      required String label,
      Value<int?> clipStartMs,
      Value<int?> clipEndMs,
      Value<double?> courtX,
      Value<double?> courtY,
      Value<bool> isStarred,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$MatchEventsTableUpdateCompanionBuilder =
    MatchEventsCompanion Function({
      Value<String> id,
      Value<String> matchId,
      Value<int> half,
      Value<int> clockMs,
      Value<int?> videoMs,
      Value<String> team,
      Value<String> buttonKey,
      Value<String> label,
      Value<int?> clipStartMs,
      Value<int?> clipEndMs,
      Value<double?> courtX,
      Value<double?> courtY,
      Value<bool> isStarred,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$MatchEventsTableFilterComposer
    extends Composer<_$AppDatabase, $MatchEventsTable> {
  $$MatchEventsTableFilterComposer({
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

  ColumnFilters<String> get matchId => $composableBuilder(
    column: $table.matchId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get half => $composableBuilder(
    column: $table.half,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get clockMs => $composableBuilder(
    column: $table.clockMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get videoMs => $composableBuilder(
    column: $table.videoMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get team => $composableBuilder(
    column: $table.team,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get buttonKey => $composableBuilder(
    column: $table.buttonKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get clipStartMs => $composableBuilder(
    column: $table.clipStartMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get clipEndMs => $composableBuilder(
    column: $table.clipEndMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get courtX => $composableBuilder(
    column: $table.courtX,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get courtY => $composableBuilder(
    column: $table.courtY,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isStarred => $composableBuilder(
    column: $table.isStarred,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MatchEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $MatchEventsTable> {
  $$MatchEventsTableOrderingComposer({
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

  ColumnOrderings<String> get matchId => $composableBuilder(
    column: $table.matchId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get half => $composableBuilder(
    column: $table.half,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get clockMs => $composableBuilder(
    column: $table.clockMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get videoMs => $composableBuilder(
    column: $table.videoMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get team => $composableBuilder(
    column: $table.team,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get buttonKey => $composableBuilder(
    column: $table.buttonKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get clipStartMs => $composableBuilder(
    column: $table.clipStartMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get clipEndMs => $composableBuilder(
    column: $table.clipEndMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get courtX => $composableBuilder(
    column: $table.courtX,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get courtY => $composableBuilder(
    column: $table.courtY,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isStarred => $composableBuilder(
    column: $table.isStarred,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MatchEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MatchEventsTable> {
  $$MatchEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get matchId =>
      $composableBuilder(column: $table.matchId, builder: (column) => column);

  GeneratedColumn<int> get half =>
      $composableBuilder(column: $table.half, builder: (column) => column);

  GeneratedColumn<int> get clockMs =>
      $composableBuilder(column: $table.clockMs, builder: (column) => column);

  GeneratedColumn<int> get videoMs =>
      $composableBuilder(column: $table.videoMs, builder: (column) => column);

  GeneratedColumn<String> get team =>
      $composableBuilder(column: $table.team, builder: (column) => column);

  GeneratedColumn<String> get buttonKey =>
      $composableBuilder(column: $table.buttonKey, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<int> get clipStartMs => $composableBuilder(
    column: $table.clipStartMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get clipEndMs =>
      $composableBuilder(column: $table.clipEndMs, builder: (column) => column);

  GeneratedColumn<double> get courtX =>
      $composableBuilder(column: $table.courtX, builder: (column) => column);

  GeneratedColumn<double> get courtY =>
      $composableBuilder(column: $table.courtY, builder: (column) => column);

  GeneratedColumn<bool> get isStarred =>
      $composableBuilder(column: $table.isStarred, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$MatchEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MatchEventsTable,
          MatchEventRecord,
          $$MatchEventsTableFilterComposer,
          $$MatchEventsTableOrderingComposer,
          $$MatchEventsTableAnnotationComposer,
          $$MatchEventsTableCreateCompanionBuilder,
          $$MatchEventsTableUpdateCompanionBuilder,
          (
            MatchEventRecord,
            BaseReferences<_$AppDatabase, $MatchEventsTable, MatchEventRecord>,
          ),
          MatchEventRecord,
          PrefetchHooks Function()
        > {
  $$MatchEventsTableTableManager(_$AppDatabase db, $MatchEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MatchEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MatchEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MatchEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> matchId = const Value.absent(),
                Value<int> half = const Value.absent(),
                Value<int> clockMs = const Value.absent(),
                Value<int?> videoMs = const Value.absent(),
                Value<String> team = const Value.absent(),
                Value<String> buttonKey = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<int?> clipStartMs = const Value.absent(),
                Value<int?> clipEndMs = const Value.absent(),
                Value<double?> courtX = const Value.absent(),
                Value<double?> courtY = const Value.absent(),
                Value<bool> isStarred = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MatchEventsCompanion(
                id: id,
                matchId: matchId,
                half: half,
                clockMs: clockMs,
                videoMs: videoMs,
                team: team,
                buttonKey: buttonKey,
                label: label,
                clipStartMs: clipStartMs,
                clipEndMs: clipEndMs,
                courtX: courtX,
                courtY: courtY,
                isStarred: isStarred,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String matchId,
                required int half,
                required int clockMs,
                Value<int?> videoMs = const Value.absent(),
                required String team,
                required String buttonKey,
                required String label,
                Value<int?> clipStartMs = const Value.absent(),
                Value<int?> clipEndMs = const Value.absent(),
                Value<double?> courtX = const Value.absent(),
                Value<double?> courtY = const Value.absent(),
                Value<bool> isStarred = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MatchEventsCompanion.insert(
                id: id,
                matchId: matchId,
                half: half,
                clockMs: clockMs,
                videoMs: videoMs,
                team: team,
                buttonKey: buttonKey,
                label: label,
                clipStartMs: clipStartMs,
                clipEndMs: clipEndMs,
                courtX: courtX,
                courtY: courtY,
                isStarred: isStarred,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MatchEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MatchEventsTable,
      MatchEventRecord,
      $$MatchEventsTableFilterComposer,
      $$MatchEventsTableOrderingComposer,
      $$MatchEventsTableAnnotationComposer,
      $$MatchEventsTableCreateCompanionBuilder,
      $$MatchEventsTableUpdateCompanionBuilder,
      (
        MatchEventRecord,
        BaseReferences<_$AppDatabase, $MatchEventsTable, MatchEventRecord>,
      ),
      MatchEventRecord,
      PrefetchHooks Function()
    >;
typedef $$EventDrawingsTableCreateCompanionBuilder =
    EventDrawingsCompanion Function({
      Value<int> id,
      required String eventId,
      required int videoMs,
      required String tool,
      required String colorHex,
      Value<double> strokeWidth,
      required String pointsJson,
      Value<DateTime> createdAt,
    });
typedef $$EventDrawingsTableUpdateCompanionBuilder =
    EventDrawingsCompanion Function({
      Value<int> id,
      Value<String> eventId,
      Value<int> videoMs,
      Value<String> tool,
      Value<String> colorHex,
      Value<double> strokeWidth,
      Value<String> pointsJson,
      Value<DateTime> createdAt,
    });

class $$EventDrawingsTableFilterComposer
    extends Composer<_$AppDatabase, $EventDrawingsTable> {
  $$EventDrawingsTableFilterComposer({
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

  ColumnFilters<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get videoMs => $composableBuilder(
    column: $table.videoMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tool => $composableBuilder(
    column: $table.tool,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get strokeWidth => $composableBuilder(
    column: $table.strokeWidth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pointsJson => $composableBuilder(
    column: $table.pointsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EventDrawingsTableOrderingComposer
    extends Composer<_$AppDatabase, $EventDrawingsTable> {
  $$EventDrawingsTableOrderingComposer({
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

  ColumnOrderings<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get videoMs => $composableBuilder(
    column: $table.videoMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tool => $composableBuilder(
    column: $table.tool,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get strokeWidth => $composableBuilder(
    column: $table.strokeWidth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pointsJson => $composableBuilder(
    column: $table.pointsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EventDrawingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $EventDrawingsTable> {
  $$EventDrawingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get eventId =>
      $composableBuilder(column: $table.eventId, builder: (column) => column);

  GeneratedColumn<int> get videoMs =>
      $composableBuilder(column: $table.videoMs, builder: (column) => column);

  GeneratedColumn<String> get tool =>
      $composableBuilder(column: $table.tool, builder: (column) => column);

  GeneratedColumn<String> get colorHex =>
      $composableBuilder(column: $table.colorHex, builder: (column) => column);

  GeneratedColumn<double> get strokeWidth => $composableBuilder(
    column: $table.strokeWidth,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pointsJson => $composableBuilder(
    column: $table.pointsJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$EventDrawingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EventDrawingsTable,
          EventDrawingRecord,
          $$EventDrawingsTableFilterComposer,
          $$EventDrawingsTableOrderingComposer,
          $$EventDrawingsTableAnnotationComposer,
          $$EventDrawingsTableCreateCompanionBuilder,
          $$EventDrawingsTableUpdateCompanionBuilder,
          (
            EventDrawingRecord,
            BaseReferences<
              _$AppDatabase,
              $EventDrawingsTable,
              EventDrawingRecord
            >,
          ),
          EventDrawingRecord,
          PrefetchHooks Function()
        > {
  $$EventDrawingsTableTableManager(_$AppDatabase db, $EventDrawingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EventDrawingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EventDrawingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EventDrawingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> eventId = const Value.absent(),
                Value<int> videoMs = const Value.absent(),
                Value<String> tool = const Value.absent(),
                Value<String> colorHex = const Value.absent(),
                Value<double> strokeWidth = const Value.absent(),
                Value<String> pointsJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => EventDrawingsCompanion(
                id: id,
                eventId: eventId,
                videoMs: videoMs,
                tool: tool,
                colorHex: colorHex,
                strokeWidth: strokeWidth,
                pointsJson: pointsJson,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String eventId,
                required int videoMs,
                required String tool,
                required String colorHex,
                Value<double> strokeWidth = const Value.absent(),
                required String pointsJson,
                Value<DateTime> createdAt = const Value.absent(),
              }) => EventDrawingsCompanion.insert(
                id: id,
                eventId: eventId,
                videoMs: videoMs,
                tool: tool,
                colorHex: colorHex,
                strokeWidth: strokeWidth,
                pointsJson: pointsJson,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EventDrawingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EventDrawingsTable,
      EventDrawingRecord,
      $$EventDrawingsTableFilterComposer,
      $$EventDrawingsTableOrderingComposer,
      $$EventDrawingsTableAnnotationComposer,
      $$EventDrawingsTableCreateCompanionBuilder,
      $$EventDrawingsTableUpdateCompanionBuilder,
      (
        EventDrawingRecord,
        BaseReferences<_$AppDatabase, $EventDrawingsTable, EventDrawingRecord>,
      ),
      EventDrawingRecord,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$MatchesTableTableManager get matches =>
      $$MatchesTableTableManager(_db, _db.matches);
  $$TagPresetsTableTableManager get tagPresets =>
      $$TagPresetsTableTableManager(_db, _db.tagPresets);
  $$MatchEventsTableTableManager get matchEvents =>
      $$MatchEventsTableTableManager(_db, _db.matchEvents);
  $$EventDrawingsTableTableManager get eventDrawings =>
      $$EventDrawingsTableTableManager(_db, _db.eventDrawings);
}
