import 'dart:io';
import 'dart:math';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/providers/state.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'font_family.dart';
import 'theme_color.dart';
import 'theme_preview.dart';
import 'theme_text_scale.dart';

class ThemeView extends StatelessWidget {
  const ThemeView({super.key});

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    return BaseScaffold(
      title: appLocalizations.theme,
      body: ListView(
        padding: EdgeInsets.only(
          top: context.appBarInset,
          bottom: 32 + context.bottomInset,
        ),
        children: [
          const ThemeLivePreview(),
          const SizedBox(height: infoSectionSpacing),
          const _ThemeModeItem(),
          const SizedBox(height: infoSectionSpacing),
          const _PureBlackItem(),
          const SizedBox(height: infoSectionSpacing),
          const ThemePrimaryColorItem(),
          const SizedBox(height: infoSectionSpacing),
          const _NavigationBarItem(),
          const SizedBox(height: infoSectionSpacing),
          const _TabAnimationItem(),
          const SizedBox(height: infoSectionSpacing),
          const _LiquidGlassItem(),
          const SizedBox(height: infoSectionSpacing),
          if (system.isMacOS || system.isWindows) ...const [
            _SidebarBlurItem(),
            SizedBox(height: infoSectionSpacing),
          ],
          const _FilledPrefixIconsItem(),
          const SizedBox(height: infoSectionSpacing),
          const _FontFamilyItem(),
          const SizedBox(height: infoSectionSpacing),
          const ThemeTextScaleItem(),
          const SizedBox(height: infoSectionSpacing),
          const _BackgroundImageItem(),
        ],
      ),
    );
  }
}

class _ThemeModeItem extends ConsumerWidget {
  const _ThemeModeItem();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final themeMode = ref.watch(
      themeSettingProvider.select((state) => state.themeMode),
    );
    final floatingBar = ref.watch(themeFloatingBarProvider);
    final liquidGlass = ref.watch(themeLiquidGlassProvider);
    final light = MiniScreen(
      colorScheme: ref.watch(genColorSchemeProvider(Brightness.light)),
      floatingBar: floatingBar,
      liquidGlass: liquidGlass,
    );
    final dark = MiniScreen(
      colorScheme: ref.watch(genColorSchemeProvider(Brightness.dark)),
      floatingBar: floatingBar,
      liquidGlass: liquidGlass,
    );
    return PreviewChoiceGroup<ThemeMode>(
      info: Info(label: appLocalizations.themeMode, glyph: AppGlyphs.sun),
      value: themeMode,
      choices: [
        PreviewChoice(
          value: ThemeMode.system,
          label: appLocalizations.auto,
          pictogram: MiniScreenThumb(
            screen: MiniSplitScreen(light: light, dark: dark),
          ),
        ),
        PreviewChoice(
          value: ThemeMode.light,
          label: appLocalizations.light,
          pictogram: MiniScreenThumb(screen: light),
        ),
        PreviewChoice(
          value: ThemeMode.dark,
          label: appLocalizations.dark,
          pictogram: MiniScreenThumb(screen: dark),
        ),
      ],
      onChanged: (value) {
        ref
            .read(themeSettingProvider.notifier)
            .update((state) => state.copyWith(themeMode: value));
      },
    );
  }
}

class _PureBlackItem extends ConsumerWidget {
  const _PureBlackItem();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final pureBlack = ref.watch(
      themeSettingProvider.select((state) => state.pureBlack),
    );
    final floatingBar = ref.watch(themeFloatingBarProvider);
    final liquidGlass = ref.watch(themeLiquidGlassProvider);
    Widget preview(bool pureBlack) => MiniScreenThumb(
      screen: MiniScreen(
        colorScheme: ref.watch(
          genColorSchemeProvider(Brightness.dark, pureBlack: pureBlack),
        ),
        floatingBar: floatingBar,
        liquidGlass: liquidGlass,
      ),
    );
    return PreviewChoiceGroup<bool>(
      info: Info(
        label: appLocalizations.pureBlackMode,
        glyph: AppGlyphs.pureBlack,
      ),
      value: pureBlack,
      choices: [
        PreviewChoice(
          value: false,
          label: appLocalizations.standard,
          pictogram: preview(false),
        ),
        PreviewChoice(
          value: true,
          label: appLocalizations.pureBlack,
          pictogram: preview(true),
        ),
      ],
      onChanged: (value) {
        ref
            .read(themeSettingProvider.notifier)
            .update((state) => state.copyWith(pureBlack: value));
      },
    );
  }
}

