// @ts-check
import { defineConfig } from 'astro/config';
import starlight from '@astrojs/starlight';

const ogAlt =
  'Example checkout on an Android tablet: order summary led by the total Rp102,500, a service fee line, two payment methods and a Review payment button.';

export default defineConfig({
  site: 'https://rakit-ui.netlify.app',
  // Pages that moved or were split into the component catalog. Astro writes a
  // redirect page for each; public/_redirects makes them real 301s on Netlify.
  redirects: {
    '/components/expandable-section': '/components/accordion/',
    '/components/status-badge': '/components/badge/',
    '/components/notice-banner': '/components/banner/',
    '/components/action-menu': '/components/menu/',
    '/components/amount-input': '/components/currency-field/',
    '/components/action-tile': '/components/list/',
    '/components/checkout': '/patterns/checkout/',
    '/components/status-receipt': '/patterns/status-receipt/',
    '/components/history': '/patterns/history/',
    '/components/verification': '/patterns/verification/',
    '/components/kyc-capture': '/patterns/kyc-capture/',
    '/components/promotions': '/patterns/promotions/',
    '/components/capture-source-sheet': '/patterns/kyc-capture/',

    '/components/foundation': '/components/',
    '/components/interaction': '/components/',
    '/concepts/motion': '/foundations/motion/',
    '/concepts/localization': '/foundations/localization/',
  },
  integrations: [
    starlight({
      title: 'Rakit UI',
      description:
        'Composable Flutter UI for mobile product screens, with a dedicated Payments category for checkout, payment status, receipts and optional KYC.',
      social: [
        {
          icon: 'github',
          label: 'GitHub',
          href: 'https://github.com/naufaldi/flutter_ui_payment',
        },
      ],
      editLink: {
        baseUrl: 'https://github.com/naufaldi/flutter_ui_payment/edit/main/website/',
      },
      customCss: ['./src/styles/hairline.css'],
      // Starlight sets twitter:card to summary_large_image; give it a real,
      // landscape docs capture so shared links show a preview (#234). JPEG copy
      // of the tablet checkout capture (pnpm og:image), since some preview
      // crawlers skip WebP (#253).
      head: [
        ['og:image', 'https://rakit-ui.netlify.app/og-image.jpg'],
        ['og:image:type', 'image/jpeg'],
        ['og:image:width', '1280'],
        ['og:image:height', '776'],
        ['og:image:alt', ogAlt],
      ].map(([property, content]) => ({ tag: 'meta', attrs: { property, content } }))
        .concat([
          ['twitter:image', 'https://rakit-ui.netlify.app/og-image.jpg'],
          ['twitter:image:alt', ogAlt],
        ].map(([name, content]) => ({ tag: 'meta', attrs: { name, content } })))
        .concat([
          // Motion gate (D121): set before first paint, only when JavaScript runs
          // and reduced motion is off. motion.ts flags itself ready; if it never
          // loads, the gate is removed after 2.5 s so nothing stays hidden.
          {
            tag: 'script',
            content:
              "if(!matchMedia('(prefers-reduced-motion: reduce)').matches){var d=document.documentElement;d.dataset.fupMotion='';setTimeout(function(){window.__fupMotionReady||delete d.dataset.fupMotion},2500)}",
          },
        ]),
      components: {
        Hero: './src/components/Hero.astro',
        // Landing frame (D110): primary links in the header and phone menu,
        // and a site footer on the homepage only.
        Header: './src/components/Header.astro',
        Sidebar: './src/components/Sidebar.astro',
        Footer: './src/components/Footer.astro',
      },
      lastUpdated: false,
      pagination: true,
      expressiveCode: {
        themes: ['github-dark', 'github-light'],
        styleOverrides: {
          borderRadius: '6px',
          borderColor: 'var(--fup-rule)',
          frames: {
            shadowColor: 'transparent',
            editorActiveTabIndicatorTopColor: 'transparent',
          },
        },
      },
      sidebar: [
        {
          label: 'Start',
          items: [
            { label: 'Introduction', slug: 'start/introduction' },
            { label: 'Installation', slug: 'start/installation' },
            { label: 'Quick start', slug: 'start/quick-start' },
            { label: 'Existing app', slug: 'start/existing-app' },
            { label: 'Try it', slug: 'start/try-it' },
          ],
        },
        {
          label: 'Concepts',
          items: [
            { label: 'Host-owned decisions', slug: 'concepts/host-owned' },
            { label: 'Payment attempt and status', slug: 'concepts/payment-attempt' },
            { label: 'Theming', slug: 'concepts/theming' },
            { label: 'Accessibility', slug: 'concepts/accessibility' },
          ],
        },
        {
          label: 'Foundations',
          items: [
            { label: 'Color', slug: 'foundations/color' },
            { label: 'Typography', slug: 'foundations/typography' },
            { label: 'Spacing and radius', slug: 'foundations/spacing' },
            { label: 'Surfaces', slug: 'foundations/surfaces' },
            { label: 'Iconography', slug: 'foundations/iconography' },
            { label: 'Motion', slug: 'foundations/motion' },
            { label: 'Focus and press', slug: 'foundations/focus' },
            { label: 'Money and dates', slug: 'foundations/money' },
            { label: 'Localization', slug: 'foundations/localization' },
          ],
        },
        { label: 'Components', items: [
          { label: 'Overview', slug: 'components' },
          { label: 'Accordion', slug: 'components/accordion' },
          { label: 'Action bar', slug: 'components/action-bar' },
          { label: 'Amount choice', slug: 'components/amount-choice' },
          { label: 'Amount text', slug: 'components/amount-text' },
          { label: 'Badge', slug: 'components/badge' },
          { label: 'Banner', slug: 'components/banner' },
          { label: 'Bar chart', slug: 'components/bar-chart' },
          { label: 'Box', slug: 'components/box' },
          { label: 'Button', slug: 'components/button' },
          { label: 'Button group', slug: 'components/button-group' },
          { label: 'Category chips', slug: 'components/category-chips' },
          { label: 'Chart module', slug: 'components/chart-module' },
          { label: 'Checkbox', slug: 'components/checkbox' },
          { label: 'Chip', slug: 'components/chip' },
          { label: 'Code', slug: 'components/code' },
          { label: 'Context view', slug: 'components/context-view' },
          { label: 'Copy button', slug: 'components/copy-button' },
          { label: 'Countdown', slug: 'components/countdown' },
          { label: 'Currency field', slug: 'components/currency-field' },
          { label: 'Data table', slug: 'components/data-table' },
          { label: 'Date field', slug: 'components/date-field' },
          { label: 'Date range picker', slug: 'components/date-range-picker' },
          { label: 'Detail page', slug: 'components/detail-page' },
          { label: 'Detail page property list', slug: 'components/detail-page-property-list' },
          { label: 'Detail page table', slug: 'components/detail-page-table' },
          { label: 'Dialog', slug: 'components/dialog' },
          { label: 'Divider', slug: 'components/divider' },
          { label: 'Focus view', slug: 'components/focus-view' },
          { label: 'Form field group', slug: 'components/form-field-group' },
          { label: 'Full page view', slug: 'components/full-page-view' },
          { label: 'Icon', slug: 'components/icon' },
          { label: 'Icon button', slug: 'components/icon-button' },
          { label: 'Image', slug: 'components/image' },
          { label: 'Info row', slug: 'components/info-row' },
          { label: 'Inline', slug: 'components/inline' },
          { label: 'Line chart', slug: 'components/line-chart' },
          { label: 'Link', slug: 'components/link' },
          { label: 'List', slug: 'components/list' },
          { label: 'Loading skeleton', slug: 'components/loading-skeleton' },
          { label: 'Media (video)', slug: 'components/media' },
          { label: 'Menu', slug: 'components/menu' },
          { label: 'Meter chart', slug: 'components/meter-chart' },
          { label: 'Navigation shell', slug: 'components/navigation' },
          { label: 'Onboarding view', slug: 'components/onboarding-view' },
          { label: 'Overview page', slug: 'components/overview-page' },
          { label: 'Privacy mask', slug: 'components/privacy-mask' },
          { label: 'Product tile', slug: 'components/product-tile' },
          { label: 'Property list', slug: 'components/property-list' },
          { label: 'Quantity stepper', slug: 'components/quantity-stepper' },
          { label: 'Radio', slug: 'components/radio' },
          { label: 'Record card', slug: 'components/record-card' },
          { label: 'Search field', slug: 'components/search-field' },
          { label: 'Section', slug: 'components/section' },
          { label: 'Select', slug: 'components/select' },
          { label: 'Settings view', slug: 'components/settings-view' },
          { label: 'Sheet', slug: 'components/sheets' },
          { label: 'Sign-in view', slug: 'components/sign-in-view' },
          { label: 'Sparkline', slug: 'components/sparkline' },
          { label: 'Spinner', slug: 'components/spinner' },
          { label: 'State message', slug: 'components/state-message' },
          { label: 'Status header', slug: 'components/status-header' },
          { label: 'Step indicator', slug: 'components/step-indicator' },
          { label: 'Switch', slug: 'components/switch' },
          { label: 'Sync badge', slug: 'components/sync-badge' },
          { label: 'Table', slug: 'components/table' },
          { label: 'Tabs', slug: 'components/tabs' },
          { label: 'Task list', slug: 'components/task-list' },
          { label: 'Text area', slug: 'components/text-area' },
          { label: 'Text field', slug: 'components/text-field' },
          { label: 'Toast', slug: 'components/toast' },
          { label: 'Tooltip', slug: 'components/tooltip' },
        ] },
        { label: 'Blocks', items: [
          { label: 'Overview', slug: 'blocks' },
          { label: 'Authentication', items: [
            { label: 'Login', slug: 'blocks/login' },
            { label: 'Register', slug: 'blocks/register' },
          ] },
          { label: 'Collection', slug: 'blocks/collection' },
          { label: 'Search results', slug: 'blocks/search-results' },
          { label: 'Payments', items: [
            { label: 'Merchant overview', slug: 'blocks/merchant-overview' },
            { label: 'Checkout and recovery', slug: 'blocks/checkout-recovery' },
            { label: 'Transaction history', slug: 'blocks/transaction-history' },
            { label: 'Report a problem', slug: 'blocks/report-a-problem' },
            { label: 'KYC review and correction', slug: 'blocks/kyc-review' },
            { label: 'Manual VA transfer', slug: 'blocks/manual-transfer' },
            { label: 'QRIS checkout', slug: 'blocks/qris-checkout' },
            { label: 'Wallet handoff and return', slug: 'blocks/wallet-handoff' },
            { label: 'Method and quote changes', slug: 'blocks/method-quote' },
            { label: 'Payment and refund detail', slug: 'blocks/refund-detail' },
            { label: 'KYC onboarding and consent', slug: 'blocks/kyc-onboarding' },
            { label: 'KYC capture and upload', slug: 'blocks/kyc-capture' },
            { label: 'Payment preferences', slug: 'blocks/payment-preferences' },
          ] },
        ] },
        { label: 'Patterns', items: [
          { label: 'Checkout', slug: 'patterns/checkout' },
          { label: 'Status and receipt', slug: 'patterns/status-receipt' },
          { label: 'Transaction history', slug: 'patterns/history' },
          { label: 'Verification (KYC)', slug: 'patterns/verification' },
          { label: 'KYC capture', slug: 'patterns/kyc-capture' },
          { label: 'Promotions', slug: 'patterns/promotions' },
        ] },
        { label: 'Guides', items: [
          { label: 'Loading', slug: 'patterns/loading' },
          { label: 'Empty and error', slug: 'patterns/empty-and-error' },
          { label: 'Forms', slug: 'patterns/forms' },
          { label: 'Views and pages', slug: 'patterns/views-and-pages' },
          { label: 'Tables on phones', slug: 'patterns/tables-on-phones' },
          { label: 'Chart layout', slug: 'patterns/chart-layout' },
        ] },
        {
          label: 'Reference',
          items: [
            { label: 'Compatibility', slug: 'reference/compatibility' },
            { label: 'Changelog', slug: 'reference/changelog' },
            { label: 'License', slug: 'reference/license' },
            { label: 'Design decisions', slug: 'reference/design-decisions' },
            { label: 'Not in the kit', slug: 'reference/not-in-the-kit' },
          ],
        },
      ],
    }),
  ],
});
