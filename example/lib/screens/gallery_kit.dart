part of 'gallery_screen.dart';

// Gallery entries for the interaction, navigation, sheet, media, promotion
// and payment-extra components. Every control here does something real in
// the demo: actions open dialogs, sheets and snack bars; the video plays a
// bundled clip; promotion and history state is held by the demo as a host
// would hold it.

void _hostSays(BuildContext context, String en, String id) =>
    showPaymentToast(context, message: _t(context, en, id));

// ── Interaction ─────────────────────────────────────────────────────────────

class _ActionsDemo extends StatelessWidget {
  const _ActionsDemo();

  Future<void> _signOut(BuildContext context) async {
    final ok = await showPaymentConfirmDialog(
      context,
      title: _t(
        context,
        'Sign out of all devices?',
        'Keluar dari semua perangkat?',
      ),
      message: _t(
        context,
        'You will need to sign in again on every device. Payments already sent are not affected.',
        'Anda perlu masuk lagi di setiap perangkat. Pembayaran yang sudah dikirim tidak terpengaruh.',
      ),
      confirmLabel: _t(context, 'Sign out', 'Keluar'),
      destructive: true,
    );
    if (!context.mounted) return;
    showPaymentToast(
      context,
      tone: ok ? StatusTone.success : StatusTone.neutral,
      message: ok
          ? _t(context, 'Signed out (simulated)', 'Berhasil keluar (simulasi)')
          : _t(context, 'Nothing changed', 'Tidak ada perubahan'),
    );
  }

