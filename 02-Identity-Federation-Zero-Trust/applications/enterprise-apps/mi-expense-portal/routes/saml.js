const express = require("express");
const passport = require("passport");
const { Strategy: SamlStrategy } = require("passport-saml");

///Entra SAML strategy
const { samlConfig } = require("../config/samlConfig");

const router = express.Router();

function summarizeSamlProfile(profile) {
    const attributes = profile?.attributes || {};

    const roleClaimNames = [
        "roles",
        "groups",
        "http://schemas.microsoft.com/ws/2008/06/identity/claims/role"
    ];

    const claims = {};

    for (const name of roleClaimNames) {
        if (Object.prototype.hasOwnProperty.call(attributes, name)) {
            const value = attributes[name];

            claims[name] = {
                type: Array.isArray(value) ? "array" : typeof value,
                count: Array.isArray(value) ? value.length : undefined
            };
        }
    }

    return {
        nameIDPresent: Boolean(profile?.nameID),
        attributeNames: Object.keys(attributes),
        roleGroupClaimSummary: claims
    };
}

passport.use(
    new SamlStrategy(
        {
            ...samlConfig
        },
        (profile, done) => {
            return done(null, profile);
        }
    )
);

passport.serializeUser((user, done) => {
    done(null, user);
});

passport.deserializeUser((user, done) => {
    done(null, user);
});

///okta SAML strategy
const { oktaSamlConfig } = require("../config/oktaSamlConfig");

passport.use(
    "okta-saml",
    new SamlStrategy(
        {
            ...oktaSamlConfig
        },
        (profile, done) => {
            return done(null, profile);
        }
    )
);


/*
 * Start SAML authentication
 */
router.get(
    "/login",
    passport.authenticate("saml")
);


/*
 * SAML Assertion Consumer Service (ACS)
 */
router.post(
    "/callback",
    passport.authenticate("saml", {
        failureRedirect: "/"
    }),
    (req, res) => {

        console.log("=== SAML AUTHENTICATION SUCCESS ===");

        console.log("=== ENTRA SAML PROFILE SUMMARY ===");
        console.dir(summarizeSamlProfile(req.user), {
            depth: null
        });
        
        console.log("=== SAML ATTRIBUTES ===");
        console.dir(req.user?.attributes, { depth: null });

        console.log("=== SAML ROLES ===");
        console.log("req.user.roles:", req.user?.roles);
        console.log("req.user.attributes.roles:", req.user?.attributes?.roles);
        console.log(
            "URI role claim:",
            req.user?.attributes?.[
                "http://schemas.microsoft.com/ws/2008/06/identity/claims/role"
            ]
        );

        // Mark the provider that authenticated this session.
        req.session.authProvider = "entra-saml";

        // Clear identities and tokens from other authentication providers.
        delete req.session.account;
        delete req.session.accessToken;
        delete req.session.idTokenClaims;
        delete req.session.oktaSamlUser;

        req.session.samlUser = req.user;
                res.redirect("/");
            }
          );

/*
 * Start Okta SAML authentication
 */
router.get(
    "/okta/login",
    passport.authenticate("okta-saml")
);


router.use("/okta/callback", (req, res, next) => {
    console.log("=== OKTA SAML CALLBACK REQUEST ===");
    console.log("Method:", req.method);
    console.log("Content-Type:", req.headers["content-type"]);
    console.log("Has SAMLResponse:", Boolean(req.body?.SAMLResponse));
    console.log("Query keys:", Object.keys(req.query || {}));
    next();
});

router.post(
    "/okta/callback",
    (req, res, next) => {
        console.log("OKTA SAML CALLBACK HIT (POST)");
        console.log("Method:", req.method);
        console.log("Content-Type:", req.headers["content-type"]);
        console.log("Callback session ID:", req.sessionID);
        console.log("Callback cookie present:", Boolean(req.headers.cookie));
        next();
    },
    passport.authenticate("okta-saml", {
        failureRedirect: "/"
    }),
    (req, res, next) => {
        if (!req.session || !req.user) {
            return res.status(401).send(
                "Authentication required."
            );
        }

        req.session.authProvider = "okta-saml";

        // Remove identity data from other providers.
        delete req.session.account;
        delete req.session.accessToken;
        delete req.session.idTokenClaims;
        delete req.session.samlUser;

        // Store the authenticated Okta profile.
        console.log("=== OKTA SAML PROFILE SUMMARY ===");
        console.dir(summarizeSamlProfile(req.user), {
            depth: null
        });
        req.session.oktaSamlUser = req.user;

        // Log the SAML attributes for debugging.
        const groups = req.user?.attributes?.groups;

        console.log("=== OKTA GROUP VALUE CHECK ===");
        console.log("Groups type:", typeof groups);
        console.log("Groups is array:", Array.isArray(groups));
        console.log(
        "Groups value:",
        typeof groups === "string"
            ? groups.slice(0, 500)
        : Array.isArray(groups)
            ? groups.filter(value => typeof value === "string")
            : "Missing or unsupported format"
);

        // Ensure the provider-specific session state is saved
        // before redirecting.
        req.session.save(err => {
            if (err) {
                return next(err);
            }

            return res.redirect("/");
        });
    }
);

module.exports = router;