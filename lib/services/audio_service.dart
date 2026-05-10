import 'dart:math' as math;
import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';

// ─── AudioService ─────────────────────────────────────────────────────────────
/// Singleton audio service. Generates all sounds programmatically from
/// sine waves encoded as in-memory WAV files — no external assets required.
class AudioService {
  AudioService._();
  static final AudioService instance = AudioService._();

  bool _soundEnabled = true;

  // Pool of players for overlapping SFX
  final List<AudioPlayer> _sfxPool = [];
  final Map<String, Uint8List> _cache = {};

  static const int _sampleRate = 44100;

  // ─── Public API ────────────────────────────────────────────────────────────

  void setSoundEnabled(bool enabled) {
    _soundEnabled = enabled;
  }

  Future<void> playSound(String id) async {
    if (!_soundEnabled) return;
    try {
      final bytes = _cache[id] ?? (_cache[id] = _generate(id));
      final player = await _acquirePlayer();
      await player.play(BytesSource(bytes), volume: 0.7);
    } catch (_) {
      // Graceful degradation — audio errors should never crash the app
    }
  }

  Future<void> dispose() async {
    for (final p in _sfxPool) {
      await p.dispose();
    }
    _sfxPool.clear();
  }

  // ─── Player pool ───────────────────────────────────────────────────────────

  Future<AudioPlayer> _acquirePlayer() async {
    // Find a stopped player or create a new one (max 6)
    for (final p in _sfxPool) {
      if (p.state == PlayerState.stopped || p.state == PlayerState.completed) {
        return p;
      }
    }
    if (_sfxPool.length < 6) {
      final p = AudioPlayer();
      await p.setReleaseMode(ReleaseMode.release);
      _sfxPool.add(p);
      return p;
    }
    // All busy — reuse the oldest
    final p = _sfxPool.removeAt(0);
    await p.stop();
    _sfxPool.add(p);
    return p;
  }

  // ─── Sound generation ─────────────────────────────────────────────────────

  Uint8List _generate(String id) {
    switch (id) {
      case 'xp_gain':
        return _xpGainWav();
      case 'habit_complete':
        return _habitCompleteWav();
      case 'quest_complete':
        return _questCompleteWav();
      case 'level_up':
        return _levelUpWav();
      case 'page_transition':
        return _pageTransitionWav();
      default:
        return _silenceWav(0.1);
    }
  }

  // ── XP Gain — two-tone bright coin ping (C6 + E6, 0.15 s) ──
  Uint8List _xpGainWav() {
    const dur = 0.15;
    return _buildWav(dur, (t, total) {
      final env = _envADSR(t, total, attack: 0.01, decay: 0.05, sustain: 0.6, release: 0.09);
      final s = (math.sin(2 * math.pi * 1047 * t)   // C6
               + math.sin(2 * math.pi * 1319 * t))   // E6
               * 0.5 * env;
      return s;
    });
  }

  // ── Habit Complete — soft chime arpeggio C5→E5→G5 (0.45 s) ──
  Uint8List _habitCompleteWav() {
    const dur = 0.45;
    // Staggered notes
    const notes = [523.25, 659.25, 783.99]; // C5, E5, G5
    const noteLen = 0.15;
    return _buildWav(dur, (t, total) {
      double s = 0;
      for (int i = 0; i < notes.length; i++) {
        final start = i * noteLen;
        final end = start + noteLen * 2.5; // each note fades for a bit
        final nt = t - start;
        if (nt < 0 || t > end) continue;
        final ntTotal = (noteLen * 2.5 * _sampleRate).round();
        final env = _envADSR(nt, ntTotal, attack: 0.01, decay: 0.1, sustain: 0.4, release: 0.49);
        s += math.sin(2 * math.pi * notes[i] * nt) * env * 0.3;
      }
      return s.clamp(-1.0, 1.0);
    });
  }

  // ── Quest Complete — short fanfare C5→E5→G5→C6 (0.7 s) ──
  Uint8List _questCompleteWav() {
    const dur = 0.7;
    final notes = [523.25, 659.25, 783.99, 1046.5]; // C5, E5, G5, C6
    const noteLen = 0.15;
    return _buildWav(dur, (t, total) {
      double s = 0;
      for (int i = 0; i < notes.length; i++) {
        final start = i * noteLen;
        final end = start + noteLen * 3;
        final nt = t - start;
        if (nt < 0 || t > end) continue;
        final ntTotal = (noteLen * 3 * _sampleRate).round();
        final env = _envADSR(nt, ntTotal, attack: 0.01, decay: 0.08, sustain: 0.5, release: 0.41);
        // Richer sound: fundamental + 5th harmonic
        s += (math.sin(2 * math.pi * notes[i] * nt)
            + math.sin(2 * math.pi * notes[i] * 1.5 * nt) * 0.3)
            * env * 0.28;
      }
      return s.clamp(-1.0, 1.0);
    });
  }

