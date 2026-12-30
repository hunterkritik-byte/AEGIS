"use client";

import { FormEvent, useState } from "react";

const features = [
  { number: "01", title: "Device visibility", text: "Review information and files that a connected device explicitly makes accessible. No hidden-access promises." },
  { number: "02", title: "Evidence-led analysis", text: "Use hashes, signatures, and detection rules to explain why an item deserves a closer look." },
  { number: "03", title: "Human-led response", text: "Review findings before taking action. Preserve evidence and avoid destructive automatic cleanup." }
];

const steps = [
  { number: "01", title: "Connect", text: "Choose a supported device and connection method." },
  { number: "02", title: "Inspect", text: "Review accessible files and run supported checks." },
  { number: "03", title: "Understand", text: "Read clear findings, context, and evidence." },
  { number: "04", title: "Decide", text: "Choose the next step yourself. No silent destructive actions." }
];

const faqs = [
  { q: "Is AEGIS ready to download?", a: "Not yet. Public release packages have not been published. The download area will be enabled only after maintainers publish verified builds and SHA-256 checksums." },
  { q: "Can AEGIS inspect every phone or file?", a: "No. Access depends on the device, operating system, connection method, permissions, and what the device exposes. USB connection alone does not unlock protected data." },
  { q: "Does AEGIS automatically delete threats?", a: "The product is being designed around review-first response. A detection should be explained and verified before any remediation is considered." },
  { q: "Are payments live?", a: "No. The connected Stripe integration is currently configured for testing. Do not treat the contribution form as a live payment service." }
];

