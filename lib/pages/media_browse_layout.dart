part of '../pages.dart';

const _minGridColumns = 1;
const _maxGridColumns = 4;

int _automaticGridColumns(double width, double maxTileWidth, double spacing) =>
    max(1, (width / (maxTileWidth + spacing)).ceil());

double _gridRowStride(
  double width,
  int columns,
  double spacing,
  double aspectRatio,
) =>
    max(0.0, width - (columns - 1) * spacing) / columns / aspectRatio + spacing;

void _keepGridRowVisible(
  ScrollController controller, {
  required double headerExtent,
  required int oldColumns,
  required int newColumns,
  required double oldStride,
  required double newStride,
}) {
  if (!controller.hasClients) return;
  final position = controller.position;
  final offset = position.pixels - headerExtent;
  if (offset <= 0) return;
  final oldRow = (offset / oldStride).floor();
  final newRow = (oldRow * oldColumns) ~/ newColumns;
  final rowProgress = offset / oldStride - oldRow;
  final target = headerExtent + (newRow + rowProgress) * newStride;
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (controller.hasClients && identical(controller.position, position)) {
      position.jumpTo(
          target.clamp(position.minScrollExtent, position.maxScrollExtent));
    }
  });
}

class _GridPinch extends StatelessWidget {
  const _GridPinch({required this.child, required this.onStep});

  final Widget child;
  final ValueChanged<int> onStep;

  @override
  Widget build(BuildContext context) {
    return RawGestureDetector(
      gestures: {
        _GridPinchRecognizer:
            GestureRecognizerFactoryWithHandlers<_GridPinchRecognizer>(
          _GridPinchRecognizer.new,
          (recognizer) => recognizer.onStep = onStep,
        ),
      },
      child: child,
    );
  }
}

class _GridPinchRecognizer extends OneSequenceGestureRecognizer {
  _GridPinchRecognizer() : super(supportedDevices: {PointerDeviceKind.touch});

  late ValueChanged<int> onStep;
  final _positions = <int, Offset>{};
  double _referenceSpan = 0;

  @override
  String get debugDescription => 'grid pinch';

  double get _span {
    final points = _positions.values.iterator;
    points.moveNext();
    final first = points.current;
    points.moveNext();
    return (first - points.current).distance;
  }

  @override
  void addAllowedPointer(PointerDownEvent event) {
    if (_positions.length == 2) return;
    super.addAllowedPointer(event);
    _positions[event.pointer] = event.position;
    if (_positions.length == 2) {
      _referenceSpan = _span;
      resolve(GestureDisposition.accepted);
    }
  }

  @override
  void handleEvent(PointerEvent event) {
    if (event is PointerUpEvent || event is PointerCancelEvent) {
      resolvePointer(event.pointer, GestureDisposition.rejected);
      _positions.remove(event.pointer);
      stopTrackingPointer(event.pointer);
    } else if (event is PointerMoveEvent) {
      _positions[event.pointer] = event.position;
      if (_positions.length != 2) return;
      final span = _span;
      if (_referenceSpan < 16) {
        _referenceSpan = span;
      } else if (span >= _referenceSpan * 1.25 ||
          span <= _referenceSpan / 1.25) {
        onStep(span > _referenceSpan ? -1 : 1);
        _referenceSpan = span;
      }
    }
  }

  @override
  void rejectGesture(int pointer) {
    _positions.remove(pointer);
    stopTrackingPointer(pointer);
  }

  @override
  void didStopTrackingLastPointer(int pointer) => _referenceSpan = 0;
}

class _BrowseToolbarTitle extends StatelessWidget {
  const _BrowseToolbarTitle(
    this.title, {
    required this.collapseExtent,
    this.controller,
  });

  final String title;
  final double collapseExtent;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    Widget label(double fontSize) => Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w700),
        );

    final scroll = controller;
    if (scroll == null) return label(21);
    return ListenableBuilder(
      listenable: scroll,
      builder: (_, __) {
        final offset = scroll.hasClients && scroll.position.hasPixels
            ? scroll.offset
            : 0.0;
        final progress = (offset / collapseExtent).clamp(0.0, 1.0);
        return label(21 - 4 * progress);
      },
    );
  }
}

class _BrowseGroupedRow extends StatelessWidget {
  const _BrowseGroupedRow({
    super.key,
    required this.first,
    required this.last,
    required this.builder,
  });

  final bool first;
  final bool last;
  final Widget Function(BorderRadius radius) builder;

  @override
  Widget build(BuildContext context) {
    const corner = Radius.circular(8);
    final radius = BorderRadius.vertical(
      top: first ? corner : Radius.zero,
      bottom: last ? corner : Radius.zero,
    );
    return Padding(
      padding: EdgeInsets.only(top: first ? 4 : 0, bottom: last ? 4 : 0),
      child: Material(
        color: AppThemeColors.glass,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            builder(radius),
            if (!last)
              PositionedDirectional(
                start: 80,
                end: 0,
                bottom: 0,
                child: Divider(
                    height: 1, thickness: 1, color: AppThemeColors.divider),
              ),
          ],
        ),
      ),
    );
  }
}
