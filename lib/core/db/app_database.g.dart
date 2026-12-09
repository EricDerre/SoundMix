// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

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
  static const VerificationMeta _addedMsMeta = const VerificationMeta(
    'addedMs',
  );
  late final GeneratedColumn<int> addedMs = GeneratedColumn<int>(
    'added_ms',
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
  static const VerificationMeta _tagsOkMeta = const VerificationMeta('tagsOk');
  late final GeneratedColumn<bool> tagsOk = GeneratedColumn<bool>(
    'tags_ok',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT TRUE',
    defaultValue: const CustomExpression('TRUE'),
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
  static const VerificationMeta _albumKeyMeta = const VerificationMeta(
    'albumKey',
  );
  late final GeneratedColumn<String> albumKey = GeneratedColumn<String>(
    'album_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'\'',
    defaultValue: const CustomExpression('\'\''),
  );
  static const VerificationMeta _loudnessStateMeta = const VerificationMeta(
    'loudnessState',
  );
  late final GeneratedColumn<int> loudnessState = GeneratedColumn<int>(
    'loudness_state',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _loudnessMeta = const VerificationMeta(
    'loudness',
  );
  late final GeneratedColumn<double> loudness = GeneratedColumn<double>(
    'loudness',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _truePeakMeta = const VerificationMeta(
    'truePeak',
  );
  late final GeneratedColumn<double> truePeak = GeneratedColumn<double>(
    'true_peak',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    path,
    folder,
    size,
    modifiedMs,
    addedMs,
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
    tagsOk,
    sortTitle,
    sortArtist,
    sortAlbum,
    albumKey,
    loudnessState,
    loudness,
    truePeak,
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
    if (data.containsKey('added_ms')) {
      context.handle(
        _addedMsMeta,
        addedMs.isAcceptableOrUnknown(data['added_ms']!, _addedMsMeta),
      );
    } else if (isInserting) {
      context.missing(_addedMsMeta);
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
    if (data.containsKey('tags_ok')) {
      context.handle(
        _tagsOkMeta,
        tagsOk.isAcceptableOrUnknown(data['tags_ok']!, _tagsOkMeta),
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
    if (data.containsKey('album_key')) {
      context.handle(
        _albumKeyMeta,
        albumKey.isAcceptableOrUnknown(data['album_key']!, _albumKeyMeta),
      );
    }
    if (data.containsKey('loudness_state')) {
      context.handle(
        _loudnessStateMeta,
        loudnessState.isAcceptableOrUnknown(
          data['loudness_state']!,
          _loudnessStateMeta,
        ),
      );
    }
    if (data.containsKey('loudness')) {
      context.handle(
        _loudnessMeta,
        loudness.isAcceptableOrUnknown(data['loudness']!, _loudnessMeta),
      );
    }
    if (data.containsKey('true_peak')) {
      context.handle(
        _truePeakMeta,
        truePeak.isAcceptableOrUnknown(data['true_peak']!, _truePeakMeta),
      );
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
      addedMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}added_ms'],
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
      tagsOk: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}tags_ok'],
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
      albumKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}album_key'],
      )!,
      loudnessState: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}loudness_state'],
      )!,
      loudness: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}loudness'],
      ),
      truePeak: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}true_peak'],
      ),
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
  final int addedMs;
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

  /// FALSE quando o leitor de tags falhou e os campos vieram da reserva
  /// (nome do arquivo, MediaStore): a faixa é lida de novo quando o leitor melhorar.
  final bool tagsOk;

  /// Chaves de ordenação (minúsculas, sem acentos), calculadas no Dart.
  final String sortTitle;
  final String sortArtist;
  final String sortAlbum;

  /// v2. Identidade do álbum: nome do álbum + artista do álbum (ou a pasta,
  /// quando falta o artista do álbum). Vazio = faixa sem álbum.
  final String albumKey;

  /// v4. Loudness (EBU R128) para nivelar o volume: 0 = ainda não medida,
  /// 1 = medida, 2 = não deu para medir. Zerada quando o arquivo muda.
  final int loudnessState;

  /// Altura média integrada, em LUFS.
  final double? loudness;

  /// Pico real, em dBTP.
  final double? truePeak;
  const Track({
    required this.id,
    required this.path,
    required this.folder,
    required this.size,
    required this.modifiedMs,
    required this.addedMs,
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
    required this.tagsOk,
    required this.sortTitle,
    required this.sortArtist,
    required this.sortAlbum,
    required this.albumKey,
    required this.loudnessState,
    this.loudness,
    this.truePeak,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['path'] = Variable<String>(path);
    map['folder'] = Variable<String>(folder);
    map['size'] = Variable<int>(size);
    map['modified_ms'] = Variable<int>(modifiedMs);
    map['added_ms'] = Variable<int>(addedMs);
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
    map['tags_ok'] = Variable<bool>(tagsOk);
    map['sort_title'] = Variable<String>(sortTitle);
    map['sort_artist'] = Variable<String>(sortArtist);
    map['sort_album'] = Variable<String>(sortAlbum);
    map['album_key'] = Variable<String>(albumKey);
    map['loudness_state'] = Variable<int>(loudnessState);
    if (!nullToAbsent || loudness != null) {
      map['loudness'] = Variable<double>(loudness);
    }
    if (!nullToAbsent || truePeak != null) {
      map['true_peak'] = Variable<double>(truePeak);
    }
    return map;
  }

  TracksCompanion toCompanion(bool nullToAbsent) {
    return TracksCompanion(
      id: Value(id),
      path: Value(path),
      folder: Value(folder),
      size: Value(size),
      modifiedMs: Value(modifiedMs),
      addedMs: Value(addedMs),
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
      tagsOk: Value(tagsOk),
      sortTitle: Value(sortTitle),
      sortArtist: Value(sortArtist),
      sortAlbum: Value(sortAlbum),
      albumKey: Value(albumKey),
      loudnessState: Value(loudnessState),
      loudness: loudness == null && nullToAbsent
          ? const Value.absent()
          : Value(loudness),
      truePeak: truePeak == null && nullToAbsent
          ? const Value.absent()
          : Value(truePeak),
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
      addedMs: serializer.fromJson<int>(json['added_ms']),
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
      tagsOk: serializer.fromJson<bool>(json['tags_ok']),
      sortTitle: serializer.fromJson<String>(json['sort_title']),
      sortArtist: serializer.fromJson<String>(json['sort_artist']),
      sortAlbum: serializer.fromJson<String>(json['sort_album']),
      albumKey: serializer.fromJson<String>(json['album_key']),
      loudnessState: serializer.fromJson<int>(json['loudness_state']),
      loudness: serializer.fromJson<double?>(json['loudness']),
      truePeak: serializer.fromJson<double?>(json['true_peak']),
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
      'added_ms': serializer.toJson<int>(addedMs),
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
      'tags_ok': serializer.toJson<bool>(tagsOk),
      'sort_title': serializer.toJson<String>(sortTitle),
      'sort_artist': serializer.toJson<String>(sortArtist),
      'sort_album': serializer.toJson<String>(sortAlbum),
      'album_key': serializer.toJson<String>(albumKey),
      'loudness_state': serializer.toJson<int>(loudnessState),
      'loudness': serializer.toJson<double?>(loudness),
      'true_peak': serializer.toJson<double?>(truePeak),
    };
  }

  Track copyWith({
    int? id,
    String? path,
    String? folder,
    int? size,
    int? modifiedMs,
    int? addedMs,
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
    bool? tagsOk,
    String? sortTitle,
    String? sortArtist,
    String? sortAlbum,
    String? albumKey,
    int? loudnessState,
    Value<double?> loudness = const Value.absent(),
    Value<double?> truePeak = const Value.absent(),
  }) => Track(
    id: id ?? this.id,
    path: path ?? this.path,
    folder: folder ?? this.folder,
    size: size ?? this.size,
    modifiedMs: modifiedMs ?? this.modifiedMs,
    addedMs: addedMs ?? this.addedMs,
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
    tagsOk: tagsOk ?? this.tagsOk,
    sortTitle: sortTitle ?? this.sortTitle,
    sortArtist: sortArtist ?? this.sortArtist,
    sortAlbum: sortAlbum ?? this.sortAlbum,
    albumKey: albumKey ?? this.albumKey,
    loudnessState: loudnessState ?? this.loudnessState,
    loudness: loudness.present ? loudness.value : this.loudness,
    truePeak: truePeak.present ? truePeak.value : this.truePeak,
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
      addedMs: data.addedMs.present ? data.addedMs.value : this.addedMs,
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
      tagsOk: data.tagsOk.present ? data.tagsOk.value : this.tagsOk,
      sortTitle: data.sortTitle.present ? data.sortTitle.value : this.sortTitle,
      sortArtist: data.sortArtist.present
          ? data.sortArtist.value
          : this.sortArtist,
      sortAlbum: data.sortAlbum.present ? data.sortAlbum.value : this.sortAlbum,
      albumKey: data.albumKey.present ? data.albumKey.value : this.albumKey,
      loudnessState: data.loudnessState.present
          ? data.loudnessState.value
          : this.loudnessState,
      loudness: data.loudness.present ? data.loudness.value : this.loudness,
      truePeak: data.truePeak.present ? data.truePeak.value : this.truePeak,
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
          ..write('addedMs: $addedMs, ')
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
          ..write('tagsOk: $tagsOk, ')
          ..write('sortTitle: $sortTitle, ')
          ..write('sortArtist: $sortArtist, ')
          ..write('sortAlbum: $sortAlbum, ')
          ..write('albumKey: $albumKey, ')
          ..write('loudnessState: $loudnessState, ')
          ..write('loudness: $loudness, ')
          ..write('truePeak: $truePeak')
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
    addedMs,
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
    tagsOk,
    sortTitle,
    sortArtist,
    sortAlbum,
    albumKey,
    loudnessState,
    loudness,
    truePeak,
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
          other.addedMs == this.addedMs &&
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
          other.tagsOk == this.tagsOk &&
          other.sortTitle == this.sortTitle &&
          other.sortArtist == this.sortArtist &&
          other.sortAlbum == this.sortAlbum &&
          other.albumKey == this.albumKey &&
          other.loudnessState == this.loudnessState &&
          other.loudness == this.loudness &&
          other.truePeak == this.truePeak);
}

