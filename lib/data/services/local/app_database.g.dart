// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $UsersTable extends Users with TableInfo<$UsersTable, User> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsersTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _userNameMeta = const VerificationMeta(
    'userName',
  );
  @override
  late final GeneratedColumn<String> userName = GeneratedColumn<String>(
    'user_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _passwordMeta = const VerificationMeta(
    'password',
  );
  @override
  late final GeneratedColumn<String> password = GeneratedColumn<String>(
    'password',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pointsMeta = const VerificationMeta('points');
  @override
  late final GeneratedColumn<int> points = GeneratedColumn<int>(
    'points',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _avatarMeta = const VerificationMeta('avatar');
  @override
  late final GeneratedColumn<String> avatar = GeneratedColumn<String>(
    'avatar',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userName,
    email,
    password,
    note,
    points,
    avatar,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'users';
  @override
  VerificationContext validateIntegrity(
    Insertable<User> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('user_name')) {
      context.handle(
        _userNameMeta,
        userName.isAcceptableOrUnknown(data['user_name']!, _userNameMeta),
      );
    } else if (isInserting) {
      context.missing(_userNameMeta);
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    }
    if (data.containsKey('password')) {
      context.handle(
        _passwordMeta,
        password.isAcceptableOrUnknown(data['password']!, _passwordMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('points')) {
      context.handle(
        _pointsMeta,
        points.isAcceptableOrUnknown(data['points']!, _pointsMeta),
      );
    }
    if (data.containsKey('avatar')) {
      context.handle(
        _avatarMeta,
        avatar.isAcceptableOrUnknown(data['avatar']!, _avatarMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  User map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return User(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      userName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_name'],
      )!,
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      ),
      password: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}password'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      points: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}points'],
      )!,
      avatar: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar'],
      ),
    );
  }

  @override
  $UsersTable createAlias(String alias) {
    return $UsersTable(attachedDatabase, alias);
  }
}

class User extends DataClass implements Insertable<User> {
  final int id;
  final String userName;
  final String? email;
  final String? password;
  final String? note;
  final int points;
  final String? avatar;
  const User({
    required this.id,
    required this.userName,
    this.email,
    this.password,
    this.note,
    required this.points,
    this.avatar,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['user_name'] = Variable<String>(userName);
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    if (!nullToAbsent || password != null) {
      map['password'] = Variable<String>(password);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['points'] = Variable<int>(points);
    if (!nullToAbsent || avatar != null) {
      map['avatar'] = Variable<String>(avatar);
    }
    return map;
  }

  UsersCompanion toCompanion(bool nullToAbsent) {
    return UsersCompanion(
      id: Value(id),
      userName: Value(userName),
      email: email == null && nullToAbsent
          ? const Value.absent()
          : Value(email),
      password: password == null && nullToAbsent
          ? const Value.absent()
          : Value(password),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      points: Value(points),
      avatar: avatar == null && nullToAbsent
          ? const Value.absent()
          : Value(avatar),
    );
  }

  factory User.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return User(
      id: serializer.fromJson<int>(json['id']),
      userName: serializer.fromJson<String>(json['userName']),
      email: serializer.fromJson<String?>(json['email']),
      password: serializer.fromJson<String?>(json['password']),
      note: serializer.fromJson<String?>(json['note']),
      points: serializer.fromJson<int>(json['points']),
      avatar: serializer.fromJson<String?>(json['avatar']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'userName': serializer.toJson<String>(userName),
      'email': serializer.toJson<String?>(email),
      'password': serializer.toJson<String?>(password),
      'note': serializer.toJson<String?>(note),
      'points': serializer.toJson<int>(points),
      'avatar': serializer.toJson<String?>(avatar),
    };
  }

  User copyWith({
    int? id,
    String? userName,
    Value<String?> email = const Value.absent(),
    Value<String?> password = const Value.absent(),
    Value<String?> note = const Value.absent(),
    int? points,
    Value<String?> avatar = const Value.absent(),
  }) => User(
    id: id ?? this.id,
    userName: userName ?? this.userName,
    email: email.present ? email.value : this.email,
    password: password.present ? password.value : this.password,
    note: note.present ? note.value : this.note,
    points: points ?? this.points,
    avatar: avatar.present ? avatar.value : this.avatar,
  );
  User copyWithCompanion(UsersCompanion data) {
    return User(
      id: data.id.present ? data.id.value : this.id,
      userName: data.userName.present ? data.userName.value : this.userName,
      email: data.email.present ? data.email.value : this.email,
      password: data.password.present ? data.password.value : this.password,
      note: data.note.present ? data.note.value : this.note,
      points: data.points.present ? data.points.value : this.points,
      avatar: data.avatar.present ? data.avatar.value : this.avatar,
    );
  }

  @override
  String toString() {
    return (StringBuffer('User(')
          ..write('id: $id, ')
          ..write('userName: $userName, ')
          ..write('email: $email, ')
          ..write('password: $password, ')
          ..write('note: $note, ')
          ..write('points: $points, ')
          ..write('avatar: $avatar')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, userName, email, password, note, points, avatar);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is User &&
          other.id == this.id &&
          other.userName == this.userName &&
          other.email == this.email &&
          other.password == this.password &&
          other.note == this.note &&
          other.points == this.points &&
          other.avatar == this.avatar);
}

class UsersCompanion extends UpdateCompanion<User> {
  final Value<int> id;
  final Value<String> userName;
  final Value<String?> email;
  final Value<String?> password;
  final Value<String?> note;
  final Value<int> points;
  final Value<String?> avatar;
  const UsersCompanion({
    this.id = const Value.absent(),
    this.userName = const Value.absent(),
    this.email = const Value.absent(),
    this.password = const Value.absent(),
    this.note = const Value.absent(),
    this.points = const Value.absent(),
    this.avatar = const Value.absent(),
  });
  UsersCompanion.insert({
    this.id = const Value.absent(),
    required String userName,
    this.email = const Value.absent(),
    this.password = const Value.absent(),
    this.note = const Value.absent(),
    this.points = const Value.absent(),
    this.avatar = const Value.absent(),
  }) : userName = Value(userName);
  static Insertable<User> custom({
    Expression<int>? id,
    Expression<String>? userName,
    Expression<String>? email,
    Expression<String>? password,
    Expression<String>? note,
    Expression<int>? points,
    Expression<String>? avatar,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userName != null) 'user_name': userName,
      if (email != null) 'email': email,
      if (password != null) 'password': password,
      if (note != null) 'note': note,
      if (points != null) 'points': points,
      if (avatar != null) 'avatar': avatar,
    });
  }

