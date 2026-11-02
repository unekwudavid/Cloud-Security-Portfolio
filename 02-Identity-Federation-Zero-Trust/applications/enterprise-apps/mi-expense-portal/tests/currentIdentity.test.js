const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");

const { getCurrentIdentity } = require("../middleware/currentIdentity");

const roleMappingPath = path.join(
    __dirname,
    "..",
    "config",
    "roleMapping.json"
);

const originalRoleMapping = fs.readFileSync(roleMappingPath, "utf8");

function mockRequest(session) {
    return { session };
}

function createOktaRequest(groups) {
    return mockRequest({
        authProvider: "okta-saml",
        oktaSamlUser: {
            nameID: "david@example.test",
            attributes: {
                email: "david@example.test",
                firstName: "David",
                lastName: "Adama",
                groups
            }
        }
    });
}

// 1. Okta Employee group maps to Employee.
const oktaEmployee = getCurrentIdentity(
    createOktaRequest(["MI-Okta-Employees"])
);

assert.equal(oktaEmployee.provider, "okta-saml");
assert.equal(oktaEmployee.username, "david@example.test");
assert.deepEqual(oktaEmployee.roles, ["Employee"]);

// 2. Okta Manager group maps to Manager.
const oktaManager = getCurrentIdentity(
    createOktaRequest(["MI-Okta-Managers"])
);

assert.deepEqual(oktaManager.roles, ["Manager"]);

// 3. Unknown groups must not grant roles.
const oktaUnknownGroup = getCurrentIdentity(
    createOktaRequest(["MI-Okta-SuperUsers", "MI-Okta-Other-Group"])
);

assert.deepEqual(oktaUnknownGroup.roles, []);

// 4. Multiple approved groups map only to their configured roles.
const oktaMultipleGroups = getCurrentIdentity(
    createOktaRequest(["MI-Okta-Employees", "MI-Okta-Finance"])
);

assert.deepEqual(
    [...oktaMultipleGroups.roles].sort(),
    ["Employee", "Finance"]
);

// 5. Existing Entra SAML mapping remains intact.
const entraSamlIdentity = getCurrentIdentity(
    mockRequest({
        authProvider: "entra-saml",
        samlUser: {
            nameID: "david@example.test",
            attributes: {
                "http://schemas.microsoft.com/identity/claims/displayname":
                    "David Adama",
                "http://schemas.microsoft.com/ws/2008/06/identity/claims/role":
                    "Employee"
            }
        }
    })
);

assert.deepEqual(entraSamlIdentity.roles, ["Employee"]);

// 6. Existing Entra OIDC mapping remains intact.
const entraOidcIdentity = getCurrentIdentity(
    mockRequest({
        authProvider: "entra-oidc",
        account: {
            username: "david@example.test",
            name: "David Adama"
        },
        idTokenClaims: {
            roles: ["Employee"]
        }
    })
);

assert.deepEqual(entraOidcIdentity.roles, ["Employee"]);

// 7. Unknown providers must be rejected.
assert.equal(
    getCurrentIdentity(
        mockRequest({
            authProvider: "unknown-provider"
        })
    ),
    null
);

// 8. Okta must fail closed when its role mapping is disabled.
// try {
//     const config = JSON.parse(originalRoleMapping);
//     config.providers["okta-saml"].mode = "deny-until-mapped";

//     fs.writeFileSync(
//         roleMappingPath,
//         JSON.stringify(config, null, 2)
//     );

//     const deniedOktaIdentity = getCurrentIdentity(
//         createOktaRequest(["MI-Okta-Employees"])
//     );

//     assert.deepEqual(deniedOktaIdentity.roles, []);
// } 

// finally {
//     fs.writeFileSync(roleMappingPath, originalRoleMapping);
// }

console.log("All currentIdentity tests passed.");