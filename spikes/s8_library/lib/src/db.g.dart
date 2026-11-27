// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'db.dart';

// ignore_for_file: type=lint
class Tracks extends Table with TableInfo<Tracks, Track> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Tracks(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL PRIMARY KEY AUTOINCREMENT',
  );
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
    'path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL UNIQUE',
  );
  static const VerificationMeta _folderMeta = const VerificationMeta('folder');
  late final GeneratedColumn<String> folder = GeneratedColumn<String>(
    'folder',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _sizeMeta = const VerificationMeta('size');
  late final GeneratedColumn<int> size = GeneratedColumn<int>(
    'size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _modifiedMsMeta = const VerificationMeta(
    'modifiedMs',
  );
  late final GeneratedColumn<int> modifiedMs = GeneratedColumn<int>(
    'modified_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _formatMeta = const VerificationMeta('format');
  late final GeneratedColumn<String> format = GeneratedColumn<String>(
    'format',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _artistMeta = const VerificationMeta('artist');
  late final GeneratedColumn<String> artist = GeneratedColumn<String>(
    'artist',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _albumMeta = const VerificationMeta('album');
  late final GeneratedColumn<String> album = GeneratedColumn<String>(
    'album',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _albumArtistMeta = const VerificationMeta(
    'albumArtist',
  );
  late final GeneratedColumn<String> albumArtist = GeneratedColumn<String>(
    'album_artist',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _genreMeta = const VerificationMeta('genre');
  late final GeneratedColumn<String> genre = GeneratedColumn<String>(
    'genre',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _yearMeta = const VerificationMeta('year');
  late final GeneratedColumn<int> year = GeneratedColumn<int>(
    'year',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _trackNoMeta = const VerificationMeta(
    'trackNo',
  );
  late final GeneratedColumn<int> trackNo = GeneratedColumn<int>(
    'track_no',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _discNoMeta = const VerificationMeta('discNo');
  late final GeneratedColumn<int> discNo = GeneratedColumn<int>(
    'disc_no',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _bitrateMeta = const VerificationMeta(
    'bitrate',
  );
  late final GeneratedColumn<int> bitrate = GeneratedColumn<int>(
    'bitrate',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _sampleRateMeta = const VerificationMeta(
    'sampleRate',
  );
  late final GeneratedColumn<int> sampleRate = GeneratedColumn<int>(
    'sample_rate',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _hasCoverMeta = const VerificationMeta(
    'hasCover',
  );
  late final GeneratedColumn<bool> hasCover = GeneratedColumn<bool>(
    'has_cover',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT FALSE',
    defaultValue: const CustomExpression('FALSE'),
  );
  static const VerificationMeta _hasLyricsMeta = const VerificationMeta(
    'hasLyrics',
  );
  late final GeneratedColumn<bool> hasLyrics = GeneratedColumn<bool>(
    'has_lyrics',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT FALSE',
    defaultValue: const CustomExpression('FALSE'),
  );
  static const VerificationMeta _sortTitleMeta = const VerificationMeta(
    'sortTitle',
  );
  late final GeneratedColumn<String> sortTitle = GeneratedColumn<String>(
    'sort_title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _sortArtistMeta = const VerificationMeta(
    'sortArtist',
  );
  late final GeneratedColumn<String> sortArtist = GeneratedColumn<String>(
    'sort_artist',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _sortAlbumMeta = const VerificationMeta(
    'sortAlbum',
  );
  late final GeneratedColumn<String> sortAlbum = GeneratedColumn<String>(
    'sort_album',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    path,
    folder,
    size,
    modifiedMs,
    format,
    title,
    artist,
    album,
    albumArtist,
    genre,
    year,
    trackNo,
    discNo,
    durationMs,
    bitrate,
    sampleRate,
    hasCover,
    hasLyrics,
    sortTitle,
    sortArtist,
    sortAlbum,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tracks';
  @override
  VerificationContext validateIntegrity(
    Insertable<Track> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('path')) {
      context.handle(
        _pathMeta,
        path.isAcceptableOrUnknown(data['path']!, _pathMeta),
      );
    } else if (isInserting) {
      context.missing(_pathMeta);
    }
    if (data.containsKey('folder')) {
      context.handle(
        _folderMeta,
        folder.isAcceptableOrUnknown(data['folder']!, _folderMeta),
      );
    } else if (isInserting) {
      context.missing(_folderMeta);
    }
    if (data.containsKey('size')) {
      context.handle(
        _sizeMeta,
        size.isAcceptableOrUnknown(data['size']!, _sizeMeta),
      );
    } else if (isInserting) {
      context.missing(_sizeMeta);
    }
    if (data.containsKey('modified_ms')) {
      context.handle(
        _modifiedMsMeta,
        modifiedMs.isAcceptableOrUnknown(data['modified_ms']!, _modifiedMsMeta),
      );
    } else if (isInserting) {
      context.missing(_modifiedMsMeta);
    }
    if (data.containsKey('format')) {
      context.handle(
        _formatMeta,
        format.isAcceptableOrUnknown(data['format']!, _formatMeta),
      );
    } else if (isInserting) {
      context.missing(_formatMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('artist')) {
      context.handle(
        _artistMeta,
        artist.isAcceptableOrUnknown(data['artist']!, _artistMeta),
      );
    }
    if (data.containsKey('album')) {
      context.handle(
        _albumMeta,
        album.isAcceptableOrUnknown(data['album']!, _albumMeta),
      );
    }
    if (data.containsKey('album_artist')) {
      context.handle(
        _albumArtistMeta,
        albumArtist.isAcceptableOrUnknown(
          data['album_artist']!,
          _albumArtistMeta,
        ),
      );
    }
    if (data.containsKey('genre')) {
      context.handle(
        _genreMeta,
        genre.isAcceptableOrUnknown(data['genre']!, _genreMeta),
      );
    }
    if (data.containsKey('year')) {
      context.handle(
        _yearMeta,
        year.isAcceptableOrUnknown(data['year']!, _yearMeta),
      );
    }
    if (data.containsKey('track_no')) {
      context.handle(
        _trackNoMeta,
        trackNo.isAcceptableOrUnknown(data['track_no']!, _trackNoMeta),
      );
    }
    if (data.containsKey('disc_no')) {
      context.handle(
        _discNoMeta,
        discNo.isAcceptableOrUnknown(data['disc_no']!, _discNoMeta),
      );
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    if (data.containsKey('bitrate')) {
      context.handle(
        _bitrateMeta,
        bitrate.isAcceptableOrUnknown(data['bitrate']!, _bitrateMeta),
      );
    }
    if (data.containsKey('sample_rate')) {
      context.handle(
        _sampleRateMeta,
        sampleRate.isAcceptableOrUnknown(data['sample_rate']!, _sampleRateMeta),
      );
    }
    if (data.containsKey('has_cover')) {
      context.handle(
        _hasCoverMeta,
        hasCover.isAcceptableOrUnknown(data['has_cover']!, _hasCoverMeta),
      );
    }
    if (data.containsKey('has_lyrics')) {
      context.handle(
        _hasLyricsMeta,
        hasLyrics.isAcceptableOrUnknown(data['has_lyrics']!, _hasLyricsMeta),
      );
    }
    if (data.containsKey('sort_title')) {
      context.handle(
        _sortTitleMeta,
        sortTitle.isAcceptableOrUnknown(data['sort_title']!, _sortTitleMeta),
      );
    } else if (isInserting) {
      context.missing(_sortTitleMeta);
    }
    if (data.containsKey('sort_artist')) {
      context.handle(
        _sortArtistMeta,
        sortArtist.isAcceptableOrUnknown(data['sort_artist']!, _sortArtistMeta),
      );
    } else if (isInserting) {
      context.missing(_sortArtistMeta);
    }
    if (data.containsKey('sort_album')) {
      context.handle(
        _sortAlbumMeta,
        sortAlbum.isAcceptableOrUnknown(data['sort_album']!, _sortAlbumMeta),
      );
    } else if (isInserting) {
      context.missing(_sortAlbumMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Track map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Track(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      path: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path'],
      )!,
      folder: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}folder'],
      )!,
      size: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size'],
      )!,
      modifiedMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}modified_ms'],
      )!,
      format: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}format'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      artist: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artist'],
      ),
      album: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}album'],
      ),
      albumArtist: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}album_artist'],
      ),
      genre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}genre'],
      ),
      year: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}year'],
      ),
      trackNo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}track_no'],
      ),
      discNo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}disc_no'],
      ),
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      ),
      bitrate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bitrate'],
      ),
      sampleRate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sample_rate'],
      ),
      hasCover: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_cover'],
      )!,
      hasLyrics: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_lyrics'],
      )!,
      sortTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sort_title'],
      )!,
      sortArtist: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sort_artist'],
      )!,
      sortAlbum: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sort_album'],
      )!,
    );
  }

  @override
  Tracks createAlias(String alias) {
    return Tracks(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class Track extends DataClass implements Insertable<Track> {
  final int id;
  final String path;
  final String folder;
  final int size;
  final int modifiedMs;
  final String format;
  final String title;
  final String? artist;
  final String? album;
  final String? albumArtist;
  final String? genre;
  final int? year;
  final int? trackNo;
  final int? discNo;
  final int? durationMs;
  final int? bitrate;
  final int? sampleRate;
  final bool hasCover;
  final bool hasLyrics;

  /// Chaves de ordenação: minúsculas e sem acentos, calculadas no Dart
  /// (o NOCASE do SQLite só entende A–Z).
  final String sortTitle;
  final String sortArtist;
  final String sortAlbum;
  const Track({
    required this.id,
    required this.path,
    required this.folder,
    required this.size,
    required this.modifiedMs,
    required this.format,
    required this.title,
    this.artist,
    this.album,
    this.albumArtist,
    this.genre,
    this.year,
    this.trackNo,
    this.discNo,
    this.durationMs,
    this.bitrate,
    this.sampleRate,
    required this.hasCover,
    required this.hasLyrics,
    required this.sortTitle,
    required this.sortArtist,
    required this.sortAlbum,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['path'] = Variable<String>(path);
    map['folder'] = Variable<String>(folder);
    map['size'] = Variable<int>(size);
    map['modified_ms'] = Variable<int>(modifiedMs);
    map['format'] = Variable<String>(format);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || artist != null) {
      map['artist'] = Variable<String>(artist);
    }
    if (!nullToAbsent || album != null) {
      map['album'] = Variable<String>(album);
    }
    if (!nullToAbsent || albumArtist != null) {
      map['album_artist'] = Variable<String>(albumArtist);
    }
    if (!nullToAbsent || genre != null) {
      map['genre'] = Variable<String>(genre);
    }
    if (!nullToAbsent || year != null) {
      map['year'] = Variable<int>(year);
    }
    if (!nullToAbsent || trackNo != null) {
      map['track_no'] = Variable<int>(trackNo);
    }
    if (!nullToAbsent || discNo != null) {
      map['disc_no'] = Variable<int>(discNo);
    }
    if (!nullToAbsent || durationMs != null) {
      map['duration_ms'] = Variable<int>(durationMs);
    }
    if (!nullToAbsent || bitrate != null) {
      map['bitrate'] = Variable<int>(bitrate);
    }
    if (!nullToAbsent || sampleRate != null) {
      map['sample_rate'] = Variable<int>(sampleRate);
    }
    map['has_cover'] = Variable<bool>(hasCover);
    map['has_lyrics'] = Variable<bool>(hasLyrics);
    map['sort_title'] = Variable<String>(sortTitle);
    map['sort_artist'] = Variable<String>(sortArtist);
    map['sort_album'] = Variable<String>(sortAlbum);
    return map;
  }

  TracksCompanion toCompanion(bool nullToAbsent) {
    return TracksCompanion(
      id: Value(id),
      path: Value(path),
      folder: Value(folder),
      size: Value(size),
      modifiedMs: Value(modifiedMs),
      format: Value(format),
      title: Value(title),
      artist: artist == null && nullToAbsent
          ? const Value.absent()
          : Value(artist),
      album: album == null && nullToAbsent
          ? const Value.absent()
          : Value(album),
      albumArtist: albumArtist == null && nullToAbsent
          ? const Value.absent()
          : Value(albumArtist),
      genre: genre == null && nullToAbsent
          ? const Value.absent()
          : Value(genre),
      year: year == null && nullToAbsent ? const Value.absent() : Value(year),
      trackNo: trackNo == null && nullToAbsent
          ? const Value.absent()
          : Value(trackNo),
      discNo: discNo == null && nullToAbsent
          ? const Value.absent()
          : Value(discNo),
      durationMs: durationMs == null && nullToAbsent
          ? const Value.absent()
          : Value(durationMs),
      bitrate: bitrate == null && nullToAbsent
          ? const Value.absent()
          : Value(bitrate),
      sampleRate: sampleRate == null && nullToAbsent
          ? const Value.absent()
          : Value(sampleRate),
      hasCover: Value(hasCover),
      hasLyrics: Value(hasLyrics),
      sortTitle: Value(sortTitle),
      sortArtist: Value(sortArtist),
      sortAlbum: Value(sortAlbum),
    );
  }

  factory Track.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Track(
      id: serializer.fromJson<int>(json['id']),
      path: serializer.fromJson<String>(json['path']),
      folder: serializer.fromJson<String>(json['folder']),
      size: serializer.fromJson<int>(json['size']),
      modifiedMs: serializer.fromJson<int>(json['modified_ms']),
      format: serializer.fromJson<String>(json['format']),
      title: serializer.fromJson<String>(json['title']),
      artist: serializer.fromJson<String?>(json['artist']),
      album: serializer.fromJson<String?>(json['album']),
      albumArtist: serializer.fromJson<String?>(json['album_artist']),
      genre: serializer.fromJson<String?>(json['genre']),
      year: serializer.fromJson<int?>(json['year']),
      trackNo: serializer.fromJson<int?>(json['track_no']),
      discNo: serializer.fromJson<int?>(json['disc_no']),
      durationMs: serializer.fromJson<int?>(json['duration_ms']),
      bitrate: serializer.fromJson<int?>(json['bitrate']),
      sampleRate: serializer.fromJson<int?>(json['sample_rate']),
      hasCover: serializer.fromJson<bool>(json['has_cover']),
      hasLyrics: serializer.fromJson<bool>(json['has_lyrics']),
      sortTitle: serializer.fromJson<String>(json['sort_title']),
      sortArtist: serializer.fromJson<String>(json['sort_artist']),
      sortAlbum: serializer.fromJson<String>(json['sort_album']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'path': serializer.toJson<String>(path),
      'folder': serializer.toJson<String>(folder),
      'size': serializer.toJson<int>(size),
      'modified_ms': serializer.toJson<int>(modifiedMs),
      'format': serializer.toJson<String>(format),
      'title': serializer.toJson<String>(title),
      'artist': serializer.toJson<String?>(artist),
      'album': serializer.toJson<String?>(album),
      'album_artist': serializer.toJson<String?>(albumArtist),
      'genre': serializer.toJson<String?>(genre),
      'year': serializer.toJson<int?>(year),
      'track_no': serializer.toJson<int?>(trackNo),
      'disc_no': serializer.toJson<int?>(discNo),
      'duration_ms': serializer.toJson<int?>(durationMs),
      'bitrate': serializer.toJson<int?>(bitrate),
      'sample_rate': serializer.toJson<int?>(sampleRate),
      'has_cover': serializer.toJson<bool>(hasCover),
      'has_lyrics': serializer.toJson<bool>(hasLyrics),
      'sort_title': serializer.toJson<String>(sortTitle),
      'sort_artist': serializer.toJson<String>(sortArtist),
      'sort_album': serializer.toJson<String>(sortAlbum),
    };
  }

  Track copyWith({
    int? id,
    String? path,
    String? folder,
    int? size,
    int? modifiedMs,
    String? format,
    String? title,
    Value<String?> artist = const Value.absent(),
    Value<String?> album = const Value.absent(),
    Value<String?> albumArtist = const Value.absent(),
    Value<String?> genre = const Value.absent(),
    Value<int?> year = const Value.absent(),
    Value<int?> trackNo = const Value.absent(),
    Value<int?> discNo = const Value.absent(),
    Value<int?> durationMs = const Value.absent(),
    Value<int?> bitrate = const Value.absent(),
    Value<int?> sampleRate = const Value.absent(),
    bool? hasCover,
    bool? hasLyrics,
    String? sortTitle,
    String? sortArtist,
    String? sortAlbum,
  }) => Track(
    id: id ?? this.id,
    path: path ?? this.path,
    folder: folder ?? this.folder,
    size: size ?? this.size,
    modifiedMs: modifiedMs ?? this.modifiedMs,
    format: format ?? this.format,
    title: title ?? this.title,
    artist: artist.present ? artist.value : this.artist,
    album: album.present ? album.value : this.album,
    albumArtist: albumArtist.present ? albumArtist.value : this.albumArtist,
    genre: genre.present ? genre.value : this.genre,
    year: year.present ? year.value : this.year,
    trackNo: trackNo.present ? trackNo.value : this.trackNo,
    discNo: discNo.present ? discNo.value : this.discNo,
    durationMs: durationMs.present ? durationMs.value : this.durationMs,
    bitrate: bitrate.present ? bitrate.value : this.bitrate,
    sampleRate: sampleRate.present ? sampleRate.value : this.sampleRate,
    hasCover: hasCover ?? this.hasCover,
    hasLyrics: hasLyrics ?? this.hasLyrics,
    sortTitle: sortTitle ?? this.sortTitle,
    sortArtist: sortArtist ?? this.sortArtist,
    sortAlbum: sortAlbum ?? this.sortAlbum,
  );
  Track copyWithCompanion(TracksCompanion data) {
    return Track(
      id: data.id.present ? data.id.value : this.id,
      path: data.path.present ? data.path.value : this.path,
      folder: data.folder.present ? data.folder.value : this.folder,
      size: data.size.present ? data.size.value : this.size,
      modifiedMs: data.modifiedMs.present
          ? data.modifiedMs.value
          : this.modifiedMs,
      format: data.format.present ? data.format.value : this.format,
      title: data.title.present ? data.title.value : this.title,
      artist: data.artist.present ? data.artist.value : this.artist,
      album: data.album.present ? data.album.value : this.album,
      albumArtist: data.albumArtist.present
          ? data.albumArtist.value
          : this.albumArtist,
      genre: data.genre.present ? data.genre.value : this.genre,
      year: data.year.present ? data.year.value : this.year,
      trackNo: data.trackNo.present ? data.trackNo.value : this.trackNo,
      discNo: data.discNo.present ? data.discNo.value : this.discNo,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      bitrate: data.bitrate.present ? data.bitrate.value : this.bitrate,
      sampleRate: data.sampleRate.present
          ? data.sampleRate.value
          : this.sampleRate,
      hasCover: data.hasCover.present ? data.hasCover.value : this.hasCover,
      hasLyrics: data.hasLyrics.present ? data.hasLyrics.value : this.hasLyrics,
      sortTitle: data.sortTitle.present ? data.sortTitle.value : this.sortTitle,
      sortArtist: data.sortArtist.present
          ? data.sortArtist.value
          : this.sortArtist,
      sortAlbum: data.sortAlbum.present ? data.sortAlbum.value : this.sortAlbum,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Track(')
          ..write('id: $id, ')
          ..write('path: $path, ')
          ..write('folder: $folder, ')
          ..write('size: $size, ')
          ..write('modifiedMs: $modifiedMs, ')
          ..write('format: $format, ')
          ..write('title: $title, ')
          ..write('artist: $artist, ')
          ..write('album: $album, ')
          ..write('albumArtist: $albumArtist, ')
          ..write('genre: $genre, ')
          ..write('year: $year, ')
          ..write('trackNo: $trackNo, ')
          ..write('discNo: $discNo, ')
          ..write('durationMs: $durationMs, ')
          ..write('bitrate: $bitrate, ')
          ..write('sampleRate: $sampleRate, ')
          ..write('hasCover: $hasCover, ')
          ..write('hasLyrics: $hasLyrics, ')
          ..write('sortTitle: $sortTitle, ')
          ..write('sortArtist: $sortArtist, ')
          ..write('sortAlbum: $sortAlbum')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    path,
    folder,
    size,
    modifiedMs,
    format,
    title,
    artist,
    album,
    albumArtist,
    genre,
    year,
    trackNo,
    discNo,
    durationMs,
    bitrate,
    sampleRate,
    hasCover,
    hasLyrics,
    sortTitle,
    sortArtist,
    sortAlbum,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Track &&
          other.id == this.id &&
          other.path == this.path &&
          other.folder == this.folder &&
          other.size == this.size &&
          other.modifiedMs == this.modifiedMs &&
          other.format == this.format &&
          other.title == this.title &&
          other.artist == this.artist &&
          other.album == this.album &&
          other.albumArtist == this.albumArtist &&
          other.genre == this.genre &&
          other.year == this.year &&
          other.trackNo == this.trackNo &&
          other.discNo == this.discNo &&
          other.durationMs == this.durationMs &&
          other.bitrate == this.bitrate &&
          other.sampleRate == this.sampleRate &&
          other.hasCover == this.hasCover &&
          other.hasLyrics == this.hasLyrics &&
          other.sortTitle == this.sortTitle &&
          other.sortArtist == this.sortArtist &&
          other.sortAlbum == this.sortAlbum);
}

class TracksCompanion extends UpdateCompanion<Track> {
  final Value<int> id;
  final Value<String> path;
  final Value<String> folder;
  final Value<int> size;
  final Value<int> modifiedMs;
  final Value<String> format;
  final Value<String> title;
  final Value<String?> artist;
  final Value<String?> album;
  final Value<String?> albumArtist;
  final Value<String?> genre;
  final Value<int?> year;
  final Value<int?> trackNo;
  final Value<int?> discNo;
  final Value<int?> durationMs;
  final Value<int?> bitrate;
  final Value<int?> sampleRate;
  final Value<bool> hasCover;
  final Value<bool> hasLyrics;
  final Value<String> sortTitle;
  final Value<String> sortArtist;
  final Value<String> sortAlbum;
  const TracksCompanion({
    this.id = const Value.absent(),
    this.path = const Value.absent(),
    this.folder = const Value.absent(),
    this.size = const Value.absent(),
    this.modifiedMs = const Value.absent(),
    this.format = const Value.absent(),
    this.title = const Value.absent(),
    this.artist = const Value.absent(),
    this.album = const Value.absent(),
    this.albumArtist = const Value.absent(),
    this.genre = const Value.absent(),
    this.year = const Value.absent(),
    this.trackNo = const Value.absent(),
    this.discNo = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.bitrate = const Value.absent(),
    this.sampleRate = const Value.absent(),
    this.hasCover = const Value.absent(),
    this.hasLyrics = const Value.absent(),
    this.sortTitle = const Value.absent(),
    this.sortArtist = const Value.absent(),
    this.sortAlbum = const Value.absent(),
  });
  TracksCompanion.insert({
    this.id = const Value.absent(),
    required String path,
    required String folder,
    required int size,
    required int modifiedMs,
    required String format,
    required String title,
    this.artist = const Value.absent(),
    this.album = const Value.absent(),
    this.albumArtist = const Value.absent(),
    this.genre = const Value.absent(),
    this.year = const Value.absent(),
    this.trackNo = const Value.absent(),
    this.discNo = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.bitrate = const Value.absent(),
    this.sampleRate = const Value.absent(),
    this.hasCover = const Value.absent(),
    this.hasLyrics = const Value.absent(),
    required String sortTitle,
    required String sortArtist,
    required String sortAlbum,
  }) : path = Value(path),
       folder = Value(folder),
       size = Value(size),
       modifiedMs = Value(modifiedMs),
       format = Value(format),
       title = Value(title),
       sortTitle = Value(sortTitle),
       sortArtist = Value(sortArtist),
       sortAlbum = Value(sortAlbum);
  static Insertable<Track> custom({
    Expression<int>? id,
    Expression<String>? path,
    Expression<String>? folder,
    Expression<int>? size,
    Expression<int>? modifiedMs,
    Expression<String>? format,
    Expression<String>? title,
    Expression<String>? artist,
    Expression<String>? album,
    Expression<String>? albumArtist,
    Expression<String>? genre,
    Expression<int>? year,
    Expression<int>? trackNo,
    Expression<int>? discNo,
    Expression<int>? durationMs,
    Expression<int>? bitrate,
    Expression<int>? sampleRate,
    Expression<bool>? hasCover,
    Expression<bool>? hasLyrics,
    Expression<String>? sortTitle,
    Expression<String>? sortArtist,
    Expression<String>? sortAlbum,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (path != null) 'path': path,
      if (folder != null) 'folder': folder,
      if (size != null) 'size': size,
      if (modifiedMs != null) 'modified_ms': modifiedMs,
      if (format != null) 'format': format,
      if (title != null) 'title': title,
      if (artist != null) 'artist': artist,
      if (album != null) 'album': album,
      if (albumArtist != null) 'album_artist': albumArtist,
      if (genre != null) 'genre': genre,
      if (year != null) 'year': year,
      if (trackNo != null) 'track_no': trackNo,
      if (discNo != null) 'disc_no': discNo,
      if (durationMs != null) 'duration_ms': durationMs,
      if (bitrate != null) 'bitrate': bitrate,
      if (sampleRate != null) 'sample_rate': sampleRate,
      if (hasCover != null) 'has_cover': hasCover,
      if (hasLyrics != null) 'has_lyrics': hasLyrics,
      if (sortTitle != null) 'sort_title': sortTitle,
      if (sortArtist != null) 'sort_artist': sortArtist,
      if (sortAlbum != null) 'sort_album': sortAlbum,
    });
  }

  TracksCompanion copyWith({
    Value<int>? id,
    Value<String>? path,
    Value<String>? folder,
    Value<int>? size,
    Value<int>? modifiedMs,
    Value<String>? format,
    Value<String>? title,
    Value<String?>? artist,
    Value<String?>? album,
    Value<String?>? albumArtist,
    Value<String?>? genre,
    Value<int?>? year,
    Value<int?>? trackNo,
    Value<int?>? discNo,
    Value<int?>? durationMs,
    Value<int?>? bitrate,
    Value<int?>? sampleRate,
    Value<bool>? hasCover,
    Value<bool>? hasLyrics,
    Value<String>? sortTitle,
    Value<String>? sortArtist,
    Value<String>? sortAlbum,
  }) {
    return TracksCompanion(
      id: id ?? this.id,
      path: path ?? this.path,
      folder: folder ?? this.folder,
      size: size ?? this.size,
      modifiedMs: modifiedMs ?? this.modifiedMs,
      format: format ?? this.format,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      album: album ?? this.album,
      albumArtist: albumArtist ?? this.albumArtist,
      genre: genre ?? this.genre,
      year: year ?? this.year,
      trackNo: trackNo ?? this.trackNo,
      discNo: discNo ?? this.discNo,
      durationMs: durationMs ?? this.durationMs,
      bitrate: bitrate ?? this.bitrate,
      sampleRate: sampleRate ?? this.sampleRate,
      hasCover: hasCover ?? this.hasCover,
      hasLyrics: hasLyrics ?? this.hasLyrics,
      sortTitle: sortTitle ?? this.sortTitle,
      sortArtist: sortArtist ?? this.sortArtist,
      sortAlbum: sortAlbum ?? this.sortAlbum,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (folder.present) {
      map['folder'] = Variable<String>(folder.value);
    }
    if (size.present) {
      map['size'] = Variable<int>(size.value);
    }
    if (modifiedMs.present) {
      map['modified_ms'] = Variable<int>(modifiedMs.value);
    }
    if (format.present) {
      map['format'] = Variable<String>(format.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (artist.present) {
      map['artist'] = Variable<String>(artist.value);
    }
    if (album.present) {
      map['album'] = Variable<String>(album.value);
    }
    if (albumArtist.present) {
      map['album_artist'] = Variable<String>(albumArtist.value);
    }
    if (genre.present) {
      map['genre'] = Variable<String>(genre.value);
    }
    if (year.present) {
      map['year'] = Variable<int>(year.value);
    }
    if (trackNo.present) {
      map['track_no'] = Variable<int>(trackNo.value);
    }
    if (discNo.present) {
      map['disc_no'] = Variable<int>(discNo.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (bitrate.present) {
      map['bitrate'] = Variable<int>(bitrate.value);
    }
    if (sampleRate.present) {
      map['sample_rate'] = Variable<int>(sampleRate.value);
    }
    if (hasCover.present) {
      map['has_cover'] = Variable<bool>(hasCover.value);
    }
    if (hasLyrics.present) {
      map['has_lyrics'] = Variable<bool>(hasLyrics.value);
    }
    if (sortTitle.present) {
      map['sort_title'] = Variable<String>(sortTitle.value);
    }
    if (sortArtist.present) {
      map['sort_artist'] = Variable<String>(sortArtist.value);
    }
    if (sortAlbum.present) {
      map['sort_album'] = Variable<String>(sortAlbum.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TracksCompanion(')
          ..write('id: $id, ')
          ..write('path: $path, ')
          ..write('folder: $folder, ')
          ..write('size: $size, ')
          ..write('modifiedMs: $modifiedMs, ')
          ..write('format: $format, ')
          ..write('title: $title, ')
          ..write('artist: $artist, ')
          ..write('album: $album, ')
          ..write('albumArtist: $albumArtist, ')
          ..write('genre: $genre, ')
          ..write('year: $year, ')
          ..write('trackNo: $trackNo, ')
          ..write('discNo: $discNo, ')
          ..write('durationMs: $durationMs, ')
          ..write('bitrate: $bitrate, ')
          ..write('sampleRate: $sampleRate, ')
          ..write('hasCover: $hasCover, ')
          ..write('hasLyrics: $hasLyrics, ')
          ..write('sortTitle: $sortTitle, ')
          ..write('sortArtist: $sortArtist, ')
          ..write('sortAlbum: $sortAlbum')
          ..write(')'))
        .toString();
  }
}

class TracksFts extends Table
    with TableInfo<TracksFts, TracksFt>, VirtualTableInfo<TracksFts, TracksFt> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  TracksFts(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _artistMeta = const VerificationMeta('artist');
  late final GeneratedColumn<String> artist = GeneratedColumn<String>(
    'artist',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _albumMeta = const VerificationMeta('album');
  late final GeneratedColumn<String> album = GeneratedColumn<String>(
    'album',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [title, artist, album];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tracks_fts';
  @override
  VerificationContext validateIntegrity(
    Insertable<TracksFt> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('artist')) {
      context.handle(
        _artistMeta,
        artist.isAcceptableOrUnknown(data['artist']!, _artistMeta),
      );
    }
    if (data.containsKey('album')) {
      context.handle(
        _albumMeta,
        album.isAcceptableOrUnknown(data['album']!, _albumMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => const {};
  @override
  TracksFt map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TracksFt(
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      ),
      artist: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artist'],
      ),
      album: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}album'],
      ),
    );
  }

  @override
  TracksFts createAlias(String alias) {
    return TracksFts(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
  @override
  String get moduleAndArgs =>
      'fts5(title, artist, album, content = \'tracks\', content_rowid = \'id\', tokenize = \'unicode61 remove_diacritics 2\')';
}

class TracksFt extends DataClass implements Insertable<TracksFt> {
  final String? title;
  final String? artist;
  final String? album;
  const TracksFt({this.title, this.artist, this.album});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    if (!nullToAbsent || artist != null) {
      map['artist'] = Variable<String>(artist);
    }
    if (!nullToAbsent || album != null) {
      map['album'] = Variable<String>(album);
    }
    return map;
  }

  TracksFtsCompanion toCompanion(bool nullToAbsent) {
    return TracksFtsCompanion(
      title: title == null && nullToAbsent
          ? const Value.absent()
          : Value(title),
      artist: artist == null && nullToAbsent
          ? const Value.absent()
          : Value(artist),
      album: album == null && nullToAbsent
          ? const Value.absent()
          : Value(album),
    );
  }

  factory TracksFt.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TracksFt(
      title: serializer.fromJson<String?>(json['title']),
      artist: serializer.fromJson<String?>(json['artist']),
      album: serializer.fromJson<String?>(json['album']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'title': serializer.toJson<String?>(title),
      'artist': serializer.toJson<String?>(artist),
      'album': serializer.toJson<String?>(album),
    };
  }

  TracksFt copyWith({
    Value<String?> title = const Value.absent(),
    Value<String?> artist = const Value.absent(),
    Value<String?> album = const Value.absent(),
  }) => TracksFt(
    title: title.present ? title.value : this.title,
    artist: artist.present ? artist.value : this.artist,
    album: album.present ? album.value : this.album,
  );
  TracksFt copyWithCompanion(TracksFtsCompanion data) {
    return TracksFt(
      title: data.title.present ? data.title.value : this.title,
      artist: data.artist.present ? data.artist.value : this.artist,
      album: data.album.present ? data.album.value : this.album,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TracksFt(')
          ..write('title: $title, ')
          ..write('artist: $artist, ')
          ..write('album: $album')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(title, artist, album);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TracksFt &&
          other.title == this.title &&
          other.artist == this.artist &&
          other.album == this.album);
}

class TracksFtsCompanion extends UpdateCompanion<TracksFt> {
  final Value<String?> title;
  final Value<String?> artist;
  final Value<String?> album;
  final Value<int> rowid;
  const TracksFtsCompanion({
    this.title = const Value.absent(),
    this.artist = const Value.absent(),
    this.album = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TracksFtsCompanion.insert({
    this.title = const Value.absent(),
    this.artist = const Value.absent(),
    this.album = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  static Insertable<TracksFt> custom({
    Expression<String>? title,
    Expression<String>? artist,
    Expression<String>? album,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (title != null) 'title': title,
      if (artist != null) 'artist': artist,
      if (album != null) 'album': album,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TracksFtsCompanion copyWith({
    Value<String?>? title,
    Value<String?>? artist,
    Value<String?>? album,
    Value<int>? rowid,
  }) {
    return TracksFtsCompanion(
      title: title ?? this.title,
      artist: artist ?? this.artist,
      album: album ?? this.album,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (artist.present) {
      map['artist'] = Variable<String>(artist.value);
    }
    if (album.present) {
      map['album'] = Variable<String>(album.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TracksFtsCompanion(')
          ..write('title: $title, ')
          ..write('artist: $artist, ')
          ..write('album: $album, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$LibraryDb extends GeneratedDatabase {
  _$LibraryDb(QueryExecutor e) : super(e);
  $LibraryDbManager get managers => $LibraryDbManager(this);
  late final Tracks tracks = Tracks(this);
  late final Index tracksByTitle = Index(
    'tracks_by_title',
    'CREATE INDEX tracks_by_title ON tracks (sort_title)',
  );
  late final Index tracksByAlbum = Index(
    'tracks_by_album',
    'CREATE INDEX tracks_by_album ON tracks (sort_album, disc_no, track_no)',
  );
  late final Index tracksByArtist = Index(
    'tracks_by_artist',
    'CREATE INDEX tracks_by_artist ON tracks (sort_artist)',
  );
  late final Index tracksByFolder = Index(
    'tracks_by_folder',
    'CREATE INDEX tracks_by_folder ON tracks (folder)',
  );
  late final TracksFts tracksFts = TracksFts(this);
  late final Trigger tracksFtsInsert = Trigger(
    'CREATE TRIGGER tracks_fts_insert AFTER INSERT ON tracks BEGIN INSERT INTO tracks_fts ("rowid", title, artist, album) VALUES (new.id, new.title, new.artist, new.album);END',
    'tracks_fts_insert',
  );
  late final Trigger tracksFtsDelete = Trigger(
    'CREATE TRIGGER tracks_fts_delete AFTER DELETE ON tracks BEGIN INSERT INTO tracks_fts (tracks_fts, "rowid", title, artist, album) VALUES (\'delete\', old.id, old.title, old.artist, old.album);END',
    'tracks_fts_delete',
  );
  late final Trigger tracksFtsUpdate = Trigger(
    'CREATE TRIGGER tracks_fts_update AFTER UPDATE ON tracks BEGIN INSERT INTO tracks_fts (tracks_fts, "rowid", title, artist, album) VALUES (\'delete\', old.id, old.title, old.artist, old.album);INSERT INTO tracks_fts ("rowid", title, artist, album) VALUES (new.id, new.title, new.artist, new.album);END',
    'tracks_fts_update',
  );
  Selectable<Track> allTracks() {
    return customSelect(
      'SELECT * FROM tracks ORDER BY sort_title, id',
      variables: [],
      readsFrom: {this.tracks},
    ).asyncMap(this.tracks.mapFromRow);
  }

  Selectable<AlbumListResult> albumList() {
    return customSelect(
      'SELECT sort_album, MIN(album) AS album, COALESCE(MIN(album_artist), MIN(artist)) AS artist, COUNT(*) AS tracks, MAX(year) AS year FROM tracks GROUP BY sort_album, COALESCE(album_artist, \'\') ORDER BY sort_album',
      variables: [],
      readsFrom: {this.tracks},
    ).map(
      (QueryRow row) => AlbumListResult(
        sortAlbum: row.read<String>('sort_album'),
        album: row.readNullable<String>('album'),
        artist: row.readNullable<String>('artist'),
        tracks: row.read<int>('tracks'),
        year: row.readNullable<int>('year'),
      ),
    );
  }

  Selectable<Track> albumTracks(String sortAlbum) {
    return customSelect(
      'SELECT * FROM tracks WHERE sort_album = ?1 ORDER BY disc_no, track_no, sort_title',
      variables: [Variable<String>(sortAlbum)],
      readsFrom: {this.tracks},
    ).asyncMap(this.tracks.mapFromRow);
  }

  Selectable<ArtistListResult> artistList() {
    return customSelect(
      'SELECT sort_artist, MIN(artist) AS artist, COUNT(*) AS tracks, COUNT(DISTINCT sort_album) AS albums FROM tracks GROUP BY sort_artist ORDER BY sort_artist',
      variables: [],
      readsFrom: {this.tracks},
    ).map(
      (QueryRow row) => ArtistListResult(
        sortArtist: row.read<String>('sort_artist'),
        artist: row.readNullable<String>('artist'),
        tracks: row.read<int>('tracks'),
        albums: row.read<int>('albums'),
      ),
    );
  }

  Selectable<FolderListResult> folderList() {
    return customSelect(
      'SELECT folder, COUNT(*) AS tracks FROM tracks GROUP BY folder ORDER BY folder',
      variables: [],
      readsFrom: {this.tracks},
    ).map(
      (QueryRow row) => FolderListResult(
        folder: row.read<String>('folder'),
        tracks: row.read<int>('tracks'),
      ),
    );
  }

  Selectable<Track> searchTracks(String query, int limit) {
    return customSelect(
      'SELECT t.* FROM tracks_fts INNER JOIN tracks AS t ON t.id = tracks_fts."rowid" WHERE tracks_fts MATCH ?1 ORDER BY rank LIMIT ?2',
      variables: [Variable<String>(query), Variable<int>(limit)],
      readsFrom: {this.tracksFts, this.tracks},
    ).asyncMap(this.tracks.mapFromRow);
  }

  Selectable<int> countSearch(String query) {
    return customSelect(
      'SELECT COUNT(*) AS _c0 FROM tracks_fts WHERE tracks_fts MATCH ?1',
      variables: [Variable<String>(query)],
      readsFrom: {this.tracksFts},
    ).map((QueryRow row) => row.read<int>('_c0'));
  }

  Selectable<int> countTracks() {
    return customSelect(
      'SELECT COUNT(*) AS _c0 FROM tracks',
      variables: [],
      readsFrom: {this.tracks},
    ).map((QueryRow row) => row.read<int>('_c0'));
  }

  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    tracks,
    tracksByTitle,
    tracksByAlbum,
    tracksByArtist,
    tracksByFolder,
    tracksFts,
    tracksFtsInsert,
    tracksFtsDelete,
    tracksFtsUpdate,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tracks',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [TableUpdate('tracks_fts', kind: UpdateKind.insert)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tracks',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('tracks_fts', kind: UpdateKind.insert)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tracks',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('tracks_fts', kind: UpdateKind.insert)],
    ),
  ]);
}

typedef $TracksCreateCompanionBuilder = TracksCompanion Function({
  Value<int> id,
  required String path,
  required String folder,
  required int size,
  required int modifiedMs,
  required String format,
  required String title,
  Value<String?> artist,
  Value<String?> album,
  Value<String?> albumArtist,
  Value<String?> genre,
  Value<int?> year,
  Value<int?> trackNo,
  Value<int?> discNo,
  Value<int?> durationMs,
  Value<int?> bitrate,
  Value<int?> sampleRate,
  Value<bool> hasCover,
  Value<bool> hasLyrics,
  required String sortTitle,
  required String sortArtist,
  required String sortAlbum,
});
typedef $TracksUpdateCompanionBuilder = TracksCompanion Function({
  Value<int> id,
  Value<String> path,
  Value<String> folder,
  Value<int> size,
  Value<int> modifiedMs,
  Value<String> format,
  Value<String> title,
  Value<String?> artist,
  Value<String?> album,
  Value<String?> albumArtist,
  Value<String?> genre,
  Value<int?> year,
  Value<int?> trackNo,
  Value<int?> discNo,
  Value<int?> durationMs,
  Value<int?> bitrate,
  Value<int?> sampleRate,
  Value<bool> hasCover,
  Value<bool> hasLyrics,
  Value<String> sortTitle,
  Value<String> sortArtist,
  Value<String> sortAlbum,
});

class $TracksFilterComposer extends Composer<_$LibraryDb, Tracks> {
  $TracksFilterComposer({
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

  ColumnFilters<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get folder => $composableBuilder(
    column: $table.folder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get size => $composableBuilder(
    column: $table.size,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get modifiedMs => $composableBuilder(
    column: $table.modifiedMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get artist => $composableBuilder(
    column: $table.artist,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get album => $composableBuilder(
    column: $table.album,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get albumArtist => $composableBuilder(
    column: $table.albumArtist,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get genre => $composableBuilder(
    column: $table.genre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get trackNo => $composableBuilder(
    column: $table.trackNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get discNo => $composableBuilder(
    column: $table.discNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bitrate => $composableBuilder(
    column: $table.bitrate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sampleRate => $composableBuilder(
    column: $table.sampleRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasCover => $composableBuilder(
    column: $table.hasCover,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasLyrics => $composableBuilder(
    column: $table.hasLyrics,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sortTitle => $composableBuilder(
    column: $table.sortTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sortArtist => $composableBuilder(
    column: $table.sortArtist,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sortAlbum => $composableBuilder(
    column: $table.sortAlbum,
    builder: (column) => ColumnFilters(column),
  );
}

class $TracksOrderingComposer extends Composer<_$LibraryDb, Tracks> {
  $TracksOrderingComposer({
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

  ColumnOrderings<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get folder => $composableBuilder(
    column: $table.folder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get size => $composableBuilder(
    column: $table.size,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get modifiedMs => $composableBuilder(
    column: $table.modifiedMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get artist => $composableBuilder(
    column: $table.artist,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get album => $composableBuilder(
    column: $table.album,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get albumArtist => $composableBuilder(
    column: $table.albumArtist,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get genre => $composableBuilder(
    column: $table.genre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get trackNo => $composableBuilder(
    column: $table.trackNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get discNo => $composableBuilder(
    column: $table.discNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bitrate => $composableBuilder(
    column: $table.bitrate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sampleRate => $composableBuilder(
    column: $table.sampleRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasCover => $composableBuilder(
    column: $table.hasCover,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasLyrics => $composableBuilder(
    column: $table.hasLyrics,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sortTitle => $composableBuilder(
    column: $table.sortTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sortArtist => $composableBuilder(
    column: $table.sortArtist,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sortAlbum => $composableBuilder(
    column: $table.sortAlbum,
    builder: (column) => ColumnOrderings(column),
  );
}

class $TracksAnnotationComposer extends Composer<_$LibraryDb, Tracks> {
  $TracksAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<String> get folder =>
      $composableBuilder(column: $table.folder, builder: (column) => column);

  GeneratedColumn<int> get size =>
      $composableBuilder(column: $table.size, builder: (column) => column);

  GeneratedColumn<int> get modifiedMs => $composableBuilder(
    column: $table.modifiedMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get format =>
      $composableBuilder(column: $table.format, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get artist =>
      $composableBuilder(column: $table.artist, builder: (column) => column);

  GeneratedColumn<String> get album =>
      $composableBuilder(column: $table.album, builder: (column) => column);

  GeneratedColumn<String> get albumArtist => $composableBuilder(
    column: $table.albumArtist,
    builder: (column) => column,
  );

  GeneratedColumn<String> get genre =>
      $composableBuilder(column: $table.genre, builder: (column) => column);

  GeneratedColumn<int> get year =>
      $composableBuilder(column: $table.year, builder: (column) => column);

  GeneratedColumn<int> get trackNo =>
      $composableBuilder(column: $table.trackNo, builder: (column) => column);

  GeneratedColumn<int> get discNo =>
      $composableBuilder(column: $table.discNo, builder: (column) => column);

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get bitrate =>
      $composableBuilder(column: $table.bitrate, builder: (column) => column);

  GeneratedColumn<int> get sampleRate => $composableBuilder(
    column: $table.sampleRate,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get hasCover =>
      $composableBuilder(column: $table.hasCover, builder: (column) => column);

  GeneratedColumn<bool> get hasLyrics =>
      $composableBuilder(column: $table.hasLyrics, builder: (column) => column);

  GeneratedColumn<String> get sortTitle =>
      $composableBuilder(column: $table.sortTitle, builder: (column) => column);

  GeneratedColumn<String> get sortArtist => $composableBuilder(
    column: $table.sortArtist,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sortAlbum =>
      $composableBuilder(column: $table.sortAlbum, builder: (column) => column);
}

class $TracksTableManager
    extends
        RootTableManager<
          _$LibraryDb,
          Tracks,
          Track,
          $TracksFilterComposer,
          $TracksOrderingComposer,
          $TracksAnnotationComposer,
          $TracksCreateCompanionBuilder,
          $TracksUpdateCompanionBuilder,
          (Track, BaseReferences<_$LibraryDb, Tracks, Track>),
          Track,
          PrefetchHooks Function()
        > {
  $TracksTableManager(_$LibraryDb db, Tracks table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $TracksFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $TracksOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $TracksAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> path = const Value.absent(),
                Value<String> folder = const Value.absent(),
                Value<int> size = const Value.absent(),
                Value<int> modifiedMs = const Value.absent(),
                Value<String> format = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> artist = const Value.absent(),
                Value<String?> album = const Value.absent(),
                Value<String?> albumArtist = const Value.absent(),
                Value<String?> genre = const Value.absent(),
                Value<int?> year = const Value.absent(),
                Value<int?> trackNo = const Value.absent(),
                Value<int?> discNo = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<int?> bitrate = const Value.absent(),
                Value<int?> sampleRate = const Value.absent(),
                Value<bool> hasCover = const Value.absent(),
                Value<bool> hasLyrics = const Value.absent(),
                Value<String> sortTitle = const Value.absent(),
                Value<String> sortArtist = const Value.absent(),
                Value<String> sortAlbum = const Value.absent(),
              }) => TracksCompanion(
                id: id,
                path: path,
                folder: folder,
                size: size,
                modifiedMs: modifiedMs,
                format: format,
                title: title,
                artist: artist,
                album: album,
                albumArtist: albumArtist,
                genre: genre,
                year: year,
                trackNo: trackNo,
                discNo: discNo,
                durationMs: durationMs,
                bitrate: bitrate,
                sampleRate: sampleRate,
                hasCover: hasCover,
                hasLyrics: hasLyrics,
                sortTitle: sortTitle,
                sortArtist: sortArtist,
                sortAlbum: sortAlbum,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String path,
                required String folder,
                required int size,
                required int modifiedMs,
                required String format,
                required String title,
                Value<String?> artist = const Value.absent(),
                Value<String?> album = const Value.absent(),
                Value<String?> albumArtist = const Value.absent(),
                Value<String?> genre = const Value.absent(),
                Value<int?> year = const Value.absent(),
                Value<int?> trackNo = const Value.absent(),
                Value<int?> discNo = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<int?> bitrate = const Value.absent(),
                Value<int?> sampleRate = const Value.absent(),
                Value<bool> hasCover = const Value.absent(),
                Value<bool> hasLyrics = const Value.absent(),
                required String sortTitle,
                required String sortArtist,
                required String sortAlbum,
              }) => TracksCompanion.insert(
                id: id,
                path: path,
                folder: folder,
                size: size,
                modifiedMs: modifiedMs,
                format: format,
                title: title,
                artist: artist,
                album: album,
                albumArtist: albumArtist,
                genre: genre,
                year: year,
                trackNo: trackNo,
                discNo: discNo,
                durationMs: durationMs,
                bitrate: bitrate,
                sampleRate: sampleRate,
                hasCover: hasCover,
                hasLyrics: hasLyrics,
                sortTitle: sortTitle,
                sortArtist: sortArtist,
                sortAlbum: sortAlbum,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Tracks, Track>(table),
                  BaseReferences<_$LibraryDb, Tracks, Track>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $TracksProcessedTableManager =
    ProcessedTableManager<
      _$LibraryDb,
      Tracks,
      Track,
      $TracksFilterComposer,
      $TracksOrderingComposer,
      $TracksAnnotationComposer,
      $TracksCreateCompanionBuilder,
      $TracksUpdateCompanionBuilder,
      (Track, BaseReferences<_$LibraryDb, Tracks, Track>),
      Track,
      PrefetchHooks Function()
    >;
typedef $TracksFtsCreateCompanionBuilder = TracksFtsCompanion Function({
  Value<String?> title,
  Value<String?> artist,
  Value<String?> album,
  Value<int> rowid,
});
typedef $TracksFtsUpdateCompanionBuilder = TracksFtsCompanion Function({
  Value<String?> title,
  Value<String?> artist,
  Value<String?> album,
  Value<int> rowid,
});

class $TracksFtsFilterComposer extends Composer<_$LibraryDb, TracksFts> {
  $TracksFtsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get artist => $composableBuilder(
    column: $table.artist,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get album => $composableBuilder(
    column: $table.album,
    builder: (column) => ColumnFilters(column),
  );
}

class $TracksFtsOrderingComposer extends Composer<_$LibraryDb, TracksFts> {
  $TracksFtsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get artist => $composableBuilder(
    column: $table.artist,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get album => $composableBuilder(
    column: $table.album,
    builder: (column) => ColumnOrderings(column),
  );
}

class $TracksFtsAnnotationComposer extends Composer<_$LibraryDb, TracksFts> {
  $TracksFtsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get artist =>
      $composableBuilder(column: $table.artist, builder: (column) => column);

  GeneratedColumn<String> get album =>
      $composableBuilder(column: $table.album, builder: (column) => column);
}

class $TracksFtsTableManager
    extends
        RootTableManager<
          _$LibraryDb,
          TracksFts,
          TracksFt,
          $TracksFtsFilterComposer,
          $TracksFtsOrderingComposer,
          $TracksFtsAnnotationComposer,
          $TracksFtsCreateCompanionBuilder,
          $TracksFtsUpdateCompanionBuilder,
          (TracksFt, BaseReferences<_$LibraryDb, TracksFts, TracksFt>),
          TracksFt,
          PrefetchHooks Function()
        > {
  $TracksFtsTableManager(_$LibraryDb db, TracksFts table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $TracksFtsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $TracksFtsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $TracksFtsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String?> title = const Value.absent(),
                Value<String?> artist = const Value.absent(),
                Value<String?> album = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TracksFtsCompanion(
                title: title,
                artist: artist,
                album: album,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String?> title = const Value.absent(),
                Value<String?> artist = const Value.absent(),
                Value<String?> album = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TracksFtsCompanion.insert(
                title: title,
                artist: artist,
                album: album,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<TracksFts, TracksFt>(table),
                  BaseReferences<_$LibraryDb, TracksFts, TracksFt>(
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

typedef $TracksFtsProcessedTableManager =
    ProcessedTableManager<
      _$LibraryDb,
      TracksFts,
      TracksFt,
      $TracksFtsFilterComposer,
      $TracksFtsOrderingComposer,
      $TracksFtsAnnotationComposer,
      $TracksFtsCreateCompanionBuilder,
      $TracksFtsUpdateCompanionBuilder,
      (TracksFt, BaseReferences<_$LibraryDb, TracksFts, TracksFt>),
      TracksFt,
      PrefetchHooks Function()
    >;

class $LibraryDbManager {
  final _$LibraryDb _db;
  $LibraryDbManager(this._db);
  $TracksTableManager get tracks => $TracksTableManager(_db, _db.tracks);
  $TracksFtsTableManager get tracksFts =>
      $TracksFtsTableManager(_db, _db.tracksFts);
}

class AlbumListResult {
  final String sortAlbum;
  final String? album;
  final String? artist;
  final int tracks;
  final int? year;
  AlbumListResult({
    required this.sortAlbum,
    this.album,
    this.artist,
    required this.tracks,
    this.year,
  });
}

class ArtistListResult {
  final String sortArtist;
  final String? artist;
  final int tracks;
  final int albums;
  ArtistListResult({
    required this.sortArtist,
    this.artist,
    required this.tracks,
    required this.albums,
  });
}

class FolderListResult {
  final String folder;
  final int tracks;
  FolderListResult({required this.folder, required this.tracks});
}
