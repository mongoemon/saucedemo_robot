# SauceDemo Robot Framework — API Testing Guide

This guide explains the **API test layer** added to the project: what it tests, why it exists alongside the UI tests, and how each file is built. It is a companion to [PROJECT_STRUCTURE_GUIDE.md](PROJECT_STRUCTURE_GUIDE.md).

---

## 1. What "API Tests" Mean for SauceDemo

SauceDemo does not expose a public REST API. The phrase "API tests" here covers two distinct testing layers that sit **below** the full browser UI tests:

| Layer | What it tests | Library used | Browser needed? |
|---|---|---|---|
| **HTTP API** | Raw HTTP responses — status codes, headers, content type, response time | `RequestsLibrary` | No |
| **Storage API** | Browser `localStorage` state — cart data, session data, persistence | `SeleniumLibrary` + `Execute JavaScript` | Yes |

Together they give fast, targeted coverage of application behaviour that is harder or slower to assert through the full Selenium UI.

---

## 2. Updated Directory Layout

```
saucedemo/
├── resource/
│   ├── web/                          ← existing page-level resources (unchanged)
│   │   ├── common.resource
│   │   ├── login_page.resource
│   │   ├── product_page.resource
│   │   ├── cart_page.resource
│   │   └── checkout_page.resource
│   └── api/                          ← NEW: API-level resources
│       ├── http_api.resource         ← HTTP session + assertion keywords
│       └── storage_api.resource      ← localStorage read/write/assert keywords
├── test_script/
│   ├── web/                          ← existing UI suites (unchanged)
│   └── api/                          ← NEW: API test suites
│       ├── http_api.robot            ← 15 HTTP-level tests (no browser)
│       └── storage_api.robot         ← 9 localStorage API tests
├── requirements.txt                  ← added robotframework-requests
└── doc/
    └── API_TESTING_GUIDE.md          ← you are here
```

The same structural rule as the UI layer applies: **one resource file per concern**. `http_api.resource` owns everything HTTP; `storage_api.resource` owns everything localStorage.

---

## 3. The HTTP API Layer

### 3.1 How it works

`RequestsLibrary` makes direct HTTP requests without opening a browser. The suite runs a single `Create Session` in the `Suite Setup` and then issues `GET On Session` calls. No ChromeDriver is required.

```
Suite Setup → Create HTTP Session
   └── GET On Session → response object
           ├── status_code
           ├── headers (Content-Type, security headers, …)
           ├── text (HTML body)
           └── elapsed (round-trip time)
```

### 3.2 Annotated resource — `resource/api/http_api.resource`

```robot
*** Settings ***
Library    RequestsLibrary    ← HTTP client; no browser dependency
Library    Collections        ← needed for Dictionary Should Contain Key

*** Variables ***
${base_url}                  https://www.saucedemo.com   ← single source of truth for the host
${home_path}                 /
${inventory_path}            /inventory.html
...
${session_alias}             saucedemo    ← named session reused by all keywords
${content_type_html}         text/html
${max_response_ms}           3000         ← performance threshold shared by all timing keywords

*** Keywords ***
Create HTTP Session
    Create Session    ${session_alias}    ${base_url}    verify=True
    ← verify=True enforces TLS certificate validation; fail fast if cert is bad

Get Response
    [Arguments]    ${path}=${home_path}
    ${response}=    GET On Session    ${session_alias}    ${path}
    RETURN    ${response}
    ← returns the full response object; callers decide what to assert

Verify Response Time Within
    [Arguments]    ${response}    ${max_ms}=${max_response_ms}
    ${elapsed_ms}=    Evaluate    ${response.elapsed.total_seconds()} * 1000
    Should Be True    ${elapsed_ms} < ${max_ms}
    ...    Response took ${elapsed_ms:.0f}ms, threshold is ${max_ms}ms
    ← :.0f suppresses decimal noise in the failure message

Verify Header Present
    [Arguments]    ${response}    ${header_name}
    Dictionary Should Contain Key    ${response.headers}    ${header_name}
    ← response.headers is a case-insensitive dict; no need to normalise case
```

