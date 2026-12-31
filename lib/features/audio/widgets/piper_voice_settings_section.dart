import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../../../core/localization/ui_locale_text.dart';
import '../piper/create_piper_engine.dart';
import '../piper/piper_engine.dart';
import '../piper/piper_voice.dart';
import '../services/piper_voice_preferences.dart';

const _automaticPiperVoiceId = '__automatic_piper_voice__';

/// Mục Cài đặt cho Piper TTS opt-in (VDP-PIPER-001).
///
/// Mặc định tắt. Trên web người dùng bật engine, chọn giọng theo ngôn ngữ
/// và nghe thử — model chỉ tải vào Cache API ở lần phát đầu. Trên native,
/// mục này chỉ hiện trạng thái BLOCKED (chưa có binding/model đã xác minh)
/// để không hứa tính năng chưa chạy được.
class PiperVoiceSettingsSection extends StatefulWidget {
  const PiperVoiceSettingsSection({super.key});

  @override
  State<PiperVoiceSettingsSection> createState() =>
      _PiperVoiceSettingsSectionState();
}

class _PiperVoiceSettingsSectionState extends State<PiperVoiceSettingsSection> {
  final PiperVoicePreferences _preferences = PiperVoicePreferences.instance;
  late final PiperEngine _engine;

  bool _loaded = false;
  bool _enabled = false;
  String _languageCode = 'vi';
  String? _savedVoiceId;
  bool _previewing = false;
  String? _progressText;
  String? _errorText;

  static const _previewTextByLanguage = {
    'vi': 'Xin chào, đây là giọng Piper trong ứng dụng VDP.',
    'en': 'Hello, this is a Piper voice preview in VDP.',
  };

  @override
  void initState() {
    super.initState();
    _engine = createPiperEngine();
    _load();
  }

  Future<void> _load() async {
    final enabled = await _preferences.loadEnabled();
    final voiceId = await _preferences.voiceIdForLanguage(_languageCode);
    if (!mounted) return;
    setState(() {
      _enabled = enabled;
      _savedVoiceId = voiceId;
      _loaded = true;
    });
  }

  Future<void> _setEnabled(bool value) async {
    setState(() => _enabled = value);
    await _preferences.saveEnabled(value);
  }

  Future<void> _selectLanguage(String languageCode) async {
    final voiceId = await _preferences.voiceIdForLanguage(languageCode);
    if (!mounted) return;
    setState(() {
      _languageCode = languageCode;
      _savedVoiceId = voiceId;
      _progressText = null;
      _errorText = null;
    });
  }

  Future<void> _selectVoice(String? voiceId) async {
    final resolved = voiceId == _automaticPiperVoiceId ? null : voiceId;
    setState(() => _savedVoiceId = resolved);
    await _preferences.saveVoiceId(_languageCode, resolved);
  }

  PiperVoice? get _selectedVoice {
    final enabledVoices =
        PiperVoiceCatalog.enabledVoicesForLanguage(_languageCode);
    if (enabledVoices.isEmpty) return null;
    for (final voice in enabledVoices) {
      if (voice.voiceId == _savedVoiceId) return voice;
    }
    return enabledVoices.first;
  }

  Future<void> _preview() async {
    final voice = _selectedVoice;
    if (voice == null || _previewing) return;
    setState(() {
      _previewing = true;
      _errorText = null;
      _progressText = _copy(context, 'synthesizing');
    });
    try {
      // Một stream duy nhất: dừng lượt trước của chính engine này.
      await _engine.stop();
      if (!await _engine.isAvailable()) {
        throw StateError(_copy(context, 'unavailable'));
      }
      await _engine.speak(
        _previewTextByLanguage[_languageCode] ??
            _previewTextByLanguage['en']!,
        voice,
        speed: 1.0,
        onProgress: (progress) {
          if (!mounted) return;
          setState(() {
            _progressText = switch (progress.phase) {
              PiperProgressPhase.loadingModel =>
                progress.total > 0
                    ? '${_copy(context, 'loadingModel')} '
                        '${(progress.loaded * 100 ~/ progress.total)}% '
                        '(${progress.source})'
                    : _copy(context, 'loadingModel'),
              PiperProgressPhase.synthesizing => _copy(context, 'synthesizing'),
              PiperProgressPhase.playing => _copy(context, 'playing'),
            };
          });
        },
      );
      if (mounted) setState(() => _progressText = _copy(context, 'playing'));
    } catch (_) {
      if (mounted) {
        setState(() {
          _errorText = _copy(context, 'previewFailed');
          _progressText = null;
        });
      }
    } finally {
      if (mounted) setState(() => _previewing = false);
    }
  }

