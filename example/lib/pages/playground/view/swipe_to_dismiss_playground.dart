import 'package:flutter/widgets.dart';
import 'package:material_3_expressive/material_3_expressive.dart';

import '../../../widgets/playground/playground.dart';

/// Live playground for [M3ESwipeToDismissBox].
class SwipeToDismissPlayground extends PlaygroundWidget {
  /// Creates the swipe-to-dismiss playground.
  const SwipeToDismissPlayground({super.key});

  @override
  PlaygroundState<SwipeToDismissPlayground> createState() =>
      _SwipeToDismissPlaygroundState();
}

class _SwipeToDismissPlaygroundState
    extends PlaygroundState<SwipeToDismissPlayground> {
  bool _startToEnd = true;
  bool _endToStart = true;
  bool _gestures = true;

  @override
  Widget buildPreview(BuildContext context) {
    return SizedBox(
      width: 360,
      child: _SwipePreview(
        enableStartToEnd: _startToEnd,
        enableEndToStart: _endToStart,
        gesturesEnabled: _gestures,
      ),
    );
  }

  @override
  List<PlaySnippet> get snippets {
    return <PlaySnippet>[
      PlaySnippet(
        label: 'Swipe to dismiss',
        code:
            '$kPlaySnippetImport\n\n'
            'final state = M3ESwipeToDismissBoxState();\n\n'
            'M3ESwipeToDismissBox(\n'
            '  state: state,\n'
            '  enableDismissFromStartToEnd: $_startToEnd,\n'
            '  enableDismissFromEndToStart: $_endToStart,\n'
            '  gesturesEnabled: $_gestures,\n'
            '  backgroundContent: ListenableBuilder(\n'
            '    listenable: state,\n'
            '    builder: (context, _) => ColoredBox(\n'
            '      color: state.dismissDirection ==\n'
            '              M3ESwipeToDismissBoxValue.endToStart\n'
            '          ? M3ETheme.of(context).colorScheme.errorContainer\n'
            '          : M3ETheme.of(context).colorScheme.primaryContainer,\n'
            '      child: const Align(\n'
            '        alignment: Alignment.center,\n'
            '        child: Icon(M3EIcons.delete),\n'
            '      ),\n'
            '    ),\n'
            '  ),\n'
            '  content: const M3ECard(\n'
            '    variant: M3ECardVariant.filled,\n'
            '    headline: \'Swipe to dismiss\',\n'
            '  ),\n'
            '  onDismiss: (direction) {},\n'
            ');',
      ),
    ];
  }

  @override
  List<Widget> buildControls(BuildContext context) {
    return <Widget>[
      PlayControlGroup(
        title: 'Interaction',
        children: <Widget>[
          PlaySwitchItem(
            label: 'Start to end',
            description: 'Dismiss toward the reading-direction end',
            value: _startToEnd,
            onChanged: (bool value) => setState(() => _startToEnd = value),
          ),
          PlaySwitchItem(
            label: 'End to start',
            description: 'Dismiss toward the reading-direction start',
            value: _endToStart,
            onChanged: (bool value) => setState(() => _endToStart = value),
          ),
          PlaySwitchItem(
            label: 'Gestures',
            description:
                'Allow pointer drags; programmatic actions always work',
            value: _gestures,
            onChanged: (bool value) => setState(() => _gestures = value),
          ),
        ],
      ),
    ];
  }
}

class _SwipePreview extends StatefulWidget {
  const _SwipePreview({
    required this.enableStartToEnd,
    required this.enableEndToStart,
    required this.gesturesEnabled,
  });

  final bool enableStartToEnd;
  final bool enableEndToStart;
  final bool gesturesEnabled;

  @override
  State<_SwipePreview> createState() => _SwipePreviewState();
}

class _SwipePreviewState extends State<_SwipePreview> {
  static const List<String> _labels = <String>[
    'Design review',
    'Weekly sync notes',
    'Release checklist',
  ];

  late final List<M3ESwipeToDismissBoxState> _states =
      List<M3ESwipeToDismissBoxState>.generate(
        _labels.length,
        (_) => M3ESwipeToDismissBoxState(),
      );

  @override
  void dispose() {
    for (final M3ESwipeToDismissBoxState state in _states) {
      state.dispose();
    }
    super.dispose();
  }

  void _dismissFirst() {
    final M3ESwipeToDismissBoxValue direction = widget.enableStartToEnd
        ? M3ESwipeToDismissBoxValue.startToEnd
        : M3ESwipeToDismissBoxValue.endToStart;
    _states.first.dismiss(direction);
  }

  void _resetAll() {
    for (final M3ESwipeToDismissBoxState state in _states) {
      state.reset();
    }
  }

  @override
  Widget build(BuildContext context) {
    final M3EThemeData theme = M3ETheme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            M3EButton(
              style: M3EButtonStyle.tonal,
              onPressed: _dismissFirst,
              child: const Text('Dismiss first'),
            ),
            const SizedBox(width: 8),
            M3EButton(
              style: M3EButtonStyle.text,
              onPressed: _resetAll,
              child: const Text('Reset'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        for (var index = 0; index < _labels.length; index++) ...<Widget>[
          if (index > 0) const SizedBox(height: 8),
          _buildBox(context, theme, index),
        ],
      ],
    );
  }

  Widget _buildBox(BuildContext context, M3EThemeData theme, int index) {
    final M3ESwipeToDismissBoxState state = _states[index];
    return M3ESwipeToDismissBox(
      key: ValueKey<int>(index),
      state: state,
      enableDismissFromStartToEnd: widget.enableStartToEnd,
      enableDismissFromEndToStart: widget.enableEndToStart,
      gesturesEnabled: widget.gesturesEnabled,
      backgroundContent: ListenableBuilder(
        listenable: state,
        builder: (BuildContext context, Widget? _) {
          final bool endToStart =
              state.dismissDirection == M3ESwipeToDismissBoxValue.endToStart;
          return ColoredBox(
            color: endToStart
                ? theme.colorScheme.errorContainer
                : theme.colorScheme.primaryContainer,
            child: Align(
              alignment: endToStart
                  ? Alignment.centerRight
                  : Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Icon(
                  endToStart ? M3EIcons.delete : M3EIcons.archive,
                  color: endToStart
                      ? theme.colorScheme.onErrorContainer
                      : theme.colorScheme.onPrimaryContainer,
                ),
              ),
            ),
          );
        },
      ),
      content: SizedBox(
        width: double.infinity,
        child: M3ECard(
          variant: M3ECardVariant.filled,
          headline: _labels[index],
          supportingText: 'Swipe left or right',
        ),
      ),
    );
  }
}
