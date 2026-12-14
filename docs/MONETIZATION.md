# Monetization — approved principles

## Business goal

Build sustainable Google Play revenue without paid development engines, assets, APIs, backends or subscriptions. Google Play Console registration is the only planned mandatory cost.

## Approved monetization

- Rewarded advertisements are optional.
- Purchases are optional.
- No forced advertisements.
- No pay-to-win advantages.
- Offline-first play remains a core requirement.

## Phase 1 implementation boundary

No ad SDK, billing SDK, provider, backend, analytics service or paid integration is included. The repository contains only service interfaces and Null development/offline adapters. They do not display ads, initiate purchases or grant rewards.

## Future compliance

Before implementation, the research lead must define ad placements, reward eligibility, purchase catalogue, entitlement behavior, refund/revocation handling, child-safety approach, privacy disclosures, consent requirements, data retention and offline purchase behavior. Google Play Billing Library 8 or later is required for new app/update submissions as of the 31 August 2026 v7 deadline; re-check the current policy before Phase 10.

## Design guardrails

- Never gate essential progress behind payment.
- Do not sell competitive power or create pay-to-win progression.
- Clearly distinguish rewarded ads from ordinary gameplay.
- Make purchase confirmation and entitlement restoration understandable.
- Do not introduce any paid service without stopping for owner review and documenting a free alternative.

Detailed economy rates and revenue projections are TO BE DEFINED by the research lead. No market-size or revenue claims are assumed here.