class TracksCompanion extends UpdateCompanion<Track> {
  final Value<int> id;
  final Value<String> path;
  final Value<String> folder;
  final Value<int> size;
  final Value<int> modifiedMs;
  final Value<int> addedMs;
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
  final Value<bool> tagsOk;
  final Value<String> sortTitle;
  final Value<String> sortArtist;
  final Value<String> sortAlbum;
  final Value<String> albumKey;
  final Value<int> loudnessState;
  final Value<double?> loudness;
  final Value<double?> truePeak;
  const TracksCompanion({
    this.id = const Value.absent(),
    this.path = const Value.absent(),
    this.folder = const Value.absent(),
    this.size = const Value.absent(),
    this.modifiedMs = const Value.absent(),
    this.addedMs = const Value.absent(),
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
    this.tagsOk = const Value.absent(),
    this.sortTitle = const Value.absent(),
    this.sortArtist = const Value.absent(),
    this.sortAlbum = const Value.absent(),
    this.albumKey = const Value.absent(),
    this.loudnessState = const Value.absent(),
    this.loudness = const Value.absent(),
    this.truePeak = const Value.absent(),
  });
  TracksCompanion.insert({
    this.id = const Value.absent(),
    required String path,
    required String folder,
    required int size,
    required int modifiedMs,
    required int addedMs,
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
    this.tagsOk = const Value.absent(),
    required String sortTitle,
    required String sortArtist,
    required String sortAlbum,
    this.albumKey = const Value.absent(),
    this.loudnessState = const Value.absent(),
    this.loudness = const Value.absent(),
    this.truePeak = const Value.absent(),
  }) : path = Value(path),
       folder = Value(folder),
       size = Value(size),
       modifiedMs = Value(modifiedMs),
       addedMs = Value(addedMs),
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
    Expression<int>? addedMs,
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
    Expression<bool>? tagsOk,
    Expression<String>? sortTitle,
    Expression<String>? sortArtist,
    Expression<String>? sortAlbum,
    Expression<String>? albumKey,
    Expression<int>? loudnessState,
    Expression<double>? loudness,
    Expression<double>? truePeak,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (path != null) 'path': path,
      if (folder != null) 'folder': folder,
      if (size != null) 'size': size,
      if (modifiedMs != null) 'modified_ms': modifiedMs,
      if (addedMs != null) 'added_ms': addedMs,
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
      if (tagsOk != null) 'tags_ok': tagsOk,
      if (sortTitle != null) 'sort_title': sortTitle,
      if (sortArtist != null) 'sort_artist': sortArtist,
      if (sortAlbum != null) 'sort_album': sortAlbum,
      if (albumKey != null) 'album_key': albumKey,
      if (loudnessState != null) 'loudness_state': loudnessState,
      if (loudness != null) 'loudness': loudness,
      if (truePeak != null) 'true_peak': truePeak,
    });
  }

  TracksCompanion copyWith({
    Value<int>? id,
    Value<String>? path,
    Value<String>? folder,
    Value<int>? size,
    Value<int>? modifiedMs,
    Value<int>? addedMs,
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
    Value<bool>? tagsOk,
    Value<String>? sortTitle,
    Value<String>? sortArtist,
    Value<String>? sortAlbum,
    Value<String>? albumKey,
    Value<int>? loudnessState,
    Value<double?>? loudness,
    Value<double?>? truePeak,
  }) {
    return TracksCompanion(
      id: id ?? this.id,
      path: path ?? this.path,
      folder: folder ?? this.folder,
      size: size ?? this.size,
      modifiedMs: modifiedMs ?? this.modifiedMs,
      addedMs: addedMs ?? this.addedMs,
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
      tagsOk: tagsOk ?? this.tagsOk,
      sortTitle: sortTitle ?? this.sortTitle,
      sortArtist: sortArtist ?? this.sortArtist,
      sortAlbum: sortAlbum ?? this.sortAlbum,
      albumKey: albumKey ?? this.albumKey,
      loudnessState: loudnessState ?? this.loudnessState,
      loudness: loudness ?? this.loudness,
      truePeak: truePeak ?? this.truePeak,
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
    if (addedMs.present) {
      map['added_ms'] = Variable<int>(addedMs.value);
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
    if (tagsOk.present) {
      map['tags_ok'] = Variable<bool>(tagsOk.value);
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
    if (albumKey.present) {
      map['album_key'] = Variable<String>(albumKey.value);
    }
    if (loudnessState.present) {
      map['loudness_state'] = Variable<int>(loudnessState.value);
    }
    if (loudness.present) {
      map['loudness'] = Variable<double>(loudness.value);
    }
    if (truePeak.present) {
      map['true_peak'] = Variable<double>(truePeak.value);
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
          ..write('addedMs: $addedMs, ')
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
          ..write('tagsOk: $tagsOk, ')
          ..write('sortTitle: $sortTitle, ')
          ..write('sortArtist: $sortArtist, ')
          ..write('sortAlbum: $sortAlbum, ')
          ..write('albumKey: $albumKey, ')
          ..write('loudnessState: $loudnessState, ')
          ..write('loudness: $loudness, ')
          ..write('truePeak: $truePeak')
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

class AlbumCovers extends Table with TableInfo<AlbumCovers, AlbumCover> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  AlbumCovers(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _albumKeyMeta = const VerificationMeta(
    'albumKey',
  );
  late final GeneratedColumn<String> albumKey = GeneratedColumn<String>(
    'album_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _fileMeta = const VerificationMeta('file');
  late final GeneratedColumn<String> file = GeneratedColumn<String>(
    'file',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _checkedMsMeta = const VerificationMeta(
    'checkedMs',
  );
  late final GeneratedColumn<int> checkedMs = GeneratedColumn<int>(
    'checked_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [albumKey, file, checkedMs];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'album_covers';
  @override
  VerificationContext validateIntegrity(
    Insertable<AlbumCover> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('album_key')) {
      context.handle(
        _albumKeyMeta,
        albumKey.isAcceptableOrUnknown(data['album_key']!, _albumKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_albumKeyMeta);
    }
    if (data.containsKey('file')) {
      context.handle(
        _fileMeta,
        file.isAcceptableOrUnknown(data['file']!, _fileMeta),
      );
    }
    if (data.containsKey('checked_ms')) {
      context.handle(
        _checkedMsMeta,
        checkedMs.isAcceptableOrUnknown(data['checked_ms']!, _checkedMsMeta),
      );
    } else if (isInserting) {
      context.missing(_checkedMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {albumKey};
  @override
  AlbumCover map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AlbumCover(
      albumKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}album_key'],
      )!,
      file: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file'],
      ),
      checkedMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}checked_ms'],
      )!,
    );
  }

  @override
  AlbumCovers createAlias(String alias) {
    return AlbumCovers(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class AlbumCover extends DataClass implements Insertable<AlbumCover> {
  final String albumKey;
  final String? file;
  final int checkedMs;
  const AlbumCover({
    required this.albumKey,
    this.file,
    required this.checkedMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['album_key'] = Variable<String>(albumKey);
    if (!nullToAbsent || file != null) {
      map['file'] = Variable<String>(file);
    }
    map['checked_ms'] = Variable<int>(checkedMs);
    return map;
  }

  AlbumCoversCompanion toCompanion(bool nullToAbsent) {
    return AlbumCoversCompanion(
      albumKey: Value(albumKey),
      file: file == null && nullToAbsent ? const Value.absent() : Value(file),
      checkedMs: Value(checkedMs),
    );
  }

  factory AlbumCover.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AlbumCover(
      albumKey: serializer.fromJson<String>(json['album_key']),
      file: serializer.fromJson<String?>(json['file']),
      checkedMs: serializer.fromJson<int>(json['checked_ms']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'album_key': serializer.toJson<String>(albumKey),
      'file': serializer.toJson<String?>(file),
      'checked_ms': serializer.toJson<int>(checkedMs),
    };
  }

  AlbumCover copyWith({
    String? albumKey,
    Value<String?> file = const Value.absent(),
    int? checkedMs,
  }) => AlbumCover(
    albumKey: albumKey ?? this.albumKey,
    file: file.present ? file.value : this.file,
    checkedMs: checkedMs ?? this.checkedMs,
  );
  AlbumCover copyWithCompanion(AlbumCoversCompanion data) {
    return AlbumCover(
      albumKey: data.albumKey.present ? data.albumKey.value : this.albumKey,
      file: data.file.present ? data.file.value : this.file,
      checkedMs: data.checkedMs.present ? data.checkedMs.value : this.checkedMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AlbumCover(')
          ..write('albumKey: $albumKey, ')
          ..write('file: $file, ')
          ..write('checkedMs: $checkedMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(albumKey, file, checkedMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AlbumCover &&
          other.albumKey == this.albumKey &&
          other.file == this.file &&
          other.checkedMs == this.checkedMs);
}

class AlbumCoversCompanion extends UpdateCompanion<AlbumCover> {
  final Value<String> albumKey;
  final Value<String?> file;
  final Value<int> checkedMs;
  final Value<int> rowid;
  const AlbumCoversCompanion({
    this.albumKey = const Value.absent(),
    this.file = const Value.absent(),
    this.checkedMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AlbumCoversCompanion.insert({
    required String albumKey,
    this.file = const Value.absent(),
    required int checkedMs,
    this.rowid = const Value.absent(),
  }) : albumKey = Value(albumKey),
       checkedMs = Value(checkedMs);
  static Insertable<AlbumCover> custom({
    Expression<String>? albumKey,
    Expression<String>? file,
    Expression<int>? checkedMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (albumKey != null) 'album_key': albumKey,
      if (file != null) 'file': file,
      if (checkedMs != null) 'checked_ms': checkedMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AlbumCoversCompanion copyWith({
    Value<String>? albumKey,
    Value<String?>? file,
    Value<int>? checkedMs,
    Value<int>? rowid,
  }) {
    return AlbumCoversCompanion(
      albumKey: albumKey ?? this.albumKey,
      file: file ?? this.file,
      checkedMs: checkedMs ?? this.checkedMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (albumKey.present) {
      map['album_key'] = Variable<String>(albumKey.value);
    }
    if (file.present) {
      map['file'] = Variable<String>(file.value);
    }
    if (checkedMs.present) {
      map['checked_ms'] = Variable<int>(checkedMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AlbumCoversCompanion(')
          ..write('albumKey: $albumKey, ')
          ..write('file: $file, ')
          ..write('checkedMs: $checkedMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Queues extends Table with TableInfo<Queues, Queue> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Queues(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'\'',
    defaultValue: const CustomExpression('\'\''),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _positionMsMeta = const VerificationMeta(
    'positionMs',
  );
  late final GeneratedColumn<int> positionMs = GeneratedColumn<int>(
    'position_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _updatedMsMeta = const VerificationMeta(
    'updatedMs',
  );
  late final GeneratedColumn<int> updatedMs = GeneratedColumn<int>(
    'updated_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    position,
    positionMs,
    updatedMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'queues';
  @override
  VerificationContext validateIntegrity(
    Insertable<Queue> instance, {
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
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    }
    if (data.containsKey('position_ms')) {
      context.handle(
        _positionMsMeta,
        positionMs.isAcceptableOrUnknown(data['position_ms']!, _positionMsMeta),
      );
    }
    if (data.containsKey('updated_ms')) {
      context.handle(
        _updatedMsMeta,
        updatedMs.isAcceptableOrUnknown(data['updated_ms']!, _updatedMsMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Queue map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Queue(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      positionMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position_ms'],
      )!,
      updatedMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_ms'],
      )!,
    );
  }

  @override
  Queues createAlias(String alias) {
    return Queues(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class Queue extends DataClass implements Insertable<Queue> {
  final int id;

  /// De onde a fila veio ("Álbum X", "Todas as músicas"...), para mostrar.
  final String name;
  final int position;
  final int positionMs;
  final int updatedMs;
  const Queue({
    required this.id,
    required this.name,
    required this.position,
    required this.positionMs,
    required this.updatedMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['position'] = Variable<int>(position);
    map['position_ms'] = Variable<int>(positionMs);
    map['updated_ms'] = Variable<int>(updatedMs);
    return map;
  }

  QueuesCompanion toCompanion(bool nullToAbsent) {
    return QueuesCompanion(
      id: Value(id),
      name: Value(name),
      position: Value(position),
      positionMs: Value(positionMs),
      updatedMs: Value(updatedMs),
    );
  }

  factory Queue.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Queue(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      position: serializer.fromJson<int>(json['position']),
      positionMs: serializer.fromJson<int>(json['position_ms']),
      updatedMs: serializer.fromJson<int>(json['updated_ms']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'position': serializer.toJson<int>(position),
      'position_ms': serializer.toJson<int>(positionMs),
      'updated_ms': serializer.toJson<int>(updatedMs),
    };
  }

  Queue copyWith({
    int? id,
    String? name,
    int? position,
    int? positionMs,
    int? updatedMs,
  }) => Queue(
    id: id ?? this.id,
    name: name ?? this.name,
    position: position ?? this.position,
    positionMs: positionMs ?? this.positionMs,
    updatedMs: updatedMs ?? this.updatedMs,
  );
  Queue copyWithCompanion(QueuesCompanion data) {
    return Queue(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      position: data.position.present ? data.position.value : this.position,
      positionMs: data.positionMs.present
          ? data.positionMs.value
          : this.positionMs,
      updatedMs: data.updatedMs.present ? data.updatedMs.value : this.updatedMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Queue(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('position: $position, ')
          ..write('positionMs: $positionMs, ')
          ..write('updatedMs: $updatedMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, position, positionMs, updatedMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Queue &&
          other.id == this.id &&
          other.name == this.name &&
          other.position == this.position &&
          other.positionMs == this.positionMs &&
          other.updatedMs == this.updatedMs);
}

class QueuesCompanion extends UpdateCompanion<Queue> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> position;
  final Value<int> positionMs;
  final Value<int> updatedMs;
  const QueuesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.position = const Value.absent(),
    this.positionMs = const Value.absent(),
    this.updatedMs = const Value.absent(),
  });
  QueuesCompanion.insert({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.position = const Value.absent(),
    this.positionMs = const Value.absent(),
    required int updatedMs,
  }) : updatedMs = Value(updatedMs);
  static Insertable<Queue> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? position,
    Expression<int>? positionMs,
    Expression<int>? updatedMs,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (position != null) 'position': position,
      if (positionMs != null) 'position_ms': positionMs,
      if (updatedMs != null) 'updated_ms': updatedMs,
    });
  }

  QueuesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int>? position,
    Value<int>? positionMs,
    Value<int>? updatedMs,
  }) {
    return QueuesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      position: position ?? this.position,
      positionMs: positionMs ?? this.positionMs,
      updatedMs: updatedMs ?? this.updatedMs,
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
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (positionMs.present) {
      map['position_ms'] = Variable<int>(positionMs.value);
    }
    if (updatedMs.present) {
      map['updated_ms'] = Variable<int>(updatedMs.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QueuesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('position: $position, ')
          ..write('positionMs: $positionMs, ')
          ..write('updatedMs: $updatedMs')
          ..write(')'))
        .toString();
  }
}

class QueueItems extends Table with TableInfo<QueueItems, QueueItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  QueueItems(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _queueIdMeta = const VerificationMeta(
    'queueId',
  );
  late final GeneratedColumn<int> queueId = GeneratedColumn<int>(
    'queue_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES queues(id)ON DELETE CASCADE',
  );
  static const VerificationMeta _idxMeta = const VerificationMeta('idx');
  late final GeneratedColumn<int> idx = GeneratedColumn<int>(
    'idx',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _trackIdMeta = const VerificationMeta(
    'trackId',
  );
  late final GeneratedColumn<int> trackId = GeneratedColumn<int>(
    'track_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES tracks(id)ON DELETE CASCADE',
  );
  @override
  List<GeneratedColumn> get $columns => [queueId, idx, trackId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'queue_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<QueueItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('queue_id')) {
      context.handle(
        _queueIdMeta,
        queueId.isAcceptableOrUnknown(data['queue_id']!, _queueIdMeta),
      );
    } else if (isInserting) {
      context.missing(_queueIdMeta);
    }
    if (data.containsKey('idx')) {
      context.handle(
        _idxMeta,
        idx.isAcceptableOrUnknown(data['idx']!, _idxMeta),
      );
    } else if (isInserting) {
      context.missing(_idxMeta);
    }
    if (data.containsKey('track_id')) {
      context.handle(
        _trackIdMeta,
        trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta),
      );
    } else if (isInserting) {
      context.missing(_trackIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {queueId, idx};
  @override
  QueueItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QueueItem(
      queueId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}queue_id'],
      )!,
      idx: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}idx'],
      )!,
      trackId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}track_id'],
      )!,
    );
  }

  @override
  QueueItems createAlias(String alias) {
    return QueueItems(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const ['PRIMARY KEY(queue_id, idx)'];
  @override
  bool get dontWriteConstraints => true;
}

class QueueItem extends DataClass implements Insertable<QueueItem> {
  final int queueId;
  final int idx;
  final int trackId;
  const QueueItem({
    required this.queueId,
    required this.idx,
    required this.trackId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['queue_id'] = Variable<int>(queueId);
    map['idx'] = Variable<int>(idx);
    map['track_id'] = Variable<int>(trackId);
    return map;
  }

  QueueItemsCompanion toCompanion(bool nullToAbsent) {
    return QueueItemsCompanion(
      queueId: Value(queueId),
      idx: Value(idx),
      trackId: Value(trackId),
    );
  }

  factory QueueItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QueueItem(
      queueId: serializer.fromJson<int>(json['queue_id']),
      idx: serializer.fromJson<int>(json['idx']),
      trackId: serializer.fromJson<int>(json['track_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'queue_id': serializer.toJson<int>(queueId),
      'idx': serializer.toJson<int>(idx),
      'track_id': serializer.toJson<int>(trackId),
    };
  }

  QueueItem copyWith({int? queueId, int? idx, int? trackId}) => QueueItem(
    queueId: queueId ?? this.queueId,
    idx: idx ?? this.idx,
    trackId: trackId ?? this.trackId,
  );
  QueueItem copyWithCompanion(QueueItemsCompanion data) {
    return QueueItem(
      queueId: data.queueId.present ? data.queueId.value : this.queueId,
      idx: data.idx.present ? data.idx.value : this.idx,
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QueueItem(')
          ..write('queueId: $queueId, ')
          ..write('idx: $idx, ')
          ..write('trackId: $trackId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(queueId, idx, trackId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QueueItem &&
          other.queueId == this.queueId &&
          other.idx == this.idx &&
          other.trackId == this.trackId);
}

class QueueItemsCompanion extends UpdateCompanion<QueueItem> {
  final Value<int> queueId;
  final Value<int> idx;
  final Value<int> trackId;
  final Value<int> rowid;
  const QueueItemsCompanion({
    this.queueId = const Value.absent(),
    this.idx = const Value.absent(),
    this.trackId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  QueueItemsCompanion.insert({
    required int queueId,
    required int idx,
    required int trackId,
    this.rowid = const Value.absent(),
  }) : queueId = Value(queueId),
       idx = Value(idx),
       trackId = Value(trackId);
  static Insertable<QueueItem> custom({
    Expression<int>? queueId,
    Expression<int>? idx,
    Expression<int>? trackId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (queueId != null) 'queue_id': queueId,
      if (idx != null) 'idx': idx,
      if (trackId != null) 'track_id': trackId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  QueueItemsCompanion copyWith({
    Value<int>? queueId,
    Value<int>? idx,
    Value<int>? trackId,
    Value<int>? rowid,
  }) {
    return QueueItemsCompanion(
      queueId: queueId ?? this.queueId,
      idx: idx ?? this.idx,
      trackId: trackId ?? this.trackId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (queueId.present) {
      map['queue_id'] = Variable<int>(queueId.value);
    }
    if (idx.present) {
      map['idx'] = Variable<int>(idx.value);
    }
    if (trackId.present) {
      map['track_id'] = Variable<int>(trackId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QueueItemsCompanion(')
          ..write('queueId: $queueId, ')
          ..write('idx: $idx, ')
          ..write('trackId: $trackId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Settings extends Table with TableInfo<Settings, Setting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Settings(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [name, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Setting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {name};
  @override
  Setting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Setting(
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  Settings createAlias(String alias) {
    return Settings(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class Setting extends DataClass implements Insertable<Setting> {
  final String name;
  final String value;
  const Setting({required this.name, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['name'] = Variable<String>(name);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(name: Value(name), value: Value(value));
  }

  factory Setting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Setting(
      name: serializer.fromJson<String>(json['name']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'name': serializer.toJson<String>(name),
      'value': serializer.toJson<String>(value),
    };
  }

  Setting copyWith({String? name, String? value}) =>
      Setting(name: name ?? this.name, value: value ?? this.value);
  Setting copyWithCompanion(SettingsCompanion data) {
    return Setting(
      name: data.name.present ? data.name.value : this.name,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Setting(')
          ..write('name: $name, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(name, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Setting &&
          other.name == this.name &&
          other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<Setting> {
  final Value<String> name;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.name = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String name,
    required String value,
    this.rowid = const Value.absent(),
  }) : name = Value(name),
       value = Value(value);
  static Insertable<Setting> custom({
    Expression<String>? name,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (name != null) 'name': name,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? name,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      name: name ?? this.name,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('name: $name, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final Tracks tracks = Tracks(this);
  late final Index tracksByTitle = Index(
    'tracks_by_title',
    'CREATE INDEX tracks_by_title ON tracks (sort_title)',
  );
  late final Index tracksByAlbumKey = Index(
    'tracks_by_album_key',
    'CREATE INDEX tracks_by_album_key ON tracks (album_key, disc_no, track_no)',
  );
  late final Index tracksByArtist = Index(
    'tracks_by_artist',
    'CREATE INDEX tracks_by_artist ON tracks (sort_artist)',
  );
  late final Index tracksByFolder = Index(
    'tracks_by_folder',
    'CREATE INDEX tracks_by_folder ON tracks (folder)',
  );
  late final Index tracksByGenre = Index(
    'tracks_by_genre',
    'CREATE INDEX tracks_by_genre ON tracks (genre)',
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
    'CREATE TRIGGER tracks_fts_update AFTER UPDATE OF title, artist, album ON tracks BEGIN INSERT INTO tracks_fts (tracks_fts, "rowid", title, artist, album) VALUES (\'delete\', old.id, old.title, old.artist, old.album);INSERT INTO tracks_fts ("rowid", title, artist, album) VALUES (new.id, new.title, new.artist, new.album);END',
    'tracks_fts_update',
  );
  late final AlbumCovers albumCovers = AlbumCovers(this);
  late final Queues queues = Queues(this);
  late final QueueItems queueItems = QueueItems(this);
  late final Index queueItemsByTrack = Index(
    'queue_items_by_track',
    'CREATE INDEX queue_items_by_track ON queue_items (track_id)',
  );
  late final Settings settings = Settings(this);
  Selectable<Track> allTracks() {
    return customSelect(
      'SELECT * FROM tracks ORDER BY sort_title, id',
      variables: [],
      readsFrom: {this.tracks},
    ).asyncMap(this.tracks.mapFromRow);
  }

  Selectable<int> countTracks() {
    return customSelect(
      'SELECT COUNT(*) AS _c0 FROM tracks',
      variables: [],
      readsFrom: {this.tracks},
    ).map((QueryRow row) => row.read<int>('_c0'));
  }

  Selectable<TrackStampsResult> trackStamps() {
    return customSelect(
      'SELECT id, path, size, modified_ms FROM tracks',
      variables: [],
      readsFrom: {this.tracks},
    ).map(
      (QueryRow row) => TrackStampsResult(
        id: row.read<int>('id'),
        path: row.read<String>('path'),
        size: row.read<int>('size'),
        modifiedMs: row.read<int>('modified_ms'),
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

  Selectable<AlbumListResult> albumList() {
    return customSelect(
      'SELECT album_key, MIN(album) AS album, CASE WHEN MIN(album_artist) IS NOT NULL THEN MIN(album_artist) WHEN COUNT(DISTINCT sort_artist) > 1 THEN NULL ELSE MIN(artist) END AS artist, COUNT(*) AS tracks, MAX(year) AS year FROM tracks WHERE album_key <> \'\' GROUP BY album_key ORDER BY MIN(sort_album), album_key',
      variables: [],
      readsFrom: {this.tracks},
    ).map(
      (QueryRow row) => AlbumListResult(
        albumKey: row.read<String>('album_key'),
        album: row.readNullable<String>('album'),
        artist: row.readNullable<String>('artist'),
        tracks: row.read<int>('tracks'),
        year: row.readNullable<int>('year'),
      ),
    );
  }

  Selectable<SearchAlbumsResult> searchAlbums(String pattern, int limit) {
    return customSelect(
      'SELECT album_key, MIN(album) AS album, CASE WHEN MIN(album_artist) IS NOT NULL THEN MIN(album_artist) WHEN COUNT(DISTINCT sort_artist) > 1 THEN NULL ELSE MIN(artist) END AS artist, COUNT(*) AS tracks, MAX(year) AS year FROM tracks WHERE album_key <> \'\' AND sort_album LIKE ?1 GROUP BY album_key ORDER BY MIN(sort_album), album_key LIMIT ?2',
      variables: [Variable<String>(pattern), Variable<int>(limit)],
      readsFrom: {this.tracks},
    ).map(
      (QueryRow row) => SearchAlbumsResult(
        albumKey: row.read<String>('album_key'),
        album: row.readNullable<String>('album'),
        artist: row.readNullable<String>('artist'),
        tracks: row.read<int>('tracks'),
        year: row.readNullable<int>('year'),
      ),
    );
  }

  Selectable<Track> albumTracks(String albumKey) {
    return customSelect(
      'SELECT * FROM tracks WHERE album_key = ?1 ORDER BY disc_no, track_no, sort_title, id',
      variables: [Variable<String>(albumKey)],
      readsFrom: {this.tracks},
    ).asyncMap(this.tracks.mapFromRow);
  }

  Selectable<ArtistListResult> artistList() {
    return customSelect(
      'SELECT sort_artist, MIN(artist) AS artist, COUNT(*) AS tracks, COUNT(DISTINCT album_key) AS albums FROM tracks GROUP BY sort_artist ORDER BY sort_artist = \'\', sort_artist',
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

  Selectable<SearchArtistsResult> searchArtists(String pattern, int limit) {
    return customSelect(
      'SELECT sort_artist, MIN(artist) AS artist, COUNT(*) AS tracks, COUNT(DISTINCT album_key) AS albums FROM tracks WHERE sort_artist <> \'\' AND sort_artist LIKE ?1 GROUP BY sort_artist ORDER BY sort_artist LIMIT ?2',
      variables: [Variable<String>(pattern), Variable<int>(limit)],
      readsFrom: {this.tracks},
    ).map(
      (QueryRow row) => SearchArtistsResult(
        sortArtist: row.read<String>('sort_artist'),
        artist: row.readNullable<String>('artist'),
        tracks: row.read<int>('tracks'),
        albums: row.read<int>('albums'),
      ),
    );
  }

  Selectable<Track> artistTracks(String sortArtist) {
    return customSelect(
      'SELECT * FROM tracks WHERE sort_artist = ?1 ORDER BY sort_album, disc_no, track_no, sort_title, id',
      variables: [Variable<String>(sortArtist)],
      readsFrom: {this.tracks},
    ).asyncMap(this.tracks.mapFromRow);
  }

  Selectable<FolderListResult> folderList() {
    return customSelect(
      'SELECT folder, COUNT(*) AS tracks FROM tracks GROUP BY folder ORDER BY folder COLLATE NOCASE',
      variables: [],
      readsFrom: {this.tracks},
    ).map(
      (QueryRow row) => FolderListResult(
        folder: row.read<String>('folder'),
        tracks: row.read<int>('tracks'),
      ),
    );
  }

  Selectable<Track> folderTracks(String folder) {
    return customSelect(
      'SELECT * FROM tracks WHERE folder = ?1 ORDER BY path COLLATE NOCASE',
      variables: [Variable<String>(folder)],
      readsFrom: {this.tracks},
    ).asyncMap(this.tracks.mapFromRow);
  }

  Selectable<GenreListResult> genreList() {
    return customSelect(
      'SELECT COALESCE(genre, \'\') AS genre, COUNT(*) AS tracks FROM tracks GROUP BY COALESCE(genre, \'\') ORDER BY COALESCE(genre, \'\') = \'\', COALESCE(genre, \'\') COLLATE NOCASE',
      variables: [],
      readsFrom: {this.tracks},
    ).map(
      (QueryRow row) => GenreListResult(
        genre: row.read<String>('genre'),
        tracks: row.read<int>('tracks'),
      ),
    );
  }

  Selectable<Track> genreTracks(String genre) {
    return customSelect(
      'SELECT * FROM tracks WHERE COALESCE(genre, \'\') = ?1 ORDER BY sort_title, id',
      variables: [Variable<String>(genre)],
      readsFrom: {this.tracks},
    ).asyncMap(this.tracks.mapFromRow);
  }

  Selectable<CoverFilesResult> coverFiles() {
    return customSelect(
      'SELECT album_key, file FROM album_covers WHERE file IS NOT NULL',
      variables: [],
      readsFrom: {this.albumCovers},
    ).map(
      (QueryRow row) => CoverFilesResult(
        albumKey: row.read<String>('album_key'),
        file: row.readNullable<String>('file'),
      ),
    );
  }

  Selectable<AlbumsWithoutCoverCheckResult> albumsWithoutCoverCheck() {
    return customSelect(
      'SELECT t.album_key, MIN(t.folder) AS folder FROM tracks AS t LEFT JOIN album_covers AS c ON c.album_key = t.album_key WHERE t.album_key <> \'\' AND c.album_key IS NULL GROUP BY t.album_key',
      variables: [],
      readsFrom: {this.tracks, this.albumCovers},
    ).map(
      (QueryRow row) => AlbumsWithoutCoverCheckResult(
        albumKey: row.read<String>('album_key'),
        folder: row.readNullable<String>('folder'),
      ),
    );
  }

  Selectable<String> albumSamplePaths(String albumKey) {
    return customSelect(
      'SELECT path FROM tracks WHERE album_key = ?1 ORDER BY disc_no, track_no, path LIMIT 3',
      variables: [Variable<String>(albumKey)],
      readsFrom: {this.tracks},
    ).map((QueryRow row) => row.read<String>('path'));
  }

  Selectable<OrphanCoversResult> orphanCovers() {
    return customSelect(
      'SELECT album_key, file FROM album_covers WHERE album_key NOT IN (SELECT album_key FROM tracks)',
      variables: [],
      readsFrom: {this.albumCovers, this.tracks},
    ).map(
      (QueryRow row) => OrphanCoversResult(
        albumKey: row.read<String>('album_key'),
        file: row.readNullable<String>('file'),
      ),
    );
  }

  Selectable<QueueListResult> queueList() {
    return customSelect(
      'SELECT q.id, q.name, q.position, q.position_ms, q.updated_ms, (SELECT COUNT(*) FROM queue_items AS i WHERE i.queue_id = q.id) AS size FROM queues AS q ORDER BY q.updated_ms DESC',
      variables: [],
      readsFrom: {this.queues, this.queueItems},
    ).map(
      (QueryRow row) => QueueListResult(
        id: row.read<int>('id'),
        name: row.read<String>('name'),
        position: row.read<int>('position'),
        positionMs: row.read<int>('position_ms'),
        updatedMs: row.read<int>('updated_ms'),
        size: row.read<int>('size'),
      ),
    );
  }

  Selectable<Track> queueTracks(int queueId) {
    return customSelect(
      'SELECT t.* FROM queue_items AS i INNER JOIN tracks AS t ON t.id = i.track_id WHERE i.queue_id = ?1 ORDER BY i.idx',
      variables: [Variable<int>(queueId)],
      readsFrom: {this.queueItems, this.tracks},
    ).asyncMap(this.tracks.mapFromRow);
  }

  Selectable<TracksToMeasureResult> tracksToMeasure(
    List<int> first,
    int limit,
  ) {
    var $arrayStartIndex = 2;
    final expandedfirst = $expandVar($arrayStartIndex, first.length);
    $arrayStartIndex += first.length;
    return customSelect(
      'SELECT id, path FROM tracks WHERE loudness_state = 0 ORDER BY id IN ($expandedfirst) DESC, id LIMIT ?1',
      variables: [Variable<int>(limit), for (var $ in first) Variable<int>($)],
      readsFrom: {this.tracks},
    ).map(
      (QueryRow row) => TracksToMeasureResult(
        id: row.read<int>('id'),
        path: row.read<String>('path'),
      ),
    );
  }

  Selectable<AlbumLoudnessResult> albumLoudness(String albumKey) {
    return customSelect(
      'SELECT loudness, true_peak, duration_ms FROM tracks WHERE album_key = ?1 AND loudness_state = 1',
      variables: [Variable<String>(albumKey)],
      readsFrom: {this.tracks},
    ).map(
      (QueryRow row) => AlbumLoudnessResult(
        loudness: row.readNullable<double>('loudness'),
        truePeak: row.readNullable<double>('true_peak'),
        durationMs: row.readNullable<int>('duration_ms'),
      ),
    );
  }

  Selectable<TrackLoudnessResult> trackLoudness(int id) {
    return customSelect(
      'SELECT loudness_state, loudness, true_peak FROM tracks WHERE id = ?1',
      variables: [Variable<int>(id)],
      readsFrom: {this.tracks},
    ).map(
      (QueryRow row) => TrackLoudnessResult(
        loudnessState: row.read<int>('loudness_state'),
        loudness: row.readNullable<double>('loudness'),
        truePeak: row.readNullable<double>('true_peak'),
      ),
    );
  }

  Selectable<double?> medianLoudness() {
    return customSelect(
      'SELECT loudness FROM tracks WHERE loudness_state = 1 ORDER BY loudness LIMIT 1 OFFSET (SELECT COUNT(*) FROM tracks WHERE loudness_state = 1) / 2',
      variables: [],
      readsFrom: {this.tracks},
    ).map((QueryRow row) => row.readNullable<double>('loudness'));
  }

  Selectable<int> countToMeasure() {
    return customSelect(
      'SELECT COUNT(*) AS _c0 FROM tracks WHERE loudness_state = 0',
      variables: [],
      readsFrom: {this.tracks},
    ).map((QueryRow row) => row.read<int>('_c0'));
  }

  Selectable<LoudnessCountsResult> loudnessCounts() {
    return customSelect(
      'SELECT loudness_state, COUNT(*) AS n FROM tracks GROUP BY loudness_state',
      variables: [],
      readsFrom: {this.tracks},
    ).map(
      (QueryRow row) => LoudnessCountsResult(
        loudnessState: row.read<int>('loudness_state'),
        n: row.read<int>('n'),
      ),
    );
  }

  Selectable<String> settingValue(String name) {
    return customSelect(
      'SELECT value FROM settings WHERE name = ?1',
      variables: [Variable<String>(name)],
      readsFrom: {this.settings},
    ).map((QueryRow row) => row.read<String>('value'));
  }

  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    tracks,
    tracksByTitle,
    tracksByAlbumKey,
    tracksByArtist,
    tracksByFolder,
    tracksByGenre,
    tracksFts,
    tracksFtsInsert,
    tracksFtsDelete,
    tracksFtsUpdate,
    albumCovers,
    queues,
    queueItems,
    queueItemsByTrack,
    settings,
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
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'queues',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('queue_items', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tracks',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('queue_items', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $TracksCreateCompanionBuilder = TracksCompanion Function({
  Value<int> id,
  required String path,
  required String folder,
  required int size,
  required int modifiedMs,
  required int addedMs,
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
  Value<bool> tagsOk,
  required String sortTitle,
  required String sortArtist,
  required String sortAlbum,
  Value<String> albumKey,
  Value<int> loudnessState,
  Value<double?> loudness,
  Value<double?> truePeak,
});
typedef $TracksUpdateCompanionBuilder = TracksCompanion Function({
  Value<int> id,
  Value<String> path,
  Value<String> folder,
  Value<int> size,
  Value<int> modifiedMs,
  Value<int> addedMs,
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
  Value<bool> tagsOk,
  Value<String> sortTitle,
  Value<String> sortArtist,
  Value<String> sortAlbum,
  Value<String> albumKey,
  Value<int> loudnessState,
  Value<double?> loudness,
  Value<double?> truePeak,
});

final class $TracksReferences
    extends BaseReferences<_$AppDatabase, Tracks, Track> {
  $TracksReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<QueueItems, List<QueueItem>> _queueItemsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.queueItems,
    aliasName: 'tracks__id__queue_items__track_id',
  );

  $QueueItemsProcessedTableManager get queueItemsRefs {
    final manager = $QueueItemsTableManager(
      $_db,
      $_db.queueItems,
    ).filter((f) => f.trackId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_queueItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $TracksFilterComposer extends Composer<_$AppDatabase, Tracks> {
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

  ColumnFilters<int> get addedMs => $composableBuilder(
    column: $table.addedMs,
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

  ColumnFilters<bool> get tagsOk => $composableBuilder(
    column: $table.tagsOk,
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

  ColumnFilters<String> get albumKey => $composableBuilder(
    column: $table.albumKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get loudnessState => $composableBuilder(
    column: $table.loudnessState,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get loudness => $composableBuilder(
    column: $table.loudness,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get truePeak => $composableBuilder(
    column: $table.truePeak,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> queueItemsRefs(
    Expression<bool> Function($QueueItemsFilterComposer f) f,
  ) {
    final $QueueItemsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.queueItems,
      getReferencedColumn: (t) => t.trackId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $QueueItemsFilterComposer(
            $db: $db,
            $table: $db.queueItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $TracksOrderingComposer extends Composer<_$AppDatabase, Tracks> {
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

  ColumnOrderings<int> get addedMs => $composableBuilder(
    column: $table.addedMs,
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

  ColumnOrderings<bool> get tagsOk => $composableBuilder(
    column: $table.tagsOk,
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

  ColumnOrderings<String> get albumKey => $composableBuilder(
    column: $table.albumKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get loudnessState => $composableBuilder(
    column: $table.loudnessState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get loudness => $composableBuilder(
    column: $table.loudness,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get truePeak => $composableBuilder(
    column: $table.truePeak,
    builder: (column) => ColumnOrderings(column),
  );
}

class $TracksAnnotationComposer extends Composer<_$AppDatabase, Tracks> {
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

  GeneratedColumn<int> get addedMs =>
      $composableBuilder(column: $table.addedMs, builder: (column) => column);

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

  GeneratedColumn<bool> get tagsOk =>
      $composableBuilder(column: $table.tagsOk, builder: (column) => column);

  GeneratedColumn<String> get sortTitle =>
      $composableBuilder(column: $table.sortTitle, builder: (column) => column);

  GeneratedColumn<String> get sortArtist => $composableBuilder(
    column: $table.sortArtist,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sortAlbum =>
      $composableBuilder(column: $table.sortAlbum, builder: (column) => column);

  GeneratedColumn<String> get albumKey =>
      $composableBuilder(column: $table.albumKey, builder: (column) => column);

  GeneratedColumn<int> get loudnessState => $composableBuilder(
    column: $table.loudnessState,
    builder: (column) => column,
  );

  GeneratedColumn<double> get loudness =>
      $composableBuilder(column: $table.loudness, builder: (column) => column);

  GeneratedColumn<double> get truePeak =>
      $composableBuilder(column: $table.truePeak, builder: (column) => column);

  Expression<T> queueItemsRefs<T extends Object>(
    Expression<T> Function($QueueItemsAnnotationComposer a) f,
  ) {
    final $QueueItemsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.queueItems,
      getReferencedColumn: (t) => t.trackId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $QueueItemsAnnotationComposer(
            $db: $db,
            $table: $db.queueItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $TracksTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          Tracks,
          Track,
          $TracksFilterComposer,
          $TracksOrderingComposer,
          $TracksAnnotationComposer,
          $TracksCreateCompanionBuilder,
          $TracksUpdateCompanionBuilder,
          (Track, $TracksReferences),
          Track,
          PrefetchHooks Function({bool queueItemsRefs})
        > {
  $TracksTableManager(_$AppDatabase db, Tracks table)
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
                Value<int> addedMs = const Value.absent(),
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
                Value<bool> tagsOk = const Value.absent(),
                Value<String> sortTitle = const Value.absent(),
                Value<String> sortArtist = const Value.absent(),
                Value<String> sortAlbum = const Value.absent(),
                Value<String> albumKey = const Value.absent(),
                Value<int> loudnessState = const Value.absent(),
                Value<double?> loudness = const Value.absent(),
                Value<double?> truePeak = const Value.absent(),
              }) => TracksCompanion(
                id: id,
                path: path,
                folder: folder,
                size: size,
                modifiedMs: modifiedMs,
                addedMs: addedMs,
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
                tagsOk: tagsOk,
                sortTitle: sortTitle,
                sortArtist: sortArtist,
                sortAlbum: sortAlbum,
                albumKey: albumKey,
                loudnessState: loudnessState,
                loudness: loudness,
                truePeak: truePeak,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String path,
                required String folder,
                required int size,
                required int modifiedMs,
                required int addedMs,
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
                Value<bool> tagsOk = const Value.absent(),
                required String sortTitle,
                required String sortArtist,
                required String sortAlbum,
                Value<String> albumKey = const Value.absent(),
                Value<int> loudnessState = const Value.absent(),
                Value<double?> loudness = const Value.absent(),
                Value<double?> truePeak = const Value.absent(),
              }) => TracksCompanion.insert(
                id: id,
                path: path,
                folder: folder,
                size: size,
                modifiedMs: modifiedMs,
                addedMs: addedMs,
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
                tagsOk: tagsOk,
                sortTitle: sortTitle,
                sortArtist: sortArtist,
                sortAlbum: sortAlbum,
                albumKey: albumKey,
                loudnessState: loudnessState,
                loudness: loudness,
                truePeak: truePeak,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Tracks, Track>(table),
                  $TracksReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({queueItemsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (queueItemsRefs) db.queueItems],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (queueItemsRefs)
                    await $_getPrefetchedDataByColumns<
                      Track,
                      Tracks,
                      QueueItem,
                      QueueItems
                    >(
                      currentTable: table,
                      referencedTable: $TracksReferences._queueItemsRefsTable(
                        db,
                      ),
                      managerFromTypedResult: (p0) =>
                          $TracksReferences(db, table, p0).queueItemsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'track_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $TracksProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      Tracks,
      Track,
      $TracksFilterComposer,
      $TracksOrderingComposer,
      $TracksAnnotationComposer,
      $TracksCreateCompanionBuilder,
      $TracksUpdateCompanionBuilder,
      (Track, $TracksReferences),
      Track,
      PrefetchHooks Function({bool queueItemsRefs})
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

class $TracksFtsFilterComposer extends Composer<_$AppDatabase, TracksFts> {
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

class $TracksFtsOrderingComposer extends Composer<_$AppDatabase, TracksFts> {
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

class $TracksFtsAnnotationComposer extends Composer<_$AppDatabase, TracksFts> {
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
          _$AppDatabase,
          TracksFts,
          TracksFt,
          $TracksFtsFilterComposer,
          $TracksFtsOrderingComposer,
          $TracksFtsAnnotationComposer,
          $TracksFtsCreateCompanionBuilder,
          $TracksFtsUpdateCompanionBuilder,
          (TracksFt, BaseReferences<_$AppDatabase, TracksFts, TracksFt>),
          TracksFt,
          PrefetchHooks Function()
        > {
  $TracksFtsTableManager(_$AppDatabase db, TracksFts table)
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
                  BaseReferences<_$AppDatabase, TracksFts, TracksFt>(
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
      _$AppDatabase,
      TracksFts,
      TracksFt,
      $TracksFtsFilterComposer,
      $TracksFtsOrderingComposer,
      $TracksFtsAnnotationComposer,
      $TracksFtsCreateCompanionBuilder,
      $TracksFtsUpdateCompanionBuilder,
      (TracksFt, BaseReferences<_$AppDatabase, TracksFts, TracksFt>),
      TracksFt,
      PrefetchHooks Function()
    >;
typedef $AlbumCoversCreateCompanionBuilder = AlbumCoversCompanion Function({
  required String albumKey,
  Value<String?> file,
  required int checkedMs,
  Value<int> rowid,
});
typedef $AlbumCoversUpdateCompanionBuilder = AlbumCoversCompanion Function({
  Value<String> albumKey,
  Value<String?> file,
  Value<int> checkedMs,
  Value<int> rowid,
});

class $AlbumCoversFilterComposer extends Composer<_$AppDatabase, AlbumCovers> {
  $AlbumCoversFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get albumKey => $composableBuilder(
    column: $table.albumKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get file => $composableBuilder(
    column: $table.file,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get checkedMs => $composableBuilder(
    column: $table.checkedMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $AlbumCoversOrderingComposer
    extends Composer<_$AppDatabase, AlbumCovers> {
  $AlbumCoversOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get albumKey => $composableBuilder(
    column: $table.albumKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get file => $composableBuilder(
    column: $table.file,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get checkedMs => $composableBuilder(
    column: $table.checkedMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $AlbumCoversAnnotationComposer
    extends Composer<_$AppDatabase, AlbumCovers> {
  $AlbumCoversAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get albumKey =>
      $composableBuilder(column: $table.albumKey, builder: (column) => column);

  GeneratedColumn<String> get file =>
      $composableBuilder(column: $table.file, builder: (column) => column);

  GeneratedColumn<int> get checkedMs =>
      $composableBuilder(column: $table.checkedMs, builder: (column) => column);
}

class $AlbumCoversTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          AlbumCovers,
          AlbumCover,
          $AlbumCoversFilterComposer,
          $AlbumCoversOrderingComposer,
          $AlbumCoversAnnotationComposer,
          $AlbumCoversCreateCompanionBuilder,
          $AlbumCoversUpdateCompanionBuilder,
          (AlbumCover, BaseReferences<_$AppDatabase, AlbumCovers, AlbumCover>),
          AlbumCover,
          PrefetchHooks Function()
        > {
  $AlbumCoversTableManager(_$AppDatabase db, AlbumCovers table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $AlbumCoversFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $AlbumCoversOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $AlbumCoversAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> albumKey = const Value.absent(),
                Value<String?> file = const Value.absent(),
                Value<int> checkedMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AlbumCoversCompanion(
                albumKey: albumKey,
                file: file,
                checkedMs: checkedMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String albumKey,
                Value<String?> file = const Value.absent(),
                required int checkedMs,
                Value<int> rowid = const Value.absent(),
              }) => AlbumCoversCompanion.insert(
                albumKey: albumKey,
                file: file,
                checkedMs: checkedMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<AlbumCovers, AlbumCover>(table),
                  BaseReferences<_$AppDatabase, AlbumCovers, AlbumCover>(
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

typedef $AlbumCoversProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      AlbumCovers,
      AlbumCover,
      $AlbumCoversFilterComposer,
      $AlbumCoversOrderingComposer,
      $AlbumCoversAnnotationComposer,
      $AlbumCoversCreateCompanionBuilder,
      $AlbumCoversUpdateCompanionBuilder,
      (AlbumCover, BaseReferences<_$AppDatabase, AlbumCovers, AlbumCover>),
      AlbumCover,
      PrefetchHooks Function()
    >;
typedef $QueuesCreateCompanionBuilder = QueuesCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<int> position,
  Value<int> positionMs,
  required int updatedMs,
});
typedef $QueuesUpdateCompanionBuilder = QueuesCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<int> position,
  Value<int> positionMs,
  Value<int> updatedMs,
});

final class $QueuesReferences
    extends BaseReferences<_$AppDatabase, Queues, Queue> {
  $QueuesReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<QueueItems, List<QueueItem>> _queueItemsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.queueItems,
    aliasName: 'queues__id__queue_items__queue_id',
  );

  $QueueItemsProcessedTableManager get queueItemsRefs {
    final manager = $QueueItemsTableManager(
      $_db,
      $_db.queueItems,
    ).filter((f) => f.queueId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_queueItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $QueuesFilterComposer extends Composer<_$AppDatabase, Queues> {
  $QueuesFilterComposer({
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

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get positionMs => $composableBuilder(
    column: $table.positionMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedMs => $composableBuilder(
    column: $table.updatedMs,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> queueItemsRefs(
    Expression<bool> Function($QueueItemsFilterComposer f) f,
  ) {
    final $QueueItemsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.queueItems,
      getReferencedColumn: (t) => t.queueId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $QueueItemsFilterComposer(
            $db: $db,
            $table: $db.queueItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $QueuesOrderingComposer extends Composer<_$AppDatabase, Queues> {
  $QueuesOrderingComposer({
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

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get positionMs => $composableBuilder(
    column: $table.positionMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedMs => $composableBuilder(
    column: $table.updatedMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $QueuesAnnotationComposer extends Composer<_$AppDatabase, Queues> {
  $QueuesAnnotationComposer({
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

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<int> get positionMs => $composableBuilder(
    column: $table.positionMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedMs =>
      $composableBuilder(column: $table.updatedMs, builder: (column) => column);

  Expression<T> queueItemsRefs<T extends Object>(
    Expression<T> Function($QueueItemsAnnotationComposer a) f,
  ) {
    final $QueueItemsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.queueItems,
      getReferencedColumn: (t) => t.queueId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $QueueItemsAnnotationComposer(
            $db: $db,
            $table: $db.queueItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $QueuesTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          Queues,
          Queue,
          $QueuesFilterComposer,
          $QueuesOrderingComposer,
          $QueuesAnnotationComposer,
          $QueuesCreateCompanionBuilder,
          $QueuesUpdateCompanionBuilder,
          (Queue, $QueuesReferences),
          Queue,
          PrefetchHooks Function({bool queueItemsRefs})
        > {
  $QueuesTableManager(_$AppDatabase db, Queues table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $QueuesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $QueuesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $QueuesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> positionMs = const Value.absent(),
                Value<int> updatedMs = const Value.absent(),
              }) => QueuesCompanion(
                id: id,
                name: name,
                position: position,
                positionMs: positionMs,
                updatedMs: updatedMs,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> positionMs = const Value.absent(),
                required int updatedMs,
              }) => QueuesCompanion.insert(
                id: id,
                name: name,
                position: position,
                positionMs: positionMs,
                updatedMs: updatedMs,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Queues, Queue>(table),
                  $QueuesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({queueItemsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (queueItemsRefs) db.queueItems],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (queueItemsRefs)
                    await $_getPrefetchedDataByColumns<
                      Queue,
                      Queues,
                      QueueItem,
                      QueueItems
                    >(
                      currentTable: table,
                      referencedTable: $QueuesReferences._queueItemsRefsTable(
                        db,
                      ),
                      managerFromTypedResult: (p0) =>
                          $QueuesReferences(db, table, p0).queueItemsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'queue_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $QueuesProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      Queues,
      Queue,
      $QueuesFilterComposer,
      $QueuesOrderingComposer,
      $QueuesAnnotationComposer,
      $QueuesCreateCompanionBuilder,
      $QueuesUpdateCompanionBuilder,
      (Queue, $QueuesReferences),
      Queue,
      PrefetchHooks Function({bool queueItemsRefs})
    >;
typedef $QueueItemsCreateCompanionBuilder = QueueItemsCompanion Function({
  required int queueId,
  required int idx,
  required int trackId,
  Value<int> rowid,
});
typedef $QueueItemsUpdateCompanionBuilder = QueueItemsCompanion Function({
  Value<int> queueId,
  Value<int> idx,
  Value<int> trackId,
  Value<int> rowid,
});

final class $QueueItemsReferences
    extends BaseReferences<_$AppDatabase, QueueItems, QueueItem> {
  $QueueItemsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Queues _queueIdTable(_$AppDatabase db) =>
      db.queues.createAlias('queue_items__queue_id__queues__id');

  $QueuesProcessedTableManager get queueId {
    final $_column = $_itemColumn<int>('queue_id')!;

    final manager = $QueuesTableManager(
      $_db,
      $_db.queues,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_queueIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static Tracks _trackIdTable(_$AppDatabase db) =>
      db.tracks.createAlias('queue_items__track_id__tracks__id');

  $TracksProcessedTableManager get trackId {
    final $_column = $_itemColumn<int>('track_id')!;

    final manager = $TracksTableManager(
      $_db,
      $_db.tracks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_trackIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $QueueItemsFilterComposer extends Composer<_$AppDatabase, QueueItems> {
  $QueueItemsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get idx => $composableBuilder(
    column: $table.idx,
    builder: (column) => ColumnFilters(column),
  );

  $QueuesFilterComposer get queueId {
    final $QueuesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.queueId,
      referencedTable: $db.queues,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $QueuesFilterComposer(
            $db: $db,
            $table: $db.queues,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $TracksFilterComposer get trackId {
    final $TracksFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trackId,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TracksFilterComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $QueueItemsOrderingComposer extends Composer<_$AppDatabase, QueueItems> {
  $QueueItemsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get idx => $composableBuilder(
    column: $table.idx,
    builder: (column) => ColumnOrderings(column),
  );

  $QueuesOrderingComposer get queueId {
    final $QueuesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.queueId,
      referencedTable: $db.queues,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $QueuesOrderingComposer(
            $db: $db,
            $table: $db.queues,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $TracksOrderingComposer get trackId {
    final $TracksOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trackId,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TracksOrderingComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $QueueItemsAnnotationComposer
    extends Composer<_$AppDatabase, QueueItems> {
  $QueueItemsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get idx =>
      $composableBuilder(column: $table.idx, builder: (column) => column);

  $QueuesAnnotationComposer get queueId {
    final $QueuesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.queueId,
      referencedTable: $db.queues,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $QueuesAnnotationComposer(
            $db: $db,
            $table: $db.queues,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $TracksAnnotationComposer get trackId {
    final $TracksAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trackId,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TracksAnnotationComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $QueueItemsTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          QueueItems,
          QueueItem,
          $QueueItemsFilterComposer,
          $QueueItemsOrderingComposer,
          $QueueItemsAnnotationComposer,
          $QueueItemsCreateCompanionBuilder,
          $QueueItemsUpdateCompanionBuilder,
          (QueueItem, $QueueItemsReferences),
          QueueItem,
          PrefetchHooks Function({bool queueId, bool trackId})
        > {
  $QueueItemsTableManager(_$AppDatabase db, QueueItems table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $QueueItemsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $QueueItemsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $QueueItemsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> queueId = const Value.absent(),
                Value<int> idx = const Value.absent(),
                Value<int> trackId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => QueueItemsCompanion(
                queueId: queueId,
                idx: idx,
                trackId: trackId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int queueId,
                required int idx,
                required int trackId,
                Value<int> rowid = const Value.absent(),
              }) => QueueItemsCompanion.insert(
                queueId: queueId,
                idx: idx,
                trackId: trackId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<QueueItems, QueueItem>(table),
                  $QueueItemsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({queueId = false, trackId = false}) {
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
                    if (queueId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.queueId,
                        referencedTable: $QueueItemsReferences._queueIdTable(
                          db,
                        ),
                        referencedColumn: $QueueItemsReferences
                            ._queueIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (trackId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.trackId,
                        referencedTable: $QueueItemsReferences._trackIdTable(
                          db,
                        ),
                        referencedColumn: $QueueItemsReferences
                            ._trackIdTable(db)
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

typedef $QueueItemsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      QueueItems,
      QueueItem,
      $QueueItemsFilterComposer,
      $QueueItemsOrderingComposer,
      $QueueItemsAnnotationComposer,
      $QueueItemsCreateCompanionBuilder,
      $QueueItemsUpdateCompanionBuilder,
      (QueueItem, $QueueItemsReferences),
      QueueItem,
      PrefetchHooks Function({bool queueId, bool trackId})
    >;
typedef $SettingsCreateCompanionBuilder = SettingsCompanion Function({
  required String name,
  required String value,
  Value<int> rowid,
});
typedef $SettingsUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> name,
  Value<String> value,
  Value<int> rowid,
});

class $SettingsFilterComposer extends Composer<_$AppDatabase, Settings> {
  $SettingsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $SettingsOrderingComposer extends Composer<_$AppDatabase, Settings> {
  $SettingsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $SettingsAnnotationComposer extends Composer<_$AppDatabase, Settings> {
  $SettingsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $SettingsTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          Settings,
          Setting,
          $SettingsFilterComposer,
          $SettingsOrderingComposer,
          $SettingsAnnotationComposer,
          $SettingsCreateCompanionBuilder,
          $SettingsUpdateCompanionBuilder,
          (Setting, BaseReferences<_$AppDatabase, Settings, Setting>),
          Setting,
          PrefetchHooks Function()
        > {
  $SettingsTableManager(_$AppDatabase db, Settings table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $SettingsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $SettingsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $SettingsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> name = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion(name: name, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String name,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion.insert(
                name: name,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Settings, Setting>(table),
                  BaseReferences<_$AppDatabase, Settings, Setting>(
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

typedef $SettingsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      Settings,
      Setting,
      $SettingsFilterComposer,
      $SettingsOrderingComposer,
      $SettingsAnnotationComposer,
      $SettingsCreateCompanionBuilder,
      $SettingsUpdateCompanionBuilder,
      (Setting, BaseReferences<_$AppDatabase, Settings, Setting>),
      Setting,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $TracksTableManager get tracks => $TracksTableManager(_db, _db.tracks);
  $TracksFtsTableManager get tracksFts =>
      $TracksFtsTableManager(_db, _db.tracksFts);
  $AlbumCoversTableManager get albumCovers =>
      $AlbumCoversTableManager(_db, _db.albumCovers);
  $QueuesTableManager get queues => $QueuesTableManager(_db, _db.queues);
  $QueueItemsTableManager get queueItems =>
      $QueueItemsTableManager(_db, _db.queueItems);
  $SettingsTableManager get settings =>
      $SettingsTableManager(_db, _db.settings);
}

class TrackStampsResult {
  final int id;
  final String path;
  final int size;
  final int modifiedMs;
  TrackStampsResult({
    required this.id,
    required this.path,
    required this.size,
    required this.modifiedMs,
  });
}

class AlbumListResult {
  final String albumKey;
  final String? album;
  final String? artist;
  final int tracks;
  final int? year;
  AlbumListResult({
    required this.albumKey,
    this.album,
    this.artist,
    required this.tracks,
    this.year,
  });
}

class SearchAlbumsResult {
  final String albumKey;
  final String? album;
  final String? artist;
  final int tracks;
  final int? year;
  SearchAlbumsResult({
    required this.albumKey,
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

class SearchArtistsResult {
  final String sortArtist;
  final String? artist;
  final int tracks;
  final int albums;
  SearchArtistsResult({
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

class GenreListResult {
  final String genre;
  final int tracks;
  GenreListResult({required this.genre, required this.tracks});
}

class CoverFilesResult {
  final String albumKey;
  final String? file;
  CoverFilesResult({required this.albumKey, this.file});
}

class AlbumsWithoutCoverCheckResult {
  final String albumKey;
  final String? folder;
  AlbumsWithoutCoverCheckResult({required this.albumKey, this.folder});
}

class OrphanCoversResult {
  final String albumKey;
  final String? file;
  OrphanCoversResult({required this.albumKey, this.file});
}

class QueueListResult {
  final int id;
  final String name;
  final int position;
  final int positionMs;
  final int updatedMs;
  final int size;
  QueueListResult({
    required this.id,
    required this.name,
    required this.position,
    required this.positionMs,
    required this.updatedMs,
    required this.size,
  });
}

class TracksToMeasureResult {
  final int id;
  final String path;
  TracksToMeasureResult({required this.id, required this.path});
}

class AlbumLoudnessResult {
  final double? loudness;
  final double? truePeak;
  final int? durationMs;
  AlbumLoudnessResult({this.loudness, this.truePeak, this.durationMs});
}

class TrackLoudnessResult {
  final int loudnessState;
  final double? loudness;
  final double? truePeak;
  TrackLoudnessResult({
    required this.loudnessState,
    this.loudness,
    this.truePeak,
  });
}

class LoudnessCountsResult {
  final int loudnessState;
  final int n;
  LoudnessCountsResult({required this.loudnessState, required this.n});
}
