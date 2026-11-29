import 'package:flutter/widgets.dart';
import 'package:material_3_expressive/material_3_expressive.dart';

import '../../../widgets/playground/controls/play_enum_choice.dart';
import '../../../widgets/playground/playground.dart';

/// Scrollbar variants.
enum _ScrollbarKind { nonInteractive, interactive }

/// Live playground for [M3EScrollbar].
class ScrollbarsPlayground extends PlaygroundWidget {
  /// Creates the scrollbar playground.
  const ScrollbarsPlayground({super.key});

  @override
  PlaygroundState<ScrollbarsPlayground> createState() =>
      _ScrollbarsPlaygroundState();
}

class _ScrollbarsPlaygroundState extends PlaygroundState<ScrollbarsPlayground> {
  final ScrollController _controller = ScrollController();
  _ScrollbarKind _kind = _ScrollbarKind.interactive;
  Axis _axis = Axis.vertical;
  bool _fade = true;
  bool _customColors = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _scrollTo(double fraction) {
    if (!_controller.hasClients) {
      return;
    }
    final ScrollPosition position = _controller.position;
    if (!position.hasContentDimensions) {
      return;
    }
    final double target =
        position.minScrollExtent +
        fraction.clamp(0.0, 1.0) *
            (position.maxScrollExtent - position.minScrollExtent);
    _controller.jumpTo(target);
  }

  Widget _list(EdgeInsets padding) {
    if (_axis == Axis.horizontal) {
      return ListView.builder(
        controller: _controller,
        scrollDirection: Axis.horizontal,
        padding: padding,
        itemCount: 20,
        itemBuilder: (BuildContext context, int index) {
          return Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: SizedBox(
              width: 180,
              child: M3EListItem(
                headline: 'Card ${index + 1}',
                supportingText: 'Drag or press the bar',
                leading: const Icon(M3EIcons.swipe_vertical),
              ),
            ),
          );
        },
      );
    }
    return ListView.builder(
      controller: _controller,
      padding: padding,
      itemCount: 40,
      itemBuilder: (BuildContext context, int index) {
        return M3EListItem(
          headline: 'Item ${index + 1}',
          supportingText: 'Scroll to reveal the scrollbar',
          leading: const Icon(M3EIcons.article),
        );
      },
    );
  }

  @override
  Widget buildPreview(BuildContext context) => const SizedBox.shrink();

  @override
  Widget buildPreviewScroll(BuildContext context, EdgeInsets padding) {
    final Widget list = _list(padding);
    final M3EColorScheme scheme = M3ETheme.of(context).colorScheme;
    if (_kind == _ScrollbarKind.nonInteractive) {
      return M3EScrollbar.nonInteractive(
        controller: _controller,
        axis: _axis,
        isFadeEnabled: _fade,
        thumbColor: _customColors ? scheme.tertiary : null,
        trackColor: _customColors
            ? scheme.tertiaryContainer.withValues(alpha: 0.35)
            : null,
        child: list,
      );
    }
    return M3EScrollbar.interactive(
      controller: _controller,
      axis: _axis,
      isFadeEnabled: _fade,
      colors: _customColors
          ? M3EScrollbarColors(
              thumbColor: scheme.tertiary,
              hoveredThumbColor: scheme.tertiary.withValues(alpha: 0.8),
              pressedThumbColor: scheme.tertiary,
              draggedThumbColor: scheme.tertiary,
              trackColor: scheme.tertiaryContainer.withValues(alpha: 0.35),
            )
          : null,
      onThumbDrag: _scrollTo,
      onTrackPress: _scrollTo,
      child: list,
    );
  }

  @override
  List<PlaySnippet> get snippets {
    final String args =
        '  controller: scrollController,\n'
        '  axis: Axis.${_axis.name},\n'
        '  isFadeEnabled: $_fade,\n';
    final String colorArgs = !_customColors
        ? ''
        : _kind == _ScrollbarKind.nonInteractive
        ? '  thumbColor: const Color(0xFF6750A4),\n'
              '  trackColor: const Color(0x33D0BCFF),\n'
        : '  colors: const M3EScrollbarColors(\n'
              '    thumbColor: Color(0xFF6750A4),\n'
              '    trackColor: Color(0x33D0BCFF),\n'
              '  ),\n';
    const String child =
        '  child: ListView.builder(\n'
        '    itemCount: 40,\n'
        '    itemBuilder: (BuildContext context, int index) =>\n'
        "        Text('Item \$index'),\n"
        '  ),\n';
    final String code = _kind == _ScrollbarKind.nonInteractive
        ? 'M3EScrollbar.nonInteractive(\n$args$colorArgs$child);'
        : 'M3EScrollbar.interactive(\n'
              '$args'
              '$colorArgs'
              '  onThumbDrag: (double fraction) => scrollTo(fraction),\n'
              '  onTrackPress: (double fraction) => scrollTo(fraction),\n'
              '$child'
              ');';
    return <PlaySnippet>[
      PlaySnippet(label: 'Scrollbar', code: '$kPlaySnippetImport\n\n$code'),
    ];
  }

  @override
  List<Widget> buildControls(BuildContext context) {
    return <Widget>[
      PlayControlGroup(
        title: 'Scrollbar',
        children: <Widget>[
          PlayEnumChoice<_ScrollbarKind>(
            label: 'Variant',
            value: _kind,
            values: _ScrollbarKind.values,
            labelOf: (_ScrollbarKind value) => switch (value) {
              _ScrollbarKind.nonInteractive => 'Non-interactive',
              _ScrollbarKind.interactive => 'Interactive',
            },
            onChanged: (_ScrollbarKind value) => setState(() => _kind = value),
          ),
          PlayEnumChoice<Axis>(
            label: 'Axis',
            value: _axis,
            values: Axis.values,
            labelOf: (Axis value) => value.name,
            onChanged: (Axis value) => setState(() => _axis = value),
          ),
          PlaySwitchItem(
            label: 'Fade',
            description: 'Show on scroll, fade after 400ms',
            value: _fade,
            onChanged: (bool value) => setState(() => _fade = value),
          ),
          PlaySwitchItem(
            label: 'Custom colors',
            description: 'Per-instance thumb and track colors',
            value: _customColors,
            onChanged: (bool value) => setState(() => _customColors = value),
          ),
        ],
      ),
    ];
  }
}
