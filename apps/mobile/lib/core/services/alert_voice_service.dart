import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../l10n/locale_provider.dart';
import '../storage/local_storage.dart';

class AlertVoiceService {
  AlertVoiceService._();
  static final AlertVoiceService instance = AlertVoiceService._();

  static const _sirenAsset = 'sounds/emergency_siren.wav';
  static const _sirenDuration = Duration(seconds: 5);

  final FlutterTts _tts = FlutterTts();
  AudioPlayer? _sirenPlayer;
  bool _ready = false;
  bool _audioUnlocked = false;
  bool _sirenPlaying = false;
  String _langCode = 'en';
  final Set<String> _spoken = {};

  Future<void> setLanguageCode(String code) async {
    _langCode = AppLocales.fromApi(code);
    await ensureReady(force: true);
  }

  Future<void> ensureReady({bool force = false}) async {
    if (_ready && !force) return;
    try {
      _langCode = AppLocales.fromApi(
        LocalStorage.settings.get('languageCode', defaultValue: 'en') as String,
      );
    } catch (_) {}
    final ttsLang = AppLocales.ttsLanguage(_langCode);
    try {
      final available = await _tts.isLanguageAvailable(ttsLang);
      final ok = available == true || available == 1 || available?.toString() == 'true';
      await _tts.setLanguage(ok ? ttsLang : 'en-US');
    } catch (_) {
      await _tts.setLanguage('en-US');
    }
    await _tts.setSpeechRate(0.42);
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);
    await _tts.awaitSpeakCompletion(true);
    _ready = true;
  }

  String get _alarmPhrase => switch (_langCode) {
        'am' => 'የአደጋ ማንቂያ! የአደጋ ማንቂያ!',
        'om' => 'Alaarmi balaa! Alaarmi balaa!',
        'ti' => 'ናይ ሓደጋ ኣላርም! ናይ ሓደጋ ኣላርም!',
        'so' => 'Alaabta degdegga! Alaabta degdegga!',
        _ => 'Emergency alarm! Emergency alarm!',
      };

  String get _alarmRepeat => switch (_langCode) {
        'am' => 'ማንቂያ! ማንቂያ!',
        'om' => 'Alaarmi! Alaarmi!',
        'ti' => 'ኣላርም! ኣላርም!',
        'so' => 'Alaarm! Alaarm!',
        _ => 'Alarm! Alarm!',
      };

  Future<void> unlockAudio() async {
    if (_audioUnlocked) return;
    try {
      await AudioPlayer.global.setAudioContext(
        AudioContext(
          android: const AudioContextAndroid(
            isSpeakerphoneOn: true,
            contentType: AndroidContentType.sonification,
            usageType: AndroidUsageType.alarm,
            audioFocus: AndroidAudioFocus.gainTransientMayDuck,
          ),
          iOS: AudioContextIOS(
            category: AVAudioSessionCategory.playback,
            options: const {},
          ),
        ),
      );
      final warm = AudioPlayer();
      await warm.setVolume(0.01);
      await warm.play(AssetSource(_sirenAsset, mimeType: 'audio/wav'));
      await Future<void>.delayed(const Duration(milliseconds: 80));
      await warm.stop();
      await warm.dispose();
      _audioUnlocked = true;
    } catch (e) {
      debugPrint('Audio unlock: $e');
    }
  }

  Future<void> playEmergencySiren() async {
    if (_sirenPlaying) return;
    _sirenPlaying = true;
    try {
      await ensureReady();
      await unlockAudio();

      await _tts.stop();
      await _tts.setVolume(1.0);
      await _tts.setSpeechRate(0.52);
      await _tts.setPitch(1.4);
      await _tts.speak(_alarmPhrase);

      final toneOk = await _playAlarmTone();
      if (!toneOk) {
        debugPrint('Alarm WAV failed — using spoken alarm loop');
        final end = DateTime.now().add(_sirenDuration);
        while (DateTime.now().isBefore(end)) {
          await _tts.speak(_alarmRepeat);
        }
      }
    } catch (e, st) {
      debugPrint('playEmergencySiren failed: $e\n$st');
      try {
        await _tts.speak(_alarmPhrase);
      } catch (_) {}
    } finally {
      await _tts.setPitch(1.0);
      await _tts.setSpeechRate(0.42);
      await stopSiren();
      _sirenPlaying = false;
    }
  }

  Future<bool> _playAlarmTone() async {
    try {
      await stopSiren();
      final player = AudioPlayer();
      _sirenPlayer = player;
      await player.setReleaseMode(ReleaseMode.stop);
      await player.setVolume(1.0);
      await player.setPlayerMode(PlayerMode.mediaPlayer);
      await player.play(AssetSource(_sirenAsset, mimeType: 'audio/wav'), volume: 1.0);
      await Future.any([
        player.onPlayerComplete.first,
        Future<void>.delayed(_sirenDuration + const Duration(milliseconds: 500)),
      ]);
      return true;
    } catch (e, st) {
      debugPrint('Alarm tone error: $e\n$st');
      return false;
    } finally {
      await stopSiren();
    }
  }

  Future<void> stopSiren() async {
    final player = _sirenPlayer;
    _sirenPlayer = null;
    if (player == null) return;
    try {
      await player.stop();
      await player.dispose();
    } catch (_) {}
  }

  Future<void> speakAlert({
    required String id,
    required String title,
    required String message,
    required String severity,
    String? place,
    bool force = false,
    bool playSiren = false,
  }) async {
    final level = severity.toUpperCase();
    final isCritical = level == 'CRITICAL';
    final shouldSiren = playSiren || isCritical;

    if (!force && _spoken.contains(id)) return;

    await ensureReady();
    if (force) await unlockAudio();
    if (!force) _spoken.add(id);

    if (shouldSiren) {
      await playEmergencySiren();
    }

    final location = (place != null && place.isNotEmpty)
        ? switch (_langCode) {
            'am' => ' ለ$place',
            'om' => ' $place',
            'ti' => ' ን$place',
            'so' => ' $place',
            _ => ' for $place',
          }
        : '';

    final prefix = isCritical
        ? switch (_langCode) {
            'am' => 'ከባድ የኢትዮአለርት አደጋ',
            'om' => 'Balaa EthioAlert cimaa',
            'ti' => 'ከቢድ ናይ ኢትዮአለርት ሓደጋ',
            'so' => 'Xaalad EthioAlert oo aad u daran',
            _ => 'Critical EthioAlert emergency',
          }
        : switch (_langCode) {
            'am' => 'ኢትዮአለርት $severity ማስጠንቀቂያ',
            'om' => 'Akeekkachiisa EthioAlert $severity',
            'ti' => 'ኢትዮአለርት $severity መጠንቀቕታ',
            'so' => 'Digniin EthioAlert $severity',
            _ => 'EthioAlert $severity warning',
          };

    final spoken = '$prefix$location. $title. $message';

    await _tts.setPitch(1.0);
    await _tts.setSpeechRate(0.42);
    await _tts.setVolume(1.0);
    await _tts.stop();
    await _tts.speak(spoken);
  }
}
