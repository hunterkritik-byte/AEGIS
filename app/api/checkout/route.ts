import { NextResponse } from "next/server";
import Stripe from "stripe";

export const runtime = "nodejs";

export async function POST(request: Request) {
  const secret = process.env.STRIPE_SECRET_KEY;
  if (!secret) return NextResponse.json({ error: "Stripe test configuration is not set yet." }, { status: 503 });
  try {
    const body = await request.json();
    const amount = Number(body.amount);
    if (!Number.isFinite(amount) || amount < 1 || amount > 5000) {
      return NextResponse.json({ error: "Enter an amount between $1 and $5,000." }, { status: 400 });
    }
    const amountMinor = Math.round(amount * 100);
    const stripe = new Stripe(secret);
    const base = process.env.NEXT_PUBLIC_SITE_URL || new URL(request.url).origin;
    const session = await stripe.checkout.sessions.create({
      mode: "payment",
      line_items: [{
        quantity: 1,
        price_data: {
          currency: "usd",
          unit_amount: amountMinor,
          product_data: { name: "AEGIS development support", description: "One-time pay-what-you-want contribution" }
        }
      }],
      success_url: `${base}/?payment=success`,
      cancel_url: `${base}/?payment=cancelled`,
      metadata: { product: "aegis-support", amount_minor: String(amountMinor) }
    }, { idempotencyKey: crypto.randomUUID() });
    if (!session.url) throw new Error("Stripe did not return a checkout URL.");
    return NextResponse.json({ url: session.url });
  } catch (error) {
    return NextResponse.json({ error: error instanceof Error ? error.message : "Checkout failed." }, { status: 500 });
  }
}