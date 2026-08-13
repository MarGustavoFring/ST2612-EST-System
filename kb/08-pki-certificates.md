# 08 — Public Key Infrastructure, Certificate Authorities, SSL/TLS
Source: Lecture 4 (Part 2), Practical 4 Part 2 + Optional Lab, Tutorial 4

## Why Certificates
- Windows Server enables secure data access based on **digital certificates**.
- **Certificates allow users or systems to prove to others that they are who they say they are.**
- Before using digital certificates you must **design a Public Key Infrastructure (PKI)**.

### The problem PKI solves
- To protect exchanged messages from **eavesdropping**, each party holds a **key pair**: the **private key is kept secret**, the **public key is shared with everyone**.
- Messages encrypted with the **public key** can only be decrypted by the corresponding **private key**.
- A message **digitally signed with the private key** can only be **verified by the corresponding public key**.
- **The problem:** *How can we obtain a genuine public key of a particular party before establishing a secure channel with them?*
- **The answer:** PKI — a trusted third party (**CA**) vouches for the binding between a public key and an identity by signing a certificate.

### Definition
**Public Key Infrastructure (PKI)** — a technology including a series of features relating to **authentication and encryption**, based on a **system of certificates**. Each certificate contains a **public key and the name of the subject**. Allows an organisation to **publish, use, renew, and/or revoke certificates and enroll clients**.

### Applications requiring certificates
- Digital signatures
- Secured e-mail (S/MIME)
- Secured HTTP communication (**HTTPS/SSL**)
- IP security (**IPsec**)
- Encrypted file system (**EFS**)

## Certificate Authority (CA) Roles and Hierarchies
- A **Certificate Authority (CA)** is an entity that **issues digital certificates to other parties**.
- The **Root CA** can issue certificates to **Subordinate / Intermediate / Issuing CAs**.
- **Issuing CAs** issue certificates to users or clients.

**Installation order: Root CA first → Intermediate CAs → Issuing CAs.**

| CA type | Description |
|---|---|
| **Root CA** | At the **top** of a certification hierarchy; **must be trusted unconditionally** by clients. Has a **self-signed certificate**. |
| **Intermediate CA** | Subordinate to a root CA |
| **Issuing CA** | Issues certificates to users and computers |

- An **Enterprise root CA** stores its information in **Active Directory** and the hosting server **must be joined to a domain**.
- **Storing the root CA offline is much more secure.**

### Enterprise CA vs Standalone CA
| | **Enterprise CA** | **Standalone CA** |
|---|---|---|
| AD integration | **Requires AD**; publishes to AD | Does **not** require AD |
| Certificate templates | **Yes** (only Enterprise Root/Subordinate CAs have templates) | **No** |
| Autoenrollment | **Yes** (via Group Policy) | **No** — requests are manual |
| Typical use | Serve the targeted Active Directory | Support any internal/external certificate enrolment; often the **offline root** |
| Approval | Usually automatic based on template permissions | Requests go to **Pending** for manual approval by default |

**Roles that can be chosen for CAs:**
- For a **Standalone CA**: Rudimentary CA · Intermediate CA
- For an **Enterprise CA**: Basic-security CA · Medium-security CA · High-security CA

### Trust Models
**1. Rooted Trust Model**
- The root CA has a **self-signed certificate**, and issues a certificate to all direct subordinate CAs.
- CAs can be **online or offline** — flexibility in deploying and managing PKI.
- Each CA serves a **single role** and is **not dependent on other CAs** → more **scalable and easier to administer** than other hierarchies.
- Possible to **add a new CA** to the hierarchy.
- Falls into two subcategories: **two-tier** and **three-tier** CA hierarchy.
- **Any CA in a rooted trust hierarchy is either a root or a subordinate but never both.**
- Each CA is responsible for **processing requests, issuing certificates, revoking certificates, and publishing CRLs**, and can be managed independently.