class _NavigationBarItem extends ConsumerWidget {
  const _NavigationBarItem();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final floatingBar = ref.watch(themeFloatingBarProvider);
    final liquidGlass = ref.watch(themeLiquidGlassProvider);
    final colorScheme = context.colorScheme;
    return PreviewChoiceGroup<bool>(
      info: Info(
        label: appLocalizations.navigationBarStyle,
        glyph: AppGlyphs.layers,
      ),
      value: floatingBar,
      choices: [
        PreviewChoice(
          value: true,
          label: appLocalizations.floating,
          pictogram: MiniScreenThumb(
            screen: MiniScreen(
              colorScheme: colorScheme,
              floatingBar: true,
              liquidGlass: liquidGlass,
            ),
          ),
        ),
        PreviewChoice(
          value: false,
          label: appLocalizations.docked,
          pictogram: MiniScreenThumb(
            screen: MiniScreen(colorScheme: colorScheme, floatingBar: false),
          ),
        ),
      ],
      onChanged: (value) {
        ref
            .read(appSettingProvider.notifier)
            .update((state) => state.copyWith(floatingNavigationBar: value));
      },
    );
  }
}

class _TabAnimationItem extends ConsumerWidget {
  const _TabAnimationItem();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final tabAnimation = ref.watch(
      appSettingProvider.select((state) => state.tabAnimation),
    );
    final floatingBar = ref.watch(themeFloatingBarProvider);
    final liquidGlass = ref.watch(themeLiquidGlassProvider);
    final colorScheme = context.colorScheme;
    Widget switching(TabAnimation tabAnimation) => MiniScreenThumb(
      screen: MiniScreen(
        colorScheme: colorScheme,
        floatingBar: floatingBar,
        liquidGlass: liquidGlass,
        selected: 1,
        previous: 0,
        progress: 0.55,
        tabAnimation: tabAnimation,
      ),
    );
    return PreviewChoiceGroup<TabAnimation>(
      info: Info(label: appLocalizations.tabAnimation, glyph: AppGlyphs.motion),
      value: tabAnimation,
      choices: [
        PreviewChoice(
          value: TabAnimation.slide,
          label: appLocalizations.slide,
          pictogram: switching(TabAnimation.slide),
        ),
        PreviewChoice(
          value: TabAnimation.fade,
          label: appLocalizations.fade,
          pictogram: switching(TabAnimation.fade),
        ),
      ],
      onChanged: (value) {
        ref
            .read(appSettingProvider.notifier)
            .update((state) => state.copyWith(tabAnimation: value));
      },
    );
  }
}

class _LiquidGlassItem extends ConsumerWidget {
  const _LiquidGlassItem();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final mode = ref.watch(
      themeSettingProvider.select((state) => state.liquidGlass),
    );
    final colorScheme = context.colorScheme;
    // Floating either way, as a docked bar stays a fill, over the list page,
    // whose rows run on under the bar where glass shows them.
    Widget preview(bool liquidGlass) => MiniScreenThumb(
      screen: MiniScreen(
        colorScheme: colorScheme,
        floatingBar: true,
        liquidGlass: liquidGlass,
        selected: 1,
      ),
    );
    return PreviewChoiceGroup<LiquidGlassMode>(
      info: Info(
        label: appLocalizations.liquidGlass,
        glyph: AppGlyphs.liquidGlass,
      ),
      value: mode,
      choices: [
        PreviewChoice(
          value: LiquidGlassMode.none,
          label: appLocalizations.none,
          pictogram: preview(false),
        ),
        PreviewChoice(
          value: LiquidGlassMode.standard,
          label: appLocalizations.standard,
          pictogram: preview(true),
        ),
        PreviewChoice(
          value: LiquidGlassMode.ultra,
          label: appLocalizations.ultra,
          pictogram: preview(true),
        ),
      ],
      onChanged: (value) {
        ref
            .read(themeSettingProvider.notifier)
            .update((state) => state.copyWith(liquidGlass: value));
      },
    );
  }
}

