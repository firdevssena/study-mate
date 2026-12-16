import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/l10n_x.dart';

/// The outside recordings we ship. Three are CC BY 3.0, which asks for the
/// author, the licence, the source and a note that they were changed. The
/// full list is in assets/LICENSES.md.
const soundCredits = [
  (
    title: 'Falling Rain SFX 1',
    author: 'valvalion',
    licence: 'CC BY 3.0',
    licenceUrl: 'https://creativecommons.org/licenses/by/3.0/',
    source: 'https://commons.wikimedia.org/wiki/File:Falling_Rain_SFX_1_2016-11-19.oga',
  ),
  (
    title: 'Campfire sound ambience',
    author: 'Glaneur de sons',
    licence: 'CC BY 3.0',
    licenceUrl: 'https://creativecommons.org/licenses/by/3.0/',
    source: 'https://commons.wikimedia.org/wiki/File:Campfire_sound_ambience.ogg',
  ),
  (
    title: 'Oceanwavescrushing',
    author: 'Luftrum',
    licence: 'CC BY 3.0',
    licenceUrl: 'https://creativecommons.org/licenses/by/3.0/',
    source: 'https://commons.wikimedia.org/wiki/File:Oceanwavescrushing.ogg',
  ),
  (
    title: 'Réveil des oiseaux',
    author: 'Joseph Sardin, BigSoundBank.com',
    licence: 'CC0 1.0',
    licenceUrl: 'https://creativecommons.org/publicdomain/zero/1.0/',
    source: 'https://commons.wikimedia.org/wiki/File:R%C3%A9veil_des_oiseaux.ogg',
  ),
];

Future<void> showSoundCredits(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  useRootNavigator: true,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (context) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    void open(String url) => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(l.soundCredits, style: t.titleLarge),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 8),
              child: Text(l.soundCreditsNote, style: t.bodyMedium),
            ),
            for (final c in soundCredits)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                title: Text(c.title),
                subtitle: Text(c.author),
                onTap: () => open(c.source),
                trailing: TextButton(
                  onPressed: () => open(c.licenceUrl),
                  child: Text(c.licence),
                ),
              ),
          ],
        ),
      ),
    );
  },
);