**2. Cross-Certification Model**
- **All CAs are self-signed**; trust relationships between CAs are based on **cross-certificates**.
- Certificates issued by one CA are trusted by computers belonging to another CA hierarchy (**cross-hierarchy trust**).
- **Cross-certificates do not need to be bidirectional.**
- **Advantages:** low cost, greater flexibility.
- **Disadvantages:** greater administrative overhead, **increased risk of unauthorised access to internal resources**.

**3. Hybrid Trust Model** — a mixture of the rooted and cross-certification models.

### Third-Party CAs
Useful when an organisation conducts most business with **external customers and clients**. Examples: **DigiCert, GlobalSign, GoDaddy** (also VeriSign, Thawte).
- **Advantages:** customers have **greater confidence** because they already trust the third-party CA; the organisation benefits from the third party's understanding of technical, legal and business issues with certificate use.
- **Disadvantages:** **high per-certificate cost**, **less flexibility** in managing certificates, **autoenrollment is not possible**.
- Windows systems already ship with a list of trusted commercial third-party CAs, viewable/configurable via the web browser (Internet Options → Content → Certificates → Trusted Root Certification Authorities).

> **Tutorial 4 Q2A — why keep the root CA offline?** The root's private key is the trust anchor for the whole hierarchy; if it is stolen the attacker can forge *any* certificate and the only remedy is rebuilding the entire PKI and redistributing the root to every client. Keeping the root **offline** (powered down / air-gapped, brought online only to sign subordinate CA certificates and CRLs) removes network attack surface entirely. The **subordinate issuing CA** handles day-to-day enrolment, and if *it* is compromised you simply revoke its certificate at the root and stand up a replacement — the root and all other branches remain trusted.

## Certificate Enrollment and Renewal Methods
**Selection depends on:** the types of certificates you intend to use, and the number and type of clients you enroll.

**Two types:**
- **Manual** — if **administrative approval is required**; most useful for issuing and renewing **computer and IPsec certificates**.
- **Automatic** — if **no approval is necessary**; can improve administrative control over certificates.

**Methods for automatic enrollment:**
- **Certificate autoenrollment and renewal** — based on a combination of **Group Policy settings and certificate templates**
- **Certificate Request Wizard** and **Certificate Renewal Wizard**
- **Web enrollment support pages** (`https://<CA-FQDN>/certsrv`)
- **Smart card enrollment station**

**Conditions for auto-enrolment:**
1. The client computer must be **integrated into Active Directory**.
2. Users require the **Read, Enroll, and Autoenroll** permissions on the template.
3. (Plus a GPO enabling *Certificate Services Client – Auto-Enrollment*.)

**Manual approval should be required for:**
- All certificates needed to perform **network administration or software development**
- All certificates issued to **joint venture partners**

**Enrolment flow:** Submit Request → Approve/Reject → Retrieval of the issued certificate.
**Renewal methods:** auto-renewal upon expiry · manual renewal before expiry.

## Certificate Templates
- Templates simplify requesting and issuing certificates. Each contains the **rules and settings**; can serve a single purpose or multiple purposes.
- **Available only on Enterprise Root and Subordinate CAs.**
- **Stored in Active Directory** and **available to every enterprise CA in the forest**.

**Certificate Templates MMC snap-in** lets administrators:
- Create additional templates by **duplicating and modifying** existing templates
- Modify template properties
- Configure policies applied to certificate **enrollment, issuance, and application**
- Allow the **autoenrollment** of certificates
- Configure **ACLs** on certificate templates

