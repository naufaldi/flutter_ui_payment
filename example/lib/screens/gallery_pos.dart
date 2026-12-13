part of 'gallery_screen.dart';

/// Point-of-sale pieces: product tiles add to a small order whose lines use
/// the quantity stepper and enter once; the tender picks a quick amount.
class _PosOrderDemo extends StatefulWidget {
  const _PosOrderDemo();

  @override
  State<_PosOrderDemo> createState() => _PosOrderDemoState();
}

class _PosOrderDemoState extends State<_PosOrderDemo> {
  static const _menu = [
    ('kopi', 'Kopi susu', 22000, Icons.local_cafe_outlined),
    ('cappuccino', 'Cappuccino', 28000, Icons.coffee_outlined),
    ('croissant', 'Croissant', 24000, Icons.bakery_dining_outlined),
    ('matcha', 'Matcha latte', 32000, Icons.emoji_food_beverage_outlined),
  ];

  // Insertion order, so new lines append and existing lines keep their place.
  final _order = <String, int>{};
  bool _row = false;

  void _add(String id) => setState(() => _order[id] = (_order[id] ?? 0) + 1);

  @override
  Widget build(BuildContext context) {
    final theme = PaymentTheme.of(context);
    final s = theme.spacing;
    final tint = theme.surfaceMuted;
    return _Entry(
      name: 'PaymentProductTile · order',
      states: _StatePicker<bool>(
        values: const [false, true],
        selected: _row,
        onSelected: (v) => setState(() => _row = v),
        label: (v) => v ? 'row' : 'stacked',
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, c) {
              final columns = _row ? 1 : (c.maxWidth / 160).floor().clamp(1, 4);
              final width = (c.maxWidth - s * (columns - 1)) / columns;
              return Wrap(
                spacing: s,
                runSpacing: s,
                children: [
                  for (final (id, name, price, icon) in _menu)
                    SizedBox(
                      width: width,
                      child: PaymentProductTile(
                        key: ValueKey('tile-$id'),
                        name: name,
                        price: Money.idr(price),
                        icon: icon,
                        tint: tint,
                        quantity: _order[id] ?? 0,
                        layout: _row
                            ? PaymentProductTileLayout.row
                            : PaymentProductTileLayout.stacked,
                        onPressed: () => _add(id),
                      ),
                    ),
                  SizedBox(
                    width: width,
                    child: PaymentProductTile(
                      name: _t(
                        context,
                        'Banana bread (sold out)',
                        'Banana bread (habis)',
                      ),
                      price: const Money.idr(26000),
                      icon: Icons.cake_outlined,
                      layout: _row
                          ? PaymentProductTileLayout.row
                          : PaymentProductTileLayout.stacked,
                      onPressed: null,
                    ),
                  ),
                ],
              );
            },
          ),
          SizedBox(height: theme.space(PaymentSpace.section)),
          Text(
            _t(context, 'Order', 'Pesanan'),
            style: PaymentType.of(context).heading,
          ),
          if (_order.isEmpty)
            Padding(
              padding: EdgeInsets.only(top: s),
              child: Text(
                _t(
                  context,
                  'Tap a product to add it.',
                  'Ketuk produk untuk menambahkannya.',
                ),
                style: PaymentType.of(context).caption,
              ),
            ),
          for (final MapEntry(key: id, value: quantity) in _order.entries)
            PaymentEnterOnce(
              key: ValueKey('line-$id'),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _menu.firstWhere((m) => m.$1 == id).$2,
                      style: PaymentType.of(context).label,
                    ),
                  ),
                  PaymentQuantityStepper(
                    value: quantity,
                    itemLabel: _menu.firstWhere((m) => m.$1 == id).$2,
                    max: 20,
                    onChanged: (v) => setState(() => _order[id] = v),
                    onRemove: () => setState(() => _order.remove(id)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _AmountChoiceSpecimen extends StatefulWidget {
  const _AmountChoiceSpecimen();

  @override
  State<_AmountChoiceSpecimen> createState() => _AmountChoiceSpecimenState();
}

class _AmountChoiceSpecimenState extends State<_AmountChoiceSpecimen> {
  PaymentAmountOption? _selected = const PaymentAmountOption(Money.idr(50000));
  bool _enabled = true;

  @override
  Widget build(BuildContext context) => _Entry(
    name: 'PaymentAmountChoice',
    states: _StatePicker<bool>(
      values: const [true, false],
      selected: _enabled,
      onSelected: (v) => setState(() => _enabled = v),
      label: (v) => v ? 'enabled' : 'disabled',
    ),
    child: PaymentAmountChoice(
      options: [
        PaymentAmountOption(
          const Money.idr(46000),
          label: _t(context, 'Exact', 'Uang pas'),
        ),
        const PaymentAmountOption(Money.idr(50000)),
        const PaymentAmountOption(Money.idr(100000)),
      ],
      selected: _selected,
      onSelected: _enabled ? (m) => setState(() => _selected = m) : null,
      cellKey: (o) => ValueKey('amount-${o.amount.minorUnits}-${o.label}'),
    ),
  );
}

class _SyncBadgeSpecimen extends StatelessWidget {
  const _SyncBadgeSpecimen();

  @override
  Widget build(BuildContext context) => _Entry(
    name: 'PaymentSyncBadge · connection · variants',
    child: Wrap(
      spacing: PaymentTheme.of(context).spacing,
      runSpacing: PaymentTheme.of(context).spacing,
      children: [
        for (final state in PaymentSyncState.values) PaymentSyncBadge(state),
        const PaymentSyncBadge(
          PaymentSyncState.savedOnDevice,
          label: 'Offline · 2',
        ),
        const PaymentSyncBadge.connection(online: false),
        const PaymentSyncBadge.connection(online: false, pending: 2),
        const PaymentSyncBadge.connection(online: true),
        const PaymentSyncBadge.connection(online: true, pending: 3),
        const PaymentSyncBadge.connection(online: true, syncing: true),
        PaymentSyncBadge.connection(
          key: const ValueKey('sync-status'),
          online: false,
          pending: 2,
          label: 'Offline · 2',
          onPressed: () => _galleryFeedback(
            context,
            'Open sync details',
            'Buka detail sinkronisasi',
          ),
        ),
      ],
    ),
  );
}
