import 'package:PiliPlus/piliye_miuix/miuix_config.dart';
import 'package:PiliPlus/piliye_miuix/widgets/miuix_haze.dart';
import 'package:PiliPlus/piliye_miuix/widgets/miuix_widgets.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

/// PiliYe · Miuix 外观中心与澎湃组件实验室
class MiuixStudioPage extends StatefulWidget {
  const MiuixStudioPage({super.key});

  @override
  State<MiuixStudioPage> createState() => _MiuixStudioPageState();
}

class _MiuixStudioPageState extends State<MiuixStudioPage> {
  double _demoOpacity = 0.78;
  bool _demoSwitchVal = true;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final topInset = MediaQuery.paddingOf(context).top;

    return Scaffold(
      body: Stack(
        children: [
          CustomScrollView(
        slivers: [
          SliverAppBar.large(
            title: const Text('Miuix 外观中心'),
            pinned: true,
            stretch: true,
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 48),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // 1. 外观总开关与形态
                Obx(
                  () => MiuixPreferenceGroup(
                    title: '澎湃外观总控',
                    children: [
                      MiuixPreferenceTile(
                        title: '启用 Miuix 澎湃外观',
                        subtitle: '开启后应用 HyperOS 色彩层次、超椭圆卡片与控件风格',
                        trailing: MiuixSwitch(
                          value: MiuixConfig.enabled.value,
                          onChanged: (v) {
                            MiuixConfig.setEnabled(v);
                            SmartDialog.showToast(
                              v ? '已启用 Miuix 澎湃外观' : '已切换回原版外观',
                            );
                          },
                        ),
                      ),
                      MiuixPreferenceTile(
                        title: 'Miuix 悬浮胶囊底栏',
                        subtitle: '首页底部采用磨砂悬浮圆角导航栏',
                        trailing: MiuixSwitch(
                          value: MiuixConfig.useFloatingNav.value,
                          onChanged: (v) {
                            MiuixConfig.setUseFloatingNav(v);
                            SmartDialog.showToast(
                              v ? '已开启悬浮胶囊底栏' : '已切换为原版底栏',
                            );
                          },
                        ),
                      ),
                      MiuixPreferenceTile(
                        title: '超椭圆大圆角卡片',
                        subtitle: '使用连续曲率 Squircle 风格圆角',
                        trailing: MiuixSwitch(
                          value: MiuixConfig.useSquircleCards.value,
                          onChanged: MiuixConfig.setUseSquircleCards,
                        ),
                      ),
                      MiuixPreferenceTile(
                        title: 'Folme 澎湃物理动画',
                        subtitle: '弹簧页面联动转场 + 全局列表橡皮筋阻尼回弹',
                        trailing: MiuixSwitch(
                          value: MiuixConfig.useFolmeMotion.value,
                          onChanged: (v) {
                            MiuixConfig.setUseFolmeMotion(v);
                            SmartDialog.showToast(
                              v ? '已开启 Folme 澎湃物理动画' : '已切换回原版动画',
                            );
                          },
                        ),
                      ),
                      MiuixPreferenceTile(
                        title: 'SharedView 一镜到底转场',
                        subtitle: '点击视频卡片从原位置无缝展开，返回精准缩回',
                        trailing: MiuixSwitch(
                          value: MiuixConfig.useSharedView.value,
                          onChanged: (v) {
                            MiuixConfig.setUseSharedView(v);
                            SmartDialog.showToast(
                              v ? '已开启 SharedView 一镜到底转场' : '已关闭 SharedView 一镜到底转场',
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // 2. Monet 种子色选择
                Obx(() {
                  final activeIdx = MiuixConfig.accentIndex.value;
                  return MiuixPreferenceGroup(
                    title: '主题种子色 (keyColor)',
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            for (var i = 0;
                                i < MiuixConfig.accentPresets.length;
                                i++)
                              _buildAccentChip(
                                preset: MiuixConfig.accentPresets[i],
                                selected: i == activeIdx,
                                isDark: isDark,
                                onTap: () {
                                  MiuixConfig.setAccentIndex(i);
                                  SmartDialog.showToast(
                                    '已切换主题色：${MiuixConfig.accentPresets[i].name}',
                                  );
                                },
                              ),
                          ],
                        ),
                      ),
                    ],
                  );
                }),

                const SizedBox(height: 20),

                // 3. Miuix 核心交互组件体验区
                MiuixPreferenceGroup(
                  title: 'Miuix 交互组件体验',
                  children: [
                    MiuixPreferenceTile(
                      title: '澎湃 Switch 手感测试',
                      subtitle: '按住滑块感受弹性微拉伸与回弹',
                      trailing: MiuixSwitch(
                        value: _demoSwitchVal,
                        onChanged: (v) => setState(() => _demoSwitchVal = v),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '粗胶囊 Slider 滑块',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: cs.onSurface,
                                ),
                              ),
                              Text(
                                '${(_demoOpacity * 100).round()}%',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: cs.primary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          MiuixSlider(
                            value: _demoOpacity,
                            onChanged: (v) => setState(() => _demoOpacity = v),
                          ),
                        ],
                      ),
                    ),
                    MiuixPreferenceTile(
                      title: '呼出 SuperDialog 弹窗',
                      subtitle: '体验 HyperOS 底部上滑超椭圆双按钮弹窗',
                      trailing: Icon(
                        Icons.chevron_right_rounded,
                        color: cs.onSurfaceVariant,
                      ),
                      onTap: () async {
                        final ok = await showMiuixSuperDialog(
                          context: context,
                          title: 'Miuix SuperDialog',
                          message:
                              '所有 Miuix 主题、组件与配置均独立存放于 lib/piliye_miuix/ 目录中，后期同步 PiliPlus 上游更新互不干扰。',
                          cancelText: '关闭',
                          confirmText: '太棒了',
                        );
                        if (ok == true) {
                          SmartDialog.showToast('PiliYe × Miuix 已就绪 ✨');
                        }
                      },
                    ),
                  ],
                ),
              ]),
            ),
          ),
        ],
      ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: MiuixProgressiveBlurBar(
              height: topInset > 0 ? topInset + 14 : 20,
              fromTop: true,
              blurSigma: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccentChip({
    required MiuixAccentPreset preset,
    required bool selected,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    final color = isDark ? preset.darkPrimary : preset.lightPrimary;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? color : color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? color : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: selected ? Colors.white : color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 7),
            Text(
              preset.name,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