class _SidebarBlurItem extends StatelessWidget {
  const _SidebarBlurItem();

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InfoHeader(
          info: Info(label: appLocalizations.sidebar, glyph: AppGlyphs.blur),
        ),
        Padding(
          padding: context.listInsets.page(top: infoSectionContentGap),
          child: generateGroup([
            ConfigToggleItem(
              title: (l) => l.backgroundBlur,
              selector: themeSettingProvider.select(
                (state) => state.sidebarBlur,
              ),
              onChanged: (ref, value) => ref
                  .read(themeSettingProvider.notifier)
                  .update((state) => state.copyWith(sidebarBlur: value)),
            ),
          ]),
        ),
      ],
    );
  }
}

class _FilledPrefixIconsItem extends StatelessWidget {
  const _FilledPrefixIconsItem();

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InfoHeader(
          info: Info(
            label: appLocalizations.listIcons,
            glyph: AppGlyphs.iconTile,
          ),
        ),
        Padding(
          padding: context.listInsets.page(top: infoSectionContentGap),
          child: generateGroup([
            ConfigToggleItem(
              title: (l) => l.filledIcons,
              selector: themeSettingProvider.select(
                (state) => state.filledPrefixIcons,
              ),
              onChanged: (ref, value) => ref
                  .read(themeSettingProvider.notifier)
                  .update((state) => state.copyWith(filledPrefixIcons: value)),
            ),
          ]),
        ),
      ],
    );
  }
}

class _FontFamilyItem extends ConsumerWidget {
  const _FontFamilyItem();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final colorScheme = context.colorScheme;
    final fontFamily = ref.watch(
      themeSettingProvider.select((state) => state.fontFamily),
    );
    final preview = Padding(
      padding: ListItem.chevronPaddingOf(
        context,
      ).copyWith(top: listRowVerticalPadding, bottom: listRowVerticalPadding),
      child: Row(
        spacing: 12,
        children: [
          Text(
            'Aa',
            style: AppTextStyle.headline
                .of(context)
                .copyWith(fontFamily: fontFamily),
          ),
          Expanded(
            child: Text(
              fontFamily ?? appLocalizations.defaultText,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyle.subheadline
                  .of(context)
                  .copyWith(
                    fontFamily: fontFamily,
                    color: colorScheme.onSurfaceVariant,
                  ),
            ),
          ),
          GlyphIcon(
            AppGlyphs.chevronForward,
            color: colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    );
    final cardColor = context.raisedSurfaceLevel.colorOf(colorScheme);
    Widget card(VoidCallback onTap) => PressSurface(
      fill: cardColor,
      shape: AppShape.lg,
      childFills: true,
      clipsChild: true,
      onPressed: onTap,
      child: preview,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InfoHeader(
          info: Info(label: appLocalizations.fontFamily, glyph: AppGlyphs.font),
        ),
        Padding(
          padding: context.listInsets.page(top: infoSectionContentGap),
          child: context.isMobileView
              ? OpenContainer<void>(
                  closedShape: AppShape.lg,
                  closedBuilder: (_, open) => card(open),
                  openBuilder: (_, _) => const FontFamilyView(),
                )
              : card(
                  () => showNestedSheet<void>(
                    context,
                    builder: (_) => const FontFamilyView(),
                  ),
                ),
        ),
      ],
    );
  }
}

class _BackgroundImageItem extends ConsumerStatefulWidget {
  const _BackgroundImageItem();

  @override
  ConsumerState<_BackgroundImageItem> createState() =>
      _BackgroundImageItemState();
}

class _BackgroundImageItemState extends ConsumerState<_BackgroundImageItem> {
  Future<void> _handleAdd() async {
    final path = await picker.pickerImage();
    if (path == null) {
      return;
    }
    final storedPath = await globalState.safeRun(
      () => backgroundHelper.persistImage(path),
    );
    if (storedPath == null || !mounted) {
      return;
    }
    ref.read(themeSettingProvider.notifier).update((state) {
      final backgroundImages = List<String>.from(state.backgroundImages);
      if (!backgroundImages.contains(storedPath)) {
        backgroundImages.add(storedPath);
      }
      return state.copyWith(
        backgroundImage: storedPath,
        backgroundImages: backgroundImages,
        backgroundImageEnabled: true,
      );
    });
  }

