"use client";

import { useState } from "react";

export default function Home() {
  const [amount, setAmount] = useState("5");
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState("");

  async function checkout() {
    setBusy(true); setError("");
    try {
      const response = await fetch("/api/checkout", {
        method: "POST", headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ amount: Number(amount) })
      });
      const data = await response.json();
      if (!response.ok) throw new Error(data.error || "Checkout could not be started.");
      window.location.assign(data.url);
    } catch (e) {
      setError(e instanceof Error ? e.message : "Something went wrong.");
      setBusy(false);
    }
  }

  return <main>
    <nav className="nav"><a className="brand" href="#">AEGIS<span>.</span></a><a href="#download">Downloads</a><a href="#mission">About</a></nav>
    <section className="hero">
      <div className="eyebrow"><i /> SECURITY TOOLKIT · EARLY ACCESS</div>
      <h1>Clarity in the face<br/>of <em>digital threats.</em></h1>
      <p className="lead">A practical security toolkit for inspecting devices, identifying suspicious files, and making safer response decisions.</p>
      <div className="actions"><a className="primary" href="#download">Explore downloads <span>↗</span></a><a className="secondary" href="#mission">How it works</a></div>
      <div className="hero-art"><div className="orbit orbit-a"/><div className="orbit orbit-b"/><div className="core"><div className="shield">A</div><small>AEGIS CORE</small><strong>PROTECTED</strong></div><div className="float-tag tag-one">● DEVICE INSPECTION</div><div className="float-tag tag-two">● THREAT INTELLIGENCE</div><div className="float-tag tag-three">● SAFE RESPONSE</div></div>
    </section>
    <section className="metrics"><div><strong>01</strong><span>Inspect with intent</span></div><div><strong>02</strong><span>Verify before action</span></div><div><strong>03</strong><span>Keep evidence clear</span></div></section>
    <section id="mission" className="content"><div className="section-label">01 / THE MISSION</div><h2>Security should be<br/><em>understandable.</em></h2><p>AEGIS is designed around a simple principle: detect carefully, explain clearly, and keep people in control. Findings should be verified before remediation, and evidence should remain available for review.</p><div className="feature-grid"><article><b>01</b><h3>Device inspection</h3><p>Review accessible files and device information through supported connection methods.</p></article><article><b>02</b><h3>Threat analysis</h3><p>Combine signatures, hashes, and rule-based checks to surface suspicious artifacts.</p></article><article><b>03</b><h3>Safer response</h3><p>Prioritize review and quarantine workflows over destructive automatic actions.</p></article></div></section>
    <section id="download" className="download"><div className="section-label">02 / GET AEGIS</div><h2>Choose your platform.</h2><p>Release packages will appear here once they are published by the maintainers.</p><div className="download-panel"><div className="download-icon">↓</div><div><h3>Downloads are being prepared</h3><p>Check back for verified release builds and SHA-256 checksums.</p></div><span className="status">COMING SOON</span></div></section>
    <section className="support"><div><div className="section-label">03 / SUPPORT DEVELOPMENT</div><h2>Pay what feels<br/><em>right to you.</em></h2><p>Support ongoing development with a one-time contribution. This sandbox checkout is for integration testing only.</p></div><div className="pay-card"><label htmlFor="amount">YOUR CONTRIBUTION (USD)</label><div className="amount"><span>$</span><input id="amount" type="number" min="1" step="0.01" value={amount} onChange={e=>setAmount(e.target.value)}/></div><div className="hint">Minimum contribution: $1.00</div><button onClick={checkout} disabled={busy || Number(amount)<1}>{busy ? "Opening checkout…" : "Continue to secure checkout ↗"}</button>{error && <p className="error">{error}</p>}<small>Payments are processed by Stripe in test mode. No real charge is made.</small></div></section>
    <footer><a className="brand" href="#">AEGIS<span>.</span></a><span>Build carefully. Defend responsibly.</span><span>© {new Date().getFullYear()} AEGIS</span></footer>
  </main>;
}