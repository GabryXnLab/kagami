/// Chi, fra le fasce rimaste senza rete, porta l'avviso «senza connessione».
library;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Le posizioni della striscia che in questo momento mostrano un errore di
/// rete. L'avviso con «Riprova» è uno solo: sta sulla prima, cioè subito sotto
/// l'ultima tavola che si è vista arrivare; le altre restano nere.
class OfflineRegistry extends ChangeNotifier {
  final Set<int> _positions = {};
  bool _disposed = false;
  bool _pending = false;

  int? get first => _positions.isEmpty
      ? null
      : _positions.reduce((a, b) => a < b ? a : b);

  void _change(bool Function() edit) {
    if (!edit()) return;
    // Si entra e si esce durante la costruzione della lista: non si può
    // avvisare nessuno finché non è finita.
    if (_pending) return;
    _pending = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _pending = false;
      if (!_disposed) notifyListeners();
    });
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

/// Il posto di una fascia senza rete: mostra [child] solo se è la prima del
/// registro, altrimenti niente.
class OfflineSlot extends StatefulWidget {
  const OfflineSlot({
    required this.position,
    required this.registry,
    required this.child,
    super.key,
  });

  final int position;
  final OfflineRegistry registry;
  final Widget child;

  @override
  State<OfflineSlot> createState() => _OfflineSlotState();
}

class _OfflineSlotState extends State<OfflineSlot> {
  @override
  void initState() {
    super.initState();
    widget.registry._change(() => widget.registry._positions.add(widget.position));
    widget.registry.addListener(_changed);
  }

  @override
  void dispose() {
    final registry = widget.registry;
    registry.removeListener(_changed);
    registry._change(() => registry._positions.remove(widget.position));
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) =>
      widget.registry.first == widget.position
          ? widget.child
          : const SizedBox.shrink();
}
