
const { getCurrentIdentity } = require("./currentIdentity");

const TRUSTED_ROLE_MAPPING_MODES = new Set([
    "trusted-token-roles",
    "trusted-saml-roles",
    "trusted-saml-groups"
]);

function requireRole(requiredRole) {
    return (req, res, next) => {
    // Debugging information    
console.log("=== AUTHORIZATION SESSION CHECK ===");
console.log("Request URL:", req.originalUrl);
console.log("Session ID:", req.sessionID);
console.log("Cookie present:", Boolean(req.headers.cookie));
console.log("Auth provider:", req.session?.authProvider);
console.log("Okta profile present:", Boolean(req.session?.oktaSamlUser));
        const identity = getCurrentIdentity(req);
// Debugging information
        console.log("=== AUTHORIZATION DEBUG ===");
console.log("Session exists:", Boolean(req.session));
console.log("Session ID:", req.sessionID);
console.log("Auth provider:", req.session?.authProvider);
console.log("Okta profile exists:", Boolean(req.session?.oktaSamlUser));
console.log("Identity exists:", Boolean(identity));

        if (!identity) {
            return res.status(401).send("Authentication required.");
        }

        const roleMapping = require("../config/roleMapping.json");
        const providerPolicy = roleMapping.providers?.[identity.provider];

        if (
            !providerPolicy ||
            !TRUSTED_ROLE_MAPPING_MODES.has(providerPolicy.mode) ||
            !Array.isArray(providerPolicy.allowedRoles)
        ) {
            return res.status(403).send("Forbidden.");
        }

        if (
            !Array.isArray(identity.roles) ||
            !providerPolicy.allowedRoles.includes(requiredRole) ||
            !identity.roles.includes(requiredRole)
        ) {
            return res.status(403).send("Forbidden.");
        }

        req.currentIdentity = identity;
        return next();
    };
}

module.exports = { requireRole };