export default function Home() {
  const [amount, setAmount] = useState("5");
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState("");
  const [notice, setNotice] = useState("");

  async function checkout(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setBusy(true);
    setError("");
    setNotice("");
    try {
      const response = await fetch("/api/checkout", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ amount: Number(amount) })
      });
      const data = await response.json();
      if (!response.ok) throw new Error(data.error || "Checkout is not available yet.");
      if (!data.url) throw new Error("The checkout service did not return a destination.");
      window.location.assign(data.url);
    } catch (e) {
      setError(e instanceof Error ? e.message : "Something went wrong. Please try again later.");
      setBusy(false);
    }
  }

  return (
    <main>
      <a className="skip-link" href="#main-content">Skip to content</a>
      <header className="site-header">
        <nav className="nav shell" aria-label="Main navigation">
          <a className="brand" href="#top" aria-label="AEGIS home"><span className="brand-mark">A</span><span>AEGIS<span className="brand-dot">.</span></span></a>
          <div className="nav-links">
            <a href="#platform">Platform</a><a href="#how-it-works">How it works</a><a href="#downloads">Downloads</a><a href="#faq">FAQ</a>
          </div>
          <a className="nav-cta" href="#downloads">Explore AEGIS <span aria-hidden="true">↗</span></a>
          <details className="mobile-nav">
            <summary aria-label="Open navigation menu"><span></span><span></span><span></span></summary>
            <div className="mobile-menu"><a href="#platform">Platform</a><a href="#how-it-works">How it works</a><a href="#downloads">Downloads</a><a href="#faq">FAQ</a></div>
          </details>
        </nav>
      </header>

      <section className="hero shell" id="top" aria-labelledby="hero-title">
        <div className="hero-copy">
          <div className="eyebrow"><span className="pulse-dot"></span> A PRACTICAL SECURITY TOOLKIT</div>
          <h1 id="hero-title">See the signal.<br /><em>Stay in control.</em></h1>
          <p className="hero-lead">AEGIS brings device inspection, threat analysis, and safer response workflows into one considered security experience.</p>
          <div className="hero-actions"><a className="button button-primary" href="#platform">Discover the platform <span aria-hidden="true">↗</span></a><a className="text-link" href="#how-it-works">See how it works <span aria-hidden="true">↓</span></a></div>
          <div className="hero-note"><span className="note-icon">✓</span> Review-first by design <span className="note-divider"></span> Evidence over guesswork</div>
        </div>
        <div className="hero-visual" aria-label="Abstract AEGIS security interface illustration">
          <div className="visual-glow"></div><div className="visual-ring ring-outer"></div><div className="visual-ring ring-inner"></div>
          <div className="visual-card">
            <div className="visual-card-top"><span className="tiny-label">AEGIS / SYSTEM OVERVIEW</span><span className="live-indicator">CONCEPT</span></div>
            <div className="visual-emblem"><div className="emblem-inner">A</div></div>
            <div className="visual-status"><span>SECURITY WORKSPACE</span><strong>Clarity by design</strong></div>
            <div className="visual-bars"><i></i><i></i><i></i><i></i><i></i><i></i><i></i><i></i><i></i><i></i><i></i><i></i></div>
            <div className="visual-card-bottom"><span>INSPECT</span><span>·</span><span>ANALYZE</span><span>·</span><span>REVIEW</span></div>
          </div>
          <div className="float-chip chip-top"><span className="chip-symbol">⌁</span><span><b>Device insight</b><small>Accessible data only</small></span></div>
          <div className="float-chip chip-bottom"><span className="chip-symbol">◎</span><span><b>Human approval</b><small>Before remediation</small></span></div>
        </div>
      </section>

      <section className="principles" aria-label="AEGIS principles"><div className="shell principles-inner"><div><span>01</span><p>Inspect with intent</p></div><div><span>02</span><p>Verify before action</p></div><div><span>03</span><p>Keep evidence clear</p></div><div><span>04</span><p>People stay in control</p></div></div></section>

      <section className="section shell" id="platform">
        <div className="section-heading"><div><div className="eyebrow">01 / THE PLATFORM</div><h2>Security that makes<br /><em>sense of the details.</em></h2></div><p className="section-intro">A thoughtful foundation for understanding what is happening across the devices and files you are authorized to inspect.</p></div>
        <div className="feature-grid">{features.map((feature) => <article className="feature-card" key={feature.number}><span className="feature-number">{feature.number}</span><div className="feature-icon" aria-hidden="true">{feature.number === "01" ? "⌘" : feature.number === "02" ? "⌕" : "↗"}</div><h3>{feature.title}</h3><p>{feature.text}</p><span className="feature-line"></span></article>)}</div>
      </section>

      <section className="workflow-section" id="how-it-works"><div className="shell section"><div className="eyebrow">02 / A CLEARER WORKFLOW</div><div className="workflow-heading"><h2>From connection<br />to <em>confident decisions.</em></h2><p>Security tools should explain their work. AEGIS is being built around a transparent sequence that keeps people involved at every step.</p></div><div className="steps">{steps.map((step, index) => <article className="step" key={step.number}><div className="step-top"><span>{step.number}</span>{index < steps.length - 1 && <i aria-hidden="true"></i>}</div><h3>{step.title}</h3><p>{step.text}</p></article>)}</div></div></section>

      <section className="section shell platform-section">
        <div className="eyebrow">03 / BUILT WITH LIMITS IN MIND</div><div className="platform-grid"><div><h2>Honest about<br /><em>what is accessible.</em></h2><p>Different operating systems expose different information. AEGIS will only report on data and actions available through the permissions and connection methods in use.</p><a className="text-link" href="https://github.com/hunterkritik-byte/AEGIS" target="_blank" rel="noreferrer">Explore the source repository <span aria-hidden="true">↗</span></a></div><div className="platform-list"><div><span className="platform-icon">W</span><div><b>Windows</b><small>Planned workstation support</small></div><span className="platform-state">IN DEVELOPMENT</span></div><div><span className="platform-icon">A</span><div><b>Android</b><small>USB inspection within granted access</small></div><span className="platform-state">PLANNED</span></div><div><span className="platform-icon">L</span><div><b>Linux & macOS</b><small>Future platform support</small></div><span className="platform-state">ROADMAP</span></div></div></div>
      </section>

      <section className="download-section" id="downloads"><div className="shell section"><div className="download-top"><div><div className="eyebrow">04 / DOWNLOADS</div><h2>Your next step<br /><em>starts here.</em></h2></div><p>We will publish installers only after a release has been built, checked, and accompanied by integrity information.</p></div><div className="release-card"><div className="release-icon" aria-hidden="true">↓</div><div className="release-copy"><span className="release-kicker">PUBLIC RELEASES</span><h3>No public build yet</h3><p>Verified installers and SHA-256 checksums will appear here when the first release is ready.</p></div><span className="release-badge">IN PREPARATION</span></div><div className="release-foot"><span>Until then, follow development on GitHub.</span><a href="https://github.com/hunterkritik-byte/AEGIS" target="_blank" rel="noreferrer">View repository ↗</a></div></div></section>

      <section className="section shell faq-section" id="faq"><div className="eyebrow">05 / QUESTIONS</div><div className="faq-layout"><h2>Good questions.<br /><em>Clear answers.</em></h2><div className="faq-list">{faqs.map((item) => <details className="faq-item" key={item.q}><summary>{item.q}<span aria-hidden="true">+</span></summary><p>{item.a}</p></details>)}</div></div></section>

      <section className="support-section"><div className="shell support-inner"><div><div className="eyebrow">06 / SUPPORT DEVELOPMENT</div><h2>Help build a more<br /><em>thoughtful defense.</em></h2><p>AEGIS is an evolving project. The contribution experience is shown for integration testing only and is not accepting live payments.</p></div><form className="support-card" onSubmit={checkout}><label htmlFor="amount">TEST CONTRIBUTION · USD</label><div className="amount-field"><span aria-hidden="true">$</span><input id="amount" type="number" inputMode="decimal" min="1" max="5000" step="0.01" value={amount} onChange={(event) => setAmount(event.target.value)} aria-describedby="amount-help" /></div><p className="amount-help" id="amount-help">Test mode only · Minimum $1 · Maximum $5,000</p><button className="button button-primary support-button" type="submit" disabled={busy || !Number.isFinite(Number(amount)) || Number(amount) < 1 || Number(amount) > 5000}>{busy ? "Preparing test checkout…" : "Continue to test checkout ↗"}</button>{error && <p className="form-error" role="alert">{error}</p>}{notice && <p role="status">{notice}</p>}<p className="test-note">No live charges are enabled. Stripe is connected in test mode.</p></form></div></section>

      <footer className="site-footer"><div className="shell footer-main"><a className="brand" href="#top"><span className="brand-mark">A</span><span>AEGIS<span className="brand-dot">.</span></span></a><p>Build carefully. Defend responsibly.</p><div className="footer-links"><a href="#platform">Platform</a><a href="#downloads">Downloads</a><a href="#faq">FAQ</a><a href="https://github.com/hunterkritik-byte/AEGIS" target="_blank" rel="noreferrer">GitHub ↗</a></div></div><div className="shell footer-bottom"><span>© {new Date().getFullYear()} AEGIS Project</span><span>Independent security tooling · Early development</span></div></footer>
    </main>
  );
}