  @override
  void dispose() {
    _engine.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final enabledVoices =
        PiperVoiceCatalog.enabledVoicesForLanguage(_languageCode);
    final unverifiedVoices = PiperVoiceCatalog.voicesForLanguage(_languageCode)
        .where((voice) => !voice.webEnabled)
        .toList(growable: false);
    final selected = _selectedVoice;

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 2, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _copy(context, 'title'),
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            _copy(context, 'subtitle'),
            style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(_copy(context, 'enable')),
            subtitle: Text(
              kIsWeb ? _copy(context, 'enableHint') : _copy(context, 'nativeBlocked'),
              style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
            ),
            value: _enabled,
            onChanged: (!kIsWeb || !_loaded)
                ? null
                : (value) => _setEnabled(value),
            secondary: const Icon(Icons.record_voice_over_outlined),
          ),
          if (kIsWeb && _enabled) ...[
            DropdownButtonFormField<String>(
              value: _languageCode,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: _copy(context, 'language'),
                border: const OutlineInputBorder(),
                isDense: true,
              ),
              items: const [
                DropdownMenuItem(value: 'vi', child: Text('vi — Tiếng Việt')),
                DropdownMenuItem(value: 'en', child: Text('en — English')),
              ],
              onChanged: (value) {
                if (value != null) _selectLanguage(value);
              },
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: selected?.voiceId ?? _automaticPiperVoiceId,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: _copy(context, 'voice'),
                border: const OutlineInputBorder(),
                isDense: true,
              ),
              items: [
                DropdownMenuItem<String>(
                  value: _automaticPiperVoiceId,
                  child: Text(
                    '${_copy(context, 'automatic')}'
                    '${selected == null ? '' : ' → ${selected.voiceId}'}',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                for (final voice in enabledVoices)
                  DropdownMenuItem<String>(
                    value: voice.voiceId,
                    child: Text(
                      voice.displayLabel,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: _selectVoice,
            ),
            if (enabledVoices.isNotEmpty) ...[
              const SizedBox(height: 8),
              for (final (index, voice) in enabledVoices.indexed)
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 4, bottom: 2),
                  child: Text(
                    '${index + 1}. ${voice.displayLabel}'
                    '${voice.modelSizeBytes == null ? '' : ' · ${(voice.modelSizeBytes! / 1048576).toStringAsFixed(0)} MB'}',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade800),
                  ),
                ),
            ],
            if (unverifiedVoices.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                _copy(context, 'unverifiedNote'),
                style: TextStyle(fontSize: 12, color: Colors.orange.shade900),
              ),
              const SizedBox(height: 2),
              for (final voice in unverifiedVoices)
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 4, bottom: 2),
                  child: Text(
                    voice.voiceId,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ),
            ],
            if (_progressText != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const SizedBox.square(
                    dimension: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _progressText!,
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade800),
                    ),
                  ),
                ],
              ),
            ],
            if (_errorText != null) ...[
              const SizedBox(height: 8),
              Text(
                _errorText!,
                style: TextStyle(fontSize: 12, color: Colors.red.shade700),
              ),
            ],
            const SizedBox(height: 8),
            FilledButton.tonalIcon(
              onPressed: (_previewing || selected == null) ? null : _preview,
              icon: _previewing
                  ? const SizedBox.square(
                      dimension: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.play_arrow_rounded, size: 18),
              label: Text(_copy(context, 'preview')),
            ),
          ],
          const SizedBox(height: 8),
          Text(
            _copy(context, 'note'),
            style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
          ),
        ],
      ),
    );
  }

  String _copy(BuildContext context, String key) =>
      localizedUiText(context, _piperCopy[key]!);
}

