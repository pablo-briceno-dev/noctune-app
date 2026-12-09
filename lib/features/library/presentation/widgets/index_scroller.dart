import 'package:flutter/material.dart';
import 'package:noctune/core/theme/tokens.dart';
import 'package:noctune/features/library/application/library_sort.dart';

/// Lista con barra lateral derecha: se arrastra el dedo por las etiquetas
/// (letras, meses...) y la lista salta a esa sección. Requiere altura fija
/// por fila para calcular la posición.
class IndexedScrollList extends StatefulWidget {
  final int itemCount;
  final double itemExtent;
  final List<IndexSection> sections;
  final IndexedWidgetBuilder itemBuilder;
  final int minItemsForIndex;

  const IndexedScrollList({
    super.key,
    required this.itemCount,
    required this.itemExtent,
    required this.sections,
    required this.itemBuilder,
    this.minItemsForIndex = 20,
  });

  @override
  State<IndexedScrollList> createState() => _IndexedScrollListState();
}

class _IndexedScrollListState extends State<IndexedScrollList> {
  final _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _jump(int section) {
    if (!_controller.hasClients) return;
    final start = widget.sections[section].start;
    final max = _controller.position.maxScrollExtent;
    _controller.jumpTo((start * widget.itemExtent).clamp(0.0, max));
  }

  /// Última sección que empieza en o antes de la primera fila visible.
  int _activeSection() {
    if (!_controller.hasClients || widget.itemCount == 0) return 0;
    final first = (_controller.offset / widget.itemExtent)
        .floor()
        .clamp(0, widget.itemCount - 1);
    var lo = 0, hi = widget.sections.length - 1, found = 0;
    while (lo <= hi) {
      final mid = (lo + hi) ~/ 2;
      if (widget.sections[mid].start <= first) {
        found = mid;
        lo = mid + 1;
      } else {
        hi = mid - 1;
      }
    }
    return found;
  }

  @override
  Widget build(BuildContext context) {
    final showIndex = widget.sections.length > 1 &&
        widget.itemCount >= widget.minItemsForIndex;
    return Stack(
      children: [
        ListView.builder(
          controller: _controller,
          itemCount: widget.itemCount,
          itemExtent: widget.itemExtent,
          // Espacio para que la barra no tape el menú de cada fila.
          padding: EdgeInsets.only(right: showIndex ? 28 : 0),
          itemBuilder: widget.itemBuilder,
        ),
        if (showIndex)
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) => IndexScroller(
                labels: [for (final s in widget.sections) s.label],
                activeIndex: _activeSection(),
                onJump: _jump,
              ),
            ),
          ),
      ],
    );
  }
}

class IndexScroller extends StatefulWidget {
  const IndexScroller({
    super.key,
    required this.labels,
    required this.activeIndex,
    required this.onJump,
  });
  final List<String> labels;
  final int activeIndex;
  final ValueChanged<int> onJump;

  @override
  State<IndexScroller> createState() => _IndexScrollerState();
}

class _IndexScrollerState extends State<IndexScroller> {
  static const _row = 18.0;
  static const _pad = 8.0;
  int? _dragIndex;
  double _fingerY = 0;

  void _drag(double dy, double stripHeight) {
    final n = widget.labels.length;
    final f = ((dy - _pad) / (stripHeight - _pad * 2)).clamp(0.0, 0.9999);
    final idx = (f * n).floor();
    _fingerY = dy;
    if (idx != _dragIndex) {
      setState(() => _dragIndex = idx);
      widget.onJump(idx);
    } else {
      setState(() {});
    }
  }

  void _end() => setState(() => _dragIndex = null);

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(builder: (context, c) {
      final n = widget.labels.length;
      final maxRows = ((c.maxHeight - _pad * 2) / _row).floor().clamp(2, 1000);
      // Si hay más secciones que filas, se muestran algunas repartidas.
      final shown = n <= maxRows
          ? List<int>.generate(n, (i) => i)
          : List<int>.generate(
              maxRows, (i) => (i * (n - 1) / (maxRows - 1)).round());
      final stripH = shown.length * _row + _pad * 2;
      final top = (c.maxHeight - stripH) / 2;
      final active = _dragIndex ?? widget.activeIndex;
      final activeShown =
          shown.lastWhere((i) => i <= active, orElse: () => shown.first);

      return Stack(
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onVerticalDragStart: (d) => _drag(d.localPosition.dy, stripH),
              onVerticalDragUpdate: (d) => _drag(d.localPosition.dy, stripH),
              onVerticalDragEnd: (_) => _end(),
              onVerticalDragCancel: _end,
              onTapDown: (d) => _drag(d.localPosition.dy, stripH),
              onTapUp: (_) => _end(),
              onTapCancel: _end,
              child: SizedBox(
                width: 28,
                height: stripH,
                child: Column(
                  children: [
                    const SizedBox(height: _pad),
                    for (final i in shown)
                      SizedBox(
                        height: _row,
                        child: Center(
                          child: Text(
                            widget.labels[i],
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: widget.labels[i].length > 2 ? 9 : 11,
                              fontWeight: i == activeShown
                                  ? FontWeight.w800
                                  : FontWeight.w500,
                              color: i == activeShown ? scheme.primary : t.muted,
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(height: _pad),
                  ],
                ),
              ),
            ),
          ),
          if (_dragIndex != null)
            Positioned(
              right: 44,
              top: (top + _fingerY - 30).clamp(0.0, c.maxHeight - 60),
              child: IgnorePointer(
                child: Container(
                  constraints: const BoxConstraints(minWidth: 60),
                  height: 60,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: const [
                      BoxShadow(color: Colors.black38, blurRadius: 12),
                    ],
                  ),
                  child: Text(
                    widget.labels[_dragIndex!],
                    style: TextStyle(
                      fontSize: widget.labels[_dragIndex!].length > 2 ? 20 : 28,
                      fontWeight: FontWeight.w800,
                      color: scheme.onPrimary,
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    });
  }
}
