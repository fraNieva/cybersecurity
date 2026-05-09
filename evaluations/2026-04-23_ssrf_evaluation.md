# SSRF Evaluation - 2026-04-23

## Topic: Server-Side Request Forgery (SSRF)

### Question 1: Trust Relationships
**Question:** Why do application servers often implicitly trust requests originating from `127.0.0.1` or `localhost`, and how does an attacker exploit this "trust" through SSRF?

**Student Answer:** Because they put a check in the front but not for internal services. It could be due to disaster recovery purposes. The attacker can modify the stockapi in order to access the admin panel and have access to the app. In this case, the service sees the request as valid as it comes from the server.

**Mentor Explanation:** 
Spot on. This is a "Perimeter Security" issue. Applications often trust the loopback interface (`127.0.0.1`) because they assume only a local administrator can access the server directly. Additionally, some administrative interfaces listen on different ports (like 8080) that are firewalled from the outside but open to internal traffic. By using SSRF, the attacker forces the server to act as a proxy, making the request appear "local" and bypassing these trust-based checks.

---

### Question 2: Access Control Bypass
**Question:** In the shopping application example, the `/admin` panel is normally restricted. Explain the mechanism by which SSRF allows an unauthenticated attacker to bypass these restrictions.

**Student Answer:** The method is intercepting an internal request, like the store one, and changing the api endpoint in the payload.

**Mentor Explanation:** 
Correct. The core mechanism is the "teleportation" of the request. While the "Front-end" has security guards (checking cookies, roles, etc.), the "Back-end" or internal components often have no guards because they trust the front-end to have already filtered the traffic. SSRF allows the attacker to jump directly into the back-end, completely avoiding the security components sitting at the perimeter.

---

### Question 3: Internal Network Reconnaissance
**Question:** If an attacker identifies an SSRF vulnerability that can reach the internal network (e.g., `192.168.0.x`), what is the general strategy for discovering other hidden back-end services?

**Student Answer:** The strategy is launching an attack passing for all the possibilities of the x (1 to 255) and when the attacker gets a 200 code status, it will be the hidden back-end service.

**Mentor Explanation:** 
Exactly right. This is known as **Host Discovery** or **Internal Port Scanning**. 
*   **Key Detail:** Don't ignore `403` or `401` codes—they also confirm a host exists.
*   **Refinement:** One should also scan common ports (80, 443, 8080) on discovered IPs to find various services.

---

### Question 4: Defense-in-Depth Failures
**Question:** How does implementing access control checks only in a component *in front* of the application server (like a WAF or Reverse Proxy) contribute to SSRF impact?

**Mentor Explanation:** 
If security checks (like "Is this user an admin?") are done by a separate piece of software that sits in front of the application, SSRF bypasses that software entirely. The server doesn't go back out through the "Front Door" (the Proxy) to talk to itself; it uses internal communication (loopback). The security component never even sees the malicious request to `/admin`.

---

### Question 5: Bypassing Port Restrictions
**Question:** If an administrative interface is listening on a non-standard port (e.g., `:8080`) and is blocked by an external firewall, how can SSRF be used to interact with it?

**Student Answer:** With SSRF you can enter by the public endpoint and after discovering the internal network you can try different ports.

**Mentor Explanation:** 
Correct. Firewalls are usually configured to block **external** traffic to sensitive ports. However, they often allow **internal** traffic (traffic from the server to itself) to move freely. By submitting a request to a public endpoint (port 80) and telling it to fetch `http://localhost:8080`, you use the server as a "bridge" to cross the firewall boundary.