**Why this is great:**
- `Create HTTP Session` is called once at suite level, not per test. All 15 tests reuse the same TCP connection pool — faster and closer to real usage.
- `Get Response` returns the full object without any assertions. Each verification keyword is a single-purpose assertion. A test can call `Verify Status Is OK` and `Verify Response Time Within` on the same response object without making two HTTP calls.
- `verify=True` means a broken TLS certificate fails immediately rather than producing confusing SSL warnings later.

### 3.3 Annotated test file — `test_script/api/http_api.robot`

```robot
*** Settings ***
Suite Setup      Create HTTP Session   ← one session for all 15 tests
Test Tags        api    http           ← suite-level tags; tests add smoke/performance/security

*** Test Cases ***
TC_HTTP_001 - Home page returns HTTP 200
    [Tags]    smoke    positive
    ${response}=    Get Response    ${home_path}
    Verify Status Is OK    ${response}
    ← simplest possible test: one response, one assertion

TC_HTTP_012 - All application pages respond within 3 seconds
    [Tags]    performance    positive
    [Template]    Page Responds Within Threshold   ← data-driven: run the keyword once per path
    ${home_path}
    ${inventory_path}
    ${cart_path}
    ${checkout_step_one_path}
    ${checkout_step_two_path}
    ${checkout_complete_path}
    ← 6 data rows → 6 Robot Framework sub-tests with individual pass/fail

TC_HTTP_013 - Response includes X-Content-Type-Options header
    [Tags]    security    positive
    ${response}=    Get Response    ${home_path}
    Verify Header Present    ${response}    X-Content-Type-Options
    ← failing this test means the server is missing a recommended security header
```

**Why this is great:**
- No `Test Setup` or `Test Teardown` needed. There is no browser to open or close. This makes the suite noticeably faster than any UI suite.
- `TC_HTTP_012` uses `[Template]` inside the test body rather than a `*** Test Cases ***` template section. This keeps all six paths in one logical test case while still reporting individual sub-test results.
- Security header tests (`TC_HTTP_013–015`) are tagged `security` so they can be run in isolation during a security audit: `robot -i security test_script/api/`.

### 3.4 What the HTTP tests cover

| Test ID | Category | What is checked |
|---|---|---|
| TC_HTTP_001–006 | Status | All 6 app routes return HTTP 200 |
| TC_HTTP_007–008 | Content-Type | HTML declared in Content-Type header |
| TC_HTTP_009–010 | Body | `Swag Labs` present in the HTML response |
| TC_HTTP_011–012 | Performance | All routes respond within 3 000 ms |
| TC_HTTP_013 | Security | `X-Content-Type-Options` header present |
| TC_HTTP_014 | Security | `X-Frame-Options` header present |
| TC_HTTP_015 | Security | `Strict-Transport-Security` header present |

---

## 4. The Storage API Layer

### 4.1 How SauceDemo uses localStorage

SauceDemo is a React single-page application. All client-side state is persisted in `localStorage` under two keys:

| Key | Type | Contents |
|---|---|---|
| `session-username` | `string` | Username of the logged-in user, e.g. `"standard_user"` |
| `cart-contents` | `JSON array` | Integer product IDs in the cart, e.g. `[4, 0, 1]` |

When the app boots, it reads these keys to restore state. When the user logs out, it clears them. Testing this layer directly is more reliable than asserting badge counts through the UI, because it verifies the **source of truth** rather than the rendered output.

### 4.2 Product ID reference

| Product | localStorage ID |
|---|---|
| Sauce Labs Backpack | `4` |
| Sauce Labs Bike Light | `0` |
| Sauce Labs Bolt T-Shirt | `1` |
| Sauce Labs Fleece Jacket | `5` |
| Sauce Labs Onesie | `2` |
| Test.allTheThings() T-Shirt (Red) | `3` |

These IDs are used by `Inject Cart Items Via LocalStorage` to seed cart state without going through the UI.

### 4.3 Annotated resource — `resource/api/storage_api.resource`

