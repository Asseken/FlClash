import 'dart:io';
import 'dart:math';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BackgroundImageItem extends ConsumerStatefulWidget {
  const BackgroundImageItem({super.key});

  @override
  ConsumerState<BackgroundImageItem> createState() =>
      _BackgroundImageItemState();
}

class _BackgroundImageItemState extends ConsumerState<BackgroundImageItem> {
  @override
  void initState() {
    super.initState();
    // The grid reads the settings list, which can miss images already stored
    // on disk. Reconcile once the first frame is done: mutating a provider
    // during build throws.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _syncStoredImages();
      }
    });
  }

  Future<void> _syncStoredImages() async {
    final stored = await backgroundHelper.listImages();
    if (!mounted) {
      return;
    }
    ref.read(themeSettingProvider.notifier).update((state) {
      final known = state.backgroundImages.toSet();
      final onDisk = stored.toSet();
      final missing = stored.where((path) => !known.contains(path)).toList();
      final gone = state.backgroundImages
          .where((path) => !onDisk.contains(path))
          .toList();
      if (missing.isEmpty && gone.isEmpty) {
        return state;
      }
      final backgroundImages = [
        ...state.backgroundImages.where(onDisk.contains),
        ...missing,
      ];
      // Only fall back when the selected image is the one that disappeared;
      // never pick a different wallpaper on the user's behalf.
      final selectedGone =
          state.backgroundImage.isNotEmpty &&
          !onDisk.contains(state.backgroundImage);
      return state.copyWith(
        backgroundImages: backgroundImages,
        backgroundImage: selectedGone
            ? (backgroundImages.isNotEmpty ? backgroundImages.first : '')
            : state.backgroundImage,
      );
    });
  }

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