  // ── Level Up — triumphant chord swell C4+E4+G4+C5 (1.3 s) ──
  Uint8List _levelUpWav() {
    const dur = 1.3;
    const freqs = [261.63, 329.63, 392.0, 523.25]; // C4, E4, G4, C5
    return _buildWav(dur, (t, total) {
      // Swell envelope: slow attack, long sustain, tail
      final env = _envADSR(t, total, attack: 0.2, decay: 0.1, sustain: 0.8, release: 0.3);
      // Vibrato shimmer after attack
      final vibrato = t > 0.25 ? math.sin(2 * math.pi * 6 * t) * 0.012 : 0.0;
      double s = 0;
      for (final f in freqs) {
        s += math.sin(2 * math.pi * (f + vibrato * f) * t) * 0.22;
      }
      // Add a higher octave sparkle at peak
      s += math.sin(2 * math.pi * 1046.5 * t) * env * 0.12;
      return (s * env).clamp(-1.0, 1.0);
    });
  }

  // ── Page Transition — short whoosh (band-pass noise, 0.15 s) ──
  Uint8List _pageTransitionWav() {
    const dur = 0.15;
    final rng = math.Random(0);
    // Simple low-frequency sine sweep as whoosh substitute
    return _buildWav(dur, (t, total) {
      final env = _envADSR(t, total, attack: 0.02, decay: 0.05, sustain: 0.3, release: 0.13);
      // Sweep from 200 Hz to 800 Hz
      final freq = 200 + 600 * (t / dur);
      final noise = (rng.nextDouble() * 2 - 1) * 0.15; // tiny noise layer
      final s = math.sin(2 * math.pi * freq * t) * 0.5 + noise;
      return (s * env).clamp(-1.0, 1.0);
    });
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  /// ADSR envelope (all values 0..1, sum of attack+decay+sustain+release ≈ 1)
  double _envADSR(double t, int totalSamples, {
    required double attack,
    required double decay,
    required double sustain,
    required double release,
  }) {
    final dur = totalSamples / _sampleRate;
    final a = attack * dur;
    final d = decay * dur;
    final r = release * dur;
    final sLevel = sustain;

    if (t < a) return t / a;
    if (t < a + d) return 1.0 - (1.0 - sLevel) * ((t - a) / d);
    if (t < dur - r) return sLevel;
    return sLevel * (1.0 - (t - (dur - r)) / r);
  }

  /// Build a WAV Uint8List by calling [sampler(t, totalSamples)] for each sample.
  Uint8List _buildWav(double durationSeconds, double Function(double t, int total) sampler) {
    final totalSamples = (durationSeconds * _sampleRate).round();
    final pcm = Int16List(totalSamples);

    for (int i = 0; i < totalSamples; i++) {
      final t = i / _sampleRate;
      final sample = sampler(t, totalSamples).clamp(-1.0, 1.0);
      pcm[i] = (sample * 32767).round().clamp(-32768, 32767);
    }

    return _encodeWav(pcm, _sampleRate);
  }

  /// Silence WAV for fallback.
  Uint8List _silenceWav(double durationSeconds) {
    final total = (durationSeconds * _sampleRate).round();
    return _encodeWav(Int16List(total), _sampleRate);
  }

  /// Encode raw PCM samples into a valid WAV byte buffer.
  static Uint8List _encodeWav(Int16List pcm, int sampleRate) {
    const channels = 1;
    const bitsPerSample = 16;
    final byteRate = sampleRate * channels * bitsPerSample ~/ 8;
    final blockAlign = channels * bitsPerSample ~/ 8;
    final dataSize = pcm.length * blockAlign;
    final fileSize = 44 + dataSize;

    final buf = ByteData(fileSize);
    int o = 0;

    // RIFF header
    _writeStr(buf, o, 'RIFF'); o += 4;
    buf.setUint32(o, fileSize - 8, Endian.little); o += 4;
    _writeStr(buf, o, 'WAVE'); o += 4;

    // fmt chunk
    _writeStr(buf, o, 'fmt '); o += 4;
    buf.setUint32(o, 16, Endian.little); o += 4;          // chunk size
    buf.setUint16(o, 1, Endian.little); o += 2;            // PCM
    buf.setUint16(o, channels, Endian.little); o += 2;
    buf.setUint32(o, sampleRate, Endian.little); o += 4;
    buf.setUint32(o, byteRate, Endian.little); o += 4;
    buf.setUint16(o, blockAlign, Endian.little); o += 2;
    buf.setUint16(o, bitsPerSample, Endian.little); o += 2;

    // data chunk
    _writeStr(buf, o, 'data'); o += 4;
    buf.setUint32(o, dataSize, Endian.little); o += 4;

    for (final sample in pcm) {
      buf.setInt16(o, sample, Endian.little); o += 2;
    }

    return buf.buffer.asUint8List();
  }

  static void _writeStr(ByteData buf, int offset, String s) {
    for (int i = 0; i < s.length; i++) {
      buf.setUint8(offset + i, s.codeUnitAt(i));
    }
  }
}
