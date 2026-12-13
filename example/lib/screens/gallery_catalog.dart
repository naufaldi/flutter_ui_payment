part of 'gallery_screen.dart';

/// A catalog grid: category chips with counts over large product tiles with
/// an add button, in rows sized by [PaymentProductTile.gridExtent].
class _ProductGridDemo extends StatefulWidget {
  const _ProductGridDemo();

  @override
  State<_ProductGridDemo> createState() => _ProductGridDemoState();
}

class _ProductGridDemoState extends State<_ProductGridDemo> {
  static const _menu = [
    ('kopi', 'Kopi susu', 22000, Icons.local_cafe_outlined, 0),
    ('cappuccino', 'Cappuccino', 28000, Icons.coffee_outlined, 0),
    ('croissant', 'Croissant', 24000, Icons.bakery_dining_outlined, 1),
    ('matcha', 'Matcha latte', 32000, Icons.emoji_food_beverage_outlined, 0),
  ];

  int _category = 0;
  bool _hairline = true;
  final _order = <String, int>{};

  void _add(String id) => setState(() => _order[id] = (_order[id] ?? 0) + 1);

  @override
  Widget build(BuildContext context) {
    final theme = PaymentTheme.of(context);
    final s = theme.spacing;
    final shown = [
      for (final item in _menu)
        if (_category == 0 || item.$5 == _category - 1) item,
    ];
    return _Entry(
      name: 'PaymentProductTile · grid',
      states: _StatePicker<bool>(
        values: const [true, false],
        selected: _hairline,
        onSelected: (v) => setState(() => _hairline = v),
        label: (v) => v ? 'hairline cardBorder' : 'default cardBorder',
      ),
      child: Theme(
        data: Theme.of(context).copyWith(
          extensions: [
            if (_hairline) theme.copyWith(cardBorder: theme.outline) else theme,
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PaymentCategoryChips(
              categories: [
                PaymentCategory(_t(context, 'All', 'Semua'), count: 4),
                PaymentCategory(_t(context, 'Drinks', 'Minuman'), count: 3),
                PaymentCategory(_t(context, 'Pastry', 'Kue'), count: 1),
              ],
              selectedIndex: _category,
              onSelected: (i) => setState(() => _category = i),
            ),
            SizedBox(height: theme.space(PaymentSpace.group)),
            LayoutBuilder(
              builder: (context, c) {
                final columns = (c.maxWidth / 140).floor().clamp(2, 4);
                final width = (c.maxWidth - s * (columns - 1)) / columns;
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: shown.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: s,
                    mainAxisSpacing: s,
                    mainAxisExtent: PaymentProductTile.gridExtent(
                      context,
                      width: width,
                      mediaAspectRatio: 1,
                      add: true,
                    ),
                  ),
                  itemBuilder: (context, i) {
                    final (id, name, price, icon, _) = shown[i];
                    return PaymentProductTile(
                      key: ValueKey('grid-tile-$id'),
                      name: name,
                      price: Money.idr(price),
                      icon: icon,
                      mediaAspectRatio: 1,
                      quantity: _order[id] ?? 0,
                      onPressed: () => _add(id),
                      onAdd: () => _add(id),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
