# Marcbantu Coin provider payments

MBC is priced at **1 MBC = 1.00 TND**. Checkout and payout amounts are converted server-side using the TND-base `MBC_TND_FX_URL` feed (default: ExchangeRate-API Open Access). The daily quote and its timestamp are stored on each order; missing, malformed, or older-than-48-hour quotes fail closed. Amounts are rounded to the nearest provider minor unit.

## Provider scope

- **IntaSend checkout:** KES, USD, EUR, GBP, UGX, TZS, RWF. Hosted checkout.
- **Paystack checkout:** KES, USD, NGN, GHS, ZAR. Availability and minimums remain subject to the merchant account’s market.
- **IntaSend payouts:** Kenya KES / M-Pesa B2C; Uganda UGX, Tanzania TZS, and Rwanda RWF / cross-border mobile-money rails.
- **Paystack payouts:** Kenya KES and Ghana GHS mobile money. Only published mobile-money operators are accepted.

The UI reads the supported options from the authenticated `/api/coin/payment-options` endpoint. Provider options are marked unavailable until Worker secrets are configured.

## Worker setup

Set secrets with Wrangler; never put provider secrets in the Android app or repository:

```powershell
npx wrangler secret put INTASEND_PUBLISHABLE_KEY
npx wrangler secret put INTASEND_SECRET_KEY
npx wrangler secret put INTASEND_WEBHOOK_CHALLENGE
npx wrangler secret put PAYSTACK_SECRET_KEY
```

`INTASEND_ENVIRONMENT` selects `sandbox` (default) or `production`. `INTASEND_PAYOUT_AUTO_APPROVE` defaults to false; set it to `true` only for an IntaSend account/key authorized for automatic payout approval. Otherwise payout batches wait in IntaSend’s approval queue. `MBC_TND_FX_URL` is a non-secret override for the selected TND-base feed.

Configure provider callbacks:

- `POST https://api.marcbantuafrica.com/api/coin/webhooks/intasend`
- `POST https://api.marcbantuafrica.com/api/coin/webhooks/paystack`

Use the same random `INTASEND_WEBHOOK_CHALLENGE` value in the IntaSend dashboard. Paystack uses its signed raw-body webhook header.

## Settlement behavior

The Worker creates a durable payment order before contacting the provider. A hosted checkout redirect does not credit the wallet. IntaSend collection events are confirmed against its authenticated payment-status API; Paystack `charge.success` events require a valid HMAC and a successful server-side verification with matching amount, currency, and reference. The wallet ledger credits each provider reference at most once.

Cash-out MBC is reserved in the same D1 batch as its pending ledger transaction. The destination account is sent to the provider but is not stored; only a keyed fingerprint and last four digits are retained. The final webhook is verified with the provider before the cash-out is settled. A final provider failure atomically restores the MBC once; network-ambiguous submissions stay in processing for idempotent retry/reconciliation and are not refunded prematurely.

Run migration `031_coin_provider_payments.sql` before deploying these routes. Test against provider sandbox credentials and callback endpoints first. No production secrets or provider credentials are included in this repository.