  UsersCompanion copyWith({
    Value<int>? id,
    Value<String>? userName,
    Value<String?>? email,
    Value<String?>? password,
    Value<String?>? note,
    Value<int>? points,
    Value<String?>? avatar,
  }) {
    return UsersCompanion(
      id: id ?? this.id,
      userName: userName ?? this.userName,
      email: email ?? this.email,
      password: password ?? this.password,
      note: note ?? this.note,
      points: points ?? this.points,
      avatar: avatar ?? this.avatar,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (userName.present) {
      map['user_name'] = Variable<String>(userName.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (password.present) {
      map['password'] = Variable<String>(password.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (points.present) {
      map['points'] = Variable<int>(points.value);
    }
    if (avatar.present) {
      map['avatar'] = Variable<String>(avatar.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsersCompanion(')
          ..write('id: $id, ')
          ..write('userName: $userName, ')
          ..write('email: $email, ')
          ..write('password: $password, ')
          ..write('note: $note, ')
          ..write('points: $points, ')
          ..write('avatar: $avatar')
          ..write(')'))
        .toString();
  }
}

class $BirdsTable extends Birds with TableInfo<$BirdsTable, Bird> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BirdsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _birdNameMeta = const VerificationMeta(
    'birdName',
  );
  @override
  late final GeneratedColumn<String> birdName = GeneratedColumn<String>(
    'bird_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latinBirdNameMeta = const VerificationMeta(
    'latinBirdName',
  );
  @override
  late final GeneratedColumn<String> latinBirdName = GeneratedColumn<String>(
    'latin_bird_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mediaMeta = const VerificationMeta('media');
  @override
  late final GeneratedColumn<String> media = GeneratedColumn<String>(
    'media',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _funfactMeta = const VerificationMeta(
    'funfact',
  );
  @override
  late final GeneratedColumn<String> funfact = GeneratedColumn<String>(
    'funfact',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rarityMeta = const VerificationMeta('rarity');
  @override
  late final GeneratedColumn<String> rarity = GeneratedColumn<String>(
    'rarity',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _habitatMeta = const VerificationMeta(
    'habitat',
  );
  @override
  late final GeneratedColumn<String> habitat = GeneratedColumn<String>(
    'habitat',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    birdName,
    latinBirdName,
    media,
    funfact,
    rarity,
    habitat,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'birds';
  @override
  VerificationContext validateIntegrity(
    Insertable<Bird> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('bird_name')) {
      context.handle(
        _birdNameMeta,
        birdName.isAcceptableOrUnknown(data['bird_name']!, _birdNameMeta),
      );
    } else if (isInserting) {
      context.missing(_birdNameMeta);
    }
    if (data.containsKey('latin_bird_name')) {
      context.handle(
        _latinBirdNameMeta,
        latinBirdName.isAcceptableOrUnknown(
          data['latin_bird_name']!,
          _latinBirdNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_latinBirdNameMeta);
    }
    if (data.containsKey('media')) {
      context.handle(
        _mediaMeta,
        media.isAcceptableOrUnknown(data['media']!, _mediaMeta),
      );
    }
    if (data.containsKey('funfact')) {
      context.handle(
        _funfactMeta,
        funfact.isAcceptableOrUnknown(data['funfact']!, _funfactMeta),
      );
    }
    if (data.containsKey('rarity')) {
      context.handle(
        _rarityMeta,
        rarity.isAcceptableOrUnknown(data['rarity']!, _rarityMeta),
      );
    }
    if (data.containsKey('habitat')) {
      context.handle(
        _habitatMeta,
        habitat.isAcceptableOrUnknown(data['habitat']!, _habitatMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Bird map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Bird(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      birdName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bird_name'],
      )!,
      latinBirdName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}latin_bird_name'],
      )!,
      media: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media'],
      ),
      funfact: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}funfact'],
      ),
      rarity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rarity'],
      ),
      habitat: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}habitat'],
      ),
    );
  }

  @override
  $BirdsTable createAlias(String alias) {
    return $BirdsTable(attachedDatabase, alias);
  }
}

class Bird extends DataClass implements Insertable<Bird> {
  final int id;
  final String birdName;
  final String latinBirdName;
  final String? media;
  final String? funfact;
  final String? rarity;
  final String? habitat;
  const Bird({
    required this.id,
    required this.birdName,
    required this.latinBirdName,
    this.media,
    this.funfact,
    this.rarity,
    this.habitat,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['bird_name'] = Variable<String>(birdName);
    map['latin_bird_name'] = Variable<String>(latinBirdName);
    if (!nullToAbsent || media != null) {
      map['media'] = Variable<String>(media);
    }
    if (!nullToAbsent || funfact != null) {
      map['funfact'] = Variable<String>(funfact);
    }
    if (!nullToAbsent || rarity != null) {
      map['rarity'] = Variable<String>(rarity);
    }
    if (!nullToAbsent || habitat != null) {
      map['habitat'] = Variable<String>(habitat);
    }
    return map;
  }

  BirdsCompanion toCompanion(bool nullToAbsent) {
    return BirdsCompanion(
      id: Value(id),
      birdName: Value(birdName),
      latinBirdName: Value(latinBirdName),
      media: media == null && nullToAbsent
          ? const Value.absent()
          : Value(media),
      funfact: funfact == null && nullToAbsent
          ? const Value.absent()
          : Value(funfact),
      rarity: rarity == null && nullToAbsent
          ? const Value.absent()
          : Value(rarity),
      habitat: habitat == null && nullToAbsent
          ? const Value.absent()
          : Value(habitat),
    );
  }

  factory Bird.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Bird(
      id: serializer.fromJson<int>(json['id']),
      birdName: serializer.fromJson<String>(json['birdName']),
      latinBirdName: serializer.fromJson<String>(json['latinBirdName']),
      media: serializer.fromJson<String?>(json['media']),
      funfact: serializer.fromJson<String?>(json['funfact']),
      rarity: serializer.fromJson<String?>(json['rarity']),
      habitat: serializer.fromJson<String?>(json['habitat']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'birdName': serializer.toJson<String>(birdName),
      'latinBirdName': serializer.toJson<String>(latinBirdName),
      'media': serializer.toJson<String?>(media),
      'funfact': serializer.toJson<String?>(funfact),
      'rarity': serializer.toJson<String?>(rarity),
      'habitat': serializer.toJson<String?>(habitat),
    };
  }

  Bird copyWith({
    int? id,
    String? birdName,
    String? latinBirdName,
    Value<String?> media = const Value.absent(),
    Value<String?> funfact = const Value.absent(),
    Value<String?> rarity = const Value.absent(),
    Value<String?> habitat = const Value.absent(),
  }) => Bird(
    id: id ?? this.id,
    birdName: birdName ?? this.birdName,
    latinBirdName: latinBirdName ?? this.latinBirdName,
    media: media.present ? media.value : this.media,
    funfact: funfact.present ? funfact.value : this.funfact,
    rarity: rarity.present ? rarity.value : this.rarity,
    habitat: habitat.present ? habitat.value : this.habitat,
  );
  Bird copyWithCompanion(BirdsCompanion data) {
    return Bird(
      id: data.id.present ? data.id.value : this.id,
      birdName: data.birdName.present ? data.birdName.value : this.birdName,
      latinBirdName: data.latinBirdName.present
          ? data.latinBirdName.value
          : this.latinBirdName,
      media: data.media.present ? data.media.value : this.media,
      funfact: data.funfact.present ? data.funfact.value : this.funfact,
      rarity: data.rarity.present ? data.rarity.value : this.rarity,
      habitat: data.habitat.present ? data.habitat.value : this.habitat,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Bird(')
          ..write('id: $id, ')
          ..write('birdName: $birdName, ')
          ..write('latinBirdName: $latinBirdName, ')
          ..write('media: $media, ')
          ..write('funfact: $funfact, ')
          ..write('rarity: $rarity, ')
          ..write('habitat: $habitat')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, birdName, latinBirdName, media, funfact, rarity, habitat);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Bird &&
          other.id == this.id &&
          other.birdName == this.birdName &&
          other.latinBirdName == this.latinBirdName &&
          other.media == this.media &&
          other.funfact == this.funfact &&
          other.rarity == this.rarity &&
          other.habitat == this.habitat);
}

class BirdsCompanion extends UpdateCompanion<Bird> {
  final Value<int> id;
  final Value<String> birdName;
  final Value<String> latinBirdName;
  final Value<String?> media;
  final Value<String?> funfact;
  final Value<String?> rarity;
  final Value<String?> habitat;
  const BirdsCompanion({
    this.id = const Value.absent(),
    this.birdName = const Value.absent(),
    this.latinBirdName = const Value.absent(),
    this.media = const Value.absent(),
    this.funfact = const Value.absent(),
    this.rarity = const Value.absent(),
    this.habitat = const Value.absent(),
  });
  BirdsCompanion.insert({
    this.id = const Value.absent(),
    required String birdName,
    required String latinBirdName,
    this.media = const Value.absent(),
    this.funfact = const Value.absent(),
    this.rarity = const Value.absent(),
    this.habitat = const Value.absent(),
  }) : birdName = Value(birdName),
       latinBirdName = Value(latinBirdName);
  static Insertable<Bird> custom({
    Expression<int>? id,
    Expression<String>? birdName,
    Expression<String>? latinBirdName,
    Expression<String>? media,
    Expression<String>? funfact,
    Expression<String>? rarity,
    Expression<String>? habitat,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (birdName != null) 'bird_name': birdName,
      if (latinBirdName != null) 'latin_bird_name': latinBirdName,
      if (media != null) 'media': media,
      if (funfact != null) 'funfact': funfact,
      if (rarity != null) 'rarity': rarity,
      if (habitat != null) 'habitat': habitat,
    });
  }

  BirdsCompanion copyWith({
    Value<int>? id,
    Value<String>? birdName,
    Value<String>? latinBirdName,
    Value<String?>? media,
    Value<String?>? funfact,
    Value<String?>? rarity,
    Value<String?>? habitat,
  }) {
    return BirdsCompanion(
      id: id ?? this.id,
      birdName: birdName ?? this.birdName,
      latinBirdName: latinBirdName ?? this.latinBirdName,
      media: media ?? this.media,
      funfact: funfact ?? this.funfact,
      rarity: rarity ?? this.rarity,
      habitat: habitat ?? this.habitat,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (birdName.present) {
      map['bird_name'] = Variable<String>(birdName.value);
    }
    if (latinBirdName.present) {
      map['latin_bird_name'] = Variable<String>(latinBirdName.value);
    }
    if (media.present) {
      map['media'] = Variable<String>(media.value);
    }
    if (funfact.present) {
      map['funfact'] = Variable<String>(funfact.value);
    }
    if (rarity.present) {
      map['rarity'] = Variable<String>(rarity.value);
    }
    if (habitat.present) {
      map['habitat'] = Variable<String>(habitat.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BirdsCompanion(')
          ..write('id: $id, ')
          ..write('birdName: $birdName, ')
          ..write('latinBirdName: $latinBirdName, ')
          ..write('media: $media, ')
          ..write('funfact: $funfact, ')
          ..write('rarity: $rarity, ')
          ..write('habitat: $habitat')
          ..write(')'))
        .toString();
  }
}

class $ObservationsTable extends Observations
    with TableInfo<$ObservationsTable, Observation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ObservationsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _birdIdMeta = const VerificationMeta('birdId');
  @override
  late final GeneratedColumn<int> birdId = GeneratedColumn<int>(
    'bird_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES birds (id)',
    ),
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<int> userId = GeneratedColumn<int>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES users (id)',
    ),
  );
  static const VerificationMeta _birdNameMeta = const VerificationMeta(
    'birdName',
  );
  @override
  late final GeneratedColumn<String> birdName = GeneratedColumn<String>(
    'bird_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latinBirdNameMeta = const VerificationMeta(
    'latinBirdName',
  );
  @override
  late final GeneratedColumn<String> latinBirdName = GeneratedColumn<String>(
    'latin_bird_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mediaMeta = const VerificationMeta('media');
  @override
  late final GeneratedColumn<String> media = GeneratedColumn<String>(
    'media',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mediaAudioMeta = const VerificationMeta(
    'mediaAudio',
  );
  @override
  late final GeneratedColumn<String> mediaAudio = GeneratedColumn<String>(
    'media_audio',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hourMeta = const VerificationMeta('hour');
  @override
  late final GeneratedColumn<DateTime> hour = GeneratedColumn<DateTime>(
    'hour',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _coordinateMeta = const VerificationMeta(
    'coordinate',
  );
  @override
  late final GeneratedColumn<String> coordinate = GeneratedColumn<String>(
    'coordinate',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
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
  static const VerificationMeta _sizeMeta = const VerificationMeta('size');
  @override
  late final GeneratedColumn<String> size = GeneratedColumn<String>(
    'size',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _genderMeta = const VerificationMeta('gender');
  @override
  late final GeneratedColumn<String> gender = GeneratedColumn<String>(
    'gender',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _localisationConfidentialityMeta =
      const VerificationMeta('localisationConfidentiality');
  @override
  late final GeneratedColumn<bool> localisationConfidentiality =
      GeneratedColumn<bool>(
        'localisation_confidentiality',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("localisation_confidentiality" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _photoConfidentialityMeta =
      const VerificationMeta('photoConfidentiality');
  @override
  late final GeneratedColumn<bool> photoConfidentiality = GeneratedColumn<bool>(
    'photo_confidentiality',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("photo_confidentiality" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _clientIdMeta = const VerificationMeta(
    'clientId',
  );
  @override
  late final GeneratedColumn<String> clientId = GeneratedColumn<String>(
    'client_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _remoteIdMeta = const VerificationMeta(
    'remoteId',
  );
  @override
  late final GeneratedColumn<int> remoteId = GeneratedColumn<int>(
    'remote_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isSyncedMeta = const VerificationMeta(
    'isSynced',
  );
  @override
  late final GeneratedColumn<bool> isSynced = GeneratedColumn<bool>(
    'is_synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    birdId,
    userId,
    birdName,
    latinBirdName,
    media,
    mediaAudio,
    note,
    date,
    hour,
    coordinate,
    latitude,
    longitude,
    size,
    gender,
    localisationConfidentiality,
    photoConfidentiality,
    clientId,
    remoteId,
    isSynced,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'observations';
  @override
  VerificationContext validateIntegrity(
    Insertable<Observation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('bird_id')) {
      context.handle(
        _birdIdMeta,
        birdId.isAcceptableOrUnknown(data['bird_id']!, _birdIdMeta),
      );
    } else if (isInserting) {
      context.missing(_birdIdMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('bird_name')) {
      context.handle(
        _birdNameMeta,
        birdName.isAcceptableOrUnknown(data['bird_name']!, _birdNameMeta),
      );
    } else if (isInserting) {
      context.missing(_birdNameMeta);
    }
    if (data.containsKey('latin_bird_name')) {
      context.handle(
        _latinBirdNameMeta,
        latinBirdName.isAcceptableOrUnknown(
          data['latin_bird_name']!,
          _latinBirdNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_latinBirdNameMeta);
    }
    if (data.containsKey('media')) {
      context.handle(
        _mediaMeta,
        media.isAcceptableOrUnknown(data['media']!, _mediaMeta),
      );
    }
    if (data.containsKey('media_audio')) {
      context.handle(
        _mediaAudioMeta,
        mediaAudio.isAcceptableOrUnknown(data['media_audio']!, _mediaAudioMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('hour')) {
      context.handle(
        _hourMeta,
        hour.isAcceptableOrUnknown(data['hour']!, _hourMeta),
      );
    } else if (isInserting) {
      context.missing(_hourMeta);
    }
    if (data.containsKey('coordinate')) {
      context.handle(
        _coordinateMeta,
        coordinate.isAcceptableOrUnknown(data['coordinate']!, _coordinateMeta),
      );
    } else if (isInserting) {
      context.missing(_coordinateMeta);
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
    if (data.containsKey('size')) {
      context.handle(
        _sizeMeta,
        size.isAcceptableOrUnknown(data['size']!, _sizeMeta),
      );
    }
    if (data.containsKey('gender')) {
      context.handle(
        _genderMeta,
        gender.isAcceptableOrUnknown(data['gender']!, _genderMeta),
      );
    }
    if (data.containsKey('localisation_confidentiality')) {
      context.handle(
        _localisationConfidentialityMeta,
        localisationConfidentiality.isAcceptableOrUnknown(
          data['localisation_confidentiality']!,
          _localisationConfidentialityMeta,
        ),
      );
    }
    if (data.containsKey('photo_confidentiality')) {
      context.handle(
        _photoConfidentialityMeta,
        photoConfidentiality.isAcceptableOrUnknown(
          data['photo_confidentiality']!,
          _photoConfidentialityMeta,
        ),
      );
    }
    if (data.containsKey('client_id')) {
      context.handle(
        _clientIdMeta,
        clientId.isAcceptableOrUnknown(data['client_id']!, _clientIdMeta),
      );
    }
    if (data.containsKey('remote_id')) {
      context.handle(
        _remoteIdMeta,
        remoteId.isAcceptableOrUnknown(data['remote_id']!, _remoteIdMeta),
      );
    }
    if (data.containsKey('is_synced')) {
      context.handle(
        _isSyncedMeta,
        isSynced.isAcceptableOrUnknown(data['is_synced']!, _isSyncedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Observation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Observation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      birdId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bird_id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}user_id'],
      )!,
      birdName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bird_name'],
      )!,
      latinBirdName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}latin_bird_name'],
      )!,
      media: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media'],
      ),
      mediaAudio: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_audio'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      hour: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}hour'],
      )!,
      coordinate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}coordinate'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      ),
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      ),
      size: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}size'],
      ),
      gender: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gender'],
      ),
      localisationConfidentiality: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}localisation_confidentiality'],
      )!,
      photoConfidentiality: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}photo_confidentiality'],
      )!,
      clientId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}client_id'],
      ),
      remoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}remote_id'],
      ),
      isSynced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_synced'],
      )!,
    );
  }

  @override
  $ObservationsTable createAlias(String alias) {
    return $ObservationsTable(attachedDatabase, alias);
  }
}

class Observation extends DataClass implements Insertable<Observation> {
  final int id;
  final int birdId;
  final int userId;
  final String birdName;
  final String latinBirdName;
  final String? media;
  final String? mediaAudio;
  final String? note;
  final DateTime date;
  final DateTime hour;
  final String coordinate;
  final double? latitude;
  final double? longitude;
  final String? size;
  final String? gender;
  final bool localisationConfidentiality;
  final bool photoConfidentiality;
  final String? clientId;
  final int? remoteId;
  final bool isSynced;
  const Observation({
    required this.id,
    required this.birdId,
    required this.userId,
    required this.birdName,
    required this.latinBirdName,
    this.media,
    this.mediaAudio,
    this.note,
    required this.date,
    required this.hour,
    required this.coordinate,
    this.latitude,
    this.longitude,
    this.size,
    this.gender,
    required this.localisationConfidentiality,
    required this.photoConfidentiality,
    this.clientId,
    this.remoteId,
    required this.isSynced,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['bird_id'] = Variable<int>(birdId);
    map['user_id'] = Variable<int>(userId);
    map['bird_name'] = Variable<String>(birdName);
    map['latin_bird_name'] = Variable<String>(latinBirdName);
    if (!nullToAbsent || media != null) {
      map['media'] = Variable<String>(media);
    }
    if (!nullToAbsent || mediaAudio != null) {
      map['media_audio'] = Variable<String>(mediaAudio);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['date'] = Variable<DateTime>(date);
    map['hour'] = Variable<DateTime>(hour);
    map['coordinate'] = Variable<String>(coordinate);
    if (!nullToAbsent || latitude != null) {
      map['latitude'] = Variable<double>(latitude);
    }
    if (!nullToAbsent || longitude != null) {
      map['longitude'] = Variable<double>(longitude);
    }
    if (!nullToAbsent || size != null) {
      map['size'] = Variable<String>(size);
    }
    if (!nullToAbsent || gender != null) {
      map['gender'] = Variable<String>(gender);
    }
    map['localisation_confidentiality'] = Variable<bool>(
      localisationConfidentiality,
    );
    map['photo_confidentiality'] = Variable<bool>(photoConfidentiality);
    if (!nullToAbsent || clientId != null) {
      map['client_id'] = Variable<String>(clientId);
    }
    if (!nullToAbsent || remoteId != null) {
      map['remote_id'] = Variable<int>(remoteId);
    }
    map['is_synced'] = Variable<bool>(isSynced);
    return map;
  }

  ObservationsCompanion toCompanion(bool nullToAbsent) {
    return ObservationsCompanion(
      id: Value(id),
      birdId: Value(birdId),
      userId: Value(userId),
      birdName: Value(birdName),
      latinBirdName: Value(latinBirdName),
      media: media == null && nullToAbsent
          ? const Value.absent()
          : Value(media),
      mediaAudio: mediaAudio == null && nullToAbsent
          ? const Value.absent()
          : Value(mediaAudio),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      date: Value(date),
      hour: Value(hour),
      coordinate: Value(coordinate),
      latitude: latitude == null && nullToAbsent
          ? const Value.absent()
          : Value(latitude),
      longitude: longitude == null && nullToAbsent
          ? const Value.absent()
          : Value(longitude),
      size: size == null && nullToAbsent ? const Value.absent() : Value(size),
      gender: gender == null && nullToAbsent
          ? const Value.absent()
          : Value(gender),
      localisationConfidentiality: Value(localisationConfidentiality),
      photoConfidentiality: Value(photoConfidentiality),
      clientId: clientId == null && nullToAbsent
          ? const Value.absent()
          : Value(clientId),
      remoteId: remoteId == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteId),
      isSynced: Value(isSynced),
    );
  }

  factory Observation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Observation(
      id: serializer.fromJson<int>(json['id']),
      birdId: serializer.fromJson<int>(json['birdId']),
      userId: serializer.fromJson<int>(json['userId']),
      birdName: serializer.fromJson<String>(json['birdName']),
      latinBirdName: serializer.fromJson<String>(json['latinBirdName']),
      media: serializer.fromJson<String?>(json['media']),
      mediaAudio: serializer.fromJson<String?>(json['mediaAudio']),
      note: serializer.fromJson<String?>(json['note']),
      date: serializer.fromJson<DateTime>(json['date']),
      hour: serializer.fromJson<DateTime>(json['hour']),
      coordinate: serializer.fromJson<String>(json['coordinate']),
      latitude: serializer.fromJson<double?>(json['latitude']),
      longitude: serializer.fromJson<double?>(json['longitude']),
      size: serializer.fromJson<String?>(json['size']),
      gender: serializer.fromJson<String?>(json['gender']),
      localisationConfidentiality: serializer.fromJson<bool>(
        json['localisationConfidentiality'],
      ),
      photoConfidentiality: serializer.fromJson<bool>(
        json['photoConfidentiality'],
      ),
      clientId: serializer.fromJson<String?>(json['clientId']),
      remoteId: serializer.fromJson<int?>(json['remoteId']),
      isSynced: serializer.fromJson<bool>(json['isSynced']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'birdId': serializer.toJson<int>(birdId),
      'userId': serializer.toJson<int>(userId),
      'birdName': serializer.toJson<String>(birdName),
      'latinBirdName': serializer.toJson<String>(latinBirdName),
      'media': serializer.toJson<String?>(media),
      'mediaAudio': serializer.toJson<String?>(mediaAudio),
      'note': serializer.toJson<String?>(note),
      'date': serializer.toJson<DateTime>(date),
      'hour': serializer.toJson<DateTime>(hour),
      'coordinate': serializer.toJson<String>(coordinate),
      'latitude': serializer.toJson<double?>(latitude),
      'longitude': serializer.toJson<double?>(longitude),
      'size': serializer.toJson<String?>(size),
      'gender': serializer.toJson<String?>(gender),
      'localisationConfidentiality': serializer.toJson<bool>(
        localisationConfidentiality,
      ),
      'photoConfidentiality': serializer.toJson<bool>(photoConfidentiality),
      'clientId': serializer.toJson<String?>(clientId),
      'remoteId': serializer.toJson<int?>(remoteId),
      'isSynced': serializer.toJson<bool>(isSynced),
    };
  }

  Observation copyWith({
    int? id,
    int? birdId,
    int? userId,
    String? birdName,
    String? latinBirdName,
    Value<String?> media = const Value.absent(),
    Value<String?> mediaAudio = const Value.absent(),
    Value<String?> note = const Value.absent(),
    DateTime? date,
    DateTime? hour,
    String? coordinate,
    Value<double?> latitude = const Value.absent(),
    Value<double?> longitude = const Value.absent(),
    Value<String?> size = const Value.absent(),
    Value<String?> gender = const Value.absent(),
    bool? localisationConfidentiality,
    bool? photoConfidentiality,
    Value<String?> clientId = const Value.absent(),
    Value<int?> remoteId = const Value.absent(),
    bool? isSynced,
  }) => Observation(
    id: id ?? this.id,
    birdId: birdId ?? this.birdId,
    userId: userId ?? this.userId,
    birdName: birdName ?? this.birdName,
    latinBirdName: latinBirdName ?? this.latinBirdName,
    media: media.present ? media.value : this.media,
    mediaAudio: mediaAudio.present ? mediaAudio.value : this.mediaAudio,
    note: note.present ? note.value : this.note,
    date: date ?? this.date,
    hour: hour ?? this.hour,
    coordinate: coordinate ?? this.coordinate,
    latitude: latitude.present ? latitude.value : this.latitude,
    longitude: longitude.present ? longitude.value : this.longitude,
    size: size.present ? size.value : this.size,
    gender: gender.present ? gender.value : this.gender,
    localisationConfidentiality:
        localisationConfidentiality ?? this.localisationConfidentiality,
    photoConfidentiality: photoConfidentiality ?? this.photoConfidentiality,
    clientId: clientId.present ? clientId.value : this.clientId,
    remoteId: remoteId.present ? remoteId.value : this.remoteId,
    isSynced: isSynced ?? this.isSynced,
  );
  Observation copyWithCompanion(ObservationsCompanion data) {
    return Observation(
      id: data.id.present ? data.id.value : this.id,
      birdId: data.birdId.present ? data.birdId.value : this.birdId,
      userId: data.userId.present ? data.userId.value : this.userId,
      birdName: data.birdName.present ? data.birdName.value : this.birdName,
      latinBirdName: data.latinBirdName.present
          ? data.latinBirdName.value
          : this.latinBirdName,
      media: data.media.present ? data.media.value : this.media,
      mediaAudio: data.mediaAudio.present
          ? data.mediaAudio.value
          : this.mediaAudio,
      note: data.note.present ? data.note.value : this.note,
      date: data.date.present ? data.date.value : this.date,
      hour: data.hour.present ? data.hour.value : this.hour,
      coordinate: data.coordinate.present
          ? data.coordinate.value
          : this.coordinate,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      size: data.size.present ? data.size.value : this.size,
      gender: data.gender.present ? data.gender.value : this.gender,
      localisationConfidentiality: data.localisationConfidentiality.present
          ? data.localisationConfidentiality.value
          : this.localisationConfidentiality,
      photoConfidentiality: data.photoConfidentiality.present
          ? data.photoConfidentiality.value
          : this.photoConfidentiality,
      clientId: data.clientId.present ? data.clientId.value : this.clientId,
      remoteId: data.remoteId.present ? data.remoteId.value : this.remoteId,
      isSynced: data.isSynced.present ? data.isSynced.value : this.isSynced,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Observation(')
          ..write('id: $id, ')
          ..write('birdId: $birdId, ')
          ..write('userId: $userId, ')
          ..write('birdName: $birdName, ')
          ..write('latinBirdName: $latinBirdName, ')
          ..write('media: $media, ')
          ..write('mediaAudio: $mediaAudio, ')
          ..write('note: $note, ')
          ..write('date: $date, ')
          ..write('hour: $hour, ')
          ..write('coordinate: $coordinate, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('size: $size, ')
          ..write('gender: $gender, ')
          ..write('localisationConfidentiality: $localisationConfidentiality, ')
          ..write('photoConfidentiality: $photoConfidentiality, ')
          ..write('clientId: $clientId, ')
          ..write('remoteId: $remoteId, ')
          ..write('isSynced: $isSynced')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    birdId,
    userId,
    birdName,
    latinBirdName,
    media,
    mediaAudio,
    note,
    date,
    hour,
    coordinate,
    latitude,
    longitude,
    size,
    gender,
    localisationConfidentiality,
    photoConfidentiality,
    clientId,
    remoteId,
    isSynced,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Observation &&
          other.id == this.id &&
          other.birdId == this.birdId &&
          other.userId == this.userId &&
          other.birdName == this.birdName &&
          other.latinBirdName == this.latinBirdName &&
          other.media == this.media &&
          other.mediaAudio == this.mediaAudio &&
          other.note == this.note &&
          other.date == this.date &&
          other.hour == this.hour &&
          other.coordinate == this.coordinate &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.size == this.size &&
          other.gender == this.gender &&
          other.localisationConfidentiality ==
              this.localisationConfidentiality &&
          other.photoConfidentiality == this.photoConfidentiality &&
          other.clientId == this.clientId &&
          other.remoteId == this.remoteId &&
          other.isSynced == this.isSynced);
}

class ObservationsCompanion extends UpdateCompanion<Observation> {
  final Value<int> id;
  final Value<int> birdId;
  final Value<int> userId;
  final Value<String> birdName;
  final Value<String> latinBirdName;
  final Value<String?> media;
  final Value<String?> mediaAudio;
  final Value<String?> note;
  final Value<DateTime> date;
  final Value<DateTime> hour;
  final Value<String> coordinate;
  final Value<double?> latitude;
  final Value<double?> longitude;
  final Value<String?> size;
  final Value<String?> gender;
  final Value<bool> localisationConfidentiality;
  final Value<bool> photoConfidentiality;
  final Value<String?> clientId;
  final Value<int?> remoteId;
  final Value<bool> isSynced;
  const ObservationsCompanion({
    this.id = const Value.absent(),
    this.birdId = const Value.absent(),
    this.userId = const Value.absent(),
    this.birdName = const Value.absent(),
    this.latinBirdName = const Value.absent(),
    this.media = const Value.absent(),
    this.mediaAudio = const Value.absent(),
    this.note = const Value.absent(),
    this.date = const Value.absent(),
    this.hour = const Value.absent(),
    this.coordinate = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.size = const Value.absent(),
    this.gender = const Value.absent(),
    this.localisationConfidentiality = const Value.absent(),
    this.photoConfidentiality = const Value.absent(),
    this.clientId = const Value.absent(),
    this.remoteId = const Value.absent(),
    this.isSynced = const Value.absent(),
  });
  ObservationsCompanion.insert({
    this.id = const Value.absent(),
    required int birdId,
    required int userId,
    required String birdName,
    required String latinBirdName,
    this.media = const Value.absent(),
    this.mediaAudio = const Value.absent(),
    this.note = const Value.absent(),
    required DateTime date,
    required DateTime hour,
    required String coordinate,
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.size = const Value.absent(),
    this.gender = const Value.absent(),
    this.localisationConfidentiality = const Value.absent(),
    this.photoConfidentiality = const Value.absent(),
    this.clientId = const Value.absent(),
    this.remoteId = const Value.absent(),
    this.isSynced = const Value.absent(),
  }) : birdId = Value(birdId),
       userId = Value(userId),
       birdName = Value(birdName),
       latinBirdName = Value(latinBirdName),
       date = Value(date),
       hour = Value(hour),
       coordinate = Value(coordinate);
  static Insertable<Observation> custom({
    Expression<int>? id,
    Expression<int>? birdId,
    Expression<int>? userId,
    Expression<String>? birdName,
    Expression<String>? latinBirdName,
    Expression<String>? media,
    Expression<String>? mediaAudio,
    Expression<String>? note,
    Expression<DateTime>? date,
    Expression<DateTime>? hour,
    Expression<String>? coordinate,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<String>? size,
    Expression<String>? gender,
    Expression<bool>? localisationConfidentiality,
    Expression<bool>? photoConfidentiality,
    Expression<String>? clientId,
    Expression<int>? remoteId,
    Expression<bool>? isSynced,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (birdId != null) 'bird_id': birdId,
      if (userId != null) 'user_id': userId,
      if (birdName != null) 'bird_name': birdName,
      if (latinBirdName != null) 'latin_bird_name': latinBirdName,
      if (media != null) 'media': media,
      if (mediaAudio != null) 'media_audio': mediaAudio,
      if (note != null) 'note': note,
      if (date != null) 'date': date,
      if (hour != null) 'hour': hour,
      if (coordinate != null) 'coordinate': coordinate,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (size != null) 'size': size,
      if (gender != null) 'gender': gender,
      if (localisationConfidentiality != null)
        'localisation_confidentiality': localisationConfidentiality,
      if (photoConfidentiality != null)
        'photo_confidentiality': photoConfidentiality,
      if (clientId != null) 'client_id': clientId,
      if (remoteId != null) 'remote_id': remoteId,
      if (isSynced != null) 'is_synced': isSynced,
    });
  }

  ObservationsCompanion copyWith({
    Value<int>? id,
    Value<int>? birdId,
    Value<int>? userId,
    Value<String>? birdName,
    Value<String>? latinBirdName,
    Value<String?>? media,
    Value<String?>? mediaAudio,
    Value<String?>? note,
    Value<DateTime>? date,
    Value<DateTime>? hour,
    Value<String>? coordinate,
    Value<double?>? latitude,
    Value<double?>? longitude,
    Value<String?>? size,
    Value<String?>? gender,
    Value<bool>? localisationConfidentiality,
    Value<bool>? photoConfidentiality,
    Value<String?>? clientId,
    Value<int?>? remoteId,
    Value<bool>? isSynced,
  }) {
    return ObservationsCompanion(
      id: id ?? this.id,
      birdId: birdId ?? this.birdId,
      userId: userId ?? this.userId,
      birdName: birdName ?? this.birdName,
      latinBirdName: latinBirdName ?? this.latinBirdName,
      media: media ?? this.media,
      mediaAudio: mediaAudio ?? this.mediaAudio,
      note: note ?? this.note,
      date: date ?? this.date,
      hour: hour ?? this.hour,
      coordinate: coordinate ?? this.coordinate,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      size: size ?? this.size,
      gender: gender ?? this.gender,
      localisationConfidentiality:
          localisationConfidentiality ?? this.localisationConfidentiality,
      photoConfidentiality: photoConfidentiality ?? this.photoConfidentiality,
      clientId: clientId ?? this.clientId,
      remoteId: remoteId ?? this.remoteId,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (birdId.present) {
      map['bird_id'] = Variable<int>(birdId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<int>(userId.value);
    }
    if (birdName.present) {
      map['bird_name'] = Variable<String>(birdName.value);
    }
    if (latinBirdName.present) {
      map['latin_bird_name'] = Variable<String>(latinBirdName.value);
    }
    if (media.present) {
      map['media'] = Variable<String>(media.value);
    }
    if (mediaAudio.present) {
      map['media_audio'] = Variable<String>(mediaAudio.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (hour.present) {
      map['hour'] = Variable<DateTime>(hour.value);
    }
    if (coordinate.present) {
      map['coordinate'] = Variable<String>(coordinate.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (size.present) {
      map['size'] = Variable<String>(size.value);
    }
    if (gender.present) {
      map['gender'] = Variable<String>(gender.value);
    }
    if (localisationConfidentiality.present) {
      map['localisation_confidentiality'] = Variable<bool>(
        localisationConfidentiality.value,
      );
    }
    if (photoConfidentiality.present) {
      map['photo_confidentiality'] = Variable<bool>(photoConfidentiality.value);
    }
    if (clientId.present) {
      map['client_id'] = Variable<String>(clientId.value);
    }
    if (remoteId.present) {
      map['remote_id'] = Variable<int>(remoteId.value);
    }
    if (isSynced.present) {
      map['is_synced'] = Variable<bool>(isSynced.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ObservationsCompanion(')
          ..write('id: $id, ')
          ..write('birdId: $birdId, ')
          ..write('userId: $userId, ')
          ..write('birdName: $birdName, ')
          ..write('latinBirdName: $latinBirdName, ')
          ..write('media: $media, ')
          ..write('mediaAudio: $mediaAudio, ')
          ..write('note: $note, ')
          ..write('date: $date, ')
          ..write('hour: $hour, ')
          ..write('coordinate: $coordinate, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('size: $size, ')
          ..write('gender: $gender, ')
          ..write('localisationConfidentiality: $localisationConfidentiality, ')
          ..write('photoConfidentiality: $photoConfidentiality, ')
          ..write('clientId: $clientId, ')
          ..write('remoteId: $remoteId, ')
          ..write('isSynced: $isSynced')
          ..write(')'))
        .toString();
  }
}

class $AchievementsTable extends Achievements
    with TableInfo<$AchievementsTable, Achievement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AchievementsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<AchievementType, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<AchievementType>($AchievementsTable.$convertertype);
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  @override
  late final GeneratedColumn<int> target = GeneratedColumn<int>(
    'target',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rewardPointsMeta = const VerificationMeta(
    'rewardPoints',
  );
  @override
  late final GeneratedColumn<int> rewardPoints = GeneratedColumn<int>(
    'reward_points',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    description,
    type,
    target,
    rewardPoints,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'achievements';
  @override
  VerificationContext validateIntegrity(
    Insertable<Achievement> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('target')) {
      context.handle(
        _targetMeta,
        target.isAcceptableOrUnknown(data['target']!, _targetMeta),
      );
    } else if (isInserting) {
      context.missing(_targetMeta);
    }
    if (data.containsKey('reward_points')) {
      context.handle(
        _rewardPointsMeta,
        rewardPoints.isAcceptableOrUnknown(
          data['reward_points']!,
          _rewardPointsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_rewardPointsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Achievement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Achievement(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      type: $AchievementsTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      target: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target'],
      )!,
      rewardPoints: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reward_points'],
      )!,
    );
  }

  @override
  $AchievementsTable createAlias(String alias) {
    return $AchievementsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<AchievementType, String, String> $convertertype =
      const EnumNameConverter<AchievementType>(AchievementType.values);
}

class Achievement extends DataClass implements Insertable<Achievement> {
  final int id;
  final String name;
  final String description;
  final AchievementType type;
  final int target;
  final int rewardPoints;
  const Achievement({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    required this.target,
    required this.rewardPoints,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['description'] = Variable<String>(description);
    {
      map['type'] = Variable<String>(
        $AchievementsTable.$convertertype.toSql(type),
      );
    }
    map['target'] = Variable<int>(target);
    map['reward_points'] = Variable<int>(rewardPoints);
    return map;
  }

  AchievementsCompanion toCompanion(bool nullToAbsent) {
    return AchievementsCompanion(
      id: Value(id),
      name: Value(name),
      description: Value(description),
      type: Value(type),
      target: Value(target),
      rewardPoints: Value(rewardPoints),
    );
  }

  factory Achievement.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Achievement(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String>(json['description']),
      type: $AchievementsTable.$convertertype.fromJson(
        serializer.fromJson<String>(json['type']),
      ),
      target: serializer.fromJson<int>(json['target']),
      rewardPoints: serializer.fromJson<int>(json['rewardPoints']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String>(description),
      'type': serializer.toJson<String>(
        $AchievementsTable.$convertertype.toJson(type),
      ),
      'target': serializer.toJson<int>(target),
      'rewardPoints': serializer.toJson<int>(rewardPoints),
    };
  }

  Achievement copyWith({
    int? id,
    String? name,
    String? description,
    AchievementType? type,
    int? target,
    int? rewardPoints,
  }) => Achievement(
    id: id ?? this.id,
    name: name ?? this.name,
    description: description ?? this.description,
    type: type ?? this.type,
    target: target ?? this.target,
    rewardPoints: rewardPoints ?? this.rewardPoints,
  );
  Achievement copyWithCompanion(AchievementsCompanion data) {
    return Achievement(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      type: data.type.present ? data.type.value : this.type,
      target: data.target.present ? data.target.value : this.target,
      rewardPoints: data.rewardPoints.present
          ? data.rewardPoints.value
          : this.rewardPoints,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Achievement(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('type: $type, ')
          ..write('target: $target, ')
          ..write('rewardPoints: $rewardPoints')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, description, type, target, rewardPoints);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Achievement &&
          other.id == this.id &&
          other.name == this.name &&
          other.description == this.description &&
          other.type == this.type &&
          other.target == this.target &&
          other.rewardPoints == this.rewardPoints);
}

class AchievementsCompanion extends UpdateCompanion<Achievement> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> description;
  final Value<AchievementType> type;
  final Value<int> target;
  final Value<int> rewardPoints;
  const AchievementsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.type = const Value.absent(),
    this.target = const Value.absent(),
    this.rewardPoints = const Value.absent(),
  });
  AchievementsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String description,
    required AchievementType type,
    required int target,
    required int rewardPoints,
  }) : name = Value(name),
       description = Value(description),
       type = Value(type),
       target = Value(target),
       rewardPoints = Value(rewardPoints);
  static Insertable<Achievement> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? type,
    Expression<int>? target,
    Expression<int>? rewardPoints,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (type != null) 'type': type,
      if (target != null) 'target': target,
      if (rewardPoints != null) 'reward_points': rewardPoints,
    });
  }

  AchievementsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? description,
    Value<AchievementType>? type,
    Value<int>? target,
    Value<int>? rewardPoints,
  }) {
    return AchievementsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      type: type ?? this.type,
      target: target ?? this.target,
      rewardPoints: rewardPoints ?? this.rewardPoints,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(
        $AchievementsTable.$convertertype.toSql(type.value),
      );
    }
    if (target.present) {
      map['target'] = Variable<int>(target.value);
    }
    if (rewardPoints.present) {
      map['reward_points'] = Variable<int>(rewardPoints.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AchievementsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('type: $type, ')
          ..write('target: $target, ')
          ..write('rewardPoints: $rewardPoints')
          ..write(')'))
        .toString();
  }
}

class $UserAchievementsTable extends UserAchievements
    with TableInfo<$UserAchievementsTable, UserAchievement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserAchievementsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<int> userId = GeneratedColumn<int>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES users (id)',
    ),
  );
  static const VerificationMeta _achievementIdMeta = const VerificationMeta(
    'achievementId',
  );
  @override
  late final GeneratedColumn<int> achievementId = GeneratedColumn<int>(
    'achievement_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES achievements (id)',
    ),
  );
  static const VerificationMeta _currentProgressMeta = const VerificationMeta(
    'currentProgress',
  );
  @override
  late final GeneratedColumn<int> currentProgress = GeneratedColumn<int>(
    'current_progress',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _unlockedMeta = const VerificationMeta(
    'unlocked',
  );
  @override
  late final GeneratedColumn<bool> unlocked = GeneratedColumn<bool>(
    'unlocked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("unlocked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _unlockDateMeta = const VerificationMeta(
    'unlockDate',
  );
  @override
  late final GeneratedColumn<DateTime> unlockDate = GeneratedColumn<DateTime>(
    'unlock_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    achievementId,
    currentProgress,
    unlocked,
    unlockDate,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_achievements';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserAchievement> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('achievement_id')) {
      context.handle(
        _achievementIdMeta,
        achievementId.isAcceptableOrUnknown(
          data['achievement_id']!,
          _achievementIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_achievementIdMeta);
    }
    if (data.containsKey('current_progress')) {
      context.handle(
        _currentProgressMeta,
        currentProgress.isAcceptableOrUnknown(
          data['current_progress']!,
          _currentProgressMeta,
        ),
      );
    }
    if (data.containsKey('unlocked')) {
      context.handle(
        _unlockedMeta,
        unlocked.isAcceptableOrUnknown(data['unlocked']!, _unlockedMeta),
      );
    }
    if (data.containsKey('unlock_date')) {
      context.handle(
        _unlockDateMeta,
        unlockDate.isAcceptableOrUnknown(data['unlock_date']!, _unlockDateMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {userId, achievementId},
  ];
  @override
  UserAchievement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserAchievement(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}user_id'],
      )!,
      achievementId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}achievement_id'],
      )!,
      currentProgress: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_progress'],
      )!,
      unlocked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}unlocked'],
      )!,
      unlockDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}unlock_date'],
      ),
    );
  }

  @override
  $UserAchievementsTable createAlias(String alias) {
    return $UserAchievementsTable(attachedDatabase, alias);
  }
}

