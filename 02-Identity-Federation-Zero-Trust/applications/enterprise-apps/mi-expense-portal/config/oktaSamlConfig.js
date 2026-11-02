require("dotenv").config();

const fs = require("fs");
const path = require("path");

const oktaCertificatePath = path.join(
    __dirname,
    "okta-saml-cert.pem"
);

const fallbackBaseUrl = (
    process.env.PUBLIC_BASE_URL ||
    process.env.APP_BASE_URL ||
    "http://localhost:3000"
).replace(/\/$/, "");

const oktaSamlConfig = {
    entryPoint: process.env.OKTA_SAML_ENTRY_POINT,
    issuer: process.env.SAML_ISSUER,
    callbackUrl:
        process.env.OKTA_SAML_CALLBACK_URL ||
        `${fallbackBaseUrl}/auth/saml/okta/callback`,
    cert: fs.readFileSync(oktaCertificatePath, "utf8"),
    identifierFormat: null,
    acceptedClockSkewMs: 5000
};

module.exports = { oktaSamlConfig };
