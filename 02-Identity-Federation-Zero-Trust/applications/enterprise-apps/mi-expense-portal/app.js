require("dotenv").config();

const fs = require("fs");
const express = require("express");
const session = require("express-session");
const passport = require("passport");
const axios = require("axios");
const path = require("path");
const { getCurrentIdentity } = require("./middleware/currentIdentity");
// const scimServiceProviderConfigRoutes =
//     require("./scim/serviceProviderConfig");

//authentication routes
const authRoutes = require("./routes/auth");
//graph routes
const graphRoutes = require("./routes/graph");
//authorization routes
const authorizationRoutes = require("./routes/authorization");
//saml federation routes
const samlRoutes = require("./routes/saml");
//scim routes
const scimUsersRoutes = require("./scim/users");
//scim groups routes
const scimGroupsRoutes = require("./scim/groups");
//scim auhentication routes
const scimAuth = require("./middleware/scimAuth");
//scim service provider config routes
const scimServiceProviderConfigRoutes =
    require("./scim/serviceProviderConfig");

const app = express();

const roleMappingPath = path.join(__dirname, "config", "roleMapping.json");
const roleMapping = JSON.parse(fs.readFileSync(roleMappingPath, "utf8"));

const getProviderState = (providerId) => {
    const providerConfig = roleMapping?.providers?.[providerId];
    if (!providerConfig) {
        return "UNAVAILABLE";
    }

    if (providerConfig.mode === "trusted-saml-groups" || providerConfig.mode === "trusted-saml-roles") {
        return "ROLE MAPPING ENABLED";
    }

    return "MAPPING REQUIRED";
};

app.set("trust proxy", 1);

const PORT = process.env.PORT || 3000;

app.use(express.static(path.join(__dirname, "public")));

app.use(express.urlencoded({ extended: true }));
app.use(express.json({
    type: ["application/json", "application/scim+json"]
}));

app.use(
    session({
        secret: process.env.SESSION_SECRET,
        resave: false,
        saveUninitialized: false
    })
);

app.use(passport.initialize());
app.use(passport.session());


/*
 * Authentication routes
 */
app.use("/auth", authRoutes);
/*
*SAML federation routes
*/
app.use("/auth/saml", samlRoutes);

app.use("/graph", graphRoutes);
app.use("/authorization", authorizationRoutes);


//mounted secured SCIM endpoints
app.use("/scim/v2", scimAuth);
app.use("/scim/v2", scimUsersRoutes);
app.use("/scim/v2", scimGroupsRoutes);
app.use("/scim/v2", scimServiceProviderConfigRoutes);