**Controlling issuance of certificate requests — three ways:**
1. Configuring **permissions on the template** from the **Security** tab
2. **Preventing the CA from issuing that certificate type by deleting the template** (from the CA's issued-templates list)
3. Configuring the **permissions on the CA**

Also: restrict permissions on CAs to prevent unauthorised access; configure the **DACL for each template**.

## Certificate Revocation
- All certificates have **specified lifetimes**, but sometimes a certificate must be **invalidated before the end of its lifetime**.
- **Reasons for revoking:** the certificate is **compromised**; **termination of the account** to whom the certificate was issued. (Also: key compromise, CA compromise, superseded, cessation of operation, affiliation changed.)
- Revoked certificates are published in the **Certificate Revocation List (CRL)**.
- **CRLs are valid only for a limited time** — PKI clients must retrieve a new CRL periodically.
- The **CRL location (CDP) must be defined along with the access path BEFORE deploying certificates.**

### OCSP (Online Certificate Status Protocol)
- Described in **RFC 6960** (proposed 2013). An Internet protocol for obtaining the **revocation status of an X.509 digital certificate**.
- **It complements — it does NOT replace — the operation of CRLs.**
- **OCSP Responder** — a server typically run by the certificate issuer, returning a **signed response** on the status of a particular issued certificate.
- **Possible responses:** **Good (Valid)**, **Revoked (Invalid)**, or **Unknown** — or **no response**, if the issuer does not implement the responder service.
- **Comparison to CRLs:**
  - **Less burden for clients** to maintain CRLs (network and storage).
  - **Easier to implement** than CRLs for up-to-date checking.
  - **OCSP uses non-encrypted messages, so it may be subject to interception.**
  - **OCSP is an optional component** for the cert server.

## SSL / TLS
- **Secure Sockets Layer (SSL)** — a **public key-based security protocol**. SSL has evolved into **Transport Layer Security (TLS)**.
- The SSL process uses **certificates for authentication** and **encryption for message integrity and confidentiality**.
- Requires installation of a **valid server certificate** to establish encrypted communications.
- Ways to obtain certificates: created using **Certificate Services**, or obtained from a **trusted third-party CA**.

**Problems SSL solves:**
- How to **authenticate the identity of the remote server** — e.g. hackers may set up a **phishing site** to mislead clients into submitting confidential information or paying for a non-existent service.
- How to ensure the transferred content is **not tampered with or intercepted** by unauthorised parties.

### HTTPS
- **HTTP over SSL** — encrypts **individual messages** in web communications rather than establishing a secure channel.
- Popular e-commerce technology, used for secure online shopping.
- **Communicates on port 443.** SSL-secured URLs begin with the **`https://`** prefix.

### IIS Authentication Methods and Security Levels (lecture 4 slide 38 table — memorise)
| Method | Security Level |
|---|---|
| Anonymous authentication | **None** |
| Basic authentication | **Low** |
| Forms authentication (IIS7 or later) | Low or Medium (with SSL) |
| Digest authentication | **Medium** |
| Advanced Digest authentication | Medium |
| **Certificate authentication** | **High** |
| **Integrated Windows authentication** | **High** |
| .NET Passport (IIS5/IIS6) | High |
| Windows Live ID (IIS7 or later) | High |

> **Basic Authentication sends the username and password over the network using Base64 encoding, which can be easily reversed** — only safe over SSL.
> **Windows Authentication is the best scheme in an intranet environment** where users have Windows domain accounts, especially when using **Kerberos**; **it does not pass the user's password across the network.**

### SSL performance and certificate content
- **Use SSL encryption only for sensitive information** — encrypted transmissions can significantly reduce transmission rates and server performance.
- **A server certificate contains:** the **organization name** affiliated with the server content, the **name of the organization that issued the certificate**, and a **public key** used to establish an encrypted connection.
- **A typical client certificate contains:** identity of the **user**, identity of the **certification authority**, a **public key** for establishing encrypted communications, and **validation information** such as an **expiration date and serial number**.
- To protect web content from unauthorised access you must either **use Basic, Digest, or Integrated Windows authentication in addition to requiring a client certificate**, or **create a Windows account mapping for client certificates**.

### General rules about web certificates
- Each Web site can have **only one server certificate** assigned to it
- **One certificate can be assigned to multiple Web sites**
- You can assign **multiple IP addresses per Web site**
- You can assign **multiple SSL ports per Web site**

### Self-Issued vs Publicly Issued
**Self-issued considerations:** Microsoft Certificate Services accommodates different certificate formats and provides auditing/logging of certificate-related activity; evaluate the **cost of each certificate**; keep the **learning curve** in mind; evaluate the **willingness of external vendors and clients to trust your organization** as a certificate supplier.
**Publicly issued considerations:** obtained from a mutually trusted third-party CA; **wait time of several days to several months**; must be **renewed on a regular basis**.

## Certificate Renewal
**Security and renewal requirements should be based on:**
- **Value of the network resources** protected by the CA trust chain
- **Degree to which you trust your certificate users**
- **Amount of administrative effort** you are willing to devote to certificate and CA renewal
- **Business value** of the certificate

**Key points:**
- All certificates have an **expiry date**; renew **before** expiry.
- **Certificate Renewal Operation** — create and sign a **new certificate containing the SAME public key**.
- **Key Renewal Operation** — the owner **generates a new key pair** and replaces the old public key while renewing the certificate.
- Eventually the **signer itself must update its key pair**; once the signer's key pair changes, a **new root CA certificate** must be generated.
- To keep PKI running smoothly you may see **multiple root CA certificates for the same CA organization co-existing** in the Trusted Root Certificate Authorities store.

## AD CS Deployment (Practical 4 Part 2)
**Role name: Active Directory Certificate Services (AD CS).**

**Role services to install (lab):** **Certification Authority**, **Certification Authority Web Enrollment**, **Online Responder**. (This pulls in **Web Server (IIS)**.) On the IIS role services page also enable **Basic Authentication** and **Centralized SSL Certificate Support**.

**Post-deployment configuration** — must be run with an account belonging to **both Domain Admins AND Enterprise Admins**:
- Setup Type → **Enterprise CA**
- CA Type → **Root CA**
- Private Key → **Create a new private key**
- Cryptography → defaults
- CA Name → defaults
- Then configure **Web Enrollment** (no options) and **Online Responder** (no options).

**Lab machine name:** `SMWCA`. Web enrolment URL: **`https://<FQDN of Root CA>/certsrv`**

### Setting up default Enterprise auto-enrollment (Lab 4-7)
DC → edit **Default Domain Policy** →
`Computer Configuration → Policies → Windows Settings → Security Settings → Public Key Policies → Automatic Certificate Request Settings`
→ right-click → **New → Automatic Certificate Request** → select the **Computer** template → Finish.

### Requesting an SSL certificate for IIS (Lab 4-8)
IIS Manager → select the **server** node → **Server Certificates** → Actions → **Create Domain Certificate…**
- **Common name MUST exactly match the web server's FQDN** (e.g. `smwca.kitty.org`).
- Next page: **Online Certification Authority** → Select your own CA → give a **Friendly name** (e.g. `certSrvSSL1`).
- Then **Bindings…** on the site → Add → type **https**, port **443**, choose the certificate.

### Installing the CA certificate chain on clients (Lab 4-9)
By default the Enterprise CA chain is **automatically deployed to all domain members via Active Directory**. Manual method (for non-domain machines):
1. Browse to `https://<Root CA FQDN>/certsrv`
2. Click **"Download a CA certificate, certificate chain or CRL"**
3. Check *Current [Root CA]* → **Download CA certificate chain** → save
4. **Do not open the file directly** — go to the download folder, right-click → **Install Certificate**
5. Certificate Import Wizard → **"Place all certificates in the following store"** → **Trusted Root Certification Authorities**
- Verify: Internet Options → **Content** → **Certificates** → **Trusted Root Certification Authorities** tab.

### Creating a custom certificate template (Lab 4-10)
MMC → add **Certificate Templates** snap-in → right-click **IPSec** → **Duplicate Template**
- Compatibility: **Server 2016** for both CA and recipient (for this lab)
- **General** tab: Template display name = `SMW IPSec`, Template name = `SMW IPSec Template`
- **Issuance Requirements** tab: ensure **"CA certificate manager approval" is NOT checked** (so auto-enrolment works)
- **Request Handling** tab: tick **"Allow private key to be exported"**
Then enable it: Server Manager → Tools → **Certification Authority** → expand the CA → right-click **Certificate Templates** → **New → Certificate Template to Issue** → select the new template.

### VPN certificate template variant (Practical 5 Part 2)
Duplicate **IPSec** template, then:
- **Request Handling**: allow private key to be exported
- **Extensions → Application Policies → Edit**: **remove "IP security IKE intermediate"**, **add "Server Authentication"**
- **Extensions → Key Usage**: ensure **Digital signature** is selected
- **Security** tab: include **Domain Computers** with **Read, Enroll and Auto-Enroll**
- **General**: name it `VPN`
Then issue it from the Certification Authority console.

### Fixing "Web Server template unavailable" (Optional Lab 4-11)
On the CA: **Certification Authority** console → right-click **Certificate Templates** → **Manage** → find **Web Server** → **Properties** → **Security** tab → **Add** → **Domain Computers** → allow **Read** and **Enroll**.

Then on the web server, MMC → **Certificates (Local Computer)** → Personal → All Tasks → **Request New Certificate** → **Web Server** template → click the "More information is required" link:
- **Subject name** entries (`<Type>=<Value>`): `Common name = server1.kitty.org`, `Organization = ST2612`, `Organizational Unit = Lab6`, `Locality = sg`, `State = sg`, `Country = SG`
- **Alternative name**: **`DNS = server1.kitty.org`**
> **Critical modern-browser fact:** since ~2017 browsers **require the SSL certificate to contain a Subject Alternative Name (SAN) DNS entry** holding the server's FQDN. A certificate with only a Common Name is flagged as invalid. This is exactly why the Lab 4-8 "Create Domain Certificate" produced a browser warning.

### Requiring SSL and Client Certificates (Optional Lab 4-13/4-14)
- IIS Manager → select the virtual directory → **SSL Settings** → tick **Require SSL** → Apply. HTTP access is then denied (**403.4 – SSL required**).
- To require **mutual (two-way) SSL**: SSL Settings → **Client certificates: Require**. You must also **disable Anonymous Authentication** and enable only **Windows Authentication**.
- The client user then needs a **User certificate** enrolled from the Root CA (easiest via MMC → Certificates (Current User) → Personal → Request New Certificate).

## Tutorial 4 Checklist Answers — required certificate fields
| Field | Impact if missing |
|---|---|
| **Serial number** | The issuer cannot uniquely identify the certificate, so **it can never be revoked** — CRLs list serial numbers. Also breaks OCSP lookups and audit trails. |
| **Subject** | No binding between the public key and an identity — you would not know **whose** key it is, defeating the purpose of a certificate and enabling impersonation. |
| **Public key** | The certificate carries nothing usable — no key exchange, no signature verification, no encryption. The certificate is meaningless. |
| **Digital signature** (of the issuer) | **Nothing proves the certificate is genuine** — anyone could forge one. This is the single field that makes the whole trust chain work. |
| **Expiry date** (validity period) | The certificate would be valid **forever**, so a compromised key stays trusted indefinitely; it also removes the natural forced key-rotation cycle and makes CRLs grow without bound. |

**What happens to an HTTPS site when its issuing CA server has an outage?**
Existing certificates keep working — the site itself stays up, because validation only needs the **cached chain**. The real impacts are: (1) **revocation checking fails** — clients cannot fetch a fresh **CRL** or reach the **OCSP responder**, so browsers either "soft-fail" (silently accept, a security risk) or hard-fail and block the site; (2) **no new enrolments or renewals** can be issued, so any certificate expiring during the outage cannot be replaced and *that* site will break; (3) auto-enrolment for domain machines stalls. Mitigations: **CRL/OCSP high availability**, longer CRL validity periods, an **OCSP responder array**, and keeping the root offline with online subordinates.

**From an end user's point of view, what decides which certificates to trust?**
Whether the certificate **chains up to a Certificate Authority already in their Trusted Root Certification Authorities store** — trust is delegated to the root, not evaluated per site. Secondary factors: the certificate is **within its validity period**, the **name matches the site being visited** (SAN), it is **not revoked**, and the **reputation/audit standing of the issuing CA** (browsers/OSes remove CAs that misbehave). In an enterprise, users implicitly trust whatever the domain pushes into that store via Group Policy.
