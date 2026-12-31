[Home](../../README.md) › [Tutorials](../README.md) › [Module 13](README.md) › **Lesson 06**

# Lesson 06: Capstone Lab — StoreKit 2 + Server Validation + Pinning (Partial Result)

## Objective

- Execute an end-to-end analysis against a modern architecture combining **StoreKit 2**, **TLS pinning** (`Alamofire`), **server-side JWS validation**, and **`AppAttest`**.
- Observe how client-side interception produces a **partial result** and identify the exact cryptographic boundary where local techniques stop.

## Prerequisites

- [Lesson 01: Gate Recon, Binary Layout, and Triage](01-recon-and-gate-taxonomy.md)
- [Lesson 05: StoreKit 2, SDKs, and Network Interception](05-storekit2-sdk-and-mitm-routes.md)

## Concept Explanation

In Lessons 02–04, pure client gates and StoreKit 1 local receipts yielded full offline unlocks. Modern applications combine four defenses:

1. TLS pinning (`Alamofire` / `SecTrustEvaluateWithError`) to block casual proxy inspection.
2. A server-side entitlement endpoint (`/v1/entitlements`) returning an Apple- or server-signed JWS (`x5c` certificate chain).
3. StoreKit 2 (`Transaction.currentEntitlements`) forwarded to the backend for verification.
4. `AppAttest` (`DeviceCheck.framework`) issuing nonce-bound hardware assertions on sensitive API calls.

This lab shows what happens when you neutralise pinning and rewrite the JWS payload, and why the outcome is partial by construction.

## Worked Example

### Phase 1: Recon

```bash
otool -L TargetApp.app/TargetApp | grep -E 'StoreKit|Alamofire|DeviceCheck|AppAttest'
strings -a TargetApp.app/TargetApp | grep -E 'jws|verify|/v1/entitlements'
```

Observed indicators:
- Linked frameworks: `StoreKit`, `Alamofire`, `DeviceCheck` (`AppAttest`).
- Endpoint string: `/v1/entitlements`, returning `{"jws":"eyJ..."}`.

### Phase 2: Pinning Neutralisation & JWS Inspection

1. Disable SSL pinning via `objection`:
   ```bash
   objection -g com.example.target explore
   # inside objection:
   ios sslpinning disable
   ```
2. Intercept `GET /v1/entitlements` in your proxy. The response body is:
   ```json
   {
     "jws": "eyJhbGciOiJFUzI1NiIsIng1YyI6WyJNSUlCLi4uIl19.eyJzdWIiOiJ1c2VyXzEyMyIsImVudGl0bGVtZW50IjoicHJvIiwiZXhwIjoxNzk4NzYxNjAwfQ.SIG_BYTES"
   }
   ```
3. Decode the payload segment:
   ```json
   {"sub":"user_123","entitlement":"pro","exp":1798761600}
   ```
4. Edit `exp` to `4102444800` (year 2100), re-encode Base64URL, and leave the signature segment unchanged (or stripped):
   ```text
   {"jws":"eyJ...(header).eyJ...(edited_payload).(original_sig)"}
   ```

### Phase 3: Execution Flow & Test Matrix

![StoreKit 2 + Server Validation (Partial Result)](../../diagrams/storekit2-partial-flow.png)

| Test Case | Expected Result | Observed Outcome |
| :--- | :--- | :--- |
| Launch with proxy active (rewrite enabled) | Pro UI unlocks | Pass (client decodes edited payload without checking `verify` failure) |
| Disable proxy and relaunch | Cached JWS re-verified | Fail (re-locks; edited signature rejected or original expired JWS restored) |
| Re-enable proxy | Pro UI unlocks again | Pass (while proxy remains active) |
| Backend `AppAttest` challenge on gated API | Server validates nonce + JWS | Fail (server rejects unauthenticated request) |

### Why It Ends Partial

The JWS verifier and signing key live on the server (and in Apple's root chain). Editing the payload invalidates the cryptographic signature; it only unlocks the UI temporarily because this client decoded the payload without enforcing `.verified`. Any server-side check or offline re-verification of the cached JWS immediately rejects the modification.

## Verify It Yourself

Decode a JWS payload locally with Python without altering its signature, to inspect its claims (`sub`, `exp`, `entitlement`):

```bash
python3 - <<'EOF'
import base64, json, sys
jws = "eyJhbGciOiJFUzI1NiJ9.eyJzdWIiOiJ1c2VyXzEyMyIsImVudGl0bGVtZW50IjoicHJvIiwiZXhwIjoxNzk4NzYxNjAwfQ.sig"
payload = jws.split(".")[1]
payload += "=" * (-len(payload) % 4)
print(json.loads(base64.urlsafe_b64decode(payload)))
EOF
```

## Exercise

During the lab above, the UI unlocked while the proxy was active, but re-locked immediately when the device went offline. Explain the two architectural checks that caused the re-lock, and state what artifact would be required to make the offline JWS pass `SecKeyVerifySignature` / `CryptoKit` verification.

<details>
<summary>Solution</summary>

1. **Why it re-locked:**
   - Offline, the app fell back to its **cached original JWS** (whose `exp` was in the past) or re-ran signature verification on the modified JWS and rejected it because the signature did not match the edited payload.
   - Any server-backed feature protected by `AppAttest` also rejected the client because the server holds the authoritative entitlement state and validates the hardware-signed nonce.
2. **Required artifact:** Producing a JWS that passes signature verification requires the **server's (or Apple's) private signing key**, which is never present on the client device.

</details>

## Troubleshooting

- **`objection` fails to disable pinning:** The app may use a custom C/BoringSSL `SSL_CTX` or check `NSPinnedDomains` before Frida attaches; verify with `otool -L` and `Info.plist`.
- **App crashes on launch with Frida:** Check for `PT_DENY_ATTACH` or `sysctl` `P_TRACED` anti-debugging (Lesson 07).

## Further Reading

- [Lesson 07: Limits & Server-Authoritative Design](07-limits-and-server-authoritative-design.md): examine server-side ledgers, `AppAttest` challenges, and RASP hardening.
- [Module 13 Overview](README.md): return to the module map and decision tree.
- [Runtime Instrumentation](../../docs/runtime-instrumentation.md): trace TLS pinning and `DeviceCheck` calls at runtime.
- [Glossary](../../docs/glossary.md): definitions for `JWS`, `App Attest`, and `RASP`.

---

← Previous: [Lesson 05: StoreKit 2 & SDKs](05-storekit2-sdk-and-mitm-routes.md) · [Module 13 Overview](README.md) · Next: [Lesson 07: Limits & Server Design](07-limits-and-server-authoritative-design.md) →
