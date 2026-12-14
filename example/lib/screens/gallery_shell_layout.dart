part of 'gallery_screen.dart';

/// A shell scaled into the gallery column: the box stands in for the
/// window, so 480 dp is the sidebar breakpoint and 360 dp the split. The box
/// is 480 dp tall, the least height the sidebar needs. On a phone the box is
/// narrower than both, so the drawer and one pane show.
class _ShellLayoutDemo extends StatefulWidget {
  const _ShellLayoutDemo();
  @override
  State<_ShellLayoutDemo> createState() => _ShellLayoutDemoState();
}

class _ShellLayoutDemoState extends State<_ShellLayoutDemo> {
  var _placement = AdaptiveNavAppBarPlacement.content;
  var _compact = AdaptiveNavCompactNavigation.drawer;
  String _selected = 'register';

  @override
  Widget build(BuildContext context) {
    final theme = PaymentTheme.of(context);
    String t(String en, String id) => _t(context, en, id);
    return _Entry(
      name:
          'AdaptiveNavShell · appBarPlacement · splitBreakpoint · '
          'compactNavigation',
      states: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _StatePicker(
            values: AdaptiveNavAppBarPlacement.values,
            selected: _placement,
            onSelected: (v) => setState(() => _placement = v),
            label: (v) => v.name,
          ),
          _StatePicker(
            values: AdaptiveNavCompactNavigation.values,
            selected: _compact,
            onSelected: (v) => setState(() => _compact = v),
            label: (v) => v.name,
          ),
        ],
      ),
      child: Container(
        height: 480,
        // The border paints over the shell, so the shell gets all 480 dp.
        decoration: BoxDecoration(borderRadius: theme.borderRadius),
        foregroundDecoration: BoxDecoration(
          border: Border.all(color: theme.outline),
          borderRadius: theme.borderRadius,
        ),
        clipBehavior: Clip.antiAlias,
        child: LayoutBuilder(
          builder: (context, box) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(size: box.biggest, padding: EdgeInsets.zero),
            child: AdaptiveNavShell(
              title: Text(t('Register', 'Kasir')),
              breakpoint: 480,
              splitBreakpoint: 360,
              sidebarWidth: 180,
              appBarPlacement: _placement,
              compactNavigation: _compact,
              // The box stands in for the window: a rail from 400 dp.
              railBreakpoint: 400,
              sidebarHeader: Text(
                'Kopi Senja',
                style: PaymentType.of(context).heading,
              ),
              selectedId: _selected,
              onSelected: (item) => setState(() => _selected = item.id),
              sections: [
                PaymentNavSection(
                  items: [
                    PaymentNavItem(
                      id: 'register',
                      label: t('Register', 'Kasir'),
                      icon: Icons.point_of_sale,
                    ),
                    PaymentNavItem(
                      id: 'history',
                      label: t('History', 'Riwayat'),
                      icon: Icons.history,
                    ),
                  ],
                ),
              ],
              body: Builder(
                builder: (context) {
                  final layout = AdaptiveNavShell.layoutOf(context)!;
                  final menu = Center(child: Text(t('Menu', 'Menu')));
                  if (!layout.split) return menu;
                  return Row(
                    children: [
                      Expanded(child: menu),
                      VerticalDivider(width: 1, color: theme.outline),
                      Expanded(
                        child: Center(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(16),
                            child: StateMessage(
                              icon: Icons.receipt_long_outlined,
                              title: t('Order is empty', 'Pesanan kosong'),
                              message: t('Tap a menu item.', 'Ketuk menu.'),
                              layout: StateMessageLayout.stacked,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
