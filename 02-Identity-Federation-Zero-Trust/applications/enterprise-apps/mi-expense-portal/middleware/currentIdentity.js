const fs = require("fs");
const path = require("path");

const roleMappingPath = path.join(
    __dirname,
    "..",
    "config",
    "roleMapping.json"
);

const roleMapping = JSON.parse(
    fs.readFileSync(roleMappingPath, "utf8")
);

const KNOWN_ROLES = new Set([
    "Employee",
    "Manager",
    "Finance",
    "Admin"
]);

const OKTA_GROUP_PREFIX = "MI-";

function getCurrentIdentity(req) {
    if (!req.session) {
        return null;
    }

    const provider = req.session.authProvider;
    const providerPolicy = roleMapping.providers[provider];

    // Fail closed for missing or unknown providers.
    if (!provider || !providerPolicy) {
        return null;
    }

    let username = null;
    let displayName = null;
    let approvedRoles = [];

    if (provider === "entra-oidc") {
        const account = req.session.account;

        if (!account || !req.session.idTokenClaims) {
            return null;
        }

        username = account.username || null;
        displayName = account.name || null;

        const tokenRoles = req.session.idTokenClaims.roles;

        if (
            providerPolicy.mode === "trusted-token-roles" &&
            Array.isArray(tokenRoles)
        ) {
            approvedRoles = tokenRoles.filter(
                role =>
                    typeof role === "string" &&
                    KNOWN_ROLES.has(role) &&
                    providerPolicy.allowedRoles.includes(role)
            );
        }
    } else if (provider === "entra-saml") {
        const samlUser = req.session.samlUser;

        if (!samlUser) {
            return null;
        }

        const attributes = samlUser.attributes || {};

        username =
            samlUser.nameID ||
            attributes[
                "http://schemas.xmlsoap.org/ws/2005/05/identity/claims/emailaddress"
            ] ||
            null;

        displayName =
            attributes[
                "http://schemas.microsoft.com/identity/claims/displayname"
            ] ||
            null;

        const claimName = providerPolicy.roleClaim;
        const rawRoles = attributes[claimName];

        if (providerPolicy.mode === "trusted-saml-roles") {
            const candidateRoles = Array.isArray(rawRoles)
                ? rawRoles
                : typeof rawRoles === "string"
                    ? [rawRoles]
                    : [];

            approvedRoles = candidateRoles.filter(
                role =>
                    typeof role === "string" &&
                    KNOWN_ROLES.has(role) &&
                    providerPolicy.allowedRoles.includes(role)
            );
        }
    } else if (provider === "okta-saml") {
        const oktaSamlUser = req.session.oktaSamlUser;

        if (!oktaSamlUser) {
            return null;
        }

        const attributes = oktaSamlUser.attributes || {};

        username =
            oktaSamlUser.nameID ||
            attributes.email ||
            null;

        displayName = [
            attributes.firstName,
            attributes.lastName
        ].filter(value => typeof value === "string" && value.trim()).join(" ") || null;

        const rawGroups = attributes[providerPolicy.groupClaim];

        if (
            providerPolicy.mode === "trusted-saml-groups" &&
            Array.isArray(providerPolicy.allowedRoles) &&
            providerPolicy.groupRoleMap &&
            rawGroups !== undefined
        ) {
            const candidateGroups = Array.isArray(rawGroups)
                ? rawGroups
                : typeof rawGroups === "string"
                    ? [rawGroups]
                    : [];

            const mappedRoles = candidateGroups
                .filter(
                    group =>
                        typeof group === "string" &&
                        group.startsWith(OKTA_GROUP_PREFIX)
                )
                .map(group => providerPolicy.groupRoleMap[group])
                .filter(
                    role =>
                        typeof role === "string" &&
                        KNOWN_ROLES.has(role) &&
                        providerPolicy.allowedRoles.includes(role)
                );

            approvedRoles = [...new Set(mappedRoles)];
        }
    } else {
        return null;
    }

    return {
        provider,
        username,
        displayName,
        roles: approvedRoles
    };
}

module.exports = { getCurrentIdentity };