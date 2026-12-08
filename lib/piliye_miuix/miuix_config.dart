import 'package:PiliPlus/utils/extension/get_ext.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

/// Miuix (HyperOS 风格) 预设主题种子色
class MiuixAccentPreset {
  final String name;
  final Color lightPrimary;
  final Color darkPrimary;

  const MiuixAccentPreset({
    required this.name,
    required this.lightPrimary,
    required this.darkPrimary,
  });
}

/// PiliYe 独立的 Miuix 外观配置中心
/// 所有存储 Key 均带 `piliye_miuix_` 前缀，完全独立于原库 `storage_key.dart`
abstract final class MiuixConfig {
  static const String _keyEnabled = 'piliye_miuix_enabled';
  static const String _keyAccentIndex = 'piliye_miuix_accent_index';
  static const String _keyFloatingNav = 'piliye_miuix_floating_nav';
  static const String _keySquircleCards = 'piliye_miuix_squircle_cards';
  static const String _keyFolmeMotion = 'piliye_miuix_folme_motion';
  static const String _keySharedView = 'piliye_miuix_shared_view';

  static const List<MiuixAccentPreset> accentPresets = [
    MiuixAccentPreset(
      name: '澎湃蓝',
      lightPrimary: Color(0xFF3482FF),
      darkPrimary: Color(0xFF277AF7),
    ),
    MiuixAccentPreset(
      name: '哔哩粉',
      lightPrimary: Color(0xFFFB7299),
      darkPrimary: Color(0xFFFF7DA3),
    ),
    MiuixAccentPreset(
      name: '松石绿',
      lightPrimary: Color(0xFF14B8A6),
      darkPrimary: Color(0xFF2DD4BF),
    ),
    MiuixAccentPreset(
      name: '星夜紫',
      lightPrimary: Color(0xFF7C5CFF),
      darkPrimary: Color(0xFF9378FF),
    ),
  ];

  static final RxBool enabled = _readBool(_keyEnabled, true).obs;
  static final RxInt accentIndex = _readInt(_keyAccentIndex, 0).obs;
  static final RxBool useFloatingNav = _readBool(_keyFloatingNav, true).obs;
  static final RxBool useSquircleCards = _readBool(_keySquircleCards, true).obs;
  static final RxBool useFolmeMotion = _readBool(_keyFolmeMotion, true).obs;
  static final RxBool useSharedView = _readBool(_keySharedView, true).obs;

  static MiuixAccentPreset get currentAccent {
    final idx = accentIndex.value;
    if (idx >= 0 && idx < accentPresets.length) {
      return accentPresets[idx];
    }
    return accentPresets.first;
  }

  static bool _readBool(String key, bool fallback) {
    try {
      final value = GStorage.setting.get(key);
      return value is bool ? value : fallback;
    } catch (_) {
      return fallback;
    }
  }

  static int _readInt(String key, int fallback) {
    try {
      final value = GStorage.setting.get(key);
      return value is int ? value : fallback;
    } catch (_) {
      return fallback;
    }
  }

  static Future<void> setEnabled(bool value) async {
    enabled.value = value;
    await GStorage.setting.put(_keyEnabled, value);
    _refreshAppTheme();
  }

  static Future<void> setAccentIndex(int index) async {
    if (index < 0 || index >= accentPresets.length) return;
    accentIndex.value = index;
    await GStorage.setting.put(_keyAccentIndex, index);
    _refreshAppTheme();
  }

  static Future<void> setUseFloatingNav(bool value) async {
    useFloatingNav.value = value;
    await GStorage.setting.put(_keyFloatingNav, value);
    Get.forceAppUpdate();
  }

  static Future<void> setUseSquircleCards(bool value) async {
    useSquircleCards.value = value;
    await GStorage.setting.put(_keySquircleCards, value);
    _refreshAppTheme();
  }

  static Future<void> setUseFolmeMotion(bool value) async {
    useFolmeMotion.value = value;
    await GStorage.setting.put(_keyFolmeMotion, value);
    _refreshAppTheme();
    Get.forceAppUpdate();
  }

  static Future<void> setUseSharedView(bool value) async {
    useSharedView.value = value;
    await GStorage.setting.put(_keySharedView, value);
  }

  static void _refreshAppTheme() {
    Get.updateMyAppTheme();
  }
}