const Map<String, Map<String, String>> _piperCopy = {
  'title': {
    'en': 'Piper voice (offline, on-device)',
    'vi': 'Giọng Piper (offline, trên máy)',
    'ja': 'Piper音声（オフライン・端末上）',
    'zh': 'Piper 语音（离线、设备端）',
    'zh_TW': 'Piper 語音（離線、裝置端）',
    'my': 'Piper အသံ (အော့ဖ်လိုင်း၊ စက်ပေါ်တွင်)',
  },
  'subtitle': {
    'en': 'Neural voices synthesized on this device — no voice server. The model downloads once when you first listen, then is cached on this device.',
    'vi': 'Giọng neural tổng hợp ngay trên máy — không qua máy chủ giọng. Model chỉ tải một lần khi nghe lần đầu, sau đó lưu trên máy.',
    'ja': 'この端末上で合成されるニューラル音声です。音声サーバーは使いません。モデルは初回再生時に一度だけダウンロードされ、端末にキャッシュされます。',
    'zh': '在设备端合成的神经语音，不经过语音服务器。模型仅在首次播放时下载一次，之后缓存在设备上。',
    'zh_TW': '在裝置端合成的神經語音，不經過語音伺服器。模型僅在首次播放時下載一次，之後快取在裝置上。',
    'my': 'ဤစက်ပေါ်တွင် တိုက်ရိုက်ပေါင်းစပ်သော neural အသံဖြစ်သည်။ အသံဆာဗာ မလိုပါ။ မော်ဒယ်ကို ပထမဆုံးနားထောင်သည့်အခါ တစ်ကြိမ်သာ ဒေါင်းလုဒ်လုပ်ပြီး စက်ပေါ်တွင် သိမ်းထားသည်။',
  },
  'enable': {
    'en': 'Use Piper voice',
    'vi': 'Dùng giọng Piper',
    'ja': 'Piper音声を使う',
    'zh': '使用 Piper 语音',
    'zh_TW': '使用 Piper 語音',
    'my': 'Piper အသံကို အသုံးပြုပါ',
  },
  'enableHint': {
    'en': 'Off keeps the browser/system voice. Languages without a Piper voice keep using the system voice so text is never read in the wrong language.',
    'vi': 'Tắt thì giữ giọng trình duyệt/hệ thống. Ngôn ngữ chưa có giọng Piper vẫn dùng giọng hệ thống để không đọc nhầm ngôn ngữ.',
    'ja': 'オフの場合はブラウザー／システムの音声を使います。Piper音声がない言語はシステム音声を使い、誤った言語で読み上げません。',
    'zh': '关闭时使用浏览器/系统语音。没有 Piper 语音的语言继续使用系统语音，避免用错语言朗读。',
    'zh_TW': '關閉時使用瀏覽器/系統語音。沒有 Piper 語音的語言繼續使用系統語音，避免用錯語言朗讀。',
    'my': 'ပိတ်ထားလျှင် ဘရောက်ဇာ/စနစ်အသံကို ဆက်သုံးသည်။ Piper အသံမရှိသော ဘာသာစကားများသည် ဘာသာမှားဖတ်ခြင်းမဖြစ်စေရန် စနစ်အသံကို ဆက်သုံးသည်။',
  },
  'nativeBlocked': {
    'en': 'Not available on this platform yet: no verified native Piper model/binding (VDP-PIPER-001 BLOCKED). System voice is used.',
    'vi': 'Chưa khả dụng trên nền tảng này: chưa có model/binding Piper native đã xác minh (VDP-PIPER-001 BLOCKED). Ứng dụng dùng giọng hệ thống.',
    'ja': 'このプラットフォームではまだ利用できません：検証済みのネイティブPiperモデル／バインディングがありません（VDP-PIPER-001 BLOCKED）。システム音声を使います。',
    'zh': '此平台尚不可用：尚无经过验证的原生 Piper 模型/绑定（VDP-PIPER-001 BLOCKED）。使用系统语音。',
    'zh_TW': '此平台尚不可用：尚無經過驗證的原生 Piper 模型/綁定（VDP-PIPER-001 BLOCKED）。使用系統語音。',
    'my': 'ဤပလက်ဖောင်းတွင် မရသေးပါ — အတည်ပြုထားသော native Piper မော်ဒယ်/ချိတ်ဆက်မှု မရှိသေးပါ (VDP-PIPER-001 BLOCKED)။ စနစ်အသံကို အသုံးပြုသည်။',
  },
  'language': {
    'en': 'Language with Piper voice',
    'vi': 'Ngôn ngữ có giọng Piper',
    'ja': 'Piper音声のある言語',
    'zh': '有 Piper 语音的语言',
    'zh_TW': '有 Piper 語音的語言',
    'my': 'Piper အသံရှိသော ဘာသာစကား',
  },
  'voice': {
    'en': 'Piper voice',
    'vi': 'Giọng Piper',
    'ja': 'Piper音声',
    'zh': 'Piper 语音',
    'zh_TW': 'Piper 語音',
    'my': 'Piper အသံ',
  },
  'automatic': {
    'en': 'Automatic (first verified voice)',
    'vi': 'Tự động (giọng đã xác minh đầu tiên)',
    'ja': '自動（最初の確認済み音声）',
    'zh': '自动（第一个已验证语音）',
    'zh_TW': '自動（第一個已驗證語音）',
    'my': 'အလိုအလျောက် (ပထမဦးဆုံး အတည်ပြုထားသောအသံ)',
  },
  'unverifiedNote': {
    'en': 'Listed voices are not enabled yet — model source/license and listening checks are pending, so no display names are assigned:',
    'vi': 'Các giọng dưới đây chưa bật — đang chờ đối chiếu nguồn model/license và nghe thử nên chưa gán tên hiển thị:',
    'ja': '以下の音声はまだ有効化されていません。モデル情報／ライセンスの確認と試聴が未了のため、表示名は付けていません：',
    'zh': '以下语音尚未启用——尚待核对模型来源/许可证并试听，因此不分配显示名称：',
    'zh_TW': '以下語音尚未啟用——尚待核對模型來源/授權並試聽，因此不分配顯示名稱：',
    'my': 'အောက်ပါအသံများကို မဖွင့်သေးပါ — မော်ဒယ်ရင်းမြစ်/လိုင်စင်နှင့် နားထောင်စမ်းသပ်ရန် ကျန်သေးသဖြင့် ပြသမည့် အမည်များ မသတ်မှတ်သေးပါ-',
  },
  'preview': {
    'en': 'Preview',
    'vi': 'Nghe thử',
    'ja': '試聴',
    'zh': '试听',
    'zh_TW': '試聽',
    'my': 'နားထောင်စမ်းရန်',
  },
  'previewFailed': {
    'en': 'Could not play the Piper preview. Check the network (first play downloads the model) and try again.',
    'vi': 'Không phát được giọng Piper mẫu. Hãy kiểm tra mạng (lần đầu cần tải model) rồi thử lại.',
    'ja': 'Piperの試聴音声を再生できませんでした。ネットワーク（初回はモデルをダウンロードします）を確認して再試行してください。',
    'zh': '无法播放 Piper 试听语音。请检查网络（首次播放需要下载模型）后重试。',
    'zh_TW': '無法播放 Piper 試聽語音。請檢查網路（首次播放需要下載模型）後重試。',
    'my': 'Piper အသံနမူနာကို မဖွင့်နိုင်ပါ။ ကွန်ယက် (ပထမဆုံးအကြိမ်တွင် မော်ဒယ်ကို ဒေါင်းလုဒ်လုပ်ရသည်) ကို စစ်ဆေးပြီး ပြန်ကြိုးစားပါ။',
  },
  'unavailable': {
    'en': 'Piper engine is not available in this browser.',
    'vi': 'Trình duyệt này chưa chạy được Piper engine.',
    'ja': 'このブラウザーではPiperエンジンを利用できません。',
    'zh': '此浏览器尚无法运行 Piper 引擎。',
    'zh_TW': '此瀏覽器尚無法執行 Piper 引擎。',
    'my': 'ဤဘရောက်ဇာတွင် Piper engine ကို မဖွင့်နိုင်သေးပါ။',
  },
  'loadingModel': {
    'en': 'Downloading voice model…',
    'vi': 'Đang tải model giọng…',
    'ja': '音声モデルをダウンロード中…',
    'zh': '正在下载语音模型…',
    'zh_TW': '正在下載語音模型…',
    'my': 'အသံမော်ဒယ်ကို ဒေါင်းလုဒ်လုပ်နေသည်…',
  },
  'synthesizing': {
    'en': 'Synthesizing…',
    'vi': 'Đang tổng hợp giọng…',
    'ja': '合成中…',
    'zh': '正在合成…',
    'zh_TW': '正在合成…',
    'my': 'ပေါင်းစပ်နေသည်…',
  },
  'playing': {
    'en': 'Playing',
    'vi': 'Đang phát',
    'ja': '再生中',
    'zh': '播放中',
    'zh_TW': '播放中',
    'my': 'ဖွင့်နေသည်',
  },
  'note': {
    'en': 'Piper runs fully on this device (WebAssembly). Cache API evidence: DevTools → Application → Cache Storage → “vdp-piper-models-v1”.',
    'vi': 'Piper chạy hoàn toàn trên máy này (WebAssembly). Bằng chứng Cache API: DevTools → Application → Cache Storage → “vdp-piper-models-v1”.',
    'ja': 'Piperはこの端末上で完全に実行されます（WebAssembly）。Cache APIの証跡：DevTools → Application → Cache Storage → “vdp-piper-models-v1”。',
    'zh': 'Piper 完全在设备端运行（WebAssembly）。Cache API 证据：DevTools → Application → Cache Storage → “vdp-piper-models-v1”。',
    'zh_TW': 'Piper 完全在裝置端執行（WebAssembly）。Cache API 證據：DevTools → Application → Cache Storage → “vdp-piper-models-v1”。',
    'my': 'Piper ကို ဤစက်ပေါ်တွင်သာ အပြည့်အဝ လုပ်ဆောင်သည် (WebAssembly)။ Cache API အထောက်အထား- DevTools → Application → Cache Storage → “vdp-piper-models-v1”။',
  },
};