```robot
*** Settings ***
Resource    ${CURDIR}/../web/common.resource
← inherits SeleniumLibrary (provides Execute JavaScript) without repeating the import

*** Variables ***
${cart_storage_key}        cart-contents      ← centralised key names; one edit fixes all keywords
${session_username_key}    session-username

*** Keywords ***
Get LocalStorage Item
    [Arguments]    ${key}
    ${value}=    Execute JavaScript    return localStorage.getItem('${key}')
    RETURN    ${value}
    ← returns Python None when the key is absent (JavaScript null → Python None)

Get Cart From LocalStorage
    ${raw}=    Get LocalStorage Item    ${cart_storage_key}
    IF    $raw is None           ← handle missing key gracefully: return an empty list
        ${cart}=    Create List
        RETURN    ${cart}
    END
    ${cart}=    Evaluate    json.loads($raw)    json
    RETURN    ${cart}
    ← $raw (Robot Framework variable syntax in Evaluate) passes the string to json.loads

Verify Cart Item Count In LocalStorage
    [Arguments]    ${expected_count}
    ${cart}=    Get Cart From LocalStorage
    Length Should Be    ${cart}    ${expected_count}
    ← single source of truth: all count assertions go through this keyword

Inject Cart Items Via LocalStorage
    [Arguments]    ${json_array}
    Set LocalStorage Item    ${cart_storage_key}    ${json_array}
    Reload Page
    ← Reload Page triggers the React app to re-read localStorage and re-render the badge
```

**Why this is great:**
- `Get LocalStorage Item` is the only place `Execute JavaScript` is called. All higher-level keywords call `Get LocalStorage Item` → `Get Cart From LocalStorage` → `Verify Cart Item Count In LocalStorage`. JavaScript is isolated to one keyword; callers never write JS.
- `Get Cart From LocalStorage` handles `None` gracefully. Without this guard, `json.loads(None)` would raise a Python exception and produce a confusing error rather than a clear assertion failure.
- `Inject Cart Items Via LocalStorage` + `Reload Page` is the minimal sequence needed to bypass the UI entirely and test how the app restores state on boot.

### 4.4 Annotated test file — `test_script/api/storage_api.robot`

```robot
*** Settings ***
Resource    ${CURDIR}/../../resource/web/login_page.resource   ← Open Login Page, Login keywords
Resource    ${CURDIR}/../../resource/web/product_page.resource ← Add Products To Cart, cart badge
Resource    ${CURDIR}/../../resource/api/storage_api.resource  ← localStorage keywords
Test Setup       Open Login Page   ← real browser needed; same Chrome setup as UI tests
Test Teardown    Close Browser
Test Tags        api    storage

*** Test Cases ***
TC_Storage_001 - Session username is stored in localStorage after successful login
    [Tags]    smoke    positive
    Login With Valid Credentials          ← UI action: fills the form and asserts inventory page
    Verify Session Username In LocalStorage    ${standard_user}
    ← storage assertion: checks the key directly, not any visible element

TC_Storage_003 - Failed login does not create a session in localStorage
    [Tags]    negative
    Login With Credentials    ${locked_out_user}    ${valid_password}   ← low-level login (no assertion)
    Verify Session Is Cleared In LocalStorage
    ← verifies the app does NOT write a session on a failed authentication attempt

TC_Storage_008 - Cart localStorage persists across a page reload
    [Tags]    positive
    Login With Valid Credentials
    Add Products To Cart    ${backpack_add_to_cart_button}    ${bike_light_add_to_cart_button}
    Verify Cart Item Count In LocalStorage    2   ← before reload
    Reload Page
    Verify Cart Item Count In LocalStorage    2   ← after reload: confirms data was not wiped

TC_Storage_009 - Cart badge reflects state directly injected into localStorage
    [Tags]    positive
    Login With Valid Credentials
    Inject Cart Items Via LocalStorage    [4, 0]   ← bypasses UI: writes IDs 4 and 0 directly
    Verify Cart Badge Count Is    2               ← UI assertion: badge must reflect the injected state
    ← mixing a storage write with a UI read is intentional: it tests the app's boot-time restore logic
```