  @override
  Widget build(BuildContext context) {
    String t(String en, String id) => _t(context, en, id);
    return _Entry(
      name: 'PaymentList · PaymentMenu · showPaymentConfirmDialog',
      child: PaymentSection(
        title: t('Account', 'Akun'),
        trailing: PaymentMenu(
          entries: [
            PaymentMenuGroup(
              items: [
                PaymentMenuItem(
                  label: t('Copy account ID', 'Salin ID akun'),
                  icon: Icons.copy_rounded,
                  onSelected: () => _hostSays(context, 'Copied', 'Disalin'),
                ),
                PaymentMenuItem(
                  label: t('Export history', 'Ekspor riwayat'),
                  icon: Icons.download_outlined,
                  onSelected: null,
                ),
              ],
            ),
            PaymentMenuGroup(
              items: [
                PaymentMenuItem(
                  label: t(
                    'Sign out everywhere',
                    'Keluar dari semua perangkat',
                  ),
                  icon: Icons.logout,
                  destructive: true,
                  onSelected: () => _signOut(context),
                ),
              ],
            ),
          ],
        ),
        child: PaymentList(
          children: [
            PaymentListItem(
              icon: Icons.receipt_long_outlined,
              title: t('Transaction history', 'Riwayat transaksi'),
              secondaryTitle: t('Last 90 days', '90 hari terakhir'),
              onPressed: () => _hostSays(
                context,
                'Host opens history',
                'Host membuka riwayat',
              ),
            ),
            PaymentListItem(
              icon: Icons.pin_outlined,
              title: t('Change PIN', 'Ubah PIN'),
              disabledReason: t(
                'Managed by your bank app',
                'Dikelola di aplikasi bank Anda',
              ),
            ),
            PaymentListItem(
              icon: Icons.logout,
              title: t(
                'Sign out of all devices',
                'Keluar dari semua perangkat',
              ),
              destructive: true,
              onPressed: () => _signOut(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExpandableDemo extends StatefulWidget {
  const _ExpandableDemo();
  @override
  State<_ExpandableDemo> createState() => _ExpandableDemoState();
}

class _ExpandableDemoState extends State<_ExpandableDemo> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    String t(String en, String id) => _t(context, en, id);
    return _Entry(
      name: 'PaymentAccordionItem',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PaymentAccordionItem(
            media: const PaymentIcon(
              Icons.help_outline,
              color: PaymentTextColor.secondary,
            ),
            title: t(
              'How long does a transfer take?',
              'Berapa lama transfer diproses?',
            ),
            child: Text(
              t(
                'Most bank transfers are confirmed within minutes. Some banks take until the next business day; the status updates when your bank reports it.',
                'Sebagian besar transfer terkonfirmasi dalam hitungan menit. Beberapa bank butuh sampai hari kerja berikutnya; status diperbarui saat bank melapor.',
              ),
            ),
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              t('Controlled: open from outside', 'Terkontrol: buka dari luar'),
            ),
            value: _open,
            onChanged: (v) => setState(() => _open = v),
          ),
          PaymentAccordionItem(
            media: const PaymentIcon(
              Icons.shield_outlined,
              color: PaymentTextColor.secondary,
            ),
            title: t('Buyer protection', 'Perlindungan pembeli'),
            subtitle: t('Provided by the merchant', 'Disediakan merchant'),
            expanded: _open,
            onExpandedChanged: (v) => setState(() => _open = v),
            child: Text(
              t(
                'Refunds are requested from the merchant and appear as a separate refund on the original payment.',
                'Refund diajukan ke merchant dan tampil sebagai refund terpisah pada pembayaran asal.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum _LoadState { loading, ready, empty, error }

class _StatesDemo extends StatefulWidget {
  const _StatesDemo();
  @override
  State<_StatesDemo> createState() => _StatesDemoState();
}

class _StatesDemoState extends State<_StatesDemo> {
  _LoadState _state = _LoadState.loading;

  Future<void> _retry() async {
    setState(() => _state = _LoadState.loading);
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (mounted) setState(() => _state = _LoadState.ready);
  }

  @override
  Widget build(BuildContext context) {
    String t(String en, String id) => _t(context, en, id);
    return _Entry(
      name: 'LoadingSkeleton · StateMessage',
      states: _StatePicker(
        values: _LoadState.values,
        selected: _state,
        onSelected: (v) => setState(() => _state = v),
        label: (v) => v.name,
      ),
      child: PaymentSection(
        title: t('Saved billers', 'Tagihan tersimpan'),
        child: switch (_state) {
          _LoadState.loading => const LoadingSkeleton(),
          _LoadState.empty => StateMessage(
            icon: Icons.bookmark_border,
            title: t('No saved billers', 'Belum ada tagihan tersimpan'),
            message: t(
              'Save a biller after paying to find it here.',
              'Simpan tagihan setelah membayar agar muncul di sini.',
            ),
          ),
          _LoadState.error => StateMessage(
            icon: Icons.cloud_off_outlined,
            tone: StatusTone.danger,
            title: t('Couldn’t load billers', 'Tagihan gagal dimuat'),
            message: t('Check your connection.', 'Periksa koneksi Anda.'),
            actionLabel: t('Try again', 'Coba lagi'),
            onAction: _retry,
          ),
          _LoadState.ready => PaymentList(
            children: [
              PaymentListItem(
                icon: Icons.bolt_outlined,
                title: t(
                  'Electricity · 5123 •••• 8890',
                  'Listrik · 5123 •••• 8890',
                ),
                onPressed: () => _hostSays(
                  context,
                  'Host opens biller',
                  'Host membuka tagihan',
                ),
              ),
              PaymentListItem(
                icon: Icons.water_drop_outlined,
                title: t('Water · PDAM Contoh', 'Air · PDAM Contoh'),
                onPressed: () => _hostSays(
                  context,
                  'Host opens biller',
                  'Host membuka tagihan',
                ),
              ),
            ],
          ),
        },
      ),
    );
  }
}

// ── Navigation ──────────────────────────────────────────────────────────────

class _NavigationDemo extends StatefulWidget {
  const _NavigationDemo();
  @override
  State<_NavigationDemo> createState() => _NavigationDemoState();
}

class _NavigationDemoState extends State<_NavigationDemo> {
  String _selected = 'home';

  @override
  Widget build(BuildContext context) {
    final theme = PaymentTheme.of(context);
    String t(String en, String id) => _t(context, en, id);
    return _Entry(
      name: 'NavSidebar · AdaptiveNavShell',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PaymentBanner(
            tone: StatusTone.info,
            title: t(
              'This gallery runs inside AdaptiveNavShell',
              'Galeri ini memakai AdaptiveNavShell',
            ),
            message: t(
              'Narrower than 720 dp: the menu button opens a drawer (scrim, Back or Escape closes it and focus returns to the button). Wider: the same items sit in a permanent sidebar.',
              'Di bawah 720 dp: tombol menu membuka drawer (scrim, Back atau Escape menutupnya dan fokus kembali ke tombol). Lebih lebar: item yang sama tampil di sidebar tetap.',
            ),
          ),
          const SizedBox(height: 12),
          Container(
            height: 340,
            decoration: BoxDecoration(
              border: Border.all(color: theme.outline),
              borderRadius: theme.borderRadius,
            ),
            clipBehavior: Clip.antiAlias,
            child: NavSidebar(
              selectedId: _selected,
              onSelected: (item) => setState(() => _selected = item.id),
              header: const MerchantHeader(name: 'Ruang Bayar', verified: true),
              sections: [
                PaymentNavSection(
                  items: [
                    PaymentNavItem(
                      id: 'home',
                      label: t('Home', 'Beranda'),
                      icon: Icons.home_outlined,
                      selectedIcon: Icons.home,
                    ),
                    PaymentNavItem(
                      id: 'pay',
                      label: t('Pay bills', 'Bayar tagihan'),
                      icon: Icons.receipt_outlined,
                    ),
                    PaymentNavItem(
                      id: 'history',
                      label: t('History', 'Riwayat'),
                      icon: Icons.history,
                      badge: '2',
                    ),
                  ],
                ),
                PaymentNavSection(
                  title: t('Account', 'Akun'),
                  items: [
                    PaymentNavItem(
                      id: 'kyc',
                      label: t('Verification', 'Verifikasi'),
                      icon: Icons.badge_outlined,
                    ),
                    PaymentNavItem(
                      id: 'limits',
                      label: t('Limits', 'Limit'),
                      icon: Icons.speed,
                      enabled: false,
                      disabledReason: t('Verify first', 'Verifikasi dulu'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Sheets ──────────────────────────────────────────────────────────────────

class _SheetsDemo extends StatelessWidget {
  const _SheetsDemo();

  Future<void> _contents(BuildContext context) {
    String t(String en, String id) => _t(context, en, id);
    return showPaymentSheet<void>(
      context: context,
      builder: (sheet) => PaymentSheet.scrollable(
        height: MediaQuery.sizeOf(sheet).height * 0.7,
        header: PaymentSheetHeader(
          title: t('Contents', 'Daftar isi'),
          onClose: () => Navigator.pop(sheet),
        ),
        body: ListView.builder(
          padding: EdgeInsets.symmetric(
            horizontal: PaymentTheme.of(sheet).space(PaymentSpace.group),
          ),
          itemCount: 60,
          itemBuilder: (context, index) => PaymentListItem(
            title: t('Section ${index + 1}', 'Bagian ${index + 1}'),
            onPressed: () => Navigator.pop(sheet),
          ),
        ),
        footer: PaymentButton(
          label: t('Done', 'Selesai'),
          onPressed: () => Navigator.pop(sheet),
        ),
      ),
    );
  }

  Future<void> _filters(BuildContext context) async {
    String t(String en, String id) => _t(context, en, id);
    final picked = await showPaymentSheet<String>(
      context: context,
      builder: (context) {
        var range = '30';
        return StatefulBuilder(
          builder: (context, setSheet) => PaymentSheet(
            header: PaymentSheetHeader(
              title: t('Filter history', 'Filter riwayat'),
              onClose: () => Navigator.pop(context),
            ),
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  children: [
                    for (final d in const ['7', '30', '90'])
                      ChoiceChip(
                        label: Text(t('$d days', '$d hari')),
                        selected: range == d,
                        onSelected: (_) => setSheet(() => range = d),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                PaymentTextField(label: t('Merchant name', 'Nama merchant')),
              ],
            ),
            footer: PaymentButton(
              label: t('Show results', 'Tampilkan hasil'),
              onPressed: () => Navigator.pop(context, range),
            ),
          ),
        );
      },
    );
    if (picked != null && context.mounted) {
      _hostSays(context, 'Filter: $picked days', 'Filter: $picked hari');
    }
  }

  Future<void> _pendingOptions(BuildContext context) async {
    String t(String en, String id) => _t(context, en, id);
    Future<void> confirmCancel(BuildContext sheet) async {
      final ok = await showPaymentConfirmDialog(
        sheet,
        title: t('Request cancellation?', 'Minta pembatalan?'),
        message: t(
          'The merchant decides. Until they confirm, the payment stays pending and may still complete.',
          'Merchant yang memutuskan. Sampai dikonfirmasi, pembayaran tetap menunggu dan masih bisa selesai.',
        ),
        confirmLabel: t('Send request', 'Kirim permintaan'),
        cancelLabel: t('Keep payment', 'Tetap bayar'),
        destructive: true,
      );
      if (ok && sheet.mounted) {
        Navigator.pop(sheet);
        if (context.mounted) {
          _hostSays(
            context,
            'Request sent. Status: pending until the merchant confirms.',
            'Permintaan terkirim. Status: menunggu konfirmasi merchant.',
          );
        }
      }
    }

    await showPaymentSheet<void>(
      context: context,
      builder: (sheet) => PaymentSheet(
        header: PaymentSheetHeader(
          title: t('Pending payment', 'Pembayaran menunggu'),
          subtitle: 'att-7Q2-0091',
          onClose: () => Navigator.pop(sheet),
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const InfoRow(label: 'Total', value: AmountText(Money.idr(104000))),
            const SizedBox(height: 8),
            PaymentBanner(
              tone: StatusTone.info,
              title: t(
                'Closing this panel does not cancel the payment',
                'Menutup panel ini tidak membatalkan pembayaran',
              ),
            ),
          ],
        ),
        footer: PaymentButton(
          label: t('Request cancellation', 'Minta pembatalan'),
          variant: PaymentButtonVariant.secondary,
          // Not async on purpose: PaymentButton shows a spinner while a
          // returned Future runs, and asking a question is not host work.
          onPressed: () => unawaited(confirmCancel(sheet)),
        ),
      ),
    );
  }

  Future<void> _details(BuildContext context) {
    String t(String en, String id) => _t(context, en, id);
    return showPaymentSideSheet<void>(
      context: context,
      builder: (panel) => PaymentSheet(
        header: PaymentSheetHeader(
          title: t('Order details', 'Detail pesanan'),
          onClose: () => Navigator.pop(panel),
        ),
        body: Column(
          children: [
            const MerchantHeader(
              name: 'Ruang Bayar Akademi',
              orderReference: 'RB-2026-1030-118',
              verified: true,
            ),
            const SizedBox(height: 16),
            const InfoRow(
              label: 'Paket Belajar',
              value: AmountText(Money.idr(100000)),
            ),
            InfoRow(
              label: t('Service fee', 'Biaya layanan'),
              value: const AmountText(Money.idr(2500)),
            ),
            const Divider(),
            const InfoRow(
              label: 'Total',
              emphasis: true,
              value: AmountText(
                Money.idr(102500),
                variant: AmountTextVariant.display,
              ),
            ),
          ],
        ),
        footer: PaymentButton(
          label: t('Close', 'Tutup'),
          variant: PaymentButtonVariant.quiet,
          onPressed: () => Navigator.pop(panel),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String t(String en, String id) => _t(context, en, id);
    return _Entry(
      name: 'PaymentSheet · showPaymentSheet · showPaymentSideSheet',
      child: PaymentList(
        children: [
          PaymentListItem(
            icon: Icons.filter_list,
            title: t('Bottom sheet with form', 'Bottom sheet dengan form'),
            secondaryTitle: t(
              'Keyboard pushes the footer up',
              'Keyboard mendorong footer ke atas',
            ),
            onPressed: () => _filters(context),
          ),
          PaymentListItem(
            icon: Icons.format_list_numbered,
            title: t('Bounded contents sheet', 'Sheet daftar isi terbatas'),
            secondaryTitle: t(
              'Builds list rows as you scroll',
              'Memuat baris saat digulir',
            ),
            onPressed: () => _contents(context),
          ),
          PaymentListItem(
            icon: Icons.pending_outlined,
            title: t(
              'Close vs. cancel payment',
              'Tutup vs. batalkan pembayaran',
            ),
            secondaryTitle: t(
              'Destructive action behind confirmation',
              'Aksi destruktif dengan konfirmasi',
            ),
            onPressed: () => _pendingOptions(context),
          ),
          PaymentListItem(
            icon: Icons.vertical_split_outlined,
            title: t('Side panel', 'Panel samping'),
            secondaryTitle: t(
              'Slides from the end edge; Escape closes',
              'Muncul dari sisi kanan; Escape menutup',
            ),
            onPressed: () => _details(context),
          ),
        ],
      ),
    );
  }
}

// ── Video ───────────────────────────────────────────────────────────────────

class _VideoDemo extends StatefulWidget {
  const _VideoDemo();
  @override
  State<_VideoDemo> createState() => _VideoDemoState();
}

class _VideoDemoState extends State<_VideoDemo> {
  late final _playable = VideoPlayerAdapter.asset(
    'assets/video/ruang_bayar_demo.mp4',
  );
  late final _broken = VideoPlayerAdapter.asset('assets/video/missing.mp4');
  String _video = 'bundled';
  final _loading = _StalledVideo();

  @override
  void dispose() {
    _playable.dispose();
    _broken.dispose();
    _loading.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String t(String en, String id) => _t(context, en, id);
    return _Entry(
      name: 'PaymentVideoPlayer + video_player adapter',
      states: _StatePicker(
        values: const ['bundled', 'missing', 'loading'],
        selected: _video,
        onSelected: (v) => setState(() => _video = v),
        label: (v) => switch (v) {
          'missing' => t('Missing file', 'File hilang'),
          'loading' => t('Loading', 'Memuat'),
          _ => t('Bundled clip', 'Klip bawaan'),
        },
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PaymentVideoPlayer(
            key: ValueKey(_video),
            controller: switch (_video) {
              'missing' => _broken,
              'loading' => _loading,
              _ => _playable,
            },
            title: t(
              'How to pay with a virtual account (demo clip)',
              'Cara bayar virtual account (klip demo)',
            ),
          ),
          const SizedBox(height: 8),
          Text(
            t(
              'Real playback of an 8 s synthetic clip bundled with the example. No autoplay; it pauses when you switch tabs, leave the app or scroll it away with the section.',
              'Pemutaran nyata klip sintetis 8 detik yang dibundel. Tidak autoplay; berhenti saat pindah tab, keluar aplikasi, atau pindah bagian.',
            ),
            textScaler: devScaler(context),
            style: devMono(PaymentTheme.of(context).textSecondary),
          ),
        ],
      ),
    );
  }
}

// ── Promotions ──────────────────────────────────────────────────────────────

class _PromoDemo extends StatefulWidget {
  const _PromoDemo();
  @override
  State<_PromoDemo> createState() => _PromoDemoState();
}

class _PromoDemoState extends State<_PromoDemo> {
  PromoSlotState _slot = PromoSlotState.ready;
  bool _bannerDismissed = false;

  @override
  Widget build(BuildContext context) {
    String t(String en, String id) => _t(context, en, id);
    final sponsored = PromoContent(
      id: 'promo-1',
      kind: PromoKind.sponsored,
      advertiser: 'Bank Contoh',
      title: t('Cashback 10% on bill payments', 'Cashback 10% bayar tagihan'),
      message: t(
        'Pay electricity or water bills with Bank Contoh VA.',
        'Bayar listrik atau air dengan VA Bank Contoh.',
      ),
      terms: t(
        'Until 31 Dec 2026 · max Rp20,000',
        'Sampai 31 Des 2026 · maks Rp20.000',
      ),
      ctaLabel: t('See offer', 'Lihat penawaran'),
      icon: Icons.savings_outlined,
    );
    final own = PromoContent(
      id: 'promo-2',
      kind: PromoKind.promotion,
      title: t(
        'Invite a friend, both get Rp10,000',
        'Ajak teman, sama-sama dapat Rp10.000',
      ),
      ctaLabel: t('Invite', 'Ajak'),
      icon: Icons.card_giftcard,
    );
    void cta(PromoContent c) => _hostSays(
      context,
      'Host opens "${c.title}"',
      'Host membuka "${c.title}"',
    );
    return _Entry(
      name: 'PromoCard · PromoSlot',
      states: _StatePicker(
        values: PromoSlotState.values,
        selected: _slot,
        onSelected: (v) => setState(() => _slot = v),
        label: (v) => v.name,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PromoSlot(
            state: _slot,
            content: sponsored,
            collapseWhenEmpty: false,
            onAction: cta,
            onRetry: () => setState(() => _slot = PromoSlotState.ready),
            // "Why this?" needs more than one line, so it opens a sheet
            // with one primary Close, its completion action (D49, D54).
            onAbout: (c) => showPaymentSheet<void>(
              context: context,
              builder: (sheet) => PaymentSheet(
                header: PaymentSheetHeader(
                  title: t('Why you see this', 'Kenapa Anda melihat ini'),
                ),
                body: Text(
                  t(
                    'Bank Contoh paid for this placement. It is shown to everyone in the bill payment section and does not use your transaction data.',
                    'Bank Contoh membayar penempatan ini. Ditampilkan ke semua orang di bagian tagihan dan tidak memakai data transaksi Anda.',
                  ),
                ),
                footer: PaymentButton(
                  key: const Key('promo-about-close'),
                  label: t('Close', 'Tutup'),
                  onPressed: () => Navigator.pop(sheet),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (_bannerDismissed)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () => setState(() => _bannerDismissed = false),
                icon: const Icon(Icons.undo),
                label: Text(
                  t('Banner dismissed. Restore', 'Banner ditutup. Pulihkan'),
                ),
              ),
            )
          else
            PromoCard(
              content: own,
              layout: PromoLayout.banner,
              onAction: () => cta(own),
              onDismiss: () {
                setState(() => _bannerDismissed = true);
                showPaymentToast(
                  context,
                  message: t('Promo hidden', 'Promo disembunyikan'),
                  actionLabel: t('Undo', 'Urungkan'),
                  onAction: () => setState(() => _bannerDismissed = false),
                );
              },
            ),
        ],
      ),
    );
  }
}

// ── Payment extras ──────────────────────────────────────────────────────────

class _MerchantStepsDemo extends StatefulWidget {
  const _MerchantStepsDemo();
  @override
  State<_MerchantStepsDemo> createState() => _MerchantStepsDemoState();
}

class _MerchantStepsDemoState extends State<_MerchantStepsDemo> {
  int _step = 1;

  @override
  Widget build(BuildContext context) {
    String t(String en, String id) => _t(context, en, id);
    final steps = [
      t('Verify', 'Verifikasi'),
      'Checkout',
      t('Authorize', 'Otorisasi'),
      t('Done', 'Selesai'),
    ];
    return _Entry(
      name: 'MerchantHeader · PaymentStepIndicator',
      states: _StatePicker(
        values: const [0, 1, 2, 3],
        selected: _step,
        onSelected: (v) => setState(() => _step = v),
        label: (v) => steps[v],
      ),
      child: PaymentSection(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MerchantHeader(
              name: 'Ruang Bayar Akademi',
              category: t('Education', 'Pendidikan'),
              orderReference: 'RB-2026-1030-118',
              verified: true,
            ),
            const SizedBox(height: 16),
            PaymentStepIndicator(steps: steps, current: _step),
          ],
        ),
      ),
    );
  }
}

class _BalanceDemo extends StatefulWidget {
  const _BalanceDemo();
  @override
  State<_BalanceDemo> createState() => _BalanceDemoState();
}

class _BalanceDemoState extends State<_BalanceDemo> {
  BalanceState _state = BalanceState.insufficient;

  @override
  Widget build(BuildContext context) {
    String t(String en, String id) => _t(context, en, id);
    return _Entry(
      name: 'BalanceCard',
      states: _StatePicker(
        values: BalanceState.values,
        selected: _state,
        onSelected: (v) => setState(() => _state = v),
        label: (v) => v.name,
      ),
      child: BalanceCard(
        state: _state,
        balance: _state == BalanceState.insufficient
            ? const Money.idr(80000)
            : const Money.idr(350000),
        shortfall: const Money.idr(22500),
        limitUsed: const Money.idr(4600000),
        limitTotal: const Money.idr(5000000),
        action: TextButton(
          onPressed: () =>
              _hostSays(context, 'Host opens top up', 'Host membuka isi saldo'),
          style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
          child: Text(t('Top up', 'Isi saldo')),
        ),
      ),
    );
  }
}

class _PromoCodeDemo extends StatefulWidget {
  const _PromoCodeDemo();
  @override
  State<_PromoCodeDemo> createState() => _PromoCodeDemoState();
}

class _PromoCodeDemoState extends State<_PromoCodeDemo> {
  PromoCodeStatus _status = PromoCodeStatus.idle;
  String? _code;
  String? _message;

  /// Simulated host check: only HEMAT10 is valid.
  Future<void> _apply(String code) async {
    setState(() => _status = PromoCodeStatus.checking);
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    setState(() {
      _code = code;
      if (code == 'HEMAT10') {
        _status = PromoCodeStatus.applied;
        _message = null;
      } else {
        _status = PromoCodeStatus.rejected;
        _message = _t(
          context,
          'This code isn’t valid. Try HEMAT10.',
          'Kode ini tidak berlaku. Coba HEMAT10.',
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final applied = _status == PromoCodeStatus.applied;
    const discount = Money.idr(-10000);
    final quote = PaymentQuote(
      id: 'Q-PROMO',
      revision: applied ? 2 : 1,
      lines: [
        const QuoteLine(label: 'Paket Belajar', amount: Money.idr(100000)),
        QuoteLine(
          label: _t(context, 'Service fee', 'Biaya layanan'),
          amount: const Money.idr(2500),
          kind: QuoteLineKind.fee,
        ),
        if (applied)
          const QuoteLine(
            label: 'HEMAT10',
            amount: discount,
            kind: QuoteLineKind.discount,
          ),
      ],
      total: Money.idr(applied ? 92500 : 102500),
      expiresAt: _now.add(const Duration(minutes: 10)),
    );
    return _Entry(
      name: 'PromoCodeInput → host re-quote → PaymentSummary',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PromoCodeInput(
            status: _status,
            appliedCode: _code,
            discount: discount,
            message: _message,
            onApply: _apply,
            onRemove: () => setState(() => _status = PromoCodeStatus.idle),
          ),
          const SizedBox(height: 12),
          PaymentSummary(quote: quote),
        ],
      ),
    );
  }
}

class _ActionBarDemo extends StatefulWidget {
  const _ActionBarDemo();
  @override
  State<_ActionBarDemo> createState() => _ActionBarDemoState();
}

class _ActionBarDemoState extends State<_ActionBarDemo> {
  bool _updating = false;

  @override
  Widget build(BuildContext context) {
    final theme = PaymentTheme.of(context);
    String t(String en, String id) => _t(context, en, id);
    return _Entry(
      name: 'PaymentActionBar',
      states: _StatePicker(
        values: const [false, true],
        selected: _updating,
        onSelected: (v) => setState(() => _updating = v),
        label: (v) => v ? t('Re-quoting', 'Memperbarui') : t('Ready', 'Siap'),
      ),
      child: ClipRRect(
        borderRadius: theme.borderRadius,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: theme.outline),
            borderRadius: theme.borderRadius,
          ),
          child: PaymentActionBar(
            total: const Money.idr(102500),
            updating: _updating,
            action: PaymentButton(
              label: t('Review & pay', 'Tinjau & bayar'),
              onPressed: _updating
                  ? null
                  : () => _hostSays(
                      context,
                      'Host opens review',
                      'Host membuka tinjauan',
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Transaction history ─────────────────────────────────────────────────────

final _records = [
  TransactionRecord(
    id: 't1',
    title: 'Paket Belajar · 1 bulan',
    merchant: 'Ruang Bayar Akademi',
    amount: const Money.idr(102500),
    createdAt: _now.subtract(const Duration(minutes: 12)),
    status: null,
    methodLabel: 'Saldo Ruang Bayar',
    reference: 'att-mvux8evr-1',
  ),
  TransactionRecord(
    id: 't2',
    title: 'Token listrik 100.000',
    merchant: 'PLN Contoh',
    amount: const Money.idr(101500),
    createdAt: _now.subtract(const Duration(hours: 3)),
    status: PaymentStatus.pending,
    methodLabel: 'Virtual account Bank Contoh',
    reference: 'VA-88081234567890',
  ),
  TransactionRecord(
    id: 't3',
    title: 'Pulsa 50.000',
    merchant: 'Operator Contoh',
    amount: const Money.idr(51000),
    createdAt: _now.subtract(const Duration(days: 1)),
    status: PaymentStatus.succeeded,
    methodLabel: 'Saldo Ruang Bayar',
    reference: 'TRX-20261029-4410',
  ),
  TransactionRecord(
    id: 't4',
    title: 'Langganan kelas desain dengan nama paket yang sangat panjang',
    merchant: 'Ruang Bayar Akademi',
    amount: const Money.idr(250000),
    createdAt: _now.subtract(const Duration(days: 3)),
    status: PaymentStatus.succeeded,
    methodLabel: 'Saldo Ruang Bayar',
    reference: 'TRX-20261027-0042',
    refund: RefundInfo(
      status: RefundStatus.partial,
      amount: const Money.idr(100000),
      updatedAt: _now.subtract(const Duration(days: 1)),
    ),
  ),
  TransactionRecord(
    id: 't5',
    title: 'Air PDAM Oktober',
    merchant: 'PDAM Contoh',
    amount: const Money.idr(87300),
    createdAt: _now.subtract(const Duration(days: 6)),
    status: PaymentStatus.failed,
    methodLabel: 'Saldo Ruang Bayar',
    reference: 'TRX-20261024-7781',
  ),
  TransactionRecord(
    id: 't6',
    title: 'Paket data 10 GB',
    merchant: 'Operator Contoh',
    amount: const Money.idr(65000),
    createdAt: _now.subtract(const Duration(days: 9)),
    status: PaymentStatus.expired,
    methodLabel: 'Virtual account Bank Contoh',
  ),
];

enum _HistorySource { ready, loading, error, empty }

class _HistoryDemo extends StatefulWidget {
  const _HistoryDemo();
  @override
  State<_HistoryDemo> createState() => _HistoryDemoState();
}

class _HistoryDemoState extends State<_HistoryDemo> {
  _HistorySource _source = _HistorySource.ready;
  String _query = '';
  TransactionFilter _filter = TransactionFilter.all;

  Future<void> _open(TransactionRecord r) {
    String t(String en, String id) => _t(context, en, id);
    final wide = MediaQuery.sizeOf(context).width >= 720;
    final actions = <Widget>[
      if (r.status == null || !(r.status!.isTerminal))
        PaymentButton(
          label: t('Check status', 'Cek status'),
          onPressed: () => Future.delayed(const Duration(milliseconds: 600)),
        ),
      if (r.status == PaymentStatus.succeeded)
        PaymentButton(
          label: t('View receipt', 'Lihat struk'),
          variant: PaymentButtonVariant.secondary,
          onPressed: () =>
              _hostSays(context, 'Host opens receipt', 'Host membuka struk'),
        ),
    ];
    Widget sheet(BuildContext context) => PaymentSheet(
      header: PaymentSheetHeader(
        title: t('Transaction', 'Transaksi'),
        onClose: () => Navigator.pop(context),
      ),
      body: TransactionDetail(record: r, actions: actions),
    );
    return wide
        ? showPaymentSideSheet<void>(context: context, builder: sheet)
        : showPaymentSheet<void>(context: context, builder: sheet);
  }

  @override
  Widget build(BuildContext context) {
    final records = switch (_source) {
      _HistorySource.empty => const <TransactionRecord>[],
      _ => TransactionRecord.where(_records, query: _query, filter: _filter),
    };
    return _Entry(
      name: 'TransactionHistory · TransactionListItem · TransactionDetail',
      states: _StatePicker(
        values: _HistorySource.values,
        selected: _source,
        onSelected: (v) => setState(() => _source = v),
        label: (v) => v.name,
      ),
      child: TransactionHistory(
        records: records,
        query: _query,
        filter: _filter,
        loading: _source == _HistorySource.loading,
        error: _source == _HistorySource.error
            ? _t(
                context,
                'The server didn’t respond.',
                'Server tidak merespons.',
              )
            : null,
        onRetry: () => setState(() => _source = _HistorySource.ready),
        onQueryChanged: (q) => setState(() => _query = q),
        onFilterChanged: (f) => setState(() => _filter = f),
        onOpen: _open,
      ),
    );
  }
}

// ── Controls ────────────────────────────────────────────────────────────────

class _ButtonsDemo extends StatelessWidget {
  const _ButtonsDemo();
  @override
  Widget build(BuildContext context) {
    final theme = PaymentTheme.of(context);
    Widget caption(String label) => Text(
      label,
      textScaler: devScaler(context),
      style: devMono(theme.textSecondary),
    );
    return _Entry(
      name: 'PaymentButton · variants',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          caption(
            _t(
              context,
              'Documentation specimen: the one-primary rule is waived here.',
              'Spesimen dokumentasi: aturan satu aksi utama dikecualikan di sini.',
            ),
          ),
          for (final variant in PaymentButtonVariant.values) ...[
            caption(variant.name),
            Wrap(
              spacing: theme.spacing,
              runSpacing: theme.spacing,
              children: [
                PaymentButton(
                  label: variant == PaymentButtonVariant.destructive
                      ? _t(context, 'Remove card', 'Hapus kartu')
                      : _t(context, 'Save changes', 'Simpan perubahan'),
                  variant: variant,
                  width: PaymentWidth.hug,
                  icon: variant == PaymentButtonVariant.destructive
                      ? Icons.delete_outline
                      : null,
                  onPressed: () => _hostSays(
                    context,
                    'Changes saved (simulated)',
                    'Perubahan disimpan (simulasi)',
                  ),
                ),
                PaymentButton(
                  label: _t(context, 'Unavailable', 'Tidak tersedia'),
                  variant: variant,
                  width: PaymentWidth.hug,
                  onPressed: null,
                ),
              ],
            ),
          ],
          caption(_t(context, 'Busy', 'Memproses')),
          Wrap(
            spacing: theme.spacing,
            runSpacing: theme.spacing,
            children: [
              for (final variant in [
                PaymentButtonVariant.primary,
                PaymentButtonVariant.destructive,
              ])
                PaymentButton(
                  label: _t(context, 'Saving changes', 'Menyimpan perubahan'),
                  variant: variant,
                  width: PaymentWidth.hug,
                  busy: true,
                  onPressed: () {},
                ),
            ],
          ),
          caption(_t(context, 'Sizes', 'Ukuran')),
          for (final size in PaymentSize.values)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: PaymentButton(
                key: size == PaymentSize.medium
                    ? const ValueKey('button-specimen-focus')
                    : null,
                label: _t(context, 'Edit', 'Ubah'),
                size: size,
                width: PaymentWidth.hug,
                variant: PaymentButtonVariant.secondary,
                onPressed: () => _hostSays(
                  context,
                  'Host opens editor',
                  'Host membuka editor',
                ),
              ),
            ),
          Row(
            children: [
              Expanded(
                child: Text(
                  _t(context, 'Saved cards', 'Kartu tersimpan'),
                  style: PaymentType.of(context).heading,
                ),
              ),
              PaymentButton(
                label: _t(context, 'Add card', 'Tambah kartu'),
                size: PaymentSize.small,
                width: PaymentWidth.hug,
                variant: PaymentButtonVariant.secondary,
                onPressed: () => _hostSays(
                  context,
                  'Host opens card form',
                  'Host membuka formulir kartu',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ButtonCustomizationDemo extends StatelessWidget {
  const _ButtonCustomizationDemo();

  @override
  Widget build(BuildContext context) {
    final theme = PaymentTheme.of(context);
    final parent = Theme.of(context);
    String t(String en, String id) => _t(context, en, id);
    return _Entry(
      name: 'PaymentButton · customization · variants',
      child: Theme(
        data: parent.copyWith(
          extensions: [
            ...parent.extensions.values,
            PaymentButtonTheme(
              style: PaymentButtonStyle(
                borderRadius: BorderRadius.circular(
                  theme.space(PaymentSpace.major),
                ),
                textStyle: const TextStyle(fontWeight: FontWeight.w700),
              ),
              primary: PaymentButtonStyle(
                backgroundColor: theme.info.foreground,
                foregroundColor: theme.surface,
              ),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: theme.space(PaymentSpace.related),
          children: [
            Text(
              t(
                'Button-only theme: pill corners and stronger labels. Inputs keep their original theme.',
                'Tema khusus tombol: sudut pil dan label tebal. Tema input tetap.',
              ),
            ),
            PaymentButton(
              label: t('Save changes', 'Simpan perubahan'),
              icon: Icons.save_outlined,
              onPressed: () => _hostSays(
                context,
                'Changes saved (simulated)',
                'Perubahan disimpan (simulasi)',
              ),
            ),
            PaymentButton(
              label: t('Preview', 'Pratinjau'),
              variant: PaymentButtonVariant.secondary,
              onPressed: () => _hostSays(
                context,
                'Preview opened (simulated)',
                'Pratinjau dibuka (simulasi)',
              ),
            ),
            PaymentButton(
              label: t('Unavailable', 'Tidak tersedia'),
              onPressed: null,
            ),
            PaymentButton(
              label: t('Saving changes', 'Menyimpan perubahan'),
              busy: true,
              onPressed: () {},
            ),
            Text(
              t(
                'Instance override: this button keeps the family typography.',
                'Override satu tombol: tipografi keluarga tetap.',
              ),
            ),
            PaymentButton(
              label: t('Continue', 'Lanjutkan'),
              style: PaymentButtonStyle(
                backgroundColor: theme.textPrimary,
                foregroundColor: theme.surface,
                borderRadius: theme.controlBorderRadius,
              ),
              onPressed: () => _hostSays(
                context,
                'Continued (simulated)',
                'Dilanjutkan (simulasi)',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A named host preset: a host function, not kit API. It reads the current
/// theme, so light, dark and brand changes follow.
PaymentFieldTheme _softFields(BuildContext context) {
  final theme = PaymentTheme.of(context);
  return PaymentFieldTheme(
    fillColor: theme.surfaceMuted,
    borderRadius: BorderRadius.circular(theme.space(PaymentSpace.group)),
    textStyle: const TextStyle(fontWeight: FontWeight.w500),
  );
}

class _FieldCustomizationDemo extends StatefulWidget {
  const _FieldCustomizationDemo();
  @override
  State<_FieldCustomizationDemo> createState() =>
      _FieldCustomizationDemoState();
}

class _FieldCustomizationDemoState extends State<_FieldCustomizationDemo> {
  String occupation = 'employee';
  DateTime? birth = DateTime(1994, 8, 17);

  @override
  Widget build(BuildContext context) {
    final theme = PaymentTheme.of(context);
    final parent = Theme.of(context);
    String t(String en, String id) => _t(context, en, id);
    return _Entry(
      name: 'PaymentTextField · customization · variants',
      child: Theme(
        // Scoped feature theme: keep the parent's other extensions.
        data: parent.copyWith(
          extensions: [...parent.extensions.values, _softFields(context)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: theme.space(PaymentSpace.group),
          children: [
            Text(
              t(
                'Field-only theme: soft filled boxes with rounder corners. Buttons keep their own theme.',
                'Tema khusus kolom: kotak berisi warna lembut dengan sudut lebih bulat. Tombol tetap memakai temanya.',
              ),
            ),
            PaymentTextField(
              label: t('Full name', 'Nama lengkap'),
              initialValue: 'Rina Kartika',
            ),
            PaymentSelect<String>(
              label: t('Occupation', 'Pekerjaan'),
              options: [
                PaymentSelectOption(
                  value: 'employee',
                  label: t('Employee', 'Karyawan'),
                ),
                PaymentSelectOption(
                  value: 'student',
                  label: t('Student', 'Pelajar'),
                ),
              ],
              value: occupation,
              onChanged: (v) => setState(() => occupation = v),
            ),
            PaymentDateField(
              label: t('Date of birth', 'Tanggal lahir'),
              value: birth,
              onChanged: (v) => setState(() => birth = v),
              firstDate: DateTime(1900),
              lastDate: DateTime(2026, 12, 31),
            ),
            PaymentCurrencyField(
              currency: 'IDR',
              initialText: '250000',
              onChanged: (_) {},
            ),
            PaymentTextField(
              label: t('Email for receipt', 'Email untuk struk'),
              type: PaymentTextFieldType.email,
              errorText: t('Enter a valid email', 'Masukkan email yang valid'),
            ),
            PaymentTextField(
              label: t('Account number', 'Nomor rekening'),
              initialValue: '1234567890',
              enabled: false,
              description: t(
                'Disabled fields switch to the muted fill.',
                'Kolom nonaktif memakai isian redup.',
              ),
            ),
            PaymentButton(
              label: t('Save profile', 'Simpan profil'),
              onPressed: () => _hostSays(
                context,
                'Profile saved (simulated)',
                'Profil disimpan (simulasi)',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AmountTextVariantsDemo extends StatelessWidget {
  const _AmountTextVariantsDemo();
  @override
  Widget build(BuildContext context) {
    final theme = PaymentTheme.of(context);
    return _Entry(
      name: 'AmountText · variants',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final variant in AmountTextVariant.values)
            Padding(
              padding: EdgeInsets.symmetric(vertical: theme.spacing),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      variant.name,
                      textScaler: devScaler(context),
                      style: devMono(theme.textSecondary),
                    ),
                  ),
                  Flexible(
                    child: AmountText(
                      const Money.idr(102500),
                      variant: variant,
                    ),
                  ),
                ],
              ),
            ),
          InfoRow(
            label: _t(context, 'Total', 'Total'),
            emphasis: true,
            value: const AmountText(
              Money.idr(102500),
              variant: AmountTextVariant.total,
            ),
          ),
          InfoRow(
            label: _t(context, 'Price, 17/24', 'Harga, 17/24'),
            value: const AmountText(
              Money.idr(22000),
              style: TextStyle(fontSize: 17, height: 24 / 17),
            ),
          ),
          InfoRow(
            label: _t(context, 'Muted', 'Redup'),
            value: AmountText(
              const Money.idr(102500),
              style: TextStyle(color: theme.textSecondary),
            ),
          ),
          InfoRow(
            label: _t(context, 'Struck', 'Dicoret'),
            value: const AmountText(
              Money.idr(102500),
              style: TextStyle(decoration: TextDecoration.lineThrough),
            ),
          ),
        ],
      ),
    );
  }
}

class _StalledVideo extends PaymentVideoController {
  @override
  Future<void> initialize() async {
    value = const VideoPlaybackValue(phase: VideoPhase.loading);
  }

  @override
  Future<void> play() async {}
  @override
  Future<void> pause() async {}
  @override
  Future<void> seekTo(Duration position) async {}
  @override
  Future<void> setMuted(bool muted) async {}
  @override
  Future<void> retry() async {}
  @override
  Widget buildSurface(BuildContext context) => const SizedBox.shrink();
}