function escapeHtml(value) {
    return String(value ?? "")
        .replace(/&/g, "&amp;")
        .replace(/</g, "&lt;")
        .replace(/>/g, "&gt;")
        .replace(/"/g, "&quot;")
        .replace(/'/g, "&#039;");
}

const providerDetails = {
    "entra-oidc": {
        name: "Microsoft Entra ID",
        protocol: "OAuth 2.0 / OpenID Connect",
        policy: "Trusted token roles",
        status: "Role authorization enabled"
    },
    "entra-saml": {
        name: "Microsoft Entra ID",
        protocol: "SAML 2.0",
        policy: "Deny until mapped",
        status: "Authentication configured"
    },
    "okta-saml": {
        name: "Okta",
        protocol: "SAML 2.0",
        policy: "Trusted group mapping",
        status: "Role mapping enabled"
    }
};

const accessChecks = [
    ["Employee", "/authorization/employee"],
    ["Manager", "/authorization/manager"],
    ["Finance", "/authorization/finance"],
    ["Admin", "/authorization/admin"]
];

/*
 * Home page
 */
app.get("/", (req, res) => {
    const identity = getCurrentIdentity(req);
    const activeProvider = identity && providerDetails[identity.provider];
    const displayName = escapeHtml(identity?.displayName || identity?.username || "Signed-in user");
    const username = escapeHtml(identity?.username || "Not provided by identity provider");
    const roles = identity?.roles || [];
    const roleBadges = roles.length
        ? roles.map(role => `<span class="role-chip">${escapeHtml(role)}</span>`).join("")
        : '<span class="role-chip role-chip--muted">No application roles mapped</span>';
    const statusMarkup = activeProvider
        ? `<div class="session-banner" role="status">
                <span class="status-indicator status-indicator--live"></span>
                <div><strong>Authenticated with ${escapeHtml(activeProvider.name)}</strong><span>${escapeHtml(activeProvider.protocol)} session</span></div>
                <a class="text-link" href="/auth/logout">Sign out</a>
            </div>
            <section class="identity-summary" aria-labelledby="identity-heading">
                <div class="section-kicker">CURRENT SESSION</div>
                <h2 id="identity-heading">${displayName}</h2>
                <p>${username}</p>
                <div class="identity-meta"><span>Provider <strong>${escapeHtml(activeProvider.name)}</strong></span><span>Authorization <strong>${escapeHtml(activeProvider.policy)}</strong></span></div>
                <div class="role-list" aria-label="Application roles">${roleBadges}</div>
            </section>`
        : `<div class="session-banner session-banner--quiet" role="status">
                <span class="status-indicator"></span>
                <div><strong>No active session</strong><span>Choose an identity provider to continue</span></div>
            </div>
            <section class="identity-summary identity-summary--empty" aria-labelledby="identity-heading">
                <div class="section-kicker">ACCESS WORKSPACE</div>
                <h2 id="identity-heading">One portal. Multiple identity paths.</h2>
                <p>Authenticate with a configured provider. The portal evaluates application roles separately from sign-in.</p>
                <div class="identity-meta"><span>Application <strong>MI Expense Portal</strong></span><span>Access model <strong>Role-based</strong></span></div>
            </section>`;

    const providerCards = [
        {
            id: "entra",
            mark: "E",
            name: "Microsoft Entra ID",
            protocol: "OAuth 2.0 · OpenID Connect",
            description: "Authorization Code flow with application roles from the ID token.",
            href: "/auth/login",
            action: "Continue with Entra ID",
            state: "OIDC · ROLE AUTHORIZATION",
            style: "provider-card--entra"
        },
        {
            id: "okta",
            mark: "O",
            name: "Okta",
            protocol: "SAML 2.0 federation",
            description: "Independent IdP sign-in; application role mapping is evaluated from Okta group claims.",
            href: "/auth/saml/okta/login",
            action: "Continue with Okta",
            state: getProviderState("okta-saml"),
            style: "provider-card--okta"
        }
    ].map(provider => `<article class="provider-card ${provider.style}">
            <div class="provider-card__top"><span class="provider-mark provider-mark--${provider.id}" aria-hidden="true">${provider.mark}</span><span class="provider-state">${provider.state}</span></div>
            <h3>${provider.name}</h3>
            <div class="provider-protocol">${provider.protocol}</div>
            <p>${provider.description}</p>
            <a class="provider-action" href="${provider.href}">${provider.action}<span aria-hidden="true">&#8594;</span></a>
        </article>`).join("");

    const accessMarkup = accessChecks.map(([role, endpoint]) => {
        const granted = roles.includes(role);
        return `<a class="access-row" href="${endpoint}">
            <span class="access-role"><span class="access-role__dot${granted ? " access-role__dot--granted" : ""}"></span>${role}</span>
            <span class="access-result${granted ? " access-result--granted" : ""}">${granted ? "Assigned" : "Test access"}</span>
            <span class="access-arrow" aria-hidden="true">&#8599;</span>
        </a>`;
    }).join("");

    res.send(`<!doctype html>
        <html lang="en">
        <head>
            <meta charset="utf-8">
            <meta name="viewport" content="width=device-width, initial-scale=1">
            <meta name="theme-color" content="#f3f6f4">
            <title>MI Expense Portal | Identity Workspace</title>
            <link rel="stylesheet" href="/style.css">
        </head>
        <body>
            <div class="app-shell">
                <header class="topbar">
                    <a class="brand" href="/" aria-label="MI Expense Portal home"><span class="brand-mark">M</span><span><strong>Mustard Innovations</strong><small>IDENTITY WORKSPACE</small></span></a>
                    <div class="topbar-right"><span class="environment-tag"><span></span>DEVELOPMENT</span><span class="topbar-divider"></span><span class="product-name">MI Expense Portal</span></div>
                </header>
                <main>
                    <section class="workspace-heading">
                        <div><div class="eyebrow">IDENTITY &amp; ACCESS</div><h1>Access workspace</h1><p>Federated sign-in and role-based access for enterprise applications.</p></div>
                        <div class="trust-stamp"><span class="trust-stamp__icon" aria-hidden="true">&#10003;</span><span><strong>Zero Trust aligned</strong><small>Verify identity · Evaluate access</small></span></div>
                    </section>
                    ${statusMarkup}
                    <section class="section-block" aria-labelledby="providers-heading">
                        <div class="section-heading"><div><div class="section-kicker">FEDERATED SIGN-IN</div><h2 id="providers-heading">Choose an identity provider</h2></div><span class="section-count">02 PROVIDERS</span></div>
                        <div class="provider-grid">${providerCards}</div>
                        <div class="secondary-flow"><span class="secondary-flow__label">ALTERNATE ENTRA FEDERATION</span><span class="secondary-flow__description">SAML 2.0 · Authentication is enabled; role access remains deny-by-default.</span><a href="/auth/saml/login" class="secondary-flow__action">Sign in with Entra SAML <span aria-hidden="true">&#8594;</span></a></div>
                    </section>
                    <section class="lower-grid">
                        <article class="model-panel" aria-labelledby="auth-model-heading">
                            <div class="section-kicker">HOW SIGN-IN WORKS</div><h2 id="auth-model-heading">Authentication models</h2>
                            <div class="model-row"><span class="model-index">01</span><div><strong>OAuth 2.0 + OpenID Connect</strong><p>Entra ID · Authorization Code flow · identity token</p></div><span class="model-tag model-tag--active">ACTIVE</span></div>
                            <div class="model-row"><span class="model-index">02</span><div><strong>SAML 2.0 federation</strong><p>Entra ID and Okta · signed assertions · provider-specific callbacks</p></div><span class="model-tag model-tag--configured">CONFIGURED</span></div>
                        </article>
                        <article class="access-panel" aria-labelledby="access-model-heading">
                            <div class="section-kicker">AFTER AUTHENTICATION</div><h2 id="access-model-heading">Authorization checks</h2>
                            <p class="access-intro">Role-based access control is evaluated per request. Sign-in alone does not grant application access.</p>
                            <div class="access-list">${accessMarkup}</div>
                            <div class="policy-note"><span aria-hidden="true">i</span><p>Only Entra OIDC roles are currently trusted. SAML providers fail closed until role claims are explicitly mapped.</p></div>
                        </article>
                    </section>
                    <footer class="page-footer"><span>MI EXPENSE PORTAL <span class="footer-separator">/</span> IDENTITY LAB</span><span>Microsoft Entra ID <i></i> Okta</span></footer>
                </main>
            </div>
        </body>
        </html>`);
});
    app.listen(PORT, () => {

    console.log(
        `MI Expense Portal running at http://localhost:${PORT}`
    );

});