**Why this is great:**
- `TC_Storage_003` (negative login) uses `Login With Credentials` rather than `Login With Valid Credentials`. The distinction matters: the low-level keyword types and clicks without asserting success, so the test can proceed to verify the storage state.
- `TC_Storage_008` makes the same assertion twice, before and after `Reload Page`. The second assertion is not redundant — it is the entire point of the test.
- `TC_Storage_009` deliberately mixes a Storage API write (`Inject Cart Items Via LocalStorage`) with a UI assertion (`Verify Cart Badge Count Is`). This tests the application's boot-time state-restoration path, which no pure UI test exercises.

### 4.5 What the storage tests cover

| Test ID | Category | What is checked |
|---|---|---|
| TC_Storage_001 | Session | `session-username` written on successful login |
| TC_Storage_002 | Session | `session-username` cleared on logout |
| TC_Storage_003 | Session | `session-username` not written on failed login |
| TC_Storage_004 | Cart | One item ID stored after adding one product |
| TC_Storage_005 | Cart | Three item IDs stored after adding three products |
| TC_Storage_006 | Cart | Item count decrements when a product is removed |
| TC_Storage_007 | Cart | Cart array is empty after all products removed |
| TC_Storage_008 | Persistence | Cart array survives a page reload |
| TC_Storage_009 | Persistence | App badge re-renders correctly from injected localStorage state |

---

## 5. How the Three Layers Fit Together

```
┌─────────────────────────────────────────────────────────────────┐
│  E2E tests (E2E.robot)                                          │
│  Full browser flow: login → add → cart → checkout → logout      │
│  Slowest; highest confidence in the complete user journey        │
├─────────────────────────────────────────────────────────────────┤
│  UI tests (login / product / cart / checkout)                   │
│  Individual feature areas; full Selenium + Chrome               │
│  Catches visual regressions and page-level interaction bugs     │
├─────────────────────────────────────────────────────────────────┤
│  Storage API tests (storage_api.robot)      ← NEW              │
│  Browser + JavaScript; no page navigation for assertions        │
│  Catches state management bugs invisible to the UI              │
├─────────────────────────────────────────────────────────────────┤
│  HTTP API tests (http_api.robot)            ← NEW              │
│  No browser; pure HTTP requests                                 │
│  Fastest; catches server/infra regressions early                │
└─────────────────────────────────────────────────────────────────┘
```

Run the bottom layer first. If `http_api.robot` is red, there is no point running UI tests against a broken server.

---

## 6. Updated Tag Strategy

| Tag | Meaning | Run command |
|---|---|---|
| `smoke` | Critical happy-path; must pass at all times | `robot -i smoke test_script/` |
| `positive` | Valid / happy-path scenario | — |
| `negative` | Invalid input or error condition | `robot -i negative test_script/` |
| `api` | Any API-layer test (HTTP or storage) | `robot -i api test_script/api/` |
| `http` | HTTP-only tests (no browser) | `robot -i http test_script/api/` |
| `storage` | localStorage API tests (browser required) | `robot -i storage test_script/api/` |
| `performance` | Response time assertions | `robot -i performance test_script/api/` |
| `security` | Security header checks | `robot -i security test_script/api/` |
| `login` / `product` / `cart` / `checkout` / `e2e` | Feature area | `robot -i cart test_script/` |

---

## 7. Running the API Tests

```bash
# Run all API tests
python -m robot -d results/api test_script/api/

# HTTP tests only — no browser, fastest feedback
python -m robot -d results/api test_script/api/http_api.robot

# Storage API tests only
python -m robot -d results/api test_script/api/storage_api.robot

# Smoke suite across all layers (UI + API)
python -m robot -d results -i smoke test_script/

# Security headers only
python -m robot -d results/api -i security test_script/api/http_api.robot

# Performance only
python -m robot -d results/api -i performance test_script/api/http_api.robot
```

---

## 8. Dependency

`robotframework-requests` must be installed. It is already in `requirements.txt`:

```bash
pip install -r requirements.txt
```

`robotframework-seleniumlibrary` (already present) handles the storage API tests. No additional installation is needed for that layer.