class UserAchievement extends DataClass implements Insertable<UserAchievement> {
  final int id;
  final int userId;
  final int achievementId;
  final int currentProgress;
  final bool unlocked;
  final DateTime? unlockDate;
  const UserAchievement({
    required this.id,
    required this.userId,
    required this.achievementId,
    required this.currentProgress,
    required this.unlocked,
    this.unlockDate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['user_id'] = Variable<int>(userId);
    map['achievement_id'] = Variable<int>(achievementId);
    map['current_progress'] = Variable<int>(currentProgress);
    map['unlocked'] = Variable<bool>(unlocked);
    if (!nullToAbsent || unlockDate != null) {
      map['unlock_date'] = Variable<DateTime>(unlockDate);
    }
    return map;
  }

  UserAchievementsCompanion toCompanion(bool nullToAbsent) {
    return UserAchievementsCompanion(
      id: Value(id),
      userId: Value(userId),
      achievementId: Value(achievementId),
      currentProgress: Value(currentProgress),
      unlocked: Value(unlocked),
      unlockDate: unlockDate == null && nullToAbsent
          ? const Value.absent()
          : Value(unlockDate),
    );
  }

  factory UserAchievement.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserAchievement(
      id: serializer.fromJson<int>(json['id']),
      userId: serializer.fromJson<int>(json['userId']),
      achievementId: serializer.fromJson<int>(json['achievementId']),
      currentProgress: serializer.fromJson<int>(json['currentProgress']),
      unlocked: serializer.fromJson<bool>(json['unlocked']),
      unlockDate: serializer.fromJson<DateTime?>(json['unlockDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'userId': serializer.toJson<int>(userId),
      'achievementId': serializer.toJson<int>(achievementId),
      'currentProgress': serializer.toJson<int>(currentProgress),
      'unlocked': serializer.toJson<bool>(unlocked),
      'unlockDate': serializer.toJson<DateTime?>(unlockDate),
    };
  }

  UserAchievement copyWith({
    int? id,
    int? userId,
    int? achievementId,
    int? currentProgress,
    bool? unlocked,
    Value<DateTime?> unlockDate = const Value.absent(),
  }) => UserAchievement(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    achievementId: achievementId ?? this.achievementId,
    currentProgress: currentProgress ?? this.currentProgress,
    unlocked: unlocked ?? this.unlocked,
    unlockDate: unlockDate.present ? unlockDate.value : this.unlockDate,
  );
  UserAchievement copyWithCompanion(UserAchievementsCompanion data) {
    return UserAchievement(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      achievementId: data.achievementId.present
          ? data.achievementId.value
          : this.achievementId,
      currentProgress: data.currentProgress.present
          ? data.currentProgress.value
          : this.currentProgress,
      unlocked: data.unlocked.present ? data.unlocked.value : this.unlocked,
      unlockDate: data.unlockDate.present
          ? data.unlockDate.value
          : this.unlockDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserAchievement(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('achievementId: $achievementId, ')
          ..write('currentProgress: $currentProgress, ')
          ..write('unlocked: $unlocked, ')
          ..write('unlockDate: $unlockDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    achievementId,
    currentProgress,
    unlocked,
    unlockDate,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserAchievement &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.achievementId == this.achievementId &&
          other.currentProgress == this.currentProgress &&
          other.unlocked == this.unlocked &&
          other.unlockDate == this.unlockDate);
}

class UserAchievementsCompanion extends UpdateCompanion<UserAchievement> {
  final Value<int> id;
  final Value<int> userId;
  final Value<int> achievementId;
  final Value<int> currentProgress;
  final Value<bool> unlocked;
  final Value<DateTime?> unlockDate;
  const UserAchievementsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.achievementId = const Value.absent(),
    this.currentProgress = const Value.absent(),
    this.unlocked = const Value.absent(),
    this.unlockDate = const Value.absent(),
  });
  UserAchievementsCompanion.insert({
    this.id = const Value.absent(),
    required int userId,
    required int achievementId,
    this.currentProgress = const Value.absent(),
    this.unlocked = const Value.absent(),
    this.unlockDate = const Value.absent(),
  }) : userId = Value(userId),
       achievementId = Value(achievementId);
  static Insertable<UserAchievement> custom({
    Expression<int>? id,
    Expression<int>? userId,
    Expression<int>? achievementId,
    Expression<int>? currentProgress,
    Expression<bool>? unlocked,
    Expression<DateTime>? unlockDate,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (achievementId != null) 'achievement_id': achievementId,
      if (currentProgress != null) 'current_progress': currentProgress,
      if (unlocked != null) 'unlocked': unlocked,
      if (unlockDate != null) 'unlock_date': unlockDate,
    });
  }

  UserAchievementsCompanion copyWith({
    Value<int>? id,
    Value<int>? userId,
    Value<int>? achievementId,
    Value<int>? currentProgress,
    Value<bool>? unlocked,
    Value<DateTime?>? unlockDate,
  }) {
    return UserAchievementsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      achievementId: achievementId ?? this.achievementId,
      currentProgress: currentProgress ?? this.currentProgress,
      unlocked: unlocked ?? this.unlocked,
      unlockDate: unlockDate ?? this.unlockDate,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<int>(userId.value);
    }
    if (achievementId.present) {
      map['achievement_id'] = Variable<int>(achievementId.value);
    }
    if (currentProgress.present) {
      map['current_progress'] = Variable<int>(currentProgress.value);
    }
    if (unlocked.present) {
      map['unlocked'] = Variable<bool>(unlocked.value);
    }
    if (unlockDate.present) {
      map['unlock_date'] = Variable<DateTime>(unlockDate.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserAchievementsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('achievementId: $achievementId, ')
          ..write('currentProgress: $currentProgress, ')
          ..write('unlocked: $unlocked, ')
          ..write('unlockDate: $unlockDate')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $UsersTable users = $UsersTable(this);
  late final $BirdsTable birds = $BirdsTable(this);
  late final $ObservationsTable observations = $ObservationsTable(this);
  late final $AchievementsTable achievements = $AchievementsTable(this);
  late final $UserAchievementsTable userAchievements = $UserAchievementsTable(
    this,
  );
  late final UsersDao usersDao = UsersDao(this as AppDatabase);
  late final BirdsDao birdsDao = BirdsDao(this as AppDatabase);
  late final ObservationsDao observationsDao = ObservationsDao(
    this as AppDatabase,
  );
  late final AchievementsDao achievementsDao = AchievementsDao(
    this as AppDatabase,
  );
  late final UserAchievementsDao userAchievementsDao = UserAchievementsDao(
    this as AppDatabase,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    users,
    birds,
    observations,
    achievements,
    userAchievements,
  ];
}

typedef $$UsersTableCreateCompanionBuilder =
    UsersCompanion Function({
      Value<int> id,
      required String userName,
      Value<String?> email,
      Value<String?> password,
      Value<String?> note,
      Value<int> points,
      Value<String?> avatar,
    });
typedef $$UsersTableUpdateCompanionBuilder =
    UsersCompanion Function({
      Value<int> id,
      Value<String> userName,
      Value<String?> email,
      Value<String?> password,
      Value<String?> note,
      Value<int> points,
      Value<String?> avatar,
    });

final class $$UsersTableReferences
    extends BaseReferences<_$AppDatabase, $UsersTable, User> {
  $$UsersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ObservationsTable, List<Observation>>
  _observationsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.observations,
    aliasName: $_aliasNameGenerator(db.users.id, db.observations.userId),
  );

  $$ObservationsTableProcessedTableManager get observationsRefs {
    final manager = $$ObservationsTableTableManager(
      $_db,
      $_db.observations,
    ).filter((f) => f.userId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_observationsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$UserAchievementsTable, List<UserAchievement>>
  _userAchievementsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.userAchievements,
    aliasName: $_aliasNameGenerator(db.users.id, db.userAchievements.userId),
  );

  $$UserAchievementsTableProcessedTableManager get userAchievementsRefs {
    final manager = $$UserAchievementsTableTableManager(
      $_db,
      $_db.userAchievements,
    ).filter((f) => f.userId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _userAchievementsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$UsersTableFilterComposer extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableFilterComposer({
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

  ColumnFilters<String> get userName => $composableBuilder(
    column: $table.userName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get password => $composableBuilder(
    column: $table.password,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get points => $composableBuilder(
    column: $table.points,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatar => $composableBuilder(
    column: $table.avatar,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> observationsRefs(
    Expression<bool> Function($$ObservationsTableFilterComposer f) f,
  ) {
    final $$ObservationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.observations,
      getReferencedColumn: (t) => t.userId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ObservationsTableFilterComposer(
            $db: $db,
            $table: $db.observations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> userAchievementsRefs(
    Expression<bool> Function($$UserAchievementsTableFilterComposer f) f,
  ) {
    final $$UserAchievementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.userAchievements,
      getReferencedColumn: (t) => t.userId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserAchievementsTableFilterComposer(
            $db: $db,
            $table: $db.userAchievements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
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
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userName => $composableBuilder(
    column: $table.userName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get password => $composableBuilder(
    column: $table.password,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get points => $composableBuilder(
    column: $table.points,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatar => $composableBuilder(
    column: $table.avatar,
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
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userName =>
      $composableBuilder(column: $table.userName, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get password =>
      $composableBuilder(column: $table.password, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get points =>
      $composableBuilder(column: $table.points, builder: (column) => column);

  GeneratedColumn<String> get avatar =>
      $composableBuilder(column: $table.avatar, builder: (column) => column);

  Expression<T> observationsRefs<T extends Object>(
    Expression<T> Function($$ObservationsTableAnnotationComposer a) f,
  ) {
    final $$ObservationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.observations,
      getReferencedColumn: (t) => t.userId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ObservationsTableAnnotationComposer(
            $db: $db,
            $table: $db.observations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> userAchievementsRefs<T extends Object>(
    Expression<T> Function($$UserAchievementsTableAnnotationComposer a) f,
  ) {
    final $$UserAchievementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.userAchievements,
      getReferencedColumn: (t) => t.userId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserAchievementsTableAnnotationComposer(
            $db: $db,
            $table: $db.userAchievements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$UsersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UsersTable,
          User,
          $$UsersTableFilterComposer,
          $$UsersTableOrderingComposer,
          $$UsersTableAnnotationComposer,
          $$UsersTableCreateCompanionBuilder,
          $$UsersTableUpdateCompanionBuilder,
          (User, $$UsersTableReferences),
          User,
          PrefetchHooks Function({
            bool observationsRefs,
            bool userAchievementsRefs,
          })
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
                Value<int> id = const Value.absent(),
                Value<String> userName = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<String?> password = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> points = const Value.absent(),
                Value<String?> avatar = const Value.absent(),
              }) => UsersCompanion(
                id: id,
                userName: userName,
                email: email,
                password: password,
                note: note,
                points: points,
                avatar: avatar,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String userName,
                Value<String?> email = const Value.absent(),
                Value<String?> password = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> points = const Value.absent(),
                Value<String?> avatar = const Value.absent(),
              }) => UsersCompanion.insert(
                id: id,
                userName: userName,
                email: email,
                password: password,
                note: note,
                points: points,
                avatar: avatar,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$UsersTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback:
              ({observationsRefs = false, userAchievementsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (observationsRefs) db.observations,
                    if (userAchievementsRefs) db.userAchievements,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (observationsRefs)
                        await $_getPrefetchedData<
                          User,
                          $UsersTable,
                          Observation
                        >(
                          currentTable: table,
                          referencedTable: $$UsersTableReferences
                              ._observationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UsersTableReferences(
                                db,
                                table,
                                p0,
                              ).observationsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.userId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (userAchievementsRefs)
                        await $_getPrefetchedData<
                          User,
                          $UsersTable,
                          UserAchievement
                        >(
                          currentTable: table,
                          referencedTable: $$UsersTableReferences
                              ._userAchievementsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UsersTableReferences(
                                db,
                                table,
                                p0,
                              ).userAchievementsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.userId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$UsersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UsersTable,
      User,
      $$UsersTableFilterComposer,
      $$UsersTableOrderingComposer,
      $$UsersTableAnnotationComposer,
      $$UsersTableCreateCompanionBuilder,
      $$UsersTableUpdateCompanionBuilder,
      (User, $$UsersTableReferences),
      User,
      PrefetchHooks Function({bool observationsRefs, bool userAchievementsRefs})
    >;
typedef $$BirdsTableCreateCompanionBuilder =
    BirdsCompanion Function({
      Value<int> id,
      required String birdName,
      required String latinBirdName,
      Value<String?> media,
      Value<String?> funfact,
      Value<String?> rarity,
      Value<String?> habitat,
    });
typedef $$BirdsTableUpdateCompanionBuilder =
    BirdsCompanion Function({
      Value<int> id,
      Value<String> birdName,
      Value<String> latinBirdName,
      Value<String?> media,
      Value<String?> funfact,
      Value<String?> rarity,
      Value<String?> habitat,
    });

final class $$BirdsTableReferences
    extends BaseReferences<_$AppDatabase, $BirdsTable, Bird> {
  $$BirdsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ObservationsTable, List<Observation>>
  _observationsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.observations,
    aliasName: $_aliasNameGenerator(db.birds.id, db.observations.birdId),
  );

  $$ObservationsTableProcessedTableManager get observationsRefs {
    final manager = $$ObservationsTableTableManager(
      $_db,
      $_db.observations,
    ).filter((f) => f.birdId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_observationsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$BirdsTableFilterComposer extends Composer<_$AppDatabase, $BirdsTable> {
  $$BirdsTableFilterComposer({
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

  ColumnFilters<String> get birdName => $composableBuilder(
    column: $table.birdName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get latinBirdName => $composableBuilder(
    column: $table.latinBirdName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get media => $composableBuilder(
    column: $table.media,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get funfact => $composableBuilder(
    column: $table.funfact,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rarity => $composableBuilder(
    column: $table.rarity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get habitat => $composableBuilder(
    column: $table.habitat,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> observationsRefs(
    Expression<bool> Function($$ObservationsTableFilterComposer f) f,
  ) {
    final $$ObservationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.observations,
      getReferencedColumn: (t) => t.birdId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ObservationsTableFilterComposer(
            $db: $db,
            $table: $db.observations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BirdsTableOrderingComposer
    extends Composer<_$AppDatabase, $BirdsTable> {
  $$BirdsTableOrderingComposer({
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

  ColumnOrderings<String> get birdName => $composableBuilder(
    column: $table.birdName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get latinBirdName => $composableBuilder(
    column: $table.latinBirdName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get media => $composableBuilder(
    column: $table.media,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get funfact => $composableBuilder(
    column: $table.funfact,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rarity => $composableBuilder(
    column: $table.rarity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get habitat => $composableBuilder(
    column: $table.habitat,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BirdsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BirdsTable> {
  $$BirdsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get birdName =>
      $composableBuilder(column: $table.birdName, builder: (column) => column);

  GeneratedColumn<String> get latinBirdName => $composableBuilder(
    column: $table.latinBirdName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get media =>
      $composableBuilder(column: $table.media, builder: (column) => column);

  GeneratedColumn<String> get funfact =>
      $composableBuilder(column: $table.funfact, builder: (column) => column);

  GeneratedColumn<String> get rarity =>
      $composableBuilder(column: $table.rarity, builder: (column) => column);

  GeneratedColumn<String> get habitat =>
      $composableBuilder(column: $table.habitat, builder: (column) => column);

  Expression<T> observationsRefs<T extends Object>(
    Expression<T> Function($$ObservationsTableAnnotationComposer a) f,
  ) {
    final $$ObservationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.observations,
      getReferencedColumn: (t) => t.birdId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ObservationsTableAnnotationComposer(
            $db: $db,
            $table: $db.observations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BirdsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BirdsTable,
          Bird,
          $$BirdsTableFilterComposer,
          $$BirdsTableOrderingComposer,
          $$BirdsTableAnnotationComposer,
          $$BirdsTableCreateCompanionBuilder,
          $$BirdsTableUpdateCompanionBuilder,
          (Bird, $$BirdsTableReferences),
          Bird,
          PrefetchHooks Function({bool observationsRefs})
        > {
  $$BirdsTableTableManager(_$AppDatabase db, $BirdsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BirdsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BirdsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BirdsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> birdName = const Value.absent(),
                Value<String> latinBirdName = const Value.absent(),
                Value<String?> media = const Value.absent(),
                Value<String?> funfact = const Value.absent(),
                Value<String?> rarity = const Value.absent(),
                Value<String?> habitat = const Value.absent(),
              }) => BirdsCompanion(
                id: id,
                birdName: birdName,
                latinBirdName: latinBirdName,
                media: media,
                funfact: funfact,
                rarity: rarity,
                habitat: habitat,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String birdName,
                required String latinBirdName,
                Value<String?> media = const Value.absent(),
                Value<String?> funfact = const Value.absent(),
                Value<String?> rarity = const Value.absent(),
                Value<String?> habitat = const Value.absent(),
              }) => BirdsCompanion.insert(
                id: id,
                birdName: birdName,
                latinBirdName: latinBirdName,
                media: media,
                funfact: funfact,
                rarity: rarity,
                habitat: habitat,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$BirdsTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback: ({observationsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (observationsRefs) db.observations],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (observationsRefs)
                    await $_getPrefetchedData<Bird, $BirdsTable, Observation>(
                      currentTable: table,
                      referencedTable: $$BirdsTableReferences
                          ._observationsRefsTable(db),
                      managerFromTypedResult: (p0) => $$BirdsTableReferences(
                        db,
                        table,
                        p0,
                      ).observationsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.birdId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$BirdsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BirdsTable,
      Bird,
      $$BirdsTableFilterComposer,
      $$BirdsTableOrderingComposer,
      $$BirdsTableAnnotationComposer,
      $$BirdsTableCreateCompanionBuilder,
      $$BirdsTableUpdateCompanionBuilder,
      (Bird, $$BirdsTableReferences),
      Bird,
      PrefetchHooks Function({bool observationsRefs})
    >;
typedef $$ObservationsTableCreateCompanionBuilder =
    ObservationsCompanion Function({
      Value<int> id,
      required int birdId,
      required int userId,
      required String birdName,
      required String latinBirdName,
      Value<String?> media,
      Value<String?> mediaAudio,
      Value<String?> note,
      required DateTime date,
      required DateTime hour,
      required String coordinate,
      Value<double?> latitude,
      Value<double?> longitude,
      Value<String?> size,
      Value<String?> gender,
      Value<bool> localisationConfidentiality,
      Value<bool> photoConfidentiality,
      Value<String?> clientId,
      Value<int?> remoteId,
      Value<bool> isSynced,
    });
typedef $$ObservationsTableUpdateCompanionBuilder =
    ObservationsCompanion Function({
      Value<int> id,
      Value<int> birdId,
      Value<int> userId,
      Value<String> birdName,
      Value<String> latinBirdName,
      Value<String?> media,
      Value<String?> mediaAudio,
      Value<String?> note,
      Value<DateTime> date,
      Value<DateTime> hour,
      Value<String> coordinate,
      Value<double?> latitude,
      Value<double?> longitude,
      Value<String?> size,
      Value<String?> gender,
      Value<bool> localisationConfidentiality,
      Value<bool> photoConfidentiality,
      Value<String?> clientId,
      Value<int?> remoteId,
      Value<bool> isSynced,
    });

final class $$ObservationsTableReferences
    extends BaseReferences<_$AppDatabase, $ObservationsTable, Observation> {
  $$ObservationsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BirdsTable _birdIdTable(_$AppDatabase db) => db.birds.createAlias(
    $_aliasNameGenerator(db.observations.birdId, db.birds.id),
  );

  $$BirdsTableProcessedTableManager get birdId {
    final $_column = $_itemColumn<int>('bird_id')!;

    final manager = $$BirdsTableTableManager(
      $_db,
      $_db.birds,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_birdIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $UsersTable _userIdTable(_$AppDatabase db) => db.users.createAlias(
    $_aliasNameGenerator(db.observations.userId, db.users.id),
  );

  $$UsersTableProcessedTableManager get userId {
    final $_column = $_itemColumn<int>('user_id')!;

    final manager = $$UsersTableTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_userIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ObservationsTableFilterComposer
    extends Composer<_$AppDatabase, $ObservationsTable> {
  $$ObservationsTableFilterComposer({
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

  ColumnFilters<String> get birdName => $composableBuilder(
    column: $table.birdName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get latinBirdName => $composableBuilder(
    column: $table.latinBirdName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get media => $composableBuilder(
    column: $table.media,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mediaAudio => $composableBuilder(
    column: $table.mediaAudio,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get hour => $composableBuilder(
    column: $table.hour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coordinate => $composableBuilder(
    column: $table.coordinate,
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

  ColumnFilters<String> get size => $composableBuilder(
    column: $table.size,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gender => $composableBuilder(
    column: $table.gender,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get localisationConfidentiality => $composableBuilder(
    column: $table.localisationConfidentiality,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get photoConfidentiality => $composableBuilder(
    column: $table.photoConfidentiality,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get clientId => $composableBuilder(
    column: $table.clientId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isSynced => $composableBuilder(
    column: $table.isSynced,
    builder: (column) => ColumnFilters(column),
  );

  $$BirdsTableFilterComposer get birdId {
    final $$BirdsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.birdId,
      referencedTable: $db.birds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BirdsTableFilterComposer(
            $db: $db,
            $table: $db.birds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$UsersTableFilterComposer get userId {
    final $$UsersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ObservationsTableOrderingComposer
    extends Composer<_$AppDatabase, $ObservationsTable> {
  $$ObservationsTableOrderingComposer({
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

  ColumnOrderings<String> get birdName => $composableBuilder(
    column: $table.birdName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get latinBirdName => $composableBuilder(
    column: $table.latinBirdName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get media => $composableBuilder(
    column: $table.media,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mediaAudio => $composableBuilder(
    column: $table.mediaAudio,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get hour => $composableBuilder(
    column: $table.hour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coordinate => $composableBuilder(
    column: $table.coordinate,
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

  ColumnOrderings<String> get size => $composableBuilder(
    column: $table.size,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gender => $composableBuilder(
    column: $table.gender,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get localisationConfidentiality => $composableBuilder(
    column: $table.localisationConfidentiality,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get photoConfidentiality => $composableBuilder(
    column: $table.photoConfidentiality,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get clientId => $composableBuilder(
    column: $table.clientId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isSynced => $composableBuilder(
    column: $table.isSynced,
    builder: (column) => ColumnOrderings(column),
  );

  $$BirdsTableOrderingComposer get birdId {
    final $$BirdsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.birdId,
      referencedTable: $db.birds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BirdsTableOrderingComposer(
            $db: $db,
            $table: $db.birds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$UsersTableOrderingComposer get userId {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ObservationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ObservationsTable> {
  $$ObservationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get birdName =>
      $composableBuilder(column: $table.birdName, builder: (column) => column);

  GeneratedColumn<String> get latinBirdName => $composableBuilder(
    column: $table.latinBirdName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get media =>
      $composableBuilder(column: $table.media, builder: (column) => column);

  GeneratedColumn<String> get mediaAudio => $composableBuilder(
    column: $table.mediaAudio,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<DateTime> get hour =>
      $composableBuilder(column: $table.hour, builder: (column) => column);

  GeneratedColumn<String> get coordinate => $composableBuilder(
    column: $table.coordinate,
    builder: (column) => column,
  );

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<String> get size =>
      $composableBuilder(column: $table.size, builder: (column) => column);

  GeneratedColumn<String> get gender =>
      $composableBuilder(column: $table.gender, builder: (column) => column);

  GeneratedColumn<bool> get localisationConfidentiality => $composableBuilder(
    column: $table.localisationConfidentiality,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get photoConfidentiality => $composableBuilder(
    column: $table.photoConfidentiality,
    builder: (column) => column,
  );

  GeneratedColumn<String> get clientId =>
      $composableBuilder(column: $table.clientId, builder: (column) => column);

  GeneratedColumn<int> get remoteId =>
      $composableBuilder(column: $table.remoteId, builder: (column) => column);

  GeneratedColumn<bool> get isSynced =>
      $composableBuilder(column: $table.isSynced, builder: (column) => column);

  $$BirdsTableAnnotationComposer get birdId {
    final $$BirdsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.birdId,
      referencedTable: $db.birds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BirdsTableAnnotationComposer(
            $db: $db,
            $table: $db.birds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$UsersTableAnnotationComposer get userId {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ObservationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ObservationsTable,
          Observation,
          $$ObservationsTableFilterComposer,
          $$ObservationsTableOrderingComposer,
          $$ObservationsTableAnnotationComposer,
          $$ObservationsTableCreateCompanionBuilder,
          $$ObservationsTableUpdateCompanionBuilder,
          (Observation, $$ObservationsTableReferences),
          Observation,
          PrefetchHooks Function({bool birdId, bool userId})
        > {
  $$ObservationsTableTableManager(_$AppDatabase db, $ObservationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ObservationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ObservationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ObservationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> birdId = const Value.absent(),
                Value<int> userId = const Value.absent(),
                Value<String> birdName = const Value.absent(),
                Value<String> latinBirdName = const Value.absent(),
                Value<String?> media = const Value.absent(),
                Value<String?> mediaAudio = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<DateTime> hour = const Value.absent(),
                Value<String> coordinate = const Value.absent(),
                Value<double?> latitude = const Value.absent(),
                Value<double?> longitude = const Value.absent(),
                Value<String?> size = const Value.absent(),
                Value<String?> gender = const Value.absent(),
                Value<bool> localisationConfidentiality = const Value.absent(),
                Value<bool> photoConfidentiality = const Value.absent(),
                Value<String?> clientId = const Value.absent(),
                Value<int?> remoteId = const Value.absent(),
                Value<bool> isSynced = const Value.absent(),
              }) => ObservationsCompanion(
                id: id,
                birdId: birdId,
                userId: userId,
                birdName: birdName,
                latinBirdName: latinBirdName,
                media: media,
                mediaAudio: mediaAudio,
                note: note,
                date: date,
                hour: hour,
                coordinate: coordinate,
                latitude: latitude,
                longitude: longitude,
                size: size,
                gender: gender,
                localisationConfidentiality: localisationConfidentiality,
                photoConfidentiality: photoConfidentiality,
                clientId: clientId,
                remoteId: remoteId,
                isSynced: isSynced,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int birdId,
                required int userId,
                required String birdName,
                required String latinBirdName,
                Value<String?> media = const Value.absent(),
                Value<String?> mediaAudio = const Value.absent(),
                Value<String?> note = const Value.absent(),
                required DateTime date,
                required DateTime hour,
                required String coordinate,
                Value<double?> latitude = const Value.absent(),
                Value<double?> longitude = const Value.absent(),
                Value<String?> size = const Value.absent(),
                Value<String?> gender = const Value.absent(),
                Value<bool> localisationConfidentiality = const Value.absent(),
                Value<bool> photoConfidentiality = const Value.absent(),
                Value<String?> clientId = const Value.absent(),
                Value<int?> remoteId = const Value.absent(),
                Value<bool> isSynced = const Value.absent(),
              }) => ObservationsCompanion.insert(
                id: id,
                birdId: birdId,
                userId: userId,
                birdName: birdName,
                latinBirdName: latinBirdName,
                media: media,
                mediaAudio: mediaAudio,
                note: note,
                date: date,
                hour: hour,
                coordinate: coordinate,
                latitude: latitude,
                longitude: longitude,
                size: size,
                gender: gender,
                localisationConfidentiality: localisationConfidentiality,
                photoConfidentiality: photoConfidentiality,
                clientId: clientId,
                remoteId: remoteId,
                isSynced: isSynced,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ObservationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({birdId = false, userId = false}) {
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
                    if (birdId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.birdId,
                                referencedTable: $$ObservationsTableReferences
                                    ._birdIdTable(db),
                                referencedColumn: $$ObservationsTableReferences
                                    ._birdIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (userId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.userId,
                                referencedTable: $$ObservationsTableReferences
                                    ._userIdTable(db),
                                referencedColumn: $$ObservationsTableReferences
                                    ._userIdTable(db)
                                    .id,
                              )
                              as T;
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

typedef $$ObservationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ObservationsTable,
      Observation,
      $$ObservationsTableFilterComposer,
      $$ObservationsTableOrderingComposer,
      $$ObservationsTableAnnotationComposer,
      $$ObservationsTableCreateCompanionBuilder,
      $$ObservationsTableUpdateCompanionBuilder,
      (Observation, $$ObservationsTableReferences),
      Observation,
      PrefetchHooks Function({bool birdId, bool userId})
    >;
typedef $$AchievementsTableCreateCompanionBuilder =
    AchievementsCompanion Function({
      Value<int> id,
      required String name,
      required String description,
      required AchievementType type,
      required int target,
      required int rewardPoints,
    });
typedef $$AchievementsTableUpdateCompanionBuilder =
    AchievementsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> description,
      Value<AchievementType> type,
      Value<int> target,
      Value<int> rewardPoints,
    });

final class $$AchievementsTableReferences
    extends BaseReferences<_$AppDatabase, $AchievementsTable, Achievement> {
  $$AchievementsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$UserAchievementsTable, List<UserAchievement>>
  _userAchievementsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.userAchievements,
    aliasName: $_aliasNameGenerator(
      db.achievements.id,
      db.userAchievements.achievementId,
    ),
  );

  $$UserAchievementsTableProcessedTableManager get userAchievementsRefs {
    final manager = $$UserAchievementsTableTableManager(
      $_db,
      $_db.userAchievements,
    ).filter((f) => f.achievementId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _userAchievementsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AchievementsTableFilterComposer
    extends Composer<_$AppDatabase, $AchievementsTable> {
  $$AchievementsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<AchievementType, AchievementType, String>
  get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rewardPoints => $composableBuilder(
    column: $table.rewardPoints,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> userAchievementsRefs(
    Expression<bool> Function($$UserAchievementsTableFilterComposer f) f,
  ) {
    final $$UserAchievementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.userAchievements,
      getReferencedColumn: (t) => t.achievementId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserAchievementsTableFilterComposer(
            $db: $db,
            $table: $db.userAchievements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AchievementsTableOrderingComposer
    extends Composer<_$AppDatabase, $AchievementsTable> {
  $$AchievementsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rewardPoints => $composableBuilder(
    column: $table.rewardPoints,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AchievementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AchievementsTable> {
  $$AchievementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<AchievementType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get target =>
      $composableBuilder(column: $table.target, builder: (column) => column);

  GeneratedColumn<int> get rewardPoints => $composableBuilder(
    column: $table.rewardPoints,
    builder: (column) => column,
  );

  Expression<T> userAchievementsRefs<T extends Object>(
    Expression<T> Function($$UserAchievementsTableAnnotationComposer a) f,
  ) {
    final $$UserAchievementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.userAchievements,
      getReferencedColumn: (t) => t.achievementId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserAchievementsTableAnnotationComposer(
            $db: $db,
            $table: $db.userAchievements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AchievementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AchievementsTable,
          Achievement,
          $$AchievementsTableFilterComposer,
          $$AchievementsTableOrderingComposer,
          $$AchievementsTableAnnotationComposer,
          $$AchievementsTableCreateCompanionBuilder,
          $$AchievementsTableUpdateCompanionBuilder,
          (Achievement, $$AchievementsTableReferences),
          Achievement,
          PrefetchHooks Function({bool userAchievementsRefs})
        > {
  $$AchievementsTableTableManager(_$AppDatabase db, $AchievementsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AchievementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AchievementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AchievementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<AchievementType> type = const Value.absent(),
                Value<int> target = const Value.absent(),
                Value<int> rewardPoints = const Value.absent(),
              }) => AchievementsCompanion(
                id: id,
                name: name,
                description: description,
                type: type,
                target: target,
                rewardPoints: rewardPoints,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String description,
                required AchievementType type,
                required int target,
                required int rewardPoints,
              }) => AchievementsCompanion.insert(
                id: id,
                name: name,
                description: description,
                type: type,
                target: target,
                rewardPoints: rewardPoints,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$AchievementsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({userAchievementsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (userAchievementsRefs) db.userAchievements,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (userAchievementsRefs)
                    await $_getPrefetchedData<
                      Achievement,
                      $AchievementsTable,
                      UserAchievement
                    >(
                      currentTable: table,
                      referencedTable: $$AchievementsTableReferences
                          ._userAchievementsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$AchievementsTableReferences(
                            db,
                            table,
                            p0,
                          ).userAchievementsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where(
                            (e) => e.achievementId == item.id,
                          ),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$AchievementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AchievementsTable,
      Achievement,
      $$AchievementsTableFilterComposer,
      $$AchievementsTableOrderingComposer,
      $$AchievementsTableAnnotationComposer,
      $$AchievementsTableCreateCompanionBuilder,
      $$AchievementsTableUpdateCompanionBuilder,
      (Achievement, $$AchievementsTableReferences),
      Achievement,
      PrefetchHooks Function({bool userAchievementsRefs})
    >;
typedef $$UserAchievementsTableCreateCompanionBuilder =
    UserAchievementsCompanion Function({
      Value<int> id,
      required int userId,
      required int achievementId,
      Value<int> currentProgress,
      Value<bool> unlocked,
      Value<DateTime?> unlockDate,
    });
typedef $$UserAchievementsTableUpdateCompanionBuilder =
    UserAchievementsCompanion Function({
      Value<int> id,
      Value<int> userId,
      Value<int> achievementId,
      Value<int> currentProgress,
      Value<bool> unlocked,
      Value<DateTime?> unlockDate,
    });

final class $$UserAchievementsTableReferences
    extends
        BaseReferences<_$AppDatabase, $UserAchievementsTable, UserAchievement> {
  $$UserAchievementsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $UsersTable _userIdTable(_$AppDatabase db) => db.users.createAlias(
    $_aliasNameGenerator(db.userAchievements.userId, db.users.id),
  );

  $$UsersTableProcessedTableManager get userId {
    final $_column = $_itemColumn<int>('user_id')!;

    final manager = $$UsersTableTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_userIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $AchievementsTable _achievementIdTable(_$AppDatabase db) =>
      db.achievements.createAlias(
        $_aliasNameGenerator(
          db.userAchievements.achievementId,
          db.achievements.id,
        ),
      );

  $$AchievementsTableProcessedTableManager get achievementId {
    final $_column = $_itemColumn<int>('achievement_id')!;

    final manager = $$AchievementsTableTableManager(
      $_db,
      $_db.achievements,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_achievementIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$UserAchievementsTableFilterComposer
    extends Composer<_$AppDatabase, $UserAchievementsTable> {
  $$UserAchievementsTableFilterComposer({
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

  ColumnFilters<int> get currentProgress => $composableBuilder(
    column: $table.currentProgress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get unlocked => $composableBuilder(
    column: $table.unlocked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get unlockDate => $composableBuilder(
    column: $table.unlockDate,
    builder: (column) => ColumnFilters(column),
  );

  $$UsersTableFilterComposer get userId {
    final $$UsersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AchievementsTableFilterComposer get achievementId {
    final $$AchievementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.achievementId,
      referencedTable: $db.achievements,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AchievementsTableFilterComposer(
            $db: $db,
            $table: $db.achievements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UserAchievementsTableOrderingComposer
    extends Composer<_$AppDatabase, $UserAchievementsTable> {
  $$UserAchievementsTableOrderingComposer({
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

  ColumnOrderings<int> get currentProgress => $composableBuilder(
    column: $table.currentProgress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get unlocked => $composableBuilder(
    column: $table.unlocked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get unlockDate => $composableBuilder(
    column: $table.unlockDate,
    builder: (column) => ColumnOrderings(column),
  );

  $$UsersTableOrderingComposer get userId {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AchievementsTableOrderingComposer get achievementId {
    final $$AchievementsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.achievementId,
      referencedTable: $db.achievements,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AchievementsTableOrderingComposer(
            $db: $db,
            $table: $db.achievements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UserAchievementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserAchievementsTable> {
  $$UserAchievementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get currentProgress => $composableBuilder(
    column: $table.currentProgress,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get unlocked =>
      $composableBuilder(column: $table.unlocked, builder: (column) => column);

  GeneratedColumn<DateTime> get unlockDate => $composableBuilder(
    column: $table.unlockDate,
    builder: (column) => column,
  );

  $$UsersTableAnnotationComposer get userId {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AchievementsTableAnnotationComposer get achievementId {
    final $$AchievementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.achievementId,
      referencedTable: $db.achievements,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AchievementsTableAnnotationComposer(
            $db: $db,
            $table: $db.achievements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UserAchievementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserAchievementsTable,
          UserAchievement,
          $$UserAchievementsTableFilterComposer,
          $$UserAchievementsTableOrderingComposer,
          $$UserAchievementsTableAnnotationComposer,
          $$UserAchievementsTableCreateCompanionBuilder,
          $$UserAchievementsTableUpdateCompanionBuilder,
          (UserAchievement, $$UserAchievementsTableReferences),
          UserAchievement,
          PrefetchHooks Function({bool userId, bool achievementId})
        > {
  $$UserAchievementsTableTableManager(
    _$AppDatabase db,
    $UserAchievementsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserAchievementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserAchievementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserAchievementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> userId = const Value.absent(),
                Value<int> achievementId = const Value.absent(),
                Value<int> currentProgress = const Value.absent(),
                Value<bool> unlocked = const Value.absent(),
                Value<DateTime?> unlockDate = const Value.absent(),
              }) => UserAchievementsCompanion(
                id: id,
                userId: userId,
                achievementId: achievementId,
                currentProgress: currentProgress,
                unlocked: unlocked,
                unlockDate: unlockDate,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int userId,
                required int achievementId,
                Value<int> currentProgress = const Value.absent(),
                Value<bool> unlocked = const Value.absent(),
                Value<DateTime?> unlockDate = const Value.absent(),
              }) => UserAchievementsCompanion.insert(
                id: id,
                userId: userId,
                achievementId: achievementId,
                currentProgress: currentProgress,
                unlocked: unlocked,
                unlockDate: unlockDate,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$UserAchievementsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({userId = false, achievementId = false}) {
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
                    if (userId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.userId,
                                referencedTable:
                                    $$UserAchievementsTableReferences
                                        ._userIdTable(db),
                                referencedColumn:
                                    $$UserAchievementsTableReferences
                                        ._userIdTable(db)
                                        .id,
                              )
                              as T;
                    }
                    if (achievementId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.achievementId,
                                referencedTable:
                                    $$UserAchievementsTableReferences
                                        ._achievementIdTable(db),
                                referencedColumn:
                                    $$UserAchievementsTableReferences
                                        ._achievementIdTable(db)
                                        .id,
                              )
                              as T;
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

typedef $$UserAchievementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserAchievementsTable,
      UserAchievement,
      $$UserAchievementsTableFilterComposer,
      $$UserAchievementsTableOrderingComposer,
      $$UserAchievementsTableAnnotationComposer,
      $$UserAchievementsTableCreateCompanionBuilder,
      $$UserAchievementsTableUpdateCompanionBuilder,
      (UserAchievement, $$UserAchievementsTableReferences),
      UserAchievement,
      PrefetchHooks Function({bool userId, bool achievementId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$UsersTableTableManager get users =>
      $$UsersTableTableManager(_db, _db.users);
  $$BirdsTableTableManager get birds =>
      $$BirdsTableTableManager(_db, _db.birds);
  $$ObservationsTableTableManager get observations =>
      $$ObservationsTableTableManager(_db, _db.observations);
  $$AchievementsTableTableManager get achievements =>
      $$AchievementsTableTableManager(_db, _db.achievements);
  $$UserAchievementsTableTableManager get userAchievements =>
      $$UserAchievementsTableTableManager(_db, _db.userAchievements);
}
