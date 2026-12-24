/// L2-067 — the asset kind meets the asset family of L2-042: its port reads
/// and writes the owner's things and reminders through the gate, and the
/// owner's things join the entity directory bound before, so the ONE expense
/// of a fuel or repair cost carries the thing it names. Bound at start
/// whatever the release switch says; the switch only decides whether the
/// story offers the kind.
library;

import 'package:lifeos/application/story/kinds/asset_kind.dart';
import 'package:lifeos/application/story/kinds/asset_story_port.dart';
import 'package:lifeos/application/story/story_origin_store.dart';
import 'package:lifeos/data/database/app_database.dart';

/// Sets [AssetStoryPorts.current] on [db] and wraps the already-set
/// [EntityDirectories.current]. Must run AFTER the people directory is set.
void bindAssetStory(AppDatabase db) {
  AssetStoryPorts.current = GateAssetStoryPort(db);
  EntityDirectories.current = AssetEntityDirectory(EntityDirectories.current);
}

/// Clears what [bindAssetStory] set (reset and a new database).
void unbindAssetStory() {
  AssetStoryPorts.current = null;
}