  Future<void> _handleDelete(String imagePath) async {
    final appLocalizations = context.appLocalizations;
    final result = await dialogs.showMessage(
      message: TextSpan(
        text: appLocalizations.deleteTip(appLocalizations.backgroundImage),
      ),
      destructive: true,
      confirmText: appLocalizations.delete,
    );
    if (result != true || !mounted) {
      return;
    }
    ref.read(themeSettingProvider.notifier).update((state) {
      final backgroundImages = List<String>.from(state.backgroundImages)
        ..remove(imagePath);
      return state.copyWith(
        backgroundImages: backgroundImages,
        backgroundImage: state.backgroundImage == imagePath
            ? (backgroundImages.isNotEmpty ? backgroundImages.first : '')
            : state.backgroundImage,
      );
    });
    await globalState.safeRun(() => backgroundHelper.deleteImage(imagePath));
  }

  void _handleSelect(String imagePath) {
    ref.read(themeSettingProvider.notifier).update((state) {
      if (state.backgroundImage == imagePath) {
        return state;
      }
      return state.copyWith(backgroundImage: imagePath);
    });
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final colorScheme = context.colorScheme;
    final themeProps = ref.watch(themeSettingProvider);
    final backgroundImages = themeProps.backgroundImages;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListItem.toggle(
          leading: const GlyphIcon(AppGlyphs.photos),
          horizontalTitleGap: 12,
          title: Text(
            appLocalizations.backgroundImage,
            style: AppTextStyle.subheadline
                .of(context, emphasized: true)
                .copyWith(color: colorScheme.onSurfaceVariant),
          ),
          subtitle: Text(appLocalizations.backgroundImageDesc),
          value: themeProps.backgroundImageEnabled,
          onChanged: (value) {
            ref
                .read(themeSettingProvider.notifier)
                .update(
                  (state) => state.copyWith(backgroundImageEnabled: value),
                );
          },
        ),
        if (backgroundImages.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              appLocalizations.noBackgroundImage,
              style: AppTextStyle.footnote
                  .of(context)
                  .copyWith(color: colorScheme.onSurfaceVariant),
            ),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: _BackgroundImageGrid(
            images: backgroundImages,
            selectedImage: themeProps.backgroundImage,
            onSelect: _handleSelect,
            onDelete: _handleDelete,
            onAdd: _handleAdd,
          ),
        ),
        if (backgroundImages.isNotEmpty) ...[
          const SizedBox(height: 16),
          _BackgroundOpacityItem(
            opacity: themeProps.backgroundOpacity,
            enabled: themeProps.backgroundImageEnabled,
          ),
        ],
      ],
    );
  }
}

class _BackgroundImageGrid extends StatelessWidget {
  const _BackgroundImageGrid({
    required this.images,
    required this.selectedImage,
    required this.onSelect,
    required this.onDelete,
    required this.onAdd,
  });

  static const double tile = 88;
  static const double gap = 8;

  final List<String> images;
  final String selectedImage;
  final ValueChanged<String> onSelect;
  final ValueChanged<String> onDelete;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final level = context.raisedSurfaceLevel;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: ShapeDecoration(
        color: level.colorOf(colorScheme),
        shape: AppShape.xl,
      ),
      child: LayoutBuilder(
        builder: (_, constraints) {
          final width = constraints.maxWidth;
          final columns = max(1, ((width + gap) / (tile + gap)).floor());
          final spacing = columns > 1
              ? ((width - columns * tile) / (columns - 1)).floorToDouble()
              : 0.0;
          return Wrap(
            spacing: spacing,
            runSpacing: gap,
            children: [
              for (final imagePath in images)
                _BackgroundImageTile(
                  imagePath: imagePath,
                  isSelected: imagePath == selectedImage,
                  onSelect: () => onSelect(imagePath),
                  onDelete: () => onDelete(imagePath),
                ),
              _AddBackgroundTile(onPressed: onAdd),
            ],
          );
        },
      ),
    );
  }
}

class _BackgroundImageTile extends StatelessWidget {
  const _BackgroundImageTile({
    required this.imagePath,
    required this.isSelected,
    required this.onSelect,
    required this.onDelete,
  });

