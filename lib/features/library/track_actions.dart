// SPDX-License-Identifier: GPL-3.0-or-later
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import '../player/player_controller.dart';
import 'library_tabs.dart';

/// O menu de uma faixa (ao segurar o dedo nela).
Future<void> showTrackActions(BuildContext context, WidgetRef ref, Track track) => showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheet) {
        final controller = ref.read(playerProvider.notifier);
        void done(String message) {
          Navigator.pop(sheet);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
        }

        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(track.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text(track.artist ?? 'Artista desconhecido', maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.playlist_play),
                title: const Text('Tocar a seguir'),
                onTap: () {
                  controller.playNext(track);
                  done('Vai tocar a seguir.');
                },
              ),
              ListTile(
                leading: const Icon(Icons.playlist_add),
                title: const Text('Adicionar à fila'),
                onTap: () {
                  controller.enqueue(track);
                  done('Adicionada ao fim da fila.');
                },
              ),
              if (track.albumKey.isNotEmpty)
                ListTile(
                  leading: const Icon(Icons.album_outlined),
                  title: const Text('Ir para o álbum'),
                  onTap: () {
                    Navigator.pop(sheet);
                    openAlbum(context, track.albumKey, track.album ?? '', track.albumArtist ?? track.artist, track.year);
                  },
                ),
              if (track.sortArtist.isNotEmpty)
                ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: const Text('Ir para o artista'),
                  onTap: () {
                    Navigator.pop(sheet);
                    openArtist(context, track.sortArtist, track.artist);
                  },
                ),
            ],
          ),
        );
      },
    );