  final String imagePath;
  final bool isSelected;
  final VoidCallback onSelect;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final colorScheme = context.colorScheme;
    final cacheWidth =
        (_BackgroundImageGrid.tile * MediaQuery.devicePixelRatioOf(context))
            .round();
    return ContextMenuRegion(
      menuItems: [
        PopupMenuItem(
          danger: true,
          glyph: AppGlyphs.delete,
          label: appLocalizations.delete,
          onPressed: onDelete,
        ),
      ],
      child: Semantics(
        button: true,
        selected: isSelected,
        label: appLocalizations.backgroundImage,
        child: SizedBox.square(
          dimension: _BackgroundImageGrid.tile,
          child: PressSurface(
            fill: Colors.transparent,
            shape: AppShape.lg,
            selected: isSelected,
            clipsChild: true,
            onPressed: onSelect,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.file(
                  File(imagePath),
                  fit: BoxFit.cover,
                  cacheWidth: cacheWidth,
                  errorBuilder: (_, _, _) => ColoredBox(
                    color: colorScheme.errorContainer,
                    child: Center(
                      child: GlyphIcon(
                        AppGlyphs.error,
                        color: colorScheme.onErrorContainer,
                      ),
                    ),
                  ),
                ),
                AnimatedOpacity(
                  opacity: isSelected ? 1 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      shape: AppShape.lg.copyWith(
                        side: BorderSide(
                          color: colorScheme.primary,
                          width: 2.5,
                        ),
                      ),
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
                if (isSelected)
                  const Positioned(
                    top: 4,
                    right: 4,
                    child: SelectionBadge(size: 22),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AddBackgroundTile extends StatelessWidget {
  const _AddBackgroundTile({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    return Semantics(
      button: true,
      label: context.appLocalizations.add,
      child: SizedBox.square(
        dimension: _BackgroundImageGrid.tile,
        child: PressSurface(
          fill: Colors.transparent,
          shape: AppShape.lg,
          onPressed: onPressed,
          child: Center(
            child: Container(
              width: 40,
              height: 40,
              decoration: ShapeDecoration(
                color: context.raisedSurfaceLevel.colorOf(colorScheme),
                shape: AppShape.circle,
              ),
              child: GlyphIcon(
                AppGlyphs.add,
                size: 20,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BackgroundOpacityItem extends ConsumerStatefulWidget {
  const _BackgroundOpacityItem({required this.opacity, required this.enabled});

  final double opacity;
  final bool enabled;

  @override
  ConsumerState<_BackgroundOpacityItem> createState() =>
      _BackgroundOpacityItemState();
}

class _BackgroundOpacityItemState
    extends ConsumerState<_BackgroundOpacityItem> {
  double? _draft;

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final colorScheme = context.colorScheme;
    final value = (_draft ?? widget.opacity)
        .clamp(minBackgroundOpacity, maxBackgroundOpacity)
        .toDouble();
    final percent = '${(value * 100).round()}%';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            appLocalizations.backgroundOpacity,
            style: AppTextStyle.subheadline
                .of(context, emphasized: true)
                .copyWith(color: colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          MediaQuery.withNoTextScaling(
            child: Row(
              spacing: 12,
              children: [
                Expanded(
                  child: DisabledMask(
                    status: !widget.enabled,
                    child: ActivateBox(
                      active: widget.enabled,
                      child: Slider(
                        min: minBackgroundOpacity,
                        max: maxBackgroundOpacity,
                        divisions: 20,
                        value: value,
                        label: percent,
                        onChanged: widget.enabled
                            ? (value) => setState(() => _draft = value)
                            : null,
                        onChangeEnd: (value) {
                          ref
                              .read(themeSettingProvider.notifier)
                              .update(
                                (state) =>
                                    state.copyWith(backgroundOpacity: value),
                              );
                          setState(() => _draft = null);
                        },
                      ),
                    ),
                  ),
                ),
                ExcludeSemantics(
                  child: SizedBox(
                    width: 44,
                    child: Text(
                      percent,
                      textAlign: TextAlign.end,
                      style: AppTextStyle.footnote
                          .of(context)
                          .copyWith(color: colorScheme.onSurfaceVariant),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
